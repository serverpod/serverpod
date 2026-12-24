import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';

import '../config/aws_endpoint_config.dart';
import '../credentials/ec2_instance_credentials_provider.dart';

/// AWS S3 cloud storage implementation for Serverpod.
///
/// This implementation uses AWS S3's native API with IAM credentials.
///
/// ## Credentials
///
/// Credentials are looked up in this order:
/// 1. The `credentialsProvider` passed to the constructor.
/// 2. An access key, set with the following environment variables or in
///    `config/passwords.yaml`:
///    - `SERVERPOD_AWS_ACCESS_KEY_ID` or `AWSAccessKeyId`
///    - `SERVERPOD_AWS_SECRET_KEY` or `AWSSecretKey`
/// 3. The IAM role attached to the EC2 instance the server runs on, see
///    [Ec2InstanceCredentialsProvider].
///
/// ## Example
///
/// ```dart
/// pod.addCloudStorage(
///   S3CloudStorage(
///     serverpod: pod,
///     storageId: 'public',
///     public: true,
///     region: 'us-east-1',
///     bucket: 'my-bucket',
///   ),
/// );
/// ```
class S3CloudStorage extends S3CompatCloudStorage {
  /// Creates a new AWS S3 cloud storage.
  ///
  /// [serverpod] is the Serverpod instance for loading credentials.
  /// [storageId] identifies this storage (typically 'public' or 'private').
  /// [public] indicates whether files should be publicly accessible.
  /// [region] is the AWS region (e.g., 'us-east-1').
  /// [bucket] is the S3 bucket name.
  /// [publicHost] optionally overrides the public URL host (e.g., for CDN).
  /// [credentialsProvider] optionally supplies the credentials. If it is
  /// omitted, the configured access key is used, or the IAM role of the EC2
  /// instance if no access key is configured.
  S3CloudStorage({
    required Serverpod serverpod,
    required super.storageId,
    required super.public,
    required super.region,
    required super.bucket,
    String? publicHost,
    S3CredentialsProvider? credentialsProvider,
  }) : super.withCredentialsProvider(
         credentialsProvider:
             credentialsProvider ?? _defaultCredentialsProvider(serverpod),
         endpoints: AwsEndpointConfig(
           publicHost: publicHost != null
               ? Uri.parse('https://$publicHost')
               : null,
         ),
         uploadStrategy: MultipartPostUploadStrategy(),
       );

  static S3CredentialsProvider _defaultCredentialsProvider(
    Serverpod serverpod,
  ) {
    serverpod.loadCustomPasswords([
      (envName: 'SERVERPOD_AWS_ACCESS_KEY_ID', alias: 'AWSAccessKeyId'),
      (envName: 'SERVERPOD_AWS_SECRET_KEY', alias: 'AWSSecretKey'),
    ]);
    final accessKey = serverpod.getPassword('AWSAccessKeyId');
    final secretKey = serverpod.getPassword('AWSSecretKey');

    if (accessKey == null && secretKey == null) {
      return Ec2InstanceCredentialsProvider();
    }
    if (accessKey == null) {
      throw StateError(
        'AWS access key not configured. '
        'Set AWSAccessKeyId in passwords.yaml or '
        'SERVERPOD_AWS_ACCESS_KEY_ID environment variable.',
      );
    }
    if (secretKey == null) {
      throw StateError(
        'AWS secret key not configured. '
        'Set AWSSecretKey in passwords.yaml or '
        'SERVERPOD_AWS_SECRET_KEY environment variable.',
      );
    }
    return StaticCredentialsProvider(
      S3Credentials(accessKeyId: accessKey, secretAccessKey: secretKey),
    );
  }
}
