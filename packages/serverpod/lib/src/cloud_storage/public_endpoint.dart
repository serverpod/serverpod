import 'dart:convert';
import 'dart:io' show HttpStatus;
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod/src/generated/cloud_storage_direct_download.dart';
import 'package:serverpod/src/generated/cloud_storage_direct_upload.dart';
import 'package:path/path.dart' as p;

const _endpointName = 'serverpod_cloud_storage';

const _mimeTypeMapping = <String, MimeType>{
  '.js': MimeType.javascript,
  '.json': MimeType.json,
  '.wasm': MimeType('application', 'wasm'),
  '.css': MimeType.css,
  '.png': MimeType('image', 'png'),
  '.jpg': MimeType('image', 'jpeg'),
  '.jpeg': MimeType('image', 'jpeg'),
  '.svg': MimeType('image', 'svg+xml'),
  '.ttf': MimeType('application', 'x-font-ttf'),
  '.woff': MimeType('application', 'x-font-woff'),
  '.mp3': MimeType('audio', 'mpeg'),
  '.pdf': MimeType.pdf,
};

/// Endpoint for the default public [DatabaseCloudStorage].
@doNotGenerate
class CloudStoragePublicEndpoint extends Endpoint {
  @override
  bool get sendAsRaw => true;

  /// Retrieves a file from the public database cloud storage.
  Future<Response> file(MethodCallSession session, String path) =>
      _fileResponse(session, storageId: 'public', path: path);

  /// Retrieves a file using a temporary database-storage download token.
  Future<Response> temporaryFile(
    MethodCallSession session,
    String storageId,
    String path,
    String key,
  ) async {
    final download = await CloudStorageDirectDownloadEntry.db.findFirstRow(
      session,
      where: (t) =>
          t.storageId.equals(storageId) &
          t.path.equals(path) &
          t.authKey.equals(key) &
          (t.expiration > DateTime.now().toUtc()),
    );
    if (download == null) {
      await CloudStorageDirectDownloadEntry.db.deleteWhere(
        session,
        where: (t) => t.expiration < DateTime.now().toUtc(),
      );
      throw EndpointNotFoundException('Temporary download URL is invalid.');
    }

    return _fileResponse(
      session,
      storageId: storageId,
      path: path,
      contentTypeOverride: download.contentType,
      downloadFileName: download.downloadFileName,
    );
  }

  /// Uploads a file to the public database cloud storage.
  Future<Response> upload(
    MethodCallSession session,
    String storageId,
    String path,
    String key,
  ) async {
    // Confirm that we are allowed to do the upload
    var uploadInfo = await session.db
        .findFirstRow<CloudStorageDirectUploadEntry>(
          where:
              CloudStorageDirectUploadEntry.t.storageId.equals(storageId) &
              CloudStorageDirectUploadEntry.t.path.equals(path),
        );

    if (uploadInfo == null ||
        uploadInfo.authKey != key ||
        !uploadInfo.expiration.isAfter(DateTime.now().toUtc())) {
      return _rejectUpload(
        session,
        HttpStatus.forbidden,
        'Upload authorization is invalid or has expired.',
      );
    }

    var storage = server.serverpod.storage[storageId];
    if (storage is! DatabaseCloudStorage) {
      return _rejectUpload(
        session,
        HttpStatus.notFound,
        'Storage "$storageId" does not accept uploads through the server.',
      );
    }

    // The upload was authorized with its own size limit, so the request size
    // limit of the server does not apply.
    var body = await _readBinaryBody(session.request, uploadInfo.maxFileSize);
    if (body == null) {
      return _rejectUpload(
        session,
        HttpStatus.requestEntityTooLarge,
        'File exceeds the maximum allowed size of ${uploadInfo.maxFileSize} '
        'bytes.',
      );
    }

    if (uploadInfo.contentLength != null &&
        body.length != uploadInfo.contentLength) {
      return _rejectUpload(
        session,
        HttpStatus.badRequest,
        'File size (${body.length} bytes) does not match the expected '
        'content length (${uploadInfo.contentLength} bytes).',
      );
    }

    var byteData = ByteData.sublistView(body);

    try {
      await storage.storeUnverifiedFile(
        session: session,
        path: path,
        byteData: byteData,
        options: StoreFileOptions(
          preventOverwrite: uploadInfo.preventOverwrite,
          metadata: FileMetadata(
            contentType: uploadInfo.contentType,
            cacheControl: uploadInfo.cacheControl,
            contentDisposition: uploadInfo.contentDisposition,
            contentEncoding: uploadInfo.contentEncoding,
            custom: _decodeCustomMetadata(uploadInfo.customMetadata),
          ),
        ),
      );
    } on CloudStorageFileAlreadyExistsException {
      return _rejectUpload(
        session,
        HttpStatus.conflict,
        'A file already exists at "$path".',
      );
    }

    await CloudStorageDirectUploadEntry.db.deleteRow(session, uploadInfo);

    return Response.ok(body: Body.fromString('true'));
  }

  Response _rejectUpload(Session session, int statusCode, String reason) {
    session.log('Upload rejected: $reason', level: LogLevel.warning);
    return Response(statusCode, body: Body.fromString(reason));
  }

  Future<Uint8List?> _readBinaryBody(Request request, int maxFileSize) async {
    int len = 0;
    var builder = BytesBuilder(copy: false);

    await for (var chunk in request.read()) {
      len += chunk.length;
      // Keep draining an oversized body. Cancelling the read resets the
      // connection before the client receives the response.
      if (len > maxFileSize) {
        builder.clear();
        continue;
      }
      builder.add(chunk);
    }
    return len > maxFileSize ? null : builder.takeBytes();
  }

  Future<Response> _fileResponse(
    MethodCallSession session, {
    required String storageId,
    required String path,
    String? contentTypeOverride,
    String? downloadFileName,
  }) async {
    try {
      final storage = server.serverpod.storage[storageId];
      if (storage is! DatabaseCloudStorage) {
        throw EndpointNotFoundException(
          'Expected DatabaseCloudStorage instance but got: ${storage.runtimeType}',
        );
      }

      final (:file, :stat) = await storage.retrieveFileWithStat(
        session: session,
        path: path,
      );

      final extension = p.extension(path).toLowerCase();
      final contentType = switch (contentTypeOverride ?? stat.contentType) {
        final value? => ContentTypeHeader.parse(value),
        null => ContentTypeHeader(
          mimeType: _mimeTypeMapping[extension] ?? MimeType.octetStream,
        ),
      };
      final headers = Headers.build((mutableHeaders) {
        if (stat.cacheControl != null) {
          mutableHeaders['Cache-Control'] = [stat.cacheControl!];
        }
        if (stat.contentEncoding != null) {
          mutableHeaders['Content-Encoding'] = [stat.contentEncoding!];
        }
        final disposition = downloadFileName == null
            ? stat.contentDisposition
            : "attachment; filename*=UTF-8''${Uri.encodeComponent(downloadFileName)}";
        if (disposition != null) {
          mutableHeaders['Content-Disposition'] = [disposition];
        }
      });
      var bodyType = BodyType.fromContentType(contentType);
      final charset = contentType.charset;
      if (charset != null && Encoding.getByName(charset) == null) {
        // Without an encoding for the charset, relic labels text as UTF-8.
        bodyType = BodyType(
          mimeType: bodyType.mimeType,
          parameters: bodyType.parameters,
        );
      }
      return Response.ok(
        body: Body(
          bytes: Uint8List.sublistView(file),
          bodyType: bodyType,
        ),
        headers: headers,
      );
    } on CloudStorageFileNotFoundException {
      throw EndpointNotFoundException('File not found: $path');
    }
  }

  Map<String, String> _decodeCustomMetadata(String? metadata) {
    if (metadata == null) return const {};
    final decoded = jsonDecode(metadata);
    if (decoded is! Map) return const {};
    return {
      for (final entry in decoded.entries)
        if (entry.key is String && entry.value is String)
          entry.key as String: entry.value as String,
    };
  }

  /// Registers the endpoint with the Serverpod by manually adding an
  /// [EndpointConnector].
  void register(Serverpod serverpod) {
    initialize(serverpod.server, _endpointName, null);

    serverpod.endpoints.connectors[_endpointName] = EndpointConnector(
      name: _endpointName,
      endpoint: this,
      methodConnectors: {
        'file': MethodConnector(
          name: name,
          params: {
            'path': ParameterDescription(
              name: 'path',
              type: String,
              nullable: false,
            ),
          },
          call: (Session session, Map<String, dynamic> params) async {
            return file(session as MethodCallSession, params['path']);
          },
        ),
        'upload': MethodConnector(
          name: name,
          params: {
            'storage': ParameterDescription(
              name: 'storage',
              type: String,
              nullable: false,
            ),
            'path': ParameterDescription(
              name: 'path',
              type: String,
              nullable: false,
            ),
            'key': ParameterDescription(
              name: 'key',
              type: String,
              nullable: false,
            ),
          },
          call: (Session session, Map<String, dynamic> params) async {
            return upload(
              session as MethodCallSession,
              params['storage'],
              params['path'],
              params['key'],
            );
          },
        ),
        'temporaryFile': MethodConnector(
          name: name,
          params: {
            'storage': ParameterDescription(
              name: 'storage',
              type: String,
              nullable: false,
            ),
            'path': ParameterDescription(
              name: 'path',
              type: String,
              nullable: false,
            ),
            'key': ParameterDescription(
              name: 'key',
              type: String,
              nullable: false,
            ),
          },
          call: (Session session, Map<String, dynamic> params) async {
            return temporaryFile(
              session as MethodCallSession,
              params['storage'],
              params['path'],
              params['key'],
            );
          },
        ),
      },
    );
  }
}
