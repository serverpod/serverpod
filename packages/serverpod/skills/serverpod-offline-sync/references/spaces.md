# Spaces and sharing

Reference for the [Serverpod Offline Sync](../SKILL.md) skill.

Each user has a personal space, whose UUID is the user id, and can be a member of any number of shared spaces as `readOnly` or `readWrite`, a role that covers every row of the space.

## Where a write lands

- With `persistentUserId`, plain ORM calls on the client write to the user's personal space, and reads return rows from every space the user belongs to.
- Run writes to a shared space in that space:

  ```dart
  await session.db.transactionForUser(
    userId,
    (tx) => Task.db.updateRow(session, task, columns: (t) => [t.done], transaction: tx),
    spaceId: projectSpaceUuid,
  );
  ```

- `spaceId:` requires write access: a non-member gets `OfflineSyncSpaceMembershipException`, and a `readOnly` member gets `OfflineSyncSpaceRoleException`, before anything is written. Read without `spaceId:`; reads already cover all of the user's spaces.
- `spaceId` is set by the engine and reads as `null`, so keep each shared space's UUID in the data, for example a `spaceUuid: UuidValue` field on the root row (`Project`), and find a child's space through its root.
- To write to several spaces in one local commit, use `session.db.transactionForSpaces(userId, {spaceA, spaceB}, (spaces) async { await spaces.runForSpace(spaceA, (tx) async { ... }); })`. Await each `runForSpace`. The spaces still replicate independently.

## Creating a shared space

Shared spaces are created only on the server, so a client cannot create one offline. The package has no endpoint for it and checks no permissions: write an endpoint, authorize the caller, then call `session.offlineSync.spaces`. Create the space together with the row it shares:

```dart
class ProjectEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<UuidValue> create(Session session, String name) async {
    final userId = session.authenticated!.authUserId;
    final spaceUuid = await session.offlineSync.spaces.createFor(userId);
    await session.db.transactionForUser(
      userId,
      (tx) => Project.db.insertRow(
        session,
        Project(name: name, spaceUuid: spaceUuid),
        transaction: tx,
      ),
      spaceId: spaceUuid,
    );
    return spaceUuid;
  }
}
```

- `transactionForUser` writes only to a committed space, so the space is created first. If the insert fails, the space remains, with its member and no rows.
- The client receives the space, its membership and the project on its next sync cycle. Until then, writing to the space throws `OfflineSyncSpaceMembershipException`.
- To share data that already exists in the personal space, copy it into the new space with new ids and delete the originals. On the client, do both in one `transactionForSpaces(userId, {userId, spaceUuid}, ...)`.

## Managing members

`session.offlineSync.spaces` is the only API for membership:

```dart
final spaces = session.offlineSync.spaces;

final space = await spaces.create(grants: {
  aliceId: OfflineSyncSpaceRole.readWrite,
  bobId: OfflineSyncSpaceRole.readOnly,
});
await spaces.grant(space: space, user: carolId, role: OfflineSyncSpaceRole.readWrite); // adds or changes the role
await spaces.grantAll(space, {daveId: OfflineSyncSpaceRole.readOnly});
await spaces.revoke(space: space, user: bobId); // no-op when not a member
final role = await spaces.roleOf(user: bobId, space: space); // null when not a member
final members = await spaces.members(space); // Map<UuidValue, OfflineSyncSpaceRole>
```

- Every method takes an optional `transaction:`, so a membership change can commit together with your own rows, such as an accepted invitation.
- `create()` without grants makes a space nobody syncs until someone is granted. Granting in an unknown space throws `OfflineSyncSpaceNotFoundException`.
- There is no owner or admin. Keep app-level roles, invitations and requests in your own tables, and check them before calling these methods.

## Membership on a client

Membership lives on the server. Each client keeps a read-only copy of its own memberships, updated by sync:

```dart
// The role in a space, or null when this device does not know of a membership (yet).
final role = await OfflineSyncSpaceMembership.roleOf(session, userUuid: userId, spaceUuid: spaceUuid);

// Every space the user syncs, the personal space included.
final spaceUuids = await OfflineSyncSpaceMembership.memberSpaces(session, userId);
```

- A client never sees other members. To list them, call an endpoint that returns `members(space)`, or keep a synced member-profile table in the space, written by the endpoint that grants access.
- Queries and watches follow membership: a granted space's rows appear once synced, and a revoked space's rows disappear.
- After a revoke, the rows stay in the local database but reads no longer return them. Changes not yet synced to a space the user can no longer write to are never applied.

## Server code

Most reads and writes of synced data happen on the client. Server endpoints handle space management, server-generated data and online-only features.

- **Wrap every server read and write of sync tables** in `session.db.transactionForUser(userId, (tx) async { ... }, spaceId: ...)` with `userId = session.authenticated!.authUserId`, and pass `transaction: tx` to each call. Inside it, reads return only the user's spaces and writes are checked against the user's role, as on a client.
- **Raw SQL bypasses the engine:** inserted rows have a `null` `spaceId` and are never synced, edits are not replicated, and reads return hidden rows and released values.
