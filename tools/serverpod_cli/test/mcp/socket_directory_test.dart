import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/mcp/socket_directory.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';

void main() {
  group('Given serverpodMcpSocketPath', () {
    test(
      'when called with a server directory, '
      'then it returns .dart_tool/serverpod/mcp.sock under that directory',
      () {
        final path = serverpodMcpSocketPath('/tmp/myapp_server');
        expect(
          path,
          equals(
            p.join('/tmp/myapp_server', '.dart_tool', 'serverpod', 'mcp.sock'),
          ),
        );
      },
    );

    test(
      'when called with a relative server directory, '
      'then the returned path is relative too',
      () {
        final path = serverpodMcpSocketPath('myapp_server');
        expect(
          path,
          equals(p.join('myapp_server', '.dart_tool', 'serverpod', 'mcp.sock')),
        );
      },
    );
  });

  // TCP stands in for a Unix socket: the channel only uses the Socket API.
  group('Given a socketChannel over a connected socket', () {
    late ServerSocket server;
    late Socket socket;
    late Socket peer;
    late StreamChannel<String> channel;
    late Future<void> peerEndOfStream;

    setUp(() async {
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final accepted = server.first;
      socket = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
      peer = await accepted;
      unawaited(peer.done.catchError((_) {}));
      channel = socketChannel(socket);
    });

    tearDown(() async {
      socket.destroy();
      peer.destroy();
      await server.close();
    });

    test(
      'when the peer sends a line, '
      'then the channel emits it',
      () async {
        peer.write('hello\n');

        await expectLater(channel.stream.first, completion('hello'));
      },
    );

    test(
      'when the channel is closed, '
      'then the peer reaches end of stream',
      () async {
        peerEndOfStream = peer.drain<void>().catchError((_) {});

        await channel.sink.close();

        await expectLater(peerEndOfStream, completes);
      },
    );

    test(
      'when the channel is closed while the peer is still open on Windows, '
      'then the socket is not destroyed',
      () async {
        peerEndOfStream = peer.drain<void>().catchError((_) {});

        await channel.sink.close();
        await peerEndOfStream;

        expect(_isDestroyed(socket), isFalse);
      },
      skip: !Platform.isWindows,
    );

    test(
      'when the channel is closed after the peer has closed, '
      'then the socket is destroyed',
      () async {
        final lines = channel.stream.drain<void>();
        peer.destroy();
        await lines;

        await channel.sink.close();

        await expectLater(_untilDestroyed(socket), completes);
      },
    );
  });
}

/// Whether [socket] has been destroyed, which a half-closed socket has not.
bool _isDestroyed(Socket socket) {
  try {
    socket.remotePort;
    return false;
  } on SocketException {
    return true;
  } on OSError {
    // The peer is gone but the socket is still open (ENOTCONN on Linux).
    return false;
  }
}

Future<void> _untilDestroyed(Socket socket) async {
  final waited = Stopwatch()..start();
  while (!_isDestroyed(socket)) {
    if (waited.elapsed > const Duration(seconds: 5)) {
      throw TimeoutException('The socket was never destroyed.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
