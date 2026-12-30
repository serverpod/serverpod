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
-- MIGRATION VERSION FOR serverpod_test_shared_module
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_test_shared_module', '20261225154856160', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225154856160', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261225154705550', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225154705550', "timestamp" = now();


COMMIT;
