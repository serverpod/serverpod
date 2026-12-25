BEGIN;

--
-- ACTION ALTER TABLE
--
CREATE INDEX "serverpod_health_connection_info_serverId_granularity_idx" ON "serverpod_health_connection_info" USING btree ("serverId", "granularity", "timestamp");
--
-- ACTION ALTER TABLE
--
CREATE INDEX "serverpod_health_metric_serverId_granularity_idx" ON "serverpod_health_metric" USING btree ("serverId", "granularity", "timestamp");

--
-- MIGRATION VERSION FOR auth
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('auth', '20261225154714033', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225154714033', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261225154705550', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225154705550', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
