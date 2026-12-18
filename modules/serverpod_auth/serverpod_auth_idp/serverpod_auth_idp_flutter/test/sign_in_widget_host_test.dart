import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show AdaptiveTextSelectionToolbar, MaterialLocalizations, TextField;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as idp;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  setUp(() {
    // The test font is wider than real fonts and would overflow the form.
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    dispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(dispatcher.clearTextScaleFactorTestValue);
  });

  group('Given an app whose root is not a material_ui MaterialApp', () {
    testWidgets(
      'when building a SignInWidget with email sign-in, '
      'then the email form renders without errors.',
      (tester) async {
        await tester.pumpWidget(_NonMaterialApp(client: _TestClient()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(TextField), findsWidgets);
      },
    );

    testWidgets(
      'when opening the text selection menu of the email field, '
      'then the menu renders without errors.',
      (tester) async {
        await tester.pumpWidget(_NonMaterialApp(client: _TestClient()));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'user');
        await tester.pump();

        await tester.tap(
          find.byType(TextField).first,
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets(
      'when the app locale is not English, '
      'then the Material localizations follow the app locale.',
      (tester) async {
        await tester.pumpWidget(
          _NonMaterialApp(client: _TestClient(), locale: const Locale('sv')),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final context = tester.element(find.byType(TextField).first);
        expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Avbryt');
      },
    );

    testWidgets(
      'when the app overrides the text direction, '
      'then the SignInWidget keeps that direction.',
      (tester) async {
        await tester.pumpWidget(
          _NonMaterialApp(
            client: _TestClient(),
            textDirection: TextDirection.rtl,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final context = tester.element(find.byType(TextField).first);
        expect(Directionality.of(context), TextDirection.rtl);
      },
    );
  });
}

class _NonMaterialApp extends StatelessWidget {
  const _NonMaterialApp({
    required this.client,
    this.locale = const Locale('en'),
    this.textDirection = TextDirection.ltr,
  });

  final ServerpodClientShared client;
  final Locale locale;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('sv')],
      localizationsDelegates: const [GlobalWidgetsLocalizations.delegate],
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Directionality(
        textDirection: textDirection,
        child: SignInWidget(client: client),
      ),
    );
  }
}

class _TestClient extends ServerpodClientShared {
  _TestClient()
    : super(
        'http://localhost:8080/',
        _TestSerializationManager(),
        streamingConnectionTimeout: null,
        connectionTimeout: null,
      ) {
    _caller = Caller(this);
    authKeyProvider = FlutterAuthSessionManager(caller: _caller);
  }

  late final Caller _caller;

  @override
  Map<String, EndpointRef> get endpointRefLookup => {
    'email': _TestEmailIdp(_caller),
  };

  @override
  Map<String, ModuleEndpointCaller> get moduleLookup => {};

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    throw UnimplementedError('Not used by this test.');
  }

  @override
  dynamic callStreamingServerEndpoint<T, G>(
    String endpoint,
    String method,
    Map<String, dynamic> args,
    Map<String, Stream> streams, {
    bool authenticated = true,
  }) {
    throw UnimplementedError('Not used by this test.');
  }
}

class _TestEmailIdp extends idp.EndpointEmailIdpBase {
  _TestEmailIdp(super.caller);

  @override
  String get name => 'email';

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Not used by this test.');
}

class _TestSerializationManager extends SerializationManager {}
