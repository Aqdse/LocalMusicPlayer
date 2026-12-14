# Schema v5 → v6 migration test plan

- Project: Local Music Player (LMP)
- Date: 13.12.2026
- Branch: `fix/scan-progress-running-only`
- Status: acceptance plan plus implemented standalone migration utility; production AppDatabase migration is not wired
- Authoritative product decisions: `SCHEMA_V6_FINAL_DECISIONS.md`
- Target DDL: `SCHEMA_V6_TARGET_SCHEMA.sql`
- Target triggers: `SCHEMA_V6_SQL_TRIGGERS.sql`

This document defines the acceptance requirements for upgrading a populated Schema v5 database to Schema v6. A standalone helper and populated success/rollback tests now implement the core conversion. They do not authorize changing the application schema version or starting CUE parsing; the helper is not connected to the production AppDatabase open/upgrade lifecycle.

## 1. Verified schema delta

The checked-in v5 Drift schema contains 25 tables. The target v6 DDL contains 34 tables.

The delta is:
- 10 target tables do not exist in v5;
- `track_audio_file_preferences` is replaced by `track_segment_preferences`;
- net table count increases by 9;
- 8 new tables are CUE-specific and must remain empty during migration;
- `track_audio_file_segments` is new and must contain only migrated whole-file segments;
- `audio_files.track_id` is removed.

The 10 new target tables are:
1. `track_segment_preferences` (replacement for the old preference table);
2. `track_audio_file_segments`;
3. `cue_sheets`;
4. `cue_sheet_revisions`;
5. `source_cue_sheets`;
6. `cue_sheet_file_references`;
7. `cue_sheet_audio_files`;
8. `source_cue_sheet_file_resolutions`;
9. `active_cue_sheet_audio_files`;
10. `cue_sheet_tracks`.

The eight CUE-specific tables are items 3–10. They must have zero rows after migration. The segment table is not a CUE table and is expected to contain rows.

A direct normalized DDL comparison between the checked-in v5 `schema.drift` and the target v6 SQL yields:
- 15 existing tables are unchanged;
- 9 existing tables change definition: `audio_files`, `audio_file_locations`, `track_metadata`, `albums`, `track_artists`, `track_albums`, `album_artists`, `playback_state`, and `playback_queue_items`;
- 10 tables are added and one old preferences table is removed;
- 30 existing indexes are unchanged, 15 indexes are added, and 3 old indexes are removed.

This inventory is a review checksum. If the target DDL changes, recalculate and review these counts rather than silently updating the expected numbers.

## 2. Source tables and preservation inventory

The v5 fixture must contain representative rows in all 25 source tables, not only the tables directly rebuilt:

| v5 table | Required preservation assertion |
|---|---|
| `music_sources` | IDs, source URI and normalized URI, type, access status, enabled/deleted state, platform access JSON, timestamps |
| `source_scan_runs` | IDs, source ownership, scan type/status, timestamps, counters |
| `source_scan_state` | Source ID, all timestamps, last scan ID, resume checkpoint |
| `tracks` | Every Track ID, creation/update timestamps, record status |
| `audio_files` | Every Audio File ID and all physical metadata, fingerprint fields and timestamps; `track_id` is intentionally removed; new `total_samples` is NULL |
| `audio_file_locations` | Every Location ID, Audio File ID, raw/normalized URI, current/history flags, validity timestamps; new `display_name` is NULL |
| `source_audio_files` | Every Source–Location–AudioFile association, relative path, seen timestamps, last scan ID and presence status |
| `artwork_assets` | IDs, hashes, format, dimensions, sizes and timestamps |
| `audio_file_metadata` | All metadata values and artwork references |
| `track_metadata` | All values/origins/timestamps; five Audio File source references become Segment references |
| `artists` | IDs, names, normalized names and timestamps |
| `albums` | IDs and all legacy album values/timestamps; new `title_origin = 'legacy'`, no CUE revision reference |
| `track_artists` | Track/Artist/role/position/origin; embedded source Audio File becomes Segment reference; user source remains NULL |
| `track_albums` | IDs, Track/Album, disc/track numbers, origin; embedded source Audio File becomes Segment reference; user source remains NULL |
| `album_artists` | Album/Artist/role/position; new `origin = 'legacy'` and NULL CUE revision reference |
| `playlists` | IDs, names, order/settings, timestamps and deleted state |
| `playlist_items` | Item IDs, playlist/Track IDs, positions, timestamps; repeated Track entries remain repeated |
| `tags` | IDs, names, normalized names, colors and timestamps |
| `track_tags` | All Track–Tag associations and timestamps |
| `track_audio_file_preferences` | Each selected Track–AudioFile pair becomes Track–Segment preference; `selected_at` is unchanged |
| `audio_file_usage_stats` | Audio File IDs, counts, duration totals and last-used timestamps |
| `settings` | Every key, JSON value and timestamp |
| `playback_state` | State row and all settings; selected Audio File becomes selected Segment |
| `playback_queue_items` | Item IDs, Track IDs, positions and timestamps; optional preferred Audio File becomes optional preferred Segment |
| `track_redirects` | Old and canonical Track IDs, reason and merge timestamp |

The fixture must cover all source tables above. Empty tables in the fixture are not sufficient evidence that the migration preserves their data.

## 3. Segment mapping contract

In v5, `audio_files.audio_file_id` is the primary key. Therefore, a v5 Audio File row can reference at most one Track, while a Track can reference multiple Audio Files.

Create one migration mapping entry for every v5 row where `audio_files.track_id IS NOT NULL`:

```text
(track_id, audio_file_id) -> one new segment_id
```

Required invariants:
- exactly one migrated segment exists for each non-NULL v5 `(track_id, audio_file_id)` pair;
- no segment is created for an Audio File whose v5 `track_id` is NULL;
- every migrated segment has the original Track ID and Audio File ID;
- `cue_sheet_track_id`, `start_sample`, and `end_sample` are NULL;
- `is_active = 1`;
- every `segment_id` is unique and conforms to the project's UUID v4 contract;
- no two migrated segments refer to the same Audio File;
- no extra segment is created;
- the segment count equals the count of v5 Audio File rows with non-NULL `track_id`.

The mapping must be created once and reused for every dependent reference. Do not independently look up or regenerate segment IDs while migrating different tables. Generate UUID v4 values in Dart using a cryptographically secure random source (the codebase already uses `Random.secure()` for UUID v4 generation); do not introduce a SQL-side pseudo-random ID generator or add a new package solely for this migration. If UUID generation is extracted into a shared utility, use the same tested implementation consistently.

The target `created_at` field represents creation of the migrated segment row, not the creation time of the physical Audio File. Capture one UTC millisecond timestamp once for the migration and use it for all segments in that migration. Tests should assert the timestamp is non-NULL and identical for all segments created by the same migration.

## 4. Dependent reference transformations

The following ten old composite-FK references must be transformed through the same mapping:

| v5 table and column | v6 table and column | Mapping rule |
|---|---|---|
| `track_metadata.title_source_audio_file_id` | `track_metadata.title_source_segment_id` | same Track + old Audio File |
| `track_metadata.year_source_audio_file_id` | `track_metadata.year_source_segment_id` | same Track + old Audio File |
| `track_metadata.genre_source_audio_file_id` | `track_metadata.genre_source_segment_id` | same Track + old Audio File |
| `track_metadata.comment_source_audio_file_id` | `track_metadata.comment_source_segment_id` | same Track + old Audio File |
| `track_metadata.artwork_source_audio_file_id` | `track_metadata.artwork_source_segment_id` | same Track + old Audio File |
| `track_artists.source_audio_file_id` | `track_artists.source_segment_id` | same Track + old Audio File |
| `track_albums.source_audio_file_id` | `track_albums.source_segment_id` | same Track + old Audio File |
| `track_audio_file_preferences.audio_file_id` | `track_segment_preferences.segment_id` | preference Track + old Audio File |
| `playback_state.current_audio_file_id` | `playback_state.current_segment_id` | current Track + old Audio File |
| `playback_queue_items.preferred_audio_file_id` | `playback_queue_items.preferred_segment_id` | queue-item Track + old Audio File |

For every transformed reference:
- NULL remains NULL;
- a non-NULL old reference must resolve to exactly one mapping entry;
- the resulting Segment must belong to the same Track as the dependent row;
- metadata values, origins, row IDs, positions, and timestamps remain unchanged unless explicitly listed as a schema addition;
- user-origin metadata/artist/album rows retain NULL source references;
- embedded-origin rows retain their embedded origin and receive the mapped Segment ID.

The three ordinary Audio File references in `audio_file_locations`, `audio_file_metadata`, and `audio_file_usage_stats` remain Audio File IDs and must not be changed to Segment IDs.

`source_audio_files` references `audio_file_locations` through `(location_id, audio_file_id)`. Both IDs must remain unchanged, so this association is copied without Segment conversion.

## 5. Required populated fixture

Use stable, human-readable test IDs so a failed assertion identifies the exact relationship.

Suggested core records:
- Tracks: `T-A`, `T-B`, `T-C`, and `T-OLD` (with a redirect from `T-OLD` to `T-C`);
- Audio Files: `AF-A1` and `AF-A2` both owned by `T-A`; `AF-B1` owned by `T-B`; `AF-ORPHAN` with NULL `track_id`;
- at least two Sources with distinct normalized source URIs;
- at least one Audio File with two Location rows (one historical and one current);
- at least one Location shared by associations from two Sources;
- a Source association in each of `present`, `not_seen`, and `unknown` states;
- scan runs and scan state with valid composite Source/Scan references;
- metadata whose five source columns collectively reference both `AF-A1` and `AF-A2`;
- metadata with user-origin fields and NULL source references;
- embedded and user rows in Track Artists and Track Albums;
- at least one album with multiple Album Artist rows;
- a Track preference selecting `AF-A2` for `T-A`;
- Playback State selecting `AF-A2` for `T-A`, with non-default position, volume, repeat, shuffle and was-playing values;
- repeated Queue entries for `T-A`, with different preferred Audio Files, plus an item with NULL preferred Audio File;
- repeated Playlist entries for the same Track;
- multiple Tags and Track–Tag associations;
- artwork assets referenced from both Audio File Metadata and Track Metadata;
- Audio File usage statistics for associated and unassociated Audio Files;
- multiple settings values, including JSON;
- a Track redirect.

Use valid values that satisfy every v5 CHECK, UNIQUE, and FK constraint. In particular:
- each Audio File has no more than one Track because `audio_file_id` is its primary key;
- every embedded source Audio File belongs to the same Track as the dependent row;
- historical Locations have `is_current = 0` and non-NULL `valid_to`;
- current Locations have `is_current = 1` and NULL `valid_to`;
- normalized current Location URIs are unique;
- Scan IDs and Source IDs in composite references match;
- Queue positions and Playlist positions obey their existing unique constraints.

Add separate fixture variants for Playback State where the Track exists but the current Audio File is NULL, and where both playback references are NULL. This verifies NULL-preserving behavior independently of the populated current-segment case.

## 6. Assertions after migration

### 6.1 Schema and table inventory
- SchemaVerifier validates migration from v5 to v6.
- Exactly the target 34 tables exist.
- Exactly the 45 indexes declared by the target DDL exist, with their expected SQL definitions (including partial and unique indexes).
- Exactly the 59 target triggers exist, with unique names and their expected SQL definitions.
- `audio_files.track_id` does not exist.
- `track_audio_file_preferences` does not exist.
- `track_segment_preferences` exists.
- `audio_files.total_samples` exists and is NULL for every migrated Audio File.
- `audio_file_locations.display_name` exists and is NULL for every old Location.
- no obsolete v5 playback trigger remains;
- all target v6 triggers are installed exactly once.

### 6.2 Data preservation
Compare complete rows before and after for every table in section 2, projecting only the intentionally renamed/transformed fields. Do not compare only row counts.

Preserve all primary IDs for Tracks, Audio Files, Locations, Sources, scans, artwork, Artists, Albums, Playlists, Playlist Items, Tags, Track Tags, settings, and redirects.

### 6.3 Segment and reference integrity
- segment count equals the number of v5 Audio Files with non-NULL Track IDs;
- every old Track–AudioFile pair has exactly one Segment;
- orphan Audio Files have no Segment;
- every one of the ten transformed references points to the expected Segment;
- every resulting composite FK uses the same Track ID as the dependent row;
- all five Track Metadata source columns are checked individually;
- preference, Playback State and every Queue Item are checked individually;
- no old Audio File source-reference column remains in the rebuilt tables.

### 6.4 CUE isolation
All eight CUE-specific tables listed in section 1 have zero rows. Every migrated segment has NULL `cue_sheet_track_id`, `start_sample`, and `end_sample`. Migration must not parse CUE files, create revisions, resolve FILE declarations, or activate CUE layouts.

### 6.5 Integrity
- `PRAGMA foreign_key_check` returns zero rows;
- `PRAGMA integrity_check` returns exactly `ok`;
- all 45 target indices and 59 target triggers are present exactly once;
- the database opens with foreign keys enabled after migration.

### 6.6 Playback trigger replacement and behavior
The v5 application creates two raw-SQL triggers that are not part of the generated Drift schema snapshot. The migration test must explicitly install their exact v5 definitions into the populated v5 test database before opening it with the v6 application migration:
- `clear_playback_state_before_track_delete` (legacy body refers to `current_audio_file_id`);
- `clear_playback_audio_file_before_delete` (legacy trigger name and body).

After migration:
- neither legacy trigger definition may remain;
- the v6 `clear_playback_state_before_track_delete` exists exactly once and refers to `current_segment_id`;
- `clear_playback_segment_before_audio_file_delete` exists exactly once;
- deleting a Track in a fixture with no RESTRICT blockers clears both playback Track and Segment references while preserving `position_ms` and other playback settings;
- deleting an Audio File in a fixture with no RESTRICT blockers clears only the current Segment reference while preserving the Track ID and `position_ms`;
- deleting an Audio File must not accidentally clear a different Track's playback state.

Use isolated fixtures for delete behavior so metadata, preferences, and queue RESTRICT foreign keys do not block the intended trigger test. Also retain a separate assertion that those RESTRICT relationships continue to block deletion when present.

## 7. Standalone migration test structure

The implemented migration test is intentionally isolated from the production `AppDatabase` lifecycle. It uses the generated v5 schema snapshot and data classes to create/populate the old database, then calls `migrateV5DatabaseToV6(database: oldDatabase, target: target)` with a separate `SchemaV6Database` target.

The test must continue to verify:
1. creation of the historical v5 schema from the generated snapshot;
2. migration of the populated fixture through the actual standalone utility;
3. target schema and data preservation assertions;
4. `foreign_key_check` and `integrity_check`;
5. rollback after deterministic injected invalid legacy provenance, preserving the v5 schema/data and `user_version`;
6. restoration of `foreign_keys=1` after both success and failure.

This test is not an `AppDatabase` upgrade test and must not be described as one. Runtime source remains `schema.drift`, `AppDatabase.schemaVersion` remains 5, and the standalone utility is not invoked during normal database open/upgrade.

The SQL acceptance tests remain separate: they test CUE and segment invariants, while the migration test verifies that a populated v5 database is transformed correctly by the standalone conversion routine.

## 8. Migration execution requirements

### 8.1 SQLite-safe table rebuild order

Every rebuilt table must follow SQLite's safe generalized rebuild procedure:
1. Create the replacement table under a new temporary name; do not rename the old table first.
2. Copy rows into the replacement table, applying only the documented column/reference transformations.
3. Drop the old table.
4. Rename the replacement table to the original table name.
5. Recreate the target indexes and triggers after all affected tables have their final names.

Do not use the tempting sequence `ALTER TABLE old_name RENAME TO backup_name` followed by creating a new `old_name`. Modern SQLite rewrites foreign-key references during table rename; that can redirect dependent tables to the temporary name and leave incorrect references after the backup is dropped. Keep `PRAGMA foreign_keys = OFF` before the transaction as specified below, but do not rely on that setting to suppress rename-reference rewriting on modern SQLite.

The migration must explicitly inventory every index and trigger attached to a rebuilt table. Old indexes/triggers that are not valid in v6 must not be recreated. The complete v6 index and trigger sets are installed only after the final table names and columns exist.

SQLite foreign-key enforcement must be disabled before starting the table-rebuild transaction, not from inside it. The complete v5 → v6 migration should execute atomically in one transaction. Re-enable foreign keys in a guaranteed cleanup path and in Drift's `beforeOpen` callback.

Before committing:
- verify the migration's source and target row counts;
- verify all mapping entries were consumed correctly;
- run `PRAGMA foreign_key_check`;
- run `PRAGMA integrity_check`;
- fail and roll back if any check fails.

The intended data-transfer order is: capture the old non-NULL Track/AudioFile pairs and create the one-time ID mapping; create and populate whole-file segments while the original AudioFile primary keys still exist; rebuild the six dependent table groups using that same mapping; rebuild `audio_files` without `track_id`; add the nullable Location display name; rebuild Album provenance; create all CUE tables empty; then create the complete target index/trigger set. This ordering is a candidate to validate against the real populated fixture, not a substitute for that test.

The old manually-created v5 playback triggers must be dropped explicitly before rebuilding affected tables. The target trigger definitions must be installed after the new schema is in place. The same v6 trigger set must also be installed on a fresh database created by `onCreate`.

Do not assume `Migrator.alterTable` alone can perform this multi-table relationship rewrite. Choose the implementation after validating Drift's transaction behavior and SQLite table-rebuild ordering against the exact generated schema. Any use of raw SQL must remain synchronized with the authoritative target DDL and trigger SQL.

## 9. Negative and rollback coverage

After the successful migration test is stable, add focused tests for:
- a non-NULL dependent source reference with no mapping must fail rather than be silently nulled;
- a reference mapped to a Segment belonging to another Track must be rejected;
- duplicate or missing mapping rows must be detected;
- a deliberately injected migration failure rolls back the entire v5 → v6 step, leaving the original v5 schema/data and schema version intact;
- foreign keys are enabled again after both success and failure.

Do not corrupt real v5 fixtures merely to provoke failure. If deterministic failure injection is required, isolate the migration body behind an internal testable boundary rather than adding a public application setting or production UI control.

## 10. Completion gate

The v5 → v6 migration is not ready to ship until all of the following pass:
- existing v1 → v5 migration tests;
- SchemaVerifier's complete migration matrix through v6;
- populated v5 → v6 data-integrity test;
- all ten dependent-reference transformation assertions;
- CUE isolation assertions;
- trigger replacement and fresh-database trigger installation tests, including the legacy-trigger fixture and both playback deletion behaviors;
- rollback and foreign-key restoration tests;
- SQL acceptance suite and SQLite integrity validation;
- full `flutter test` and `flutter analyze`.

The standalone migration utility and its populated success/rollback tests are implemented. Keep `AppDatabase.schemaVersion = 5` and do not enable v6 in the application until the remaining contract/runtime review, schema approval and production migration wiring are completed and verified.


## 11. Implemented standalone migration status — 13.12.2026

The current branch contains:
- app/lib/core/database/schema_v5_to_v6_migration.dart — isolated migration function; it requires an open v5 database and a separate SchemaV6Database target.
- app/lib/core/database/schema_v6_database.dart — target schema used for export/validation, not the application database.
- app/test/drift/app_database/schema_v5_to_v6_migration_test.dart — populated success case and injected-failure rollback case.
- Runtime source remains app/lib/core/database/schema.drift; AppDatabase.schemaVersion remains 5 and does not invoke the helper.
- The migration validates foreign keys, SQLite integrity, target table/index/trigger counts and user_version, and restores foreign-key enforcement after success or failure.
- Full flutter test on commit 54d68f0 passed 827/827, including the migration and schema-sync tests.

This is evidence that the standalone conversion routine is implemented and tested. It is not evidence that an existing user database will be upgraded automatically by the production application.
