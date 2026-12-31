import 'package:amazon_cognito_identity_dart_2/sig_v4.dart';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../config/s3_endpoint_config.dart';
import '../credentials/s3_credentials.dart';
import '../credentials/s3_credentials_provider.dart';
import 'exceptions.dart';

/// Client for making signed requests to S3-compatible storage APIs.
///
/// This client handles AWS Signature Version 4 signing for all requests.
class S3Client {
  final S3CredentialsProvider _credentialsProvider;
  final S3Credentials? _staticCredentials;
  final String _bucket;
  final String _region;
  final S3EndpointConfig _endpoints;
  final http.Client _httpClient;

  static const _service = 's3';

  /// Creates a new S3Client.
  ///
  /// [accessKey] and [secretKey] are the credentials for signing requests.
  /// [bucket] is the target bucket name.
  /// [region] is the AWS region (or equivalent).
  /// [endpoints] provides the URL patterns for the storage provider.
  /// [httpClient] can be provided for testing or custom HTTP handling.
  S3Client({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required S3EndpointConfig endpoints,
    http.Client? httpClient,
  }) : this.withCredentialsProvider(
         credentialsProvider: StaticCredentialsProvider(
           S3Credentials(accessKeyId: accessKey, secretAccessKey: secretKey),
         ),
         bucket: bucket,
         region: region,
         endpoints: endpoints,
         httpClient: httpClient,
       );

  /// Creates a new S3Client that signs requests with the credentials returned
  /// by [credentialsProvider].
  ///
  /// [bucket] is the target bucket name.
  /// [region] is the AWS region (or equivalent).
  /// [endpoints] provides the URL patterns for the storage provider.
  /// [httpClient] can be provided for testing or custom HTTP handling.
  S3Client.withCredentialsProvider({
    required S3CredentialsProvider credentialsProvider,
    required String bucket,
    required String region,
    required S3EndpointConfig endpoints,
    http.Client? httpClient,
  }) : _credentialsProvider = credentialsProvider,
       _staticCredentials = credentialsProvider is StaticCredentialsProvider
           ? credentialsProvider.credentials
           : null,
       _bucket = bucket,
       _region = region,
       _endpoints = endpoints,
       _httpClient = httpClient ?? http.Client();

  /// Closes the underlying HTTP client.
  void close() {
    _httpClient.close();
  }

  /// Gets an object from the bucket.
  ///
  /// Returns the HTTP response containing the object data.
  Future<http.Response> getObject(String key) {
    return _doSignedRequest(key: key, method: 'GET');
  }

  /// Gets object metadata without downloading the content.
  ///
  /// Returns the HTTP response with headers containing metadata.
  Future<http.Response> headObject(String key) {
    return _doSignedRequest(key: key, method: 'HEAD');
  }

  /// Deletes an object from the bucket.
  ///
  /// Returns the HTTP response.
  Future<http.Response> deleteObject(String key) {
    return _doSignedRequest(key: key, method: 'DELETE');
  }

  /// Creates a query-signed URL for an object request.
  ///
  /// Throws a [StateError] if this client was created with a credentials
  /// provider that does not hold fixed credentials. Use
  /// [buildPresignedUriWithCredentials] in that case.
  Uri buildPresignedUri({
    required String key,
    required String method,
    required Duration expiration,
    Map<String, String> queryParams = const {},
  }) {
    return buildPresignedUriWithCredentials(
      credentials: _requireStaticCredentials(),
      key: key,
      method: method,
      expiration: expiration,
      queryParams: queryParams,
    );
  }

  /// Creates a query-signed URL for an object request, signed with
  /// [credentials].
  Uri buildPresignedUriWithCredentials({
    required S3Credentials credentials,
    required String key,
    required String method,
    required Duration expiration,
    Map<String, String> queryParams = const {},
  }) {
    final expirationSeconds = expiration.inSeconds;
    if (expirationSeconds < 1 || expirationSeconds > 604800) {
      throw CloudStorageException(
        'S3 presigned URLs must expire between 1 second and 7 days.',
      );
    }

    final bucketUri = _endpoints.buildBucketUri(_bucket, _region);
    final unencodedPath = bucketUri.path.endsWith('/')
        ? '${bucketUri.path}$key'
        : '${bucketUri.path}/$key';
    final normalizedPath = unencodedPath.startsWith('/')
        ? unencodedPath
        : '/$unencodedPath';
    final encodedPath = normalizedPath
        .split('/')
        .map(Uri.encodeComponent)
        .join('/');
    final hostHeader = _buildHostHeader(bucketUri);
    final datetime = SigV4.generateDatetime();
    final credentialScope = SigV4.buildCredentialScope(
      datetime,
      _region,
      _service,
    );
    final signedQuery = <String, String>{
      ...queryParams,
      'X-Amz-Algorithm': 'AWS4-HMAC-SHA256',
      'X-Amz-Credential': '${credentials.accessKeyId}/$credentialScope',
      'X-Amz-Date': datetime,
      'X-Amz-Expires': expirationSeconds.toString(),
      'X-Amz-SignedHeaders': 'host',
      'X-Amz-Security-Token': ?credentials.sessionToken,
    };
    final canonicalQuery = SigV4.buildCanonicalQueryString(signedQuery);
    final canonicalRequest =
        '''$method
$encodedPath
$canonicalQuery
host:$hostHeader

host
UNSIGNED-PAYLOAD''';
    final stringToSign = SigV4.buildStringToSign(
      datetime,
      credentialScope,
      SigV4.hashCanonicalRequest(canonicalRequest),
    );
    final signingKey = SigV4.calculateSigningKey(
      credentials.secretAccessKey,
      datetime,
      _region,
      _service,
    );
    signedQuery['X-Amz-Signature'] = SigV4.calculateSignature(
      signingKey,
      stringToSign,
    );

    return _buildUri(
      bucketUri: bucketUri,
      path: unencodedPath,
      canonicalQuery: SigV4.buildCanonicalQueryString(signedQuery),
    );
  }

  /// Builds signed request parameters without executing the request.
  ///
  /// Useful for integrating with custom HTTP clients.
  ///
  /// Throws a [StateError] if this client was created with a credentials
  /// provider that does not hold fixed credentials. Use
  /// [buildSignedParamsWithCredentials] in that case.
  SignedRequestParams buildSignedParams({
    required String key,
    Map<String, String>? queryParams,
    String method = 'GET',
  }) {
    return buildSignedParamsWithCredentials(
      credentials: _requireStaticCredentials(),
      key: key,
      queryParams: queryParams,
      method: method,
    );
  }

  /// Builds signed request parameters, signed with [credentials], without
  /// executing the request.
  ///
  /// Useful for integrating with custom HTTP clients.
  SignedRequestParams buildSignedParamsWithCredentials({
    required S3Credentials credentials,
    required String key,
    Map<String, String>? queryParams,
    String method = 'GET',
  }) {
    final bucketUri = _endpoints.buildBucketUri(_bucket, _region);
    final unencodedPath = bucketUri.path.endsWith('/')
        ? '${bucketUri.path}$key'
        : '${bucketUri.path}/$key';
    final canonicalQuery = SigV4.buildCanonicalQueryString(queryParams);
    final uri = _buildUri(
      bucketUri: bucketUri,
      path: unencodedPath,
      canonicalQuery: canonicalQuery,
    );

    // For signing, include port in host header for non-standard ports
    final hostHeader = _buildHostHeader(bucketUri);

    final payload = SigV4.hashCanonicalRequest('');
    final datetime = SigV4.generateDatetime();
    final credentialScope = SigV4.buildCredentialScope(
      datetime,
      _region,
      _service,
    );

    // Normalize the path to avoid double slashes, then encode each segment
    final normalizedPath = unencodedPath.startsWith('/')
        ? unencodedPath
        : '/$unencodedPath';
    final encodedPath = normalizedPath
        .split('/')
        .map(Uri.encodeComponent)
        .join('/');

    // Headers must be listed in sorted order.
    final amzHeaders = <String, String>{
      'x-amz-content-sha256': payload,
      'x-amz-date': datetime,
      'x-amz-security-token': ?credentials.sessionToken,
    };
    final signedHeaders = ['host', ...amzHeaders.keys].join(';');
    final canonicalHeaders = [
      'host:$hostHeader',
      for (final entry in amzHeaders.entries) '${entry.key}:${entry.value}',
    ].join('\n');

    final canonicalRequest =
        '''$method
$encodedPath
$canonicalQuery
$canonicalHeaders

$signedHeaders
$payload''';

    final stringToSign = SigV4.buildStringToSign(
      datetime,
      credentialScope,
      SigV4.hashCanonicalRequest(canonicalRequest),
    );
    final signingKey = SigV4.calculateSigningKey(
      credentials.secretAccessKey,
      datetime,
      _region,
      _service,
    );
    final signature = SigV4.calculateSignature(signingKey, stringToSign);

    final authorization = [
      'AWS4-HMAC-SHA256 Credential=${credentials.accessKeyId}/$credentialScope',
      'SignedHeaders=$signedHeaders',
      'Signature=$signature',
    ].join(',');

    return SignedRequestParams(uri, {
      'Authorization': authorization,
      ...amzHeaders,
    });
  }

  Future<http.Response> _doSignedRequest({
    required String key,
    required String method,
    Map<String, String>? queryParams,
  }) async {
    final params = buildSignedParamsWithCredentials(
      credentials: await _credentialsProvider.resolve(),
      key: key,
      queryParams: queryParams,
      method: method,
    );

    switch (method) {
      case 'GET':
        return _httpClient.get(params.uri, headers: params.headers);
      case 'HEAD':
        return _httpClient.head(params.uri, headers: params.headers);
      case 'DELETE':
        return _httpClient.delete(params.uri, headers: params.headers);
      default:
        throw ArgumentError('Unsupported HTTP method: $method');
    }
  }

  S3Credentials _requireStaticCredentials() {
    final credentials = _staticCredentials;
    if (credentials == null) {
      throw StateError(
        'This S3Client resolves its credentials asynchronously. '
        'Pass credentials to the *WithCredentials variant instead.',
      );
    }
    return credentials;
  }

  /// Checks the response for errors and throws appropriate exceptions.
  void checkResponseError(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    switch (response.statusCode) {
      case 403:
        throw NoPermissionsException(response);
      default:
        throw S3Exception(response);
    }
  }

  /// Builds the host header value, including port for non-standard ports.
  String _buildHostHeader(Uri uri) {
    // Standard ports (80 for http, 443 for https) should not include port
    final isStandardPort =
        (uri.scheme == 'https' && uri.port == 443) ||
        (uri.scheme == 'http' && uri.port == 80) ||
        uri.port == 0;

    if (isStandardPort) {
      return uri.host;
    }
    return '${uri.host}:${uri.port}';
  }

  Uri _buildUri({
    required Uri bucketUri,
    required String path,
    required String canonicalQuery,
  }) {
    final uri = Uri(
      scheme: bucketUri.scheme,
      host: bucketUri.host,
      port: bucketUri.port,
      path: path,
    );
    if (canonicalQuery.isEmpty) return uri;
    return Uri.parse('$uri?$canonicalQuery');
  }
}

/// Contains the URI and headers for a signed S3 request.
class SignedRequestParams {
  /// The full URI for the request.
  final Uri uri;

  /// The headers required for the signed request.
  final Map<String, String> headers;

  /// Creates a new SignedRequestParams.
  const SignedRequestParams(this.uri, this.headers);
}
