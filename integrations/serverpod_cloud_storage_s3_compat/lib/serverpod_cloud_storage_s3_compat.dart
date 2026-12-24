/// Base package for S3-compatible cloud storage integrations with Serverpod.
///
/// This package provides abstractions for building cloud storage integrations
/// that work with S3-compatible APIs, including AWS S3, Google Cloud Storage
/// (via S3 compatibility), Cloudflare R2, LocalStack, and other providers.
///
/// ## Key Components
///
/// ### Base Implementation
/// - [S3CompatCloudStorage] - Base CloudStorage implementation
///
/// ### Endpoint Configuration
/// - [S3EndpointConfig] - Abstract interface for endpoint URLs
/// - [CustomEndpointConfig] - Custom S3-compatible endpoint configuration
///
/// Provider-specific endpoint configs are in their respective packages:
/// - `AwsEndpointConfig` in `serverpod_cloud_storage_s3`
/// - `GcpEndpointConfig` in `serverpod_cloud_storage_gcp`
/// - `R2EndpointConfig` in `serverpod_cloud_storage_r2`
///
/// ### Upload Strategy
/// - [S3UploadStrategy] - Abstract interface for upload mechanisms
/// - [S3UploadStrategyV2] - Upload mechanisms that support temporary
///   credentials
/// - [MultipartPostUploadStrategy] - POST with presigned policy (AWS, GCP, LocalStack)
/// - [PresignedPutUploadStrategy] - PUT with presigned URL (Cloudflare R2)
///
/// ### Credentials
/// - [S3Credentials] - Credentials used to sign requests
/// - [S3CredentialsProvider] - Abstract interface for supplying credentials
/// - [StaticCredentialsProvider] - Fixed credentials
/// - [RefreshingCredentialsProvider] - Cached credentials that are refreshed
///   before they expire
///
/// ### S3 Client
/// - [S3Client] - Client for signed S3 API requests
/// - [S3Exception] - Exception for S3 API errors
library;

// Base implementation
export 'src/s3_compat_cloud_storage.dart';

// Client
export 'src/client/exceptions.dart';
export 'src/client/s3_client.dart';

// Credentials
export 'src/credentials/s3_credentials.dart';
export 'src/credentials/s3_credentials_provider.dart';

// Endpoint configurations
export 'src/config/custom_endpoint_config.dart';
export 'src/config/s3_endpoint_config.dart';

// Upload strategies
export 'src/upload/multipart_post_strategy.dart';
export 'src/upload/policy.dart';
export 'src/upload/presigned_put_strategy.dart';
export 'src/upload/s3_upload_strategy.dart';
