import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_server/serverpod_auth_server.dart';
import 'package:test/test.dart';

import '../../test_tools/serverpod_test_tools.dart';

void main() {
  final sentResetCodes = <String, String>{};

  AuthConfig authConfig({
    required bool requireEmailForPasswordReset,
    int maxAllowedEmailSignInAttempts = 5,
  }) {
    return AuthConfig(
      sendValidationEmail: (session, email, validationCode) async => true,
      sendPasswordResetEmail: (session, userInfo, validationCode) async {
        sentResetCodes[userInfo.email!] = validationCode;
        return true;
      },
      extraSaltyHash: false,
      requireEmailForPasswordReset: requireEmailForPasswordReset,
      maxAllowedEmailSignInAttempts: maxAllowedEmailSignInAttempts,
    );
  }

  setUpAll(() {
    AuthConfig.set(authConfig(requireEmailForPasswordReset: false));
  });

  setUp(sentResetCodes.clear);

  withServerpod('Given a user with a pending password reset,', (
    sessionBuilder,
    _,
  ) {
    late Session session;
    const email = 'reset.owner@serverpod.dev';
    const newPassword = 'new-password';
    late String resetCode;

    setUp(() async {
      session = sessionBuilder.build();
      await Emails.createUser(session, 'owner', email, 'old-password');
      await Emails.initiatePasswordReset(session, email);
      resetCode = sentResetCodes[email]!;
    });

    test(
      'when resetting the password with the code and the email of the user, '
      'then the user can sign in with the new password.',
      () async {
        await Emails.resetPassword(
          session,
          resetCode,
          newPassword,
          email: email,
        );

        var response = await Emails.authenticate(session, email, newPassword);
        expect(response.success, isTrue);
      },
    );

    test(
      'when resetting the password with the code and the email of the user in upper case and padded with spaces, '
      'then the reset is accepted.',
      () async {
        var accepted = await Emails.resetPassword(
          session,
          resetCode,
          newPassword,
          email: '  RESET.OWNER@SERVERPOD.DEV ',
        );

        expect(accepted, isTrue);
      },
    );

    test(
      'when resetting the password with the code and a blank email, '
      'then the reset is accepted.',
      () async {
        var accepted = await Emails.resetPassword(
          session,
          resetCode,
          newPassword,
          email: ' ',
        );

        expect(accepted, isTrue);
      },
    );

    test(
      'when resetting the password with the code and an unknown email, '
      'then the reset is rejected.',
      () async {
        var accepted = await Emails.resetPassword(
          session,
          resetCode,
          newPassword,
          email: 'nobody@serverpod.dev',
        );

        expect(accepted, isFalse);
      },
    );
  });

  withServerpod(
    'Given two users of which only the first has a pending password reset,',
    (sessionBuilder, _) {
      late Session session;
      const firstEmail = 'first@serverpod.dev';
      const secondEmail = 'second@serverpod.dev';
      const oldPassword = 'old-password';
      const newPassword = 'new-password';
      late String firstResetCode;

      setUp(() async {
        session = sessionBuilder.build();
        await Emails.createUser(session, 'first', firstEmail, oldPassword);
        await Emails.createUser(session, 'second', secondEmail, oldPassword);
        await Emails.initiatePasswordReset(session, firstEmail);
        firstResetCode = sentResetCodes[firstEmail]!;
      });

      group(
        'when resetting the password with the code of the first user and the email of the second user,',
        () {
          late bool accepted;

          setUp(() async {
            accepted = await Emails.resetPassword(
              session,
              firstResetCode,
              newPassword,
              email: secondEmail,
            );
          });

          test('then the reset is rejected.', () {
            expect(accepted, isFalse);
          });

          test(
            'then the second user still signs in with the old password.',
            () async {
              var response = await Emails.authenticate(
                session,
                secondEmail,
                oldPassword,
              );

              expect(response.success, isTrue);
            },
          );

          test(
            'then the code still resets the password of the first user.',
            () async {
              var acceptedForFirstUser = await Emails.resetPassword(
                session,
                firstResetCode,
                newPassword,
                email: firstEmail,
              );

              expect(acceptedForFirstUser, isTrue);
            },
          );
        },
      );
    },
  );

  withServerpod(
    'Given a server that requires the email for password resets and a user with a pending password reset,',
    (sessionBuilder, _) {
      late Session session;
      const email = 'reset.owner@serverpod.dev';
      const newPassword = 'new-password';
      late String resetCode;

      setUp(() async {
        session = sessionBuilder.build();
        AuthConfig.set(authConfig(requireEmailForPasswordReset: true));
        await Emails.createUser(session, 'owner', email, 'old-password');
        await Emails.initiatePasswordReset(session, email);
        resetCode = sentResetCodes[email]!;
      });

      tearDown(() {
        AuthConfig.set(authConfig(requireEmailForPasswordReset: false));
      });

      group('when resetting the password with the code and no email,', () {
        late bool accepted;

        setUp(() async {
          accepted = await Emails.resetPassword(
            session,
            resetCode,
            newPassword,
          );
        });

        test('then the reset is rejected.', () {
          expect(accepted, isFalse);
        });

        test(
          'then the code still resets the password with the email of the user.',
          () async {
            var acceptedWithEmail = await Emails.resetPassword(
              session,
              resetCode,
              newPassword,
              email: email,
            );

            expect(acceptedWithEmail, isTrue);
          },
        );
      });

      test(
        'when resetting the password with the code and a blank email, '
        'then the reset is rejected.',
        () async {
          var accepted = await Emails.resetPassword(
            session,
            resetCode,
            newPassword,
            email: ' ',
          );

          expect(accepted, isFalse);
        },
      );

      test(
        'when resetting the password with the code and the email of the user, '
        'then the reset is accepted.',
        () async {
          var accepted = await Emails.resetPassword(
            session,
            resetCode,
            newPassword,
            email: email,
          );

          expect(accepted, isTrue);
        },
      );
    },
  );

  withServerpod(
    'Given a server that allows 2 failed attempts per email and a user with a pending password reset,',
    (sessionBuilder, _) {
      late Session session;
      const email = 'reset.owner@serverpod.dev';
      const oldPassword = 'old-password';
      const newPassword = 'new-password';
      late String resetCode;

      setUp(() async {
        session = sessionBuilder.build();
        AuthConfig.set(
          authConfig(
            requireEmailForPasswordReset: false,
            maxAllowedEmailSignInAttempts: 2,
          ),
        );
        await Emails.createUser(session, 'owner', email, oldPassword);
        await Emails.initiatePasswordReset(session, email);
        resetCode = sentResetCodes[email]!;
      });

      tearDown(() {
        AuthConfig.set(authConfig(requireEmailForPasswordReset: false));
      });

      group(
        'and 1 reset attempted with a wrong code and the email of the user,',
        () {
          setUp(() async {
            await Emails.resetPassword(
              session,
              'wrong-code',
              newPassword,
              email: email,
            );
          });

          test(
            'when resetting the password with the right code and the email of the user, '
            'then the reset is accepted.',
            () async {
              var accepted = await Emails.resetPassword(
                session,
                resetCode,
                newPassword,
                email: email,
              );

              expect(accepted, isTrue);
            },
          );
        },
      );

      group(
        'and 2 resets attempted with a wrong code and the email of the user,',
        () {
          setUp(() async {
            for (var attempt = 0; attempt < 2; attempt++) {
              await Emails.resetPassword(
                session,
                'wrong-code',
                newPassword,
                email: email,
              );
            }
          });

          test(
            'when resetting the password with the right code and the email of the user, '
            'then the reset is rejected.',
            () async {
              var accepted = await Emails.resetPassword(
                session,
                resetCode,
                newPassword,
                email: email,
              );

              expect(accepted, isFalse);
            },
          );

          test(
            'when signing in with the email and the right password, '
            'then the sign in fails with too many failed attempts.',
            () async {
              var response = await Emails.authenticate(
                session,
                email,
                oldPassword,
              );

              expect(
                response.failReason,
                AuthenticationFailReason.tooManyFailedAttempts,
              );
            },
          );
        },
      );
    },
  );
}
