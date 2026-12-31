import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';

/// Supplies the temporary credentials of the IAM role attached to the EC2
/// instance the server runs on.
///
/// The credentials are read from the instance metadata service using IMDSv2,
/// cached, and refreshed shortly before they expire.
class Ec2InstanceCredentialsProvider implements S3CredentialsProvider {
  static final _defaultEndpoint = Uri.http('169.254.169.254', '/');
  static const _tokenTtlSeconds = 21600;
  static const _credentialsPath = 'latest/meta-data/iam/security-credentials/';

  final http.Client _httpClient;
  final Uri _endpoint;
  final String? _roleName;
  final Duration _timeout;
  late final RefreshingCredentialsProvider _cache;

  /// Creates a provider for the IAM role attached to this EC2 instance.
  ///
  /// [roleName] selects the role. If it is omitted, the role attached to the
  /// instance profile is used.
  /// [timeout] limits each request to the instance metadata service, so that a
  /// server that is not running on EC2 fails quickly.
  /// [endpoint] and [httpClient] can be provided for testing.
  Ec2InstanceCredentialsProvider({
    this._roleName,
    this._timeout = const Duration(seconds: 1),
    Uri? endpoint,
    http.Client? httpClient,
  }) : _endpoint = endpoint ?? _defaultEndpoint,
       _httpClient = httpClient ?? http.Client() {
    _cache = RefreshingCredentialsProvider(_fetch);
  }

  @override
  Future<S3Credentials> resolve() => _cache.resolve();

  /// Closes the underlying HTTP client.
  void close() {
    _httpClient.close();
  }

  Future<S3Credentials> _fetch() async {
    try {
      final token = await _request(
        'PUT',
        'latest/api/token',
        headers: {
          'X-aws-ec2-metadata-token-ttl-seconds': '$_tokenTtlSeconds',
        },
      );
      final tokenHeader = {'X-aws-ec2-metadata-token': token};

      final roleName =
          _roleName ??
          (await _request(
            'GET',
            _credentialsPath,
            headers: tokenHeader,
          )).split('\n').first.trim();
      if (roleName.isEmpty) {
        throw const FormatException('No IAM role is attached to the instance.');
      }

      final body = await _request(
        'GET',
        '$_credentialsPath$roleName',
        headers: tokenHeader,
      );
      return _parseCredentials(body);
    } catch (error) {
      throw CloudStorageException(
        'Could not load AWS credentials from the EC2 instance metadata '
        'service. Attach an IAM role to the instance, or configure an access '
        'key. ($error)',
      );
    }
  }

  Future<String> _request(
    String method,
    String path, {
    required Map<String, String> headers,
  }) async {
    final request = http.Request(method, _endpoint.resolve(path))
      ..headers.addAll(headers);
    final response = await http.Response.fromStream(
      await _httpClient.send(request).timeout(_timeout),
    ).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        '$method /$path returned status ${response.statusCode}',
        request.url,
      );
    }
    return response.body;
  }

  static S3Credentials _parseCredentials(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Unexpected credentials response.');
    }
    if (json['Code'] != 'Success') {
      throw FormatException(
        'The credentials response has code ${json['Code']}.',
      );
    }
    final accessKeyId = json['AccessKeyId'];
    final secretAccessKey = json['SecretAccessKey'];
    final sessionToken = json['Token'];
    final expiration = json['Expiration'];
    if (accessKeyId is! String ||
        secretAccessKey is! String ||
        sessionToken is! String ||
        expiration is! String) {
      throw const FormatException(
        'The credentials response is missing fields.',
      );
    }
    return S3Credentials(
      accessKeyId: accessKeyId,
      secretAccessKey: secretAccessKey,
      sessionToken: sessionToken,
      expiration: DateTime.parse(expiration),
    );
  }
}
