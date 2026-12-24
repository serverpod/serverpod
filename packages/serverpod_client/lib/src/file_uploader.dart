import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// The outcome of an upload made by a [FileUploader].
class FileUploadResult {
  /// True if the file was uploaded.
  final bool success;

  /// The HTTP status code of the response, or null if the upload failed before
  /// a response was received.
  final int? statusCode;

  /// The response body of a rejected upload, which is where the server and
  /// storage providers explain the rejection. It is null if the upload
  /// succeeded or the response has no body.
  final String? reason;

  /// The error that stopped the upload or the reading of its response, such as
  /// a network error or an error from the source stream. It is null if the
  /// whole response was received.
  final Object? error;

  /// Creates a new [FileUploadResult].
  const FileUploadResult({
    required this.success,
    this.statusCode,
    this.reason,
    this.error,
  });

  @override
  String toString() =>
      'FileUploadResult(success: $success, statusCode: $statusCode, '
      'reason: $reason, error: $error)';
}

/// The file uploader uploads files to Serverpod's cloud storage. On the server
/// you can setup a custom storage service, such as S3 or Google Cloud. To
/// directly upload a file, you first need to retrieve an upload description
/// from your server. After the file is uploaded, make sure to notify the server
/// by calling `verifyUpload` on the current Session object.
class FileUploader {
  late final _UploadDescription _uploadDescription;
  bool _attemptedUpload = false;

  /// Creates a new FileUploader from an [uploadDescription] created by the
  /// server.
  FileUploader(String uploadDescription) {
    _uploadDescription = _UploadDescription(uploadDescription);
  }

  /// Uploads a file contained by a [ByteData] object, returns true if
  /// successful. Use [uploadByteDataWithResult] to find out why an upload
  /// failed.
  Future<bool> uploadByteData(ByteData byteData) async =>
      (await uploadByteDataWithResult(byteData)).success;

  /// Uploads a file from a [Stream], returns true if successful. The [length]
  /// of the stream is optional. If it's not provided for a multipart upload
  /// and the upload description doesn't pin the exact file size, the entire
  /// file will be buffered in memory. Use [uploadWithResult] to find out why
  /// an upload failed.
  Future<bool> upload(Stream<List<int>> stream, [int? length]) async =>
      (await uploadWithResult(stream, length)).success;

  /// Uploads a file contained by a [ByteData] object and returns the outcome
  /// of the upload. A failed upload does not throw.
  Future<FileUploadResult> uploadByteDataWithResult(ByteData byteData) {
    var stream = http.ByteStream.fromBytes(Uint8List.sublistView(byteData));
    return _upload(stream, byteData.lengthInBytes);
  }

  /// Uploads a file from a [Stream] and returns the outcome of the upload. A
  /// failed upload does not throw. The [length] of the stream is optional. If
  /// it's not provided for a multipart upload and the upload description
  /// doesn't pin the exact file size, the entire file will be buffered in
  /// memory.
  Future<FileUploadResult> uploadWithResult(
    Stream<List<int>> stream, [
    int? length,
  ]) => _upload(stream.toByteStream(), length);

  Future<FileUploadResult> _upload(http.ByteStream stream, int? length) async {
    if (_attemptedUpload) {
      throw Exception(
        'Data has already been uploaded using this FileUploader.',
      );
    }
    _attemptedUpload = true;

    // The client is closed in the `finally` below instead of relying on the
    // response stream's `onDone`, which is skipped when the stream errors.
    final client = http.Client();
    try {
      switch (_uploadDescription.type) {
        case _UploadType.binary:
          final method = _uploadDescription.method ?? 'POST';
          final request = _BinaryUploadRequest(
            method,
            _uploadDescription.url,
            stream,
          );

          // Apply custom headers from description, with defaults
          final headers = {
            'Content-Type': 'application/octet-stream',
            'Accept': '*/*',
            ..._uploadDescription.headers,
          };
          request.headers.addAll(headers);
          request.contentLength = length;

          final response = await client.send(request);

          // Accept both 200 and 204 as success (PUT uploads often return 200)
          return await _readResult(
            response,
            success: response.statusCode == 200 || response.statusCode == 204,
          );

        case _UploadType.multipart:
          // Multipart providers require a Content-Length, so a file size
          // pinned by the server's policy lets the stream be sent unbuffered.
          length ??= _uploadDescription.contentLength;
          var multipartFile = switch (length) {
            null => http.MultipartFile.fromBytes(
              _uploadDescription.field!,
              await stream.toBytes(),
              filename: _uploadDescription.fileName,
            ),
            _ => http.MultipartFile(
              _uploadDescription.field!,
              stream,
              length,
              filename: _uploadDescription.fileName,
            ),
          };

          var request = http.MultipartRequest('POST', _uploadDescription.url);
          request.files.add(multipartFile);
          for (var key in _uploadDescription.requestFields.keys) {
            request.fields[key] = _uploadDescription.requestFields[key]!;
          }

          var response = await client.send(request);

          return await _readResult(
            response,
            success: response.statusCode == 204,
          );
      }
    } catch (e) {
      return FileUploadResult(success: false, error: e);
    } finally {
      client.close();
    }
  }

  /// Reads the [response] to its end, keeping the body only as the reason of a
  /// rejected upload.
  Future<FileUploadResult> _readResult(
    http.StreamedResponse response, {
    required bool success,
  }) async {
    try {
      if (success) {
        await response.stream.drain();
        return FileUploadResult(success: true, statusCode: response.statusCode);
      }

      final body = await response.stream.toBytes();
      return FileUploadResult(
        success: false,
        statusCode: response.statusCode,
        reason: body.isEmpty ? null : utf8.decode(body, allowMalformed: true),
      );
    } catch (e) {
      return FileUploadResult(
        success: false,
        statusCode: response.statusCode,
        error: e,
      );
    }
  }
}

/// A request that sends the stream of a binary upload as its body.
///
/// Unlike [http.StreamedRequest], the stream is only listened to once the
/// client sends the body, the same way [http.MultipartRequest] reads its files.
/// A request that cannot be sent therefore never listens to the stream, which
/// would otherwise keep a source such as `File.openRead()` open.
class _BinaryUploadRequest extends http.BaseRequest {
  final http.ByteStream _body;

  _BinaryUploadRequest(super.method, super.url, this._body);

  @override
  http.ByteStream finalize() {
    super.finalize();
    return _body;
  }
}

enum _UploadType {
  binary,
  multipart,
}

class _UploadDescription {
  late _UploadType type;
  late Uri url;
  String? field;
  String? fileName;
  Map<String, String> requestFields = {};

  /// HTTP method for binary uploads (defaults to POST for backwards compat).
  String? method;

  /// Custom headers for binary uploads.
  Map<String, String> headers = {};

  /// Exact file size in bytes pinned by a multipart upload policy, if any.
  int? contentLength;

  _UploadDescription(String description) {
    var data = jsonDecode(description);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Description not a JSON (map) object');
    }
    if (data['type'] == 'binary') {
      type = _UploadType.binary;
    } else if (data['type'] == 'multipart') {
      type = _UploadType.multipart;
    } else {
      throw const FormatException('Missing type, can be binary or multipart');
    }

    url = Uri.parse(data['url']);

    if (type == _UploadType.multipart) {
      field = data['field'];
      fileName = data['file-name'];
      requestFields = (data['request-fields'] as Map).cast<String, String>();
      contentLength = _policyContentLength(requestFields);
    } else if (type == _UploadType.binary) {
      method = data['method'] as String?;
      if (data['headers'] != null) {
        headers = (data['headers'] as Map).cast<String, String>();
      }
    }
  }

  /// Reads the file size from a presigned POST policy whose
  /// `content-length-range` condition has equal lower and upper bounds.
  static int? _policyContentLength(Map<String, String> requestFields) {
    String? policy;
    for (var entry in requestFields.entries) {
      if (entry.key.toLowerCase() == 'policy') policy = entry.value;
    }
    if (policy == null) return null;

    try {
      var decoded = jsonDecode(utf8.decode(base64.decode(policy)));
      if (decoded is! Map) return null;
      var conditions = decoded['conditions'];
      if (conditions is! List) return null;
      for (var condition in conditions) {
        if (condition is List &&
            condition.length == 3 &&
            condition[0] == 'content-length-range' &&
            condition[1] is int &&
            condition[1] == condition[2]) {
          return condition[1] as int;
        }
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}

extension on Stream<List<int>> {
  http.ByteStream toByteStream() {
    final self = this;
    if (self is http.ByteStream) return self;
    return http.ByteStream(self);
  }
}
