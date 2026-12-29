/// Builds the percent-encoded URL path of the object with the given [key].
///
/// The [key] is always treated as unencoded, so a literal `%20` in it becomes
/// `%2520`. Use the result both for signing and as the path of the request URI.
String buildEncodedObjectPath(Uri bucketUri, String key) {
  // The path of a Uri is already encoded, unlike the key.
  final bucketPath = Uri.decodeComponent(bucketUri.path);
  return encodePathSegments(
    bucketPath.endsWith('/') ? '$bucketPath$key' : '$bucketPath/$key',
  );
}

/// Percent-encodes each segment of [path], preserving the `/` separators.
String encodePathSegments(String path) =>
    path.split('/').map(Uri.encodeComponent).join('/');
