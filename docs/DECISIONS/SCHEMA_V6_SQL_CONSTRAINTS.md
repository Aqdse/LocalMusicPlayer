# Schema v6 — SQLite DDL and integrity constraints

- **Дата:** 13.12.2026
- **Статус:** technical DDL candidate; проходит отдельную SQLite validation до включения в Drift migration.
- **Зависимые документы:** DATABASE_SCHEMA_V6_DESIGN.md, SCHEMA_V6_FINAL_DECISIONS.md, SCHEMA_V6_REVIEW_REMEDIATION.md, SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md.
- **Основа:** фактическая v5 schema.drift на ветке fix/scan-progress-running-only.

Этот документ фиксирует реляционные ключи и SQL-level invariants. Он не означает, что физическая Schema v5 уже изменена или что migration реализована.

## 1. Обязательные parent keys, уже существующие в v5

Следующие ключи должны остаться в v6, поскольку новые составные FK опираются на них. source_scan_runs уже имеет UNIQUE(scan_id,source_id) в v5; этот constraint сохраняется без дополнительного индекса:
- source_audio_files: PRIMARY KEY (source_id, location_id);
- audio_file_locations: UNIQUE (location_id, audio_file_id);
- tracks: PRIMARY KEY (track_id);
- audio_files: PRIMARY KEY (audio_file_id);
- albums: PRIMARY KEY (album_id).

Нельзя заменять составные FK отдельными FK, если они должны доказывать принадлежность одной и той же паре Source/Location/AudioFile.

## 2. Изменения существующих таблиц

### 2.1. audio_files

Удалить track_id, UNIQUE(audio_file_id, track_id), FK к tracks и индекс audio_files_track_idx. Добавить nullable total_samples INTEGER CHECK (total_samples IS NULL OR total_samples >= 0). Остальные v5 physical fields и fingerprint all-or-none CHECK сохраняются.

### 2.2. audio_file_locations

Добавить nullable display_name TEXT. Оно приходит только из StorageFileEntry.displayName; не backfill-ить из locator/relative_path. Существующие PK, UNIQUE(location_id,audio_file_id), current-location partial unique indexes и temporal CHECK сохраняются.

### 2.3. track_audio_file_segments

Новая таблица. Границы — целые sample offsets; интервал [start_sample,end_sample).

```sql
CREATE TABLE track_audio_file_segments (
    segment_id TEXT NOT NULL PRIMARY KEY,
    track_id TEXT NOT NULL,
    audio_file_id TEXT NOT NULL,
    cue_sheet_track_id TEXT UNIQUE,
    start_sample INTEGER,
    end_sample INTEGER,
    is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1)),
    created_at INTEGER NOT NULL,

    UNIQUE (segment_id, track_id),

    CHECK (
        (cue_sheet_track_id IS NULL
            AND start_sample IS NULL
            AND end_sample IS NULL)
        OR
        (cue_sheet_track_id IS NOT NULL
            AND start_sample IS NOT NULL
            AND start_sample >= 0
            AND (end_sample IS NULL OR end_sample > start_sample))
    ),

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,

    FOREIGN KEY (audio_file_id)
        REFERENCES audio_files(audio_file_id)
        ON DELETE CASCADE,

    FOREIGN KEY (cue_sheet_track_id)
        REFERENCES cue_sheet_tracks(cue_sheet_track_id)
        ON DELETE RESTRICT
);

CREATE INDEX track_audio_file_segments_track_active_idx
ON track_audio_file_segments(track_id, is_active);

CREATE INDEX track_audio_file_segments_audio_active_idx
ON track_audio_file_segments(audio_file_id, is_active);

CREATE UNIQUE INDEX track_audio_file_segments_active_whole_file_uq
ON track_audio_file_segments(audio_file_id)
WHERE is_active = 1 AND cue_sheet_track_id IS NULL;

```

Whole-file segment: cue_sheet_track_id/start_sample/end_sample все NULL. CUE segment: cue_sheet_track_id и start_sample обязательны; end_sample NULL допускается только для последнего сегмента AudioFile, когда total_samples ещё неизвестен.

### 2.4. Track metadata provenance

track_metadata сохраняет текущие поля title/year/genre/comment/artwork, но каждый source_audio_file_id заменяется на source_segment_id.

Для title/year/genre/comment:
- NULL value → origin NULL и source_segment_id NULL;
- origin user → source_segment_id NULL;
- origin embedded/cue → source_segment_id NOT NULL.

Для artwork:
- разрешены только user/embedded;
- origin cue не разрешён без отдельного решения;
- user artwork имеет NULL source_segment_id, embedded artwork — NOT NULL.

Каждый source_segment_id имеет composite FK:
`FOREIGN KEY (source_segment_id, track_id) REFERENCES track_audio_file_segments(segment_id, track_id) ON DELETE RESTRICT`.
Это сохраняет принадлежность provenance конкретному Track. Для origin cue дополнительный trigger требует, чтобы segment.cue_sheet_track_id IS NOT NULL. User metadata никогда не получает source segment.

### 2.5. Track artists и Track albums

В track_artists и track_albums:
- origin CHECK расширяется до embedded/user/cue;
- source_audio_file_id заменяется source_segment_id;
- user → source_segment_id NULL;
- embedded/cue → source_segment_id NOT NULL;
- composite FK (source_segment_id,track_id) → track_audio_file_segments(segment_id,track_id) ON DELETE RESTRICT.

Для origin cue trigger требует CUE segment. Для origin embedded допускается whole-file или CUE segment, если embedded metadata физического AudioFile применена к этому Track. Все CUE-origin metadata provenance checks допускают исторический/inactive segment, чтобы unavailable Track оставался узнаваемым.

### 2.6. Album provenance

albums получает:
- title_origin TEXT NOT NULL CHECK IN ('user','cue','legacy');
- title_source_cue_revision_id TEXT NULL, FK title_source_cue_revision_id → cue_sheet_revisions(revision_id) ON DELETE RESTRICT.

CHECK:
- cue → title_source_cue_revision_id NOT NULL;
- user/legacy → title_source_cue_revision_id NULL.

album_artists получает:
- origin TEXT NOT NULL CHECK IN ('user','cue','legacy');
- source_cue_revision_id TEXT NULL, FK source_cue_revision_id → cue_sheet_revisions(revision_id) ON DELETE RESTRICT;
- CHECK cue → source revision NOT NULL; user/legacy → NULL.

Все существующие v5 albums и album_artists rows мигрируют с origin legacy: v5 не сохраняла provenance, поэтому нельзя выдумывать, что старые значения были user-created или embedded. CUE-origin rows обновляются атомарно; user/legacy rows не перезаписываются.

### 2.7. Preferences, Playback State и Queue

track_audio_file_preferences заменяется на track_segment_preferences:

```sql
CREATE TABLE track_segment_preferences (
    track_id TEXT NOT NULL PRIMARY KEY,
    segment_id TEXT NOT NULL,
    selected_at INTEGER NOT NULL,
    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,
    FOREIGN KEY (segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT
);

CREATE INDEX track_segment_preferences_segment_idx
ON track_segment_preferences(segment_id);
```

playback_state сохраняет current_track_id, но заменяет current_audio_file_id на current_segment_id. Composite FK (current_segment_id,current_track_id) → segments(segment_id,track_id). Position_ms остаётся относительно начала сегмента. При удалении AudioFile trigger очищает current_segment_id, сохраняя current_track_id и position_ms.

playback_queue_items заменяет preferred_audio_file_id на nullable preferred_segment_id; composite FK (preferred_segment_id,track_id) → segments(segment_id,track_id) ON DELETE RESTRICT. Duplicate Track queue items и unique positions сохраняются.

## 3. Новые CUE tables

### 3.1. cue_sheets и cue_sheet_revisions

```sql
CREATE TABLE cue_sheets (
    cue_sheet_id TEXT NOT NULL PRIMARY KEY,
    album_id TEXT,
    source_kind TEXT NOT NULL
        CHECK (source_kind IN ('external','embedded')),
    source_locator TEXT,
    normalized_source_locator TEXT,
    embedded_audio_file_id TEXT,
    last_applied_revision_id TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,

    UNIQUE (cue_sheet_id, last_applied_revision_id),

    CHECK (
        (source_kind='external'
            AND source_locator IS NOT NULL
            AND normalized_source_locator IS NOT NULL
            AND embedded_audio_file_id IS NULL)
        OR
        (source_kind='embedded'
            AND source_locator IS NULL
            AND normalized_source_locator IS NULL
            AND embedded_audio_file_id IS NOT NULL)
    ),

    FOREIGN KEY (album_id)
        REFERENCES albums(album_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (embedded_audio_file_id)
        REFERENCES audio_files(audio_file_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (cue_sheet_id, last_applied_revision_id)
        REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)
        DEFERRABLE INITIALLY DEFERRED
);

CREATE UNIQUE INDEX cue_sheets_external_locator_uq
ON cue_sheets(normalized_source_locator)
WHERE source_kind='external';

CREATE UNIQUE INDEX cue_sheets_embedded_audio_uq
ON cue_sheets(embedded_audio_file_id)
WHERE source_kind='embedded';

CREATE TABLE cue_sheet_revisions (
    revision_id TEXT NOT NULL PRIMARY KEY,
    cue_sheet_id TEXT NOT NULL,
    content_hash TEXT NOT NULL,
    parser_version TEXT NOT NULL,
    status TEXT NOT NULL
        CHECK (status IN (
            'validated','active','active_with_errors',
            'conflict','invalid','unsupported','superseded'
        )),
    diagnostics_json TEXT NOT NULL,
    parsed_at INTEGER NOT NULL,
    raw_content BLOB NOT NULL,
    source_time_unit TEXT NOT NULL
        CHECK (source_time_unit IN ('cd_frames','samples')),
    source_encoding TEXT,
    lead_out_value INTEGER,
    album_metadata_json TEXT,

    CHECK (
        (source_time_unit='cd_frames' AND source_encoding IS NOT NULL AND source_encoding IN ('utf8','utf8_bom','unsupported','windows_1251','utf16le_bom','utf16be_bom') AND lead_out_value IS NULL)
        OR
        (source_time_unit='samples' AND source_encoding IS NULL AND lead_out_value IS NOT NULL AND lead_out_value >= 0)
    ),

    UNIQUE (cue_sheet_id, revision_id),
    UNIQUE (cue_sheet_id, content_hash, parser_version),
    CHECK (length(content_hash)=64 AND content_hash NOT GLOB '*[^0-9a-f]*'),

    FOREIGN KEY (cue_sheet_id)
        REFERENCES cue_sheets(cue_sheet_id)
        ON DELETE RESTRICT
);
```

External revision uses source_time_unit='cd_frames', source_encoding='utf8'/'utf8_bom'/'unsupported' or an explicitly selected decoder identity ('windows_1251','utf16le_bom','utf16be_bom') and lead_out_value NULL; embedded revision uses 'samples', source_encoding NULL and required lead_out_value (the FLAC CUESHEET lead-out track offset). A trigger enforces consistency with cue_sheets.source_kind. LMP v1 does not guess legacy ANSI encodings; an unsupported raw revision can be retried only after an explicit user decoder choice, which creates a new immutable revision. raw_content/content_hash/parser_version/source_time_unit/album_metadata_json are immutable after revision creation; status and diagnostics_json may transition as the revision is validated/activated/superseded. An unsupported-encoding revision cannot be promoted by changing status; retrying with a selected decoder creates a new revision. Revision status transitions are tied to the active-layout pointer: an active/active_with_errors revision may become validated or superseded only after its active mappings have been removed and another revision has been selected; a superseded revision may return to active/active_with_errors only after its immutable snapshot has been reselected through the activation trigger. A revision that remains selected cannot be downgraded. This preserves immutable declarations while allowing same-source rollback to a previously superseded snapshot.

### 3.2. source_cue_sheets

```sql
CREATE TABLE source_cue_sheets (
    source_id TEXT NOT NULL,
    cue_sheet_id TEXT NOT NULL,
    cue_relative_path TEXT,
    first_seen_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL,
    last_scan_id TEXT,
    presence_status TEXT NOT NULL
        CHECK (presence_status IN ('present','not_seen','unknown')),
    last_resolution_status TEXT NOT NULL
        CHECK (last_resolution_status IN (
            'eligible','incomplete','ambiguous','conflict','failed','unresolved'
        )),
    last_evaluated_revision_id TEXT,
    last_diagnostics_json TEXT,

    PRIMARY KEY (source_id, cue_sheet_id),

    CHECK (first_seen_at <= last_seen_at),
    CHECK (
        (last_resolution_status='unresolved' AND last_evaluated_revision_id IS NULL)
        OR
        (last_resolution_status<>'unresolved' AND last_evaluated_revision_id IS NOT NULL)
    ),

    FOREIGN KEY (source_id)
        REFERENCES music_sources(source_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (cue_sheet_id)
        REFERENCES cue_sheets(cue_sheet_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (last_scan_id, source_id)
        REFERENCES source_scan_runs(scan_id, source_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (cue_sheet_id, last_evaluated_revision_id)
        REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)
        ON DELETE RESTRICT
        DEFERRABLE INITIALLY DEFERRED
);
```

last_resolution_status/last_evaluated_revision_id — summary последней попытки, не active pointer. cue_relative_path приходит из StorageFileEntry.relativePath; для Single File Source может быть NULL и используется exact sibling lookup. Presence не управляет active layout.

### 3.3. FILE declarations and Source resolution

```sql
CREATE TABLE cue_sheet_file_references (
    file_reference_id TEXT NOT NULL PRIMARY KEY,
    revision_id TEXT NOT NULL,
    file_ordinal INTEGER NOT NULL CHECK (file_ordinal >= 0),
    declared_file_name TEXT NOT NULL,
    file_type TEXT NOT NULL,

    UNIQUE (revision_id, file_ordinal),
    UNIQUE (revision_id, file_reference_id),

    FOREIGN KEY (revision_id)
        REFERENCES cue_sheet_revisions(revision_id)
        ON DELETE RESTRICT
);

CREATE TABLE cue_sheet_audio_files (
    membership_id TEXT NOT NULL PRIMARY KEY,
    source_id TEXT,
    cue_sheet_id TEXT NOT NULL,
    revision_id TEXT NOT NULL,
    audio_file_id TEXT NOT NULL,

    UNIQUE (source_id, cue_sheet_id, revision_id, audio_file_id),
    UNIQUE (membership_id, cue_sheet_id, revision_id, audio_file_id),

    FOREIGN KEY (cue_sheet_id, revision_id)
        REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (audio_file_id)
        REFERENCES audio_files(audio_file_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (source_id, cue_sheet_id)
        REFERENCES source_cue_sheets(source_id, cue_sheet_id)
        ON DELETE RESTRICT
);

CREATE UNIQUE INDEX cue_sheet_audio_files_embedded_uq
ON cue_sheet_audio_files(cue_sheet_id, revision_id, audio_file_id)
WHERE source_id IS NULL;

CREATE TABLE source_cue_sheet_file_resolutions (
    source_id TEXT NOT NULL,
    cue_sheet_id TEXT NOT NULL,
    revision_id TEXT NOT NULL,
    file_reference_id TEXT NOT NULL,
    resolution_status TEXT NOT NULL
        CHECK (resolution_status IN (
            'resolved','missing','outside_source','ambiguous','unsupported','failed'
        )),
    audio_file_id TEXT,
    location_id TEXT,
    checked_at INTEGER NOT NULL,
    diagnostics_json TEXT,

    PRIMARY KEY (source_id, cue_sheet_id, revision_id, file_reference_id),

    CHECK (
        (resolution_status='resolved'
            AND audio_file_id IS NOT NULL
            AND location_id IS NOT NULL)
        OR
        (resolution_status<>'resolved'
            AND audio_file_id IS NULL
            AND location_id IS NULL)
    ),

    FOREIGN KEY (source_id, cue_sheet_id)
        REFERENCES source_cue_sheets(source_id, cue_sheet_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (cue_sheet_id, revision_id)
        REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (revision_id, file_reference_id)
        REFERENCES cue_sheet_file_references(revision_id, file_reference_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (source_id, location_id)
        REFERENCES source_audio_files(source_id, location_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (location_id, audio_file_id)
        REFERENCES audio_file_locations(location_id, audio_file_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (source_id, cue_sheet_id, revision_id, audio_file_id)
        REFERENCES cue_sheet_audio_files(source_id, cue_sheet_id, revision_id, audio_file_id)
        DEFERRABLE INITIALLY DEFERRED
);
```

For external membership source_id is NOT NULL and each resolved FILE row must have a matching membership row at COMMIT. For embedded membership source_id is NULL; it is validated against cue_sheets.embedded_audio_file_id by trigger. The membership_id is UUID v4 created by Dart code.

```sql
CREATE INDEX source_cue_sheet_file_resolutions_revision_file_idx
ON source_cue_sheet_file_resolutions(cue_sheet_id, revision_id, file_reference_id, source_id);

CREATE INDEX source_cue_sheet_file_resolutions_audio_file_idx
ON source_cue_sheet_file_resolutions(audio_file_id, location_id)
WHERE resolution_status='resolved';

CREATE INDEX cue_sheet_audio_files_revision_idx
ON cue_sheet_audio_files(cue_sheet_id, revision_id, source_id);

CREATE INDEX source_cue_sheets_cue_presence_idx
ON source_cue_sheets(cue_sheet_id, presence_status);
```

### 3.4. Active mapping and TRACK entries

```sql
CREATE TABLE active_cue_sheet_audio_files (
    audio_file_id TEXT NOT NULL PRIMARY KEY,
    membership_id TEXT NOT NULL UNIQUE,
    cue_sheet_id TEXT NOT NULL,
    revision_id TEXT NOT NULL,

    FOREIGN KEY (membership_id, cue_sheet_id, revision_id, audio_file_id)
        REFERENCES cue_sheet_audio_files(
            membership_id, cue_sheet_id, revision_id, audio_file_id
        )
        ON DELETE RESTRICT,

    FOREIGN KEY (cue_sheet_id, revision_id)
        REFERENCES cue_sheets(cue_sheet_id, last_applied_revision_id)
        DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE cue_sheet_tracks (
    cue_sheet_track_id TEXT NOT NULL PRIMARY KEY,
    revision_id TEXT NOT NULL,
    file_reference_id TEXT,
    track_number INTEGER NOT NULL CHECK (track_number > 0),
    track_type TEXT NOT NULL,
    index00_value INTEGER,
    index01_value INTEGER NOT NULL CHECK (index01_value >= 0),
    index_positions_json TEXT NOT NULL,
    pregap_value INTEGER CHECK (pregap_value IS NULL OR pregap_value >= 0),
    postgap_value INTEGER CHECK (postgap_value IS NULL OR postgap_value >= 0),
    title TEXT,
    performer TEXT,
    songwriter TEXT,
    isrc TEXT,
    flags_json TEXT,
    rem_json TEXT,
    diagnostics_json TEXT,

    UNIQUE (revision_id, track_number),
    CHECK (index00_value IS NULL OR (index00_value >= 0 AND index00_value <= index01_value)),

    FOREIGN KEY (revision_id)
        REFERENCES cue_sheet_revisions(revision_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (revision_id, file_reference_id)
        REFERENCES cue_sheet_file_references(revision_id, file_reference_id)
        ON DELETE RESTRICT
);
```

active_cue_sheet_audio_files has one row per AudioFile; its membership_id selects the Source association for external CUE or the embedded AudioFile membership (source_id NULL). It is the global selected-layout source of truth. cue_sheets.last_applied_revision_id is only that source's last successfully applied revision and may remain set after another source supersedes its active mapping. A trigger verifies membership columns and last-applied revision. cue_sheet_tracks.file_reference_id is mandatory for external CUE and NULL for embedded CUESHEET.

## 4. Required trigger contracts

### 4.2. Source precedence / cross-source activation

Before changing active mappings, application orchestration validates every AudioFile claim:
- valid external CUE may replace selected embedded layout;
- invalid/incomplete external CUE leaves selected embedded layout unchanged;
- embedded CUESHEET never replaces selected external layout;
- another external cue_sheet_id cannot silently replace an already selected external layout; this is conflict until a future explicit replacement event;
- same cue_sheet_id revision replacement is allowed after full validation.

All affected mappings and segments change in one transaction. If one AudioFile conflicts, the entire multi-file activation rolls back. The `active_cue_sheet_audio_files.audio_file_id` primary key is the final SQL guard against two simultaneous layouts.



Конкретные CREATE TRIGGER definitions находятся в `SCHEMA_V6_SQL_TRIGGERS.sql`; этот документ и trigger file должны оставаться синхронизированными.

The following triggers are part of the schema, not optional application checks:

1. **Revision source time:** external CUE ↔ cd_frames; embedded CUESHEET ↔ samples.
2. **External/embedded membership:** external cue_sheet_audio_files rows require source_id and a source_cue_sheets association plus at least one resolved FILE row. Embedded rows require source_id NULL and audio_file_id equal to cue_sheets.embedded_audio_file_id.
3. **Source identity and FILE resolution:** source_cue_sheets and FILE declarations/resolutions are external-only; embedded CUESHEET has no Source association and no FILE declarations. Normalized CUE source identity (`normalized_source_locator`) is immutable. The raw platform locator (`source_locator`) may be refreshed when its normalized value remains unchanged; this updates the stored representation, not the CUE source identity. A change to the normalized locator requires a new CUE source identity. source_cue_sheet_file_resolutions is external-only. resolved rows require a location that belongs to the exact Source and AudioFile via the two composite FKs. A resolved AudioFile ID cannot be downgraded or changed; location_id may change only when the AudioFile ID remains identical and the new Location belongs to the same Source. Resolved evidence cannot be deleted.
4. **Immutable revision declarations:** cue_sheet_file_references and cue_sheet_tracks cannot be inserted, updated or deleted after a revision has been applied (including after it becomes superseded). A correction creates a new revision. cue_sheet_audio_files is Source-specific resolved membership, not parser snapshot content: it remains appendable for later Source evaluations, but existing membership rows cannot be updated/deleted.
5. **TRACK source kind:** external TRACK requires file_reference_id; embedded TRACK forbids it.
6. **Active membership:** active_cue_sheet_audio_files must match membership_id, cue_sheet_id, revision_id and audio_file_id exactly. A new active mapping cannot be inserted while its revision is selected by last_applied_revision_id, even after its segments have been deactivated. Mapping replacement must target a new immutable revision; deactivate the old layout, insert the complete new mapping set, then revalidate/switch the revision pointer atomically.
7. **Active pointer:** before changing cue_sheets.last_applied_revision_id:
   - revision belongs to cue_sheet and status is validated/active_with_errors/superseded; a superseded revision may be reselected as a layout, but its historical status is not reopened;
   - every pending CUE segment start_sample is rechecked against INDEX 01 using the AudioFile's current sample_rate, not merely the value present when the segment row was inserted;
   - at least one TRACK exists and all TRACK entries are AUDIO for v1;
   - external layout selects exactly one eligible Source association whose last_evaluated_revision_id is this revision;
   - every FILE directive resolves in that selected Source;
   - every other eligible Source association for the same revision has identical FILE→AudioFile IDs; different Location IDs are allowed, different AudioFile IDs are conflict;
   - active mapping exactly covers the selected association's distinct AudioFile membership (not memberships from incomplete/other Sources);
   - embedded layout maps exactly one membership to embedded_audio_file_id and has no Source association;
   - exactly one pending segment exists for each TRACK entry;
   - known total_samples implies exact EOF on the last segment; unknown EOF may be NULL only on the last segment.
8. **Segment source:** a CUE segment must map its cue_sheet_track FILE reference through the selected membership's Source resolution to the same audio_file_id; embedded segments must map to embedded_audio_file_id. An active CUE segment must belong to cue_sheets.last_applied_revision_id.
9. **Whole-file exclusivity:** an active whole-file segment cannot coexist with an active CUE mapping/segment for the same AudioFile.
10. **Intervals:** active segments on one AudioFile cannot overlap. Segment AudioFile/CUE identity/start/end boundaries are immutable after creation, except one-time completion of NULL final end_sample when total_samples becomes known. This exception is allowed only while the segment itself is active; inactive historical segments remain immutable. NULL end_sample is treated as positive infinity for overlap checking. CUE segment start_sample is non-null and non-negative; end_sample, when present, must be greater than start_sample and not exceed total_samples.
11. **Sample coordinates and EOF:** every AudioFile in an active CUE layout must have known positive sample_rate; changing an already-known sample_rate while active CUE segments exist requires layout revalidation. Activation also rechecks every pending segment's normalized INDEX 01 against the current sample_rate, covering technical changes made before any segment becomes active. If total_samples changes from NULL to known, only the final active external-CUE segment's end_sample is filled with that exact value; embedded CUESHEET final end remains its explicit lead_out_value. A known total_samples change that invalidates existing boundaries requires layout revalidation; it must not silently corrupt active segments.
12. **Metadata provenance:** CUE-origin Track metadata/artists/albums must reference a CUE segment of the same Track; CUE Track–Album membership must match cue_sheets.album_id. Album title and Album Artist CUE provenance must reference a revision whose cue_sheets.album_id matches that Album.
13. **Playback deletion behavior:** before deleting an AudioFile, clear playback_state.current_segment_id while preserving current_track_id/position; deleting a Track clears both IDs. Preferences, queue preferred segments and metadata provenance remain RESTRICT references as appropriate.

### 4.1. Activation transaction order

1. Store immutable revision and FILE declarations.
2. Store per-Source resolution rows; create source-scoped membership only for resolved AudioFiles.
3. Choose an eligible Source association; compare overlapping resolved FILE evidence from all Source associations evaluated for this revision, including incomplete ones.
4. Preflight current active mapping for every claimed AudioFile: same cue_sheet replacement is allowed; valid external may replace embedded; embedded cannot replace external; a different external cue_sheet is conflict. If any conflict exists, abort before mutation. Otherwise deactivate only the permitted old segments and remove their active mapping rows (same cue_sheet or superseded embedded source); deactivate whole-file segments for newly claimed AudioFiles. These changes remain inside one transaction.
5. Insert new active mapping rows using membership_id.
6. Insert one pending segment (is_active=0) per TRACK entry.
7. If targetRevision differs from the currently selected revision, execute UPDATE cue_sheets SET last_applied_revision_id = targetRevision. This pointer change invokes the activation trigger, which validates mapping completeness and pending segment coverage, including re-selection of a previously applied but now non-selected revision. If targetRevision is already selected, treat the operation as an idempotent no-op: do not replace its mapping or recreate its segments.
8. Activate the new segments (is_active=1). Interval/source triggers validate each row.
9. Update revision statuses (new active, old superseded), run PRAGMA foreign_key_check and integrity assertions, then COMMIT.

Any failure rolls back the entire transaction and preserves the previous last-known-good layout.

## 5. Migration and acceptance tests

The migration fixture must preserve all v5 IDs and rows. For every v5 audio_files row with track_id NOT NULL, create exactly one whole-file segment and use its ID to translate metadata/artist/album/preference/playback/queue source references. New CUE tables start empty; no parsing occurs during migration.

Required SQLite tests:
- foreign_keys pragma is ON; foreign_key_check returns no rows; integrity_check returns ok;
- valid external single-file and multi-file CUE activation;
- valid external CUE atomically replaces selected embedded layout;
- invalid/incomplete external CUE leaves selected embedded layout unchanged;
- embedded CUESHEET cannot replace selected external layout;
- different external cue_sheet_id claiming an AudioFile already selected by another external source is conflict;
- one Folder Source eligible + one Single File Source incomplete;
- multiple eligible Sources with same AudioFile IDs but different location_ids;
- one eligible + one incomplete Source with matching partial AudioFile mappings → activation allowed;
- one eligible + one incomplete Source with a conflicting resolved AudioFile ID → activation abort/rollback;
- multiple eligible Sources with different AudioFile IDs → activation abort/rollback;
- resolved FILE row cannot be downgraded, remapped to another AudioFile or deleted;
- active or superseded CUE revision cannot receive new FILE/TRACK declarations;
- active CUE layout cannot be extended by inserting another active AudioFile mapping;
- unsupported-encoding revision cannot be promoted to validated by changing status;
- source/location mismatch rejected;
- embedded CUESHEET membership works with source_id NULL and no synthetic FILE reference;
- external TRACK without FILE reference and embedded TRACK with FILE reference rejected;
- missing/ambiguous FILE blocks activation;
- active mapping missing/extra membership rejected;
- missing pending segment or segment mapped to wrong AudioFile rejected;
- non-AUDIO/data track rejected for v1;
- whole-file/CUE coexistence and overlapping intervals rejected;
- exact EOF and unknown-EOF last-segment rules;
- failure during multi-file activation rolls back pointer, mappings and segment activation;
- deleting AudioFile preserves Track but clears current playback segment; provenance/preference/queue references retain their documented RESTRICT behavior.

## 6. Implementation boundary

The SQL design protects relational consistency. It does not replace:
- Storage locator normalization, exact sibling lookup or platform access;
- SourceManagement eligibility and source-boundary checks;
- pure Dart CUE parsing and sample conversion;
- deterministic Track matching;
- App Core playback resolution;
- Scanner coverage/reconciliation policy.

Those decisions stay in their respective modules. Playback Core remains independent of Database, CUE and Media Library.


## 7. Drift migration execution model

Schema v5 → v6 rebuilds tables that contain direct Track–AudioFile foreign keys. Migration must not disable foreign keys inside an active transaction. Drift's official migration guidance requires PRAGMA foreign_keys to be disabled before the transaction, then the coordinated rebuild/data transfer runs in a transaction, followed by foreign_key_check and re-enabling foreign keys. See Drift Migrator API and step-by-step migration guidance.

Target flow for AppDatabase.onUpgrade (from == 5, to == 6):

1. Execute PRAGMA foreign_keys = OFF before starting the migration transaction.
2. In one transaction, create a temporary migration map for every v5 (track_id,audio_file_id) pair. Generate segment UUID v4 values in Dart; do not generate UUIDs in SQLite.
3. Create one whole-file segment per pair, with NULL boundaries and cue_sheet_track_id.
4. Rebuild all tables that reference audio_files.track_id or the composite (audio_file_id,track_id) key, translating source_audio_file_id and AudioFile preferences/playback/queue references through the migration map.
5. Rebuild audio_files without track_id, preserving every physical field and ID; add total_samples as NULL. Add audio_file_locations.display_name as NULL.
6. Rebuild albums/album_artists with origin legacy. Create the eight other CUE tables empty; no parser or scanner is invoked.
7. Verify every non-null v5 pair and every non-null dependent reference has exactly one migration-map row. Any missing pair aborts the transaction.
8. Drop the temporary migration map; run PRAGMA foreign_key_check and PRAGMA integrity_check inside the transaction. Any violation throws and rolls back all changes.
9. Commit; re-enable PRAGMA foreign_keys = ON in a finally-safe path. beforeOpen continues to enforce foreign_keys=ON for every normal connection.

Use Drift TableMigration/Migrator APIs for compatible table rebuilds where they can express the row transformation. The generated segment UUID mapping and pair-based reference translation require explicit migration code or a temporary map; do not approximate with a title/path match. The exact sequence must be validated against a complete v5 fixture using Drift's SchemaVerifier/migration test workflow before this code is accepted.


## 14. Local SQLite validation tool

The complete target DDL and integrity triggers are executable review artifacts. Validate them before implementing Drift v6:

Run from the `app` directory:

```powershell
dart run tool/schema_v6_sqlite_validation.dart
```

The tool loads the target schema and trigger scripts into an in-memory SQLite database, verifies the 34-table target, checks key v5-to-v6 relationship changes, exercises external CUE activation and embedded FLAC lead-out semantics, tests composite Track/Segment references, and runs `PRAGMA foreign_key_check` plus `PRAGMA integrity_check`. It does not open or modify the user's application database and does not perform the v5-to-v6 migration.


## 8. Дополнительные deletion invariants

Trigger set дополнительно запрещает:
- DELETE из `active_cue_sheet_audio_files`, пока на AudioFile остаётся хотя бы один active segment;
- DELETE активного CUE segment до его деактивации;
- DELETE Track, пока у него есть active CUE segment.

Это обеспечивает, что штатная layout replacement сначала деактивирует прежние segments и только затем удаляет прежние mapping rows. Прямые SQL попытки этих трёх удалений должны завершаться ABORT; соответствующие проверки включены в `schema_v6_sqlite_validation.dart`. Whole-file Track deletion сохраняет прежнюю playback cleanup semantics.


The trigger set now contains 57 triggers. In addition to the contracts above, it prevents direct deletion of an active mapping while active segments remain, direct deletion of an active CUE segment, and direct deletion of a Track with an active CUE segment. It also prevents post-activation FILE/TRACK declaration inserts, extension of an active layout through a new mapping insert, unsupported-encoding status promotion, and reopening an applied/superseded revision by changing its status. Revision diagnostics remain updateable; the immutable source snapshot excludes diagnostics_json. These guards preserve active-layout consistency; the normal replacement transaction deactivates old segments before removing old mappings.


An active mapping row is immutable. A mapping change must use the documented transaction: deactivate old segments, remove the old mapping, insert the complete replacement mapping, validate/switch the revision pointer, then activate the new segments. Direct UPDATE is rejected by SQLite so that changing membership cannot bypass eligibility and active-layout coverage validation.


## 9. Executable SQL acceptance suite

In addition to the DDL smoke check, run the focused trigger acceptance suite from `app`:

```powershell
dart run tool/schema_v6_sql_acceptance.dart
```

This uses a fresh in-memory SQLite database and tests immutable source evidence, technical metadata revalidation, interval overlap/EOF bounds, incomplete multi-file activation, and transaction rollback preserving the previous active layout. The suite must pass before treating these tested invariants as verified. It is not the populated v5 migration fixture.
