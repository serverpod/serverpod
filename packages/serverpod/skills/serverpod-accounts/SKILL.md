---
name: serverpod-accounts
description: Managing identity providers (IDPs), linking new sign-in methods to an existing or anonymous account, and merging accounts with AccountMergeConfig. Use when inspecting connected IDPs, building account-linking UI, handling merge conflicts, or defining how application data merges across AuthUsers. For initial auth setup, signing in, or managing scopes, use serverpod-auth.
---

# Serverpod Accounts: IDPs, Linking, and Merging

Signed-in users (including anonymous/guest users) can inspect their connected identity providers, link additional sign-in methods to their `AuthUser`, and merge two pre-existing accounts when a sign-in method already belongs to another `AuthUser`.

`serverpod_auth_core_server` exposes `AccountLinkingEndpoint` automatically at `client.auth.caller.accountLinking` — you do not need to subclass it in your server.

## Managing IDPs

### Check available and connected IDPs (Flutter)

`client.auth.idp` (`AvailableIdps`) inspects which IDP endpoints the server exposes. Call `getConnectedIdps()` to query which of those providers are currently attached to the signed-in user:

```dart
// Providers exposed by the server.
final available = client.auth.idp;
if (available.hasGoogle) { /* ... */ }
if (available.hasEmailOtp) { /* ... */ }
// Also: hasEmail, hasApple, hasGitHub, hasMicrosoft, hasFacebook,
// hasFirebase, hasAnonymous, has<T>(), hasAny, count.

// Providers connected to the currently signed-in user.
final ConnectedIdps connected = await client.auth.idp.getConnectedIdps();
final connectedNames = connected.names; // e.g. ('email', 'google')
final hasEmail = connected.hasEmail;
final hasGoogle = connected.hasGoogle;
```

- `getConnectedIdps()` iterates over every `EndpointIdpBase` registered on the client and calls `hasAccount()` on each.
- After linking a new provider, call `getConnectedIdps()` again to refresh the UI.
- For Google Sign-In on native platforms, `await client.auth.disconnectGoogleAccount()` revokes the device's Google OAuth grant (it does not delete the server-side link).

### Inspect IDPs on the server

```dart
import 'package:serverpod_auth_idp_server/core.dart';

// All initialized IdentityProvider instances on the server.
final providers = AuthServices.instance.providers;
final methods = providers.map((p) => p.method).toList();
```

Each built-in provider's business class (e.g. `EmailIdp`, `GoogleIdp`) exposes `hasAccount(session)` and implements `IdentityProvider`.

## Linking a new IDP

### Flutter: `AccountLinkingController` with `SignInWidget`

Pass an `AccountLinkingController` to `SignInWidget` (or an individual provider widget such as `EmailSignInWidget`, `EmailOtpSignInWidget`, `GoogleSignInWidget`, `AppleSignInWidget`, `GitHubSignInWidget`, `MicrosoftSignInWidget`, or `FacebookSignInWidget`) while the user is signed in:

```dart
class _LinkAccountSheetState extends State<_LinkAccountSheet> {
  late final _controller = AccountLinkingController(
    client: widget.client,
    confirmMerge: (AccountLinkConflict conflict) async {
      final label =
          conflict.profile?.email ??
          conflict.profile?.userName ??
          conflict.profile?.fullName ??
          'another account';
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Combine accounts?'),
          content: Text(
            'You already have an account for $label '
            '(created ${conflict.createdAt}). Combining merges it into '
            'your current account and removes the other account.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Combine'),
            ),
          ],
        ),
      );
      return confirmed ?? false;
    },
    onLinked: () => Navigator.of(context).pop(),
    onCancelled: () => Navigator.of(context).pop(),
    onError: (Object error) => _showError(error),
  );

  @override
  void dispose() {
    _controller.dispose(); // Cancels any in-progress link request.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SignInWidget(
      client: widget.client,
      accountLinking: _controller,
    );
  }
}
```

Key behavior in linking mode:

- The user stays signed in to their original account throughout.
- `SignInWidget` automatically hides `AnonymousSignInWidget` (anonymous accounts have no credential to link).
- Each provider controller calls `accountLinking.start()` before authenticating and passes the resulting `AuthSuccess` to `accountLinking.handleAuthSuccess(...)` instead of replacing the current session.
- If `confirmMerge` is omitted and the credential belongs to another `AuthUser`, the controller reports `AccountMergeNotConfiguredException`, cancels the link request, and calls `onCancelled`.

### Custom client flow (without `AccountLinkingController`)

Linking is a three-step protocol on `client.auth.caller.accountLinking`:

1. Start the request while signed in:
   `await client.auth.caller.accountLinking.createLinkRequest();`
2. Authenticate with the additional provider as usual, keeping the returned `AuthSuccess.token` as `proofToken` (**do not** sign the client in with it).
3. Complete the link:
   ```dart
   var result = await client.auth.caller.accountLinking.executeLinkRequest(
     proofToken: authSuccess.token,
     approveMerge: false,
   );

   if (result.status == AccountLinkStatus.mergeRequired) {
     // Show `result.conflict` (`authUserId`, `profile`, `createdAt`, `method`).
     final approved = await askUserToMerge(result.conflict!);
     if (!approved) {
       await client.auth.caller.accountLinking.cancelLinkRequest();
       return;
     }
     result = await client.auth.caller.accountLinking.executeLinkRequest(
       proofToken: authSuccess.token,
       approveMerge: true,
     );
   }
   ```
   - `AccountLinkStatus.linked` — brand-new credential attached; no pre-existing account was merged.
   - `AccountLinkStatus.mergeRequired` — credential belongs to another `AuthUser`; nothing changed yet.
   - `AccountLinkStatus.merged` — pre-existing account was merged into the current account and removed.

Call `cancelLinkRequest()` if the user backs out before completing the flow so the session immediately stops allowing sign-ins for other users.

## Merging accounts and `AccountMergeConfig`

### Defining `AccountMergeConfig`

Configure `accountMergeConfig` in `pod.initializeAuthServices(...)` in `lib/server.dart` to migrate or reconcile your application's tables from `userToRemoveId` to `userToKeepId` inside the merge transaction:

```dart
import 'package:serverpod_auth_idp_server/core.dart';

pod.initializeAuthServices(
  tokenManagerBuilders: [/* ... */],
  identityProviderBuilders: [/* ... */],
  accountMergeConfig: AccountMergeConfig(
    // Optional: how long a link request stays valid (default: 15 minutes).
    linkRequestLifetime: const Duration(minutes: 15),
    applicationMergeHandler: (
      Session session, {
      required UuidValue userToKeepId,
      required UuidValue userToRemoveId,
      required Transaction transaction,
    }) async {
      // Reassign rows from the removed user to the kept user.
      await MyDomainData.db.updateWhere(
        session,
        where: (t) => t.authUserId.equals(userToRemoveId),
        columnValues: (t) => [t.authUserId(userToKeepId)],
        transaction: transaction,
      );
    },
  ),
);
```

Always pass `transaction: transaction` to every database call inside `applicationMergeHandler` so a failure rolls back the entire merge cleanly.

### Default merge hook order

With the default `AccountMergeConfig(...)` constructor, `AccountMerger.merge` runs these hooks in order inside a single transaction/savepoint:

1. `AccountMergeConfig.defaultIdpMergeHandler` — calls `mergeAuthUsers(...)` on every initialized `IdentityProvider`.
2. `AccountMergeConfig.defaultCoreDataMergeHandler` — unions `AuthUser.scopeNames`, ORs `blocked`, moves `RefreshToken` and `ServerSideSession` rows, and merges `UserProfile` fields and profile image.
3. `applicationMergeHandler` — your callback for application-specific tables.
4. `AccountMergeConfig.defaultMergeCleanupHandler` — deletes `userToRemoveId` from `AuthUser` (triggering `onDelete=Cascade` on any unmoved rows).

**New credentials vs. pre-existing accounts:**

- Linking a brand-new credential (e.g. an anonymous user registering a new email or Google account) does **not** require `applicationMergeHandler`: Serverpod uses `newAccountMergeHooks`, which omits the throwing `defaultMergeHandler` (but still runs your `applicationMergeHandler` if configured).
- Merging two pre-existing accounts **requires** `applicationMergeHandler` (or `AccountMergeConfig.custom`); otherwise `executeLinkRequest` throws `AccountMergeNotConfiguredException`.

### Full control with `AccountMergeConfig.custom`

Use `AccountMergeConfig.custom` when you need custom hook ordering or want to replace a default handler. **No automatic merge runs** with `.custom`, so include the built-in handlers you still want:

```dart
accountMergeConfig: AccountMergeConfig.custom(
  mergeHooks: [
    AccountMergeConfig.defaultIdpMergeHandler,
    AccountMergeConfig.defaultCoreDataMergeHandler,
    myApplicationMergeHandler,
    AccountMergeConfig.defaultMergeCleanupHandler,
  ],
),
```

### Triggering a merge directly on the server

For admin tools or custom workflows, invoke `AccountMerger.merge` directly:

```dart
await AuthServices.instance.accountMerger.merge(
  session,
  userToKeepId: userToKeepId,
  userToRemoveId: userToRemoveId,
);
```

### Custom `IdentityProvider` support

If you write a custom `IdentityProvider`:

1. Implement `IdentityProvider.mergeAuthUsers(session, userToKeepId:, userToRemoveId:, transaction:)` to migrate your provider's tables (or make it an explicit no-op if the provider stores no data to retain; throwing rolls back the merge).
2. Call `AccountLinkRequests.attachToActiveLinkRequest(session, authUserId: ..., method: method, newAccount: ..., transaction: transaction)` right before issuing a token so your provider participates in the account-linking flow.

### Serverpod module authors

If you write a reusable module for Serverpod, consider implementing a `mergeAuthUsers(session, userToKeepId:, userToRemoveId:, transaction:)` method so that developers can easily include any of your tables when merging user accounts.

### Exceptions

| Exception | When it is thrown |
| --- | --- |
| `AccountAlreadyLinkedException` | The user tried to link a sign-in method that already belongs to their current account. |
| `AccountLinkRequestNotFoundException` | No active link request exists for this session, it expired, or `proofToken` does not match the attached sign-in. |
| `AccountMergeNotConfiguredException` | Merging two pre-existing accounts was requested, but no `applicationMergeHandler` (or `AccountMergeConfig.custom`) is configured. |
| `AccountMergeFailedException` | A merge hook threw during `executeLinkRequest`; the transaction rolled back and both accounts remain unchanged. |

## Related skills

- [`../serverpod-auth/SKILL.md`](../serverpod-auth/SKILL.md) — initial auth setup, signing in, anonymous auth, social providers, scopes, and user profiles.
