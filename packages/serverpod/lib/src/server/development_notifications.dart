import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_shared/development_notifications.dart';

/// Marks an alert as eligible for the local runner, without changing its text.
/// Request context is available here, but cannot be inferred from CLI logs.
String? developmentNotificationToken(Session session) {
  final token = Platform.environment[developmentNotificationTokenEnv];
  if (token == null || !isValidDevelopmentNotificationToken(token)) return null;
  if (session.serverpod.runMode != ServerpodRunMode.development ||
      !isLoopbackHost(session.serverpod.config.apiServer.publicHost)) {
    return null;
  }
  final request = session.request;
  if (request == null || !isLocalDevelopmentRequest(request)) return null;
  return token;
}

/// Checks the actual connection peer, never a proxy-provided client address.
/// Host and Origin protect the shortcut against DNS rebinding and web callers
/// from non-local origins. Native clients may omit Origin.
bool isLocalDevelopmentRequest(Request request) {
  try {
    final peer = InternetAddress.tryParse(
      request.connectionInfo.remote.address.toString(),
    );
    if (peer == null || !peer.isLoopback) return false;
    if (request.headers.names.any((header) {
      final name = header.lower;
      return name == 'forwarded' ||
          name.startsWith('x-forwarded-') ||
          name == 'x-real-ip';
    })) {
      return false;
    }

    final hosts = request.headers['host']?.toList();
    if (hosts == null || hosts.length != 1) return false;
    final host = Uri.tryParse('${request.url.scheme}://${hosts.single}');
    if (host == null ||
        !_isLocalUri(host) ||
        host.path.isNotEmpty ||
        host.port != request.connectionInfo.localPort ||
        !_isLocalUri(request.url) ||
        host.host != request.url.host ||
        host.port != request.url.port) {
      return false;
    }

    final origins = request.headers['origin']?.toList();
    if (origins != null) {
      if (origins.length != 1) return false;
      final origin = Uri.tryParse(origins.single);
      if (origin == null || !_isLocalUri(origin) || origin.path.isNotEmpty) {
        return false;
      }
    }
    return true;
  } on FormatException {
    return false;
  }
}

bool _isLocalUri(Uri uri) =>
    (uri.scheme == 'http' || uri.scheme == 'https') &&
    uri.hasAuthority &&
    uri.userInfo.isEmpty &&
    !uri.hasQuery &&
    !uri.hasFragment &&
    isLoopbackHost(uri.host);

/// Only the literal localhost name and loopback IP addresses are accepted.
/// No DNS resolution, suffix matching, or wildcard bind-address allowances.
bool isLoopbackHost(String host) =>
    host.toLowerCase() == 'localhost' ||
    (InternetAddress.tryParse(host)?.isLoopback ?? false);
