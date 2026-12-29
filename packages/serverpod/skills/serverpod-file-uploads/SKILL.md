---
name: serverpod-file-uploads
description: File uploads in Serverpod — upload descriptions, verification, storage backends (database, S3, GCP). Use when implementing file uploads or cloud storage.
---

# Serverpod File Uploads

Flow: server issues upload description → client uploads → server verifies. Default storage is the database; use S3, GCP, R2, or compatible object storage for production.

## Server: create upload description

```dart
Future<String> getUploadDescription(Session session, String path) async {
  return await session.storage.createUploadDescription(
    storageId: 'public',
    path: path,
  );
}
```

Always authorize the request and derive the path from trusted server-side state (user id, tenant id, object id). Do not accept arbitrary client paths.

### Limit the upload size

Have the client send its file size, and pass it as `contentLength` together with a server-defined `maxFileSize` (default 10 MB):

```dart
Future<String> getUploadDescription(Session session, int byteSize) async {
  final path = ...; // Derived from trusted server-side state.
  return await session.storage.createUploadDescription(
    storageId: 'private',
    path: path,
    options: UploadOptions(
      contentLength: byteSize,
      maxFileSize: 20 * 1024 * 1024,
    ),
  );
}
```

This throws a `CloudStorageException` if `contentLength` exceeds `maxFileSize`. Never set `maxFileSize` from a client value. Keep the size parameter required: `PresignedPutUploadStrategy` enforces no size limit without `contentLength`. On the client, pass the same size to the uploader: `uploader.upload(stream, byteSize)`.

## Server: verify upload

```dart
Future<bool> verifyUpload(Session session, String path) async {
  return await session.storage.verifyUpload(
    storageId: 'public', path: path);
}
```

Always verify after client upload when using object storage.

## Client: upload

```dart
var desc = await client.myEndpoint.getUploadDescription('profile/$userId/avatar.png');
var uploader = FileUploader(desc);
await uploader.upload(byteDataOrStream);
await client.myEndpoint.verifyUpload('profile/$userId/avatar.png');
```

Use `Stream` for large files. Paths: no leading slash, object-store compatible, normalized, and scoped to the authenticated user/tenant.

## Security checklist

- Require authentication/authorization for both description and verification endpoints.
- Validate or derive content type, size, and extension before issuing descriptions.
- Never let clients choose cross-tenant paths or storage IDs.
- Store metadata in your database after `verifyUpload` succeeds.

## Accessing stored files

- `session.storage.fileExists(storageId: 'public', path: path)`
- `session.storage.publicDownloadUrl(storageId: 'public', path: path)` (public storage only)
- `session.storage.temporaryDownloadUrl(storageId: 'private', path: path)` (time-limited access to private files)
- `session.storage.retrieveFile(storageId: 'public', path: path)`

## Storage backends

- **Database (default):** `public` and `private` storages. Fine for dev.
- **Google Cloud Storage:** Add `serverpod_cloud_storage_gcp`, set HMAC keys in `passwords.yaml` or env. Register: `pod.addCloudStorage(GoogleCloudStorage(...))`.
- **AWS S3:** Add `serverpod_cloud_storage_s3`, set AWS keys. Register: `pod.addCloudStorage(S3CloudStorage(...))`. For `preventOverwrite`, pass `uploadStrategy: PresignedPutUploadStrategy()`; it sets no object ACL, so public files need a bucket policy. It only limits the size of direct uploads when `contentLength` is set (see [Limit the upload size](#limit-the-upload-size)). Web apps also need a matching bucket CORS rule (see [CORS for presigned PUT uploads](#cors-for-presigned-put-uploads)).
- **S3-compatible/R2:** Use the matching integration package when targeting compatible providers.

Use `storageId: 'public'` or `'private'` when replacing defaults.

### CORS for presigned PUT uploads

When a web app uploads with `PresignedPutUploadStrategy`, the bucket needs a CORS rule for the app's origin that allows `PUT` and the headers sent by the browser. A rule that only allows `POST`, as used by the default S3 strategy, blocks the upload at preflight.

```json
[
  {
    "AllowedOrigins": ["https://app.example.com"],
    "AllowedMethods": ["PUT"],
    "AllowedHeaders": ["Content-Type", "If-None-Match"]
  }
]
```

`If-None-Match` is required with `preventOverwrite`. Also allow the headers of any `metadata` set in `UploadOptions`: `Cache-Control`, `Content-Disposition`, `Content-Encoding` and `x-amz-meta-*`. Keep `POST` in `AllowedMethods` while clients still use multipart uploads.
