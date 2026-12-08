@OnPlatform({
  'browser': Skip('WebSocket tests are not supported in browser'),
})
library;

import 'dart:async';
import 'dart:io';

import 'package:relic/relic.dart';
import 'package:serverpod_client/serverpod_client.dart';
import 'package:serverpod_client/src/client_method_stream_manager.dart';
import 'package:serverpod_client/src/method_stream/method_stream_connection_details.dart';
import 'package:test/test.dart';

import 'websocket_extensions.dart';

import '../test_utils/method_stream_connection_details_builder.dart';
import '../test_utils/test_web_socket_server.dart';

class TestSerializationManager extends SerializationManager {
  @override
  String? getClassNameForObject(Object? data) {
    if (data is TestSerializableException) return 'TestSerializableException';
    return super.getClassNameForObject(data);
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    if (data['className'] == 'TestSerializableException') {
      return TestSerializableException();
    }
    return super.deserializeByClassName(data);
  }
}

class TestSerializableException extends SerializableException {}

void main() async {
  test(
    'Given no websocket server when attempting to connect then WebSocketConnectException is thrown.',
    () {
      var streamManager = ClientMethodStreamManager(
        // Windows takes ~2s to report a refused connection.
        connectionTimeout: const Duration(seconds: 5),
        webSocketHost: Uri.parse('ws://localhost:12345'),
        serializationManager: TestSerializationManager(),
      );

      expect(
        () => streamManager.openMethodStream(
          MethodStreamConnectionDetailsBuilder().build(),
        ),
        throwsA(isA<WebSocketConnectException>()),
      );
    },
  );

  group('Given a server withholding method acceptance,', () {
    Completer<Uri> callbackUrlFuture;
    late Uri webSocketHost;
    late Future<void> Function() closeServer;
    late int openCommandsReceived;
    setUp(() async {
      openCommandsReceived = 0;
      callbackUrlFuture = Completer<Uri>();
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          webSocket.textEvents.listen((event) {
            final message = WebSocketMessage.fromJsonString(
              event,
              TestSerializationManager(),
            );
            if (message is OpenMethodStreamCommand) openCommandsReceived++;
          });
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      webSocketHost = await callbackUrlFuture.future;
    });

    tearDown(() async => await closeServer());

    test(
      'when a method is opened, '
      'then opening fails with ConnectionAttemptTimedOutException.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        expect(
          () => streamManager.openMethodStream(
            MethodStreamConnectionDetailsBuilder().build(),
          ),
          throwsA(isA<ConnectionAttemptTimedOutException>()),
        );
      },
    );

    test(
      'when multiple methods are opened, '
      'then each method sends its own open command.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        Future<void> openMethodStream() async => streamManager.openMethodStream(
          MethodStreamConnectionDetailsBuilder().build(),
        );

        await Future.wait([
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
        ]).onError<ConnectionAttemptTimedOutException>(
          (error, stackTrace) => Future.value([]),
        );

        expect(openCommandsReceived, 5);
      },
    );
  });

  group('Given a server that never answers the websocket upgrade', () {
    late ServerSocket server;
    late List<Socket> acceptedSockets;
    late Uri webSocketHost;

    setUp(() async {
      acceptedSockets = [];
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((socket) {
        acceptedSockets.add(socket);
        socket.listen((_) {});
      });
      webSocketHost = Uri.parse(
        'ws://${InternetAddress.loopbackIPv4.host}:${server.port}',
      );
    });

    tearDown(() async {
      for (var socket in acceptedSockets) {
        socket.destroy();
      }
      await server.close();
    });

    test(
      'when trying to open method stream then ConnectionAttemptTimedOutException is thrown.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        await expectLater(
          streamManager.openMethodStream(
            MethodStreamConnectionDetailsBuilder().build(),
          ),
          throwsA(isA<ConnectionAttemptTimedOutException>()),
        );
      },
    );

    test(
      'when trying to open multiple method streams then a connection attempt is made for each method stream.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        Future<void> openMethodStream() async => streamManager.openMethodStream(
          MethodStreamConnectionDetailsBuilder().build(),
        );

        await Future.wait([
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
        ]).onError<ConnectionAttemptTimedOutException>(
          (error, stackTrace) => Future.value([]),
        );

        expect(acceptedSockets, hasLength(3));
      },
    );
  });

  group('Given websocket server that completes initialization sequence', () {
    Completer<Uri> callbackUrlFuture;
    late Uri webSocketHost;
    late Future<void> Function() closeServer;
    late int pingCommandsReceived;
    setUp(() async {
      pingCommandsReceived = 0;
      callbackUrlFuture = Completer<Uri>();
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          webSocket.textEvents.listen((event) {
            var message = WebSocketMessage.fromJsonString(
              event,
              TestSerializationManager(),
            );
            if (message is PingCommand) {
              pingCommandsReceived++;
              webSocket.sendText(PongCommand.buildMessage());
            } else if (message is OpenMethodStreamCommand) {
              webSocket.sendText(
                OpenMethodStreamResponse.buildMessage(
                  connectionId: message.connectionId,
                  endpoint: message.endpoint,
                  method: message.method,
                  responseType: OpenMethodStreamResponseType.success,
                ),
              );
            }
          });
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      webSocketHost = await callbackUrlFuture.future;
    });

    tearDown(() async => await closeServer());
    test(
      'when multiple methods are opened, '
      'then they open without a startup ping.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        Future<void> openMethodStream() async => streamManager.openMethodStream(
          MethodStreamConnectionDetailsBuilder().build(),
        );

        await Future.wait([
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
          openMethodStream(),
        ]);
        expect(pingCommandsReceived, 0);
      },
    );
  });

  group(
    'Given websocket server that completes initialization sequence with error',
    () {
      Completer<Uri> callbackUrlFuture;
      late Completer<void> webSocketClosed;
      late Uri webSocketHost;
      late Future<void> Function() closeServer;
      setUp(() async {
        webSocketClosed = Completer<void>();
        callbackUrlFuture = Completer<Uri>();
        closeServer = await TestWebSocketServer.startServer(
          webSocketHandler: (webSocket) {
            webSocket.textEvents.listen(
              (event) {
                var message = WebSocketMessage.fromJsonString(
                  event,
                  TestSerializationManager(),
                );
                if (message is PingCommand) {
                  webSocket.sendText(PongCommand.buildMessage());
                } else if (message is OpenMethodStreamCommand) {
                  webSocket.sendText(
                    OpenMethodStreamResponse.buildMessage(
                      connectionId: message.connectionId,
                      endpoint: message.endpoint,
                      method: message.method,
                      responseType:
                          OpenMethodStreamResponseType.endpointNotFound,
                    ),
                  );
                }
              },
              onDone: () {
                webSocketClosed.complete();
              },
            );
          },
          onConnected: (host) {
            callbackUrlFuture.complete(host);
          },
        );

        webSocketHost = await callbackUrlFuture.future;
      });

      tearDown(() async => await closeServer());
      test(
        'when trying to open method stream then websocket connection is closed.',
        () async {
          var streamManager = ClientMethodStreamManager(
            connectionTimeout: const Duration(milliseconds: 100),
            webSocketHost: webSocketHost,
            serializationManager: TestSerializationManager(),
          );

          expect(
            () => streamManager.openMethodStream(
              MethodStreamConnectionDetailsBuilder().build(),
            ),
            throwsA(isA<OpenMethodStreamException>()),
          );

          await expectLater(webSocketClosed.future, completes);
        },
      );
    },
  );

  group(
    'Given websocket server that completes initialization sequence and then closes method stream',
    () {
      Completer<Uri> callbackUrlFuture;
      late Completer<void> webSocketClosed;
      late Uri webSocketHost;
      late Future<void> Function() closeServer;
      setUp(() async {
        webSocketClosed = Completer<void>();
        callbackUrlFuture = Completer<Uri>();
        closeServer = await TestWebSocketServer.startServer(
          webSocketHandler: (webSocket) {
            webSocket.textEvents.listen(
              (event) {
                var message = WebSocketMessage.fromJsonString(
                  event,
                  TestSerializationManager(),
                );
                if (message is PingCommand) {
                  webSocket.sendText(PongCommand.buildMessage());
                } else if (message is OpenMethodStreamCommand) {
                  webSocket.sendText(
                    OpenMethodStreamResponse.buildMessage(
                      connectionId: message.connectionId,
                      endpoint: message.endpoint,
                      method: message.method,
                      responseType: OpenMethodStreamResponseType.success,
                    ),
                  );

                  webSocket.sendText(
                    CloseMethodStreamCommand.buildMessage(
                      endpoint: message.endpoint,
                      connectionId: message.connectionId,
                      method: message.method,
                      reason: CloseReason.done,
                    ),
                  );
                }
              },
              onDone: () {
                webSocketClosed.complete();
              },
            );
          },
          onConnected: (host) {
            callbackUrlFuture.complete(host);
          },
        );

        webSocketHost = await callbackUrlFuture.future;
      });

      tearDown(() async => await closeServer());
      test(
        'when opening method stream then websocket connection is closed.',
        () async {
          var streamManager = ClientMethodStreamManager(
            connectionTimeout: const Duration(milliseconds: 100),
            webSocketHost: webSocketHost,
            serializationManager: TestSerializationManager(),
          );

          await streamManager.openMethodStream(
            MethodStreamConnectionDetailsBuilder().build(),
          );

          await expectLater(webSocketClosed.future, completes);
        },
      );
    },
  );

  group('Given open method streaming connection', () {
    Completer<Uri> callbackUrlFuture;
    late RelicWebSocket testWebSocket;
    late Completer<void> webSocketClosed;
    late Future<void> Function() closeServer;
    late MethodStreamConnectionDetails streamConnectionDetails;
    setUp(() async {
      webSocketClosed = Completer<void>();
      callbackUrlFuture = Completer<Uri>();
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          testWebSocket = webSocket;
          webSocket.textEvents.listen(
            (event) {
              var message = WebSocketMessage.fromJsonString(
                event,
                TestSerializationManager(),
              );
              if (message is PingCommand) {
                webSocket.sendText(PongCommand.buildMessage());
              } else if (message is OpenMethodStreamCommand) {
                webSocket.sendText(
                  OpenMethodStreamResponse.buildMessage(
                    connectionId: message.connectionId,
                    endpoint: message.endpoint,
                    method: message.method,
                    responseType: OpenMethodStreamResponseType.success,
                  ),
                );
              }
            },
            onDone: () {
              webSocketClosed.complete();
            },
          );
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      var webSocketHost = await callbackUrlFuture.future;
      var streamManager = ClientMethodStreamManager(
        connectionTimeout: const Duration(milliseconds: 100),
        webSocketHost: webSocketHost,
        serializationManager: TestSerializationManager(),
      );

      streamConnectionDetails = MethodStreamConnectionDetailsBuilder().build();
      await streamManager.openMethodStream(
        streamConnectionDetails,
      );
    });

    tearDown(() async => await closeServer());
    test(
      'when websocket connection is closed then outbound stream is closed with exception.',
      () async {
        var errorCompleter = Completer();
        var outputController = streamConnectionDetails.outputController;
        outputController.stream.listen(
          (e) {
            // ignore
          },
          onError: (e, s) => errorCompleter.complete(e),
        );

        await testWebSocket.close();
        await expectLater(webSocketClosed.future, completes);
        await expectLater(errorCompleter.future, completes);
        var error = await errorCompleter.future;
        expect(error, isA<WebSocketClosedException>());
      },
    );
  });

  group('Given single connected method stream', () {
    Completer<Uri> callbackUrlFuture;
    late Completer<CloseMethodStreamCommand> closeMethodStreamCommandCompleter;
    late Completer<void> webSocketClosed;
    late Uri webSocketHost;
    late Future<void> Function() closeServer;
    setUp(() async {
      webSocketClosed = Completer<void>();
      callbackUrlFuture = Completer<Uri>();
      closeMethodStreamCommandCompleter = Completer<CloseMethodStreamCommand>();
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          webSocket.textEvents.listen(
            (event) {
              var message = WebSocketMessage.fromJsonString(
                event,
                TestSerializationManager(),
              );
              if (message is PingCommand) {
                webSocket.sendText(PongCommand.buildMessage());
              } else if (message is OpenMethodStreamCommand) {
                webSocket.sendText(
                  OpenMethodStreamResponse.buildMessage(
                    connectionId: message.connectionId,
                    endpoint: message.endpoint,
                    method: message.method,
                    responseType: OpenMethodStreamResponseType.success,
                  ),
                );
              } else if (message is CloseMethodStreamCommand) {
                closeMethodStreamCommandCompleter.complete(message);
              }
            },
            onDone: () {
              webSocketClosed.complete();
            },
          );
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      webSocketHost = await callbackUrlFuture.future;
    });

    tearDown(() async => await closeServer());

    test(
      'when output stream stops being listened to then CloseMethodStreamCommand is sent.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        var connectionDetails = MethodStreamConnectionDetailsBuilder().build();
        await streamManager.openMethodStream(
          connectionDetails,
        );

        var subscription = connectionDetails.outputController.stream.listen(
          (event) {},
        );
        await subscription.cancel();

        await expectLater(closeMethodStreamCommandCompleter.future, completes);
        var message = await closeMethodStreamCommandCompleter.future;
        expect(message.reason, CloseReason.done);
      },
    );

    test(
      'when output stream stops being listened to then WebSocket connection is closed.',
      () async {
        var streamManager = ClientMethodStreamManager(
          connectionTimeout: const Duration(milliseconds: 100),
          webSocketHost: webSocketHost,
          serializationManager: TestSerializationManager(),
        );

        var connectionDetails = MethodStreamConnectionDetailsBuilder().build();
        await streamManager.openMethodStream(
          connectionDetails,
        );

        var subscription = connectionDetails.outputController.stream.listen(
          (event) {},
        );
        await subscription.cancel();

        await expectLater(webSocketClosed.future, completes);
      },
    );
  });

  group('Given a connected method stream with a closed output controller,', () {
    Completer<Uri> callbackUrlFuture;
    late RelicWebSocket testWebSocket;
    late OpenMethodStreamCommand openMethodStreamCommand;
    late Completer<void> webSocketClosed;
    late Future<void> Function() closeServer;
    late ClientMethodStreamManager streamManager;
    late MethodStreamConnectionDetails streamConnectionDetails;
    setUp(() async {
      webSocketClosed = Completer<void>();
      callbackUrlFuture = Completer<Uri>();
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          testWebSocket = webSocket;
          webSocket.textEvents.listen(
            (event) {
              var message = WebSocketMessage.fromJsonString(
                event,
                TestSerializationManager(),
              );
              if (message is PingCommand) {
                webSocket.sendText(PongCommand.buildMessage());
              } else if (message is OpenMethodStreamCommand) {
                openMethodStreamCommand = message;
                webSocket.sendText(
                  OpenMethodStreamResponse.buildMessage(
                    connectionId: message.connectionId,
                    endpoint: message.endpoint,
                    method: message.method,
                    responseType: OpenMethodStreamResponseType.success,
                  ),
                );
              }
            },
            onDone: () {
              webSocketClosed.complete();
            },
          );
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      var webSocketHost = await callbackUrlFuture.future;
      streamManager = ClientMethodStreamManager(
        connectionTimeout: const Duration(milliseconds: 100),
        webSocketHost: webSocketHost,
        serializationManager: TestSerializationManager(),
      );

      streamConnectionDetails = MethodStreamConnectionDetailsBuilder().build();
      await streamManager.openMethodStream(streamConnectionDetails);

      // The controller has no listener, so the close future never completes.
      // It is still marked closed synchronously, which is the state under test.
      unawaited(streamConnectionDetails.outputController.close());
    });

    tearDown(() async => await closeServer());

    test(
      'when the server closes the method stream command with error reason, '
      'then the websocket connection is closed without an exception.',
      () async {
        testWebSocket.sendText(
          CloseMethodStreamCommand.buildMessage(
            endpoint: openMethodStreamCommand.endpoint,
            connectionId: openMethodStreamCommand.connectionId,
            method: openMethodStreamCommand.method,
            reason: CloseReason.error,
          ),
        );

        await expectLater(
          webSocketClosed.future.timeout(const Duration(seconds: 1)),
          completes,
        );
      },
    );

    test(
      'when all connections are closed with an exception, '
      'then closing completes without an exception.',
      () async {
        await expectLater(
          streamManager.closeAllConnections(const ConnectionClosedException()),
          completes,
        );
      },
    );

    test(
      'when the server sends a serializable exception, '
      'then closing all connections completes without an exception.',
      () async {
        testWebSocket.sendText(
          MethodStreamSerializableException.buildMessage(
            endpoint: openMethodStreamCommand.endpoint,
            connectionId: openMethodStreamCommand.connectionId,
            method: openMethodStreamCommand.method,
            object: TestSerializableException(),
            serializationManager: TestSerializationManager(),
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 20));
        await expectLater(streamManager.closeAllConnections(), completes);
      },
    );
  });

  group('Given idle method stream connection', () {
    Completer<Uri> callbackUrlFuture;
    late Future<void> Function() closeServer;
    late MethodStreamConnectionDetails streamConnectionDetails;
    setUp(() async {
      callbackUrlFuture = Completer<Uri>();
      var respondToPing = true;
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          webSocket.textEvents.listen(
            (event) {
              var message = WebSocketMessage.fromJsonString(
                event,
                TestSerializationManager(),
              );
              if (message is PingCommand && respondToPing) {
                webSocket.sendText(PongCommand.buildMessage());
              } else if (message is OpenMethodStreamCommand) {
                webSocket.sendText(
                  OpenMethodStreamResponse.buildMessage(
                    connectionId: message.connectionId,
                    endpoint: message.endpoint,
                    method: message.method,
                    responseType: OpenMethodStreamResponseType.success,
                  ),
                );
                respondToPing = false;
              }
            },
          );
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      var webSocketHost = await callbackUrlFuture.future;
      var streamManager = ClientMethodStreamManager(
        connectionTimeout: const Duration(milliseconds: 100),
        webSocketHost: webSocketHost,
        serializationManager: TestSerializationManager(),
        pingInterval: const Duration(milliseconds: 20),
        idleTimeout: const Duration(milliseconds: 40),
      );

      streamConnectionDetails = MethodStreamConnectionDetailsBuilder().build();
      await streamManager.openMethodStream(streamConnectionDetails);
    });

    tearDown(() async => await closeServer());

    test(
      'when no messages are received then stream closes with idle timeout exception.',
      () async {
        var errorCompleter = Completer<Object>();
        streamConnectionDetails.outputController.stream.listen(
          (e) {},
          onError: (e, s) => errorCompleter.complete(e),
        );

        var error = await errorCompleter.future.timeout(
          const Duration(milliseconds: 200),
        );
        expect(error, isA<MethodStreamIdleTimeoutException>());
      },
    );
  });

  group('Given active method stream connection', () {
    Completer<Uri> callbackUrlFuture;
    late Future<void> Function() closeServer;
    late MethodStreamConnectionDetails streamConnectionDetails;
    Timer? stopRespondingTimer;
    setUp(() async {
      callbackUrlFuture = Completer<Uri>();
      var respondToPing = true;
      stopRespondingTimer = Timer(
        const Duration(milliseconds: 60),
        () => respondToPing = false,
      );
      closeServer = await TestWebSocketServer.startServer(
        webSocketHandler: (webSocket) {
          webSocket.textEvents.listen(
            (event) {
              var message = WebSocketMessage.fromJsonString(
                event,
                TestSerializationManager(),
              );
              if (message is PingCommand && respondToPing) {
                webSocket.sendText(PongCommand.buildMessage());
              } else if (message is OpenMethodStreamCommand) {
                webSocket.sendText(
                  OpenMethodStreamResponse.buildMessage(
                    connectionId: message.connectionId,
                    endpoint: message.endpoint,
                    method: message.method,
                    responseType: OpenMethodStreamResponseType.success,
                  ),
                );
              }
            },
          );
        },
        onConnected: (host) {
          callbackUrlFuture.complete(host);
        },
      );

      var webSocketHost = await callbackUrlFuture.future;
      var streamManager = ClientMethodStreamManager(
        connectionTimeout: const Duration(milliseconds: 100),
        webSocketHost: webSocketHost,
        serializationManager: TestSerializationManager(),
        pingInterval: const Duration(milliseconds: 20),
        idleTimeout: const Duration(milliseconds: 80),
      );

      streamConnectionDetails = MethodStreamConnectionDetailsBuilder().build();
      await streamManager.openMethodStream(streamConnectionDetails);
    });

    tearDown(() async {
      stopRespondingTimer?.cancel();
      await closeServer();
    });

    test(
      'when messages are received regularly then idle timeout is delayed until inactivity.',
      () async {
        var errorCompleter = Completer<Object>();
        streamConnectionDetails.outputController.stream.listen(
          (e) {},
          onError: (e, s) => errorCompleter.complete(e),
        );

        expect(
          () => errorCompleter.future.timeout(
            const Duration(milliseconds: 70),
          ),
          throwsA(isA<TimeoutException>()),
        );

        var error = await errorCompleter.future.timeout(
          const Duration(milliseconds: 250),
        );
        expect(error, isA<MethodStreamIdleTimeoutException>());
      },
    );
  });
}
