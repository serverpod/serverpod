import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

/// A local HTTP server that file uploads can be sent to in tests. It records
/// the request it receives and answers with a configurable response.
class TestUploadServer {
  final HttpServer _server;
  final _body = BytesBuilder();
  final _waiters = <(int, Completer<void>)>[];

  int statusCode = 200;
  List<int>? responseBody;

  /// When true, the response is sent with a `Content-Encoding: gzip` header
  /// and a body that is not valid gzip, so the client's response stream
  /// emits an error while decoding it.
  bool failResponseStream = false;
  int? contentLength;
  bool? chunked;

  TestUploadServer._(this._server) {
    _server.listen(_handle);
  }

  static Future<TestUploadServer> start() async => TestUploadServer._(
    await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
  );

  Uri get url => Uri.http('${_server.address.host}:${_server.port}', '/');

  List<int> get body => _body.toBytes();

  /// Completes once the client has closed its connection, which `http` only
  /// does once the response stream has been drained.
  Future<void> awaitNoOpenConnections() async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (_server.connectionsInfo().total > 0) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Connection was not released after the upload completed.');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Completes once at least [count] body bytes have been received.
  Future<void> receivedBytes(int count) {
    if (_body.length >= count) return Future.value();
    final completer = Completer<void>();
    _waiters.add((count, completer));
    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => fail('Body was not streamed before the source closed.'),
    );
  }

  Future<void> _handle(HttpRequest request) async {
    contentLength = request.headers.contentLength;
    chunked = request.headers.chunkedTransferEncoding;
    await for (final chunk in request) {
      _body.add(chunk);
      _waiters.removeWhere((waiter) {
        final (count, completer) = waiter;
        if (_body.length < count) return false;
        completer.complete();
        return true;
      });
    }
    request.response.statusCode = statusCode;
    if (failResponseStream) {
      request.response.headers.set(HttpHeaders.contentEncodingHeader, 'gzip');
      request.response.add(const [0, 1, 2, 3]);
    } else if (responseBody case final responseBody?) {
      request.response.add(responseBody);
    }
    await request.response.close();
  }

  Future<void> close() => _server.close(force: true);
}
