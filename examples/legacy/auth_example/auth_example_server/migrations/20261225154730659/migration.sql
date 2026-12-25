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
-- MIGRATION VERSION FOR auth_example
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('auth_example', '20261225154730659', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225154730659', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261225154705550', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225154705550', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth', '20261016112127598', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112127598', "timestamp" = now();


COMMIT;
