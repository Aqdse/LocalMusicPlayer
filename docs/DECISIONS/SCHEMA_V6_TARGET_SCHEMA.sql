-- LocalMusicPlayer Schema v6 target DDL (review candidate).
-- This is the complete 34-table target schema, not the v5->v6 migration.
-- v5 tables unchanged are retained verbatim; changed tables are rebuilt.
-- Integrity triggers are defined separately in SCHEMA_V6_SQL_TRIGGERS.sql.
﻿
-- ============================================================
-- LOCAL MUSIC PLAYER
-- SQLite schema, version 2
-- Parts 1-4: Sources, media, catalog, playlists and user tags
-- ============================================================


-- ============================================================
-- 1. MUSIC SOURCES
-- ============================================================

CREATE TABLE music_sources (
    source_id TEXT NOT NULL PRIMARY KEY,
    source_uri TEXT NOT NULL,
    normalized_source_uri TEXT NOT NULL,
    display_name TEXT NOT NULL,

    source_type TEXT NOT NULL
        CHECK (source_type IN ('folder', 'single_file')),

    access_status TEXT NOT NULL
        CHECK (
            access_status IN (
                'available',
                'unavailable',
                'permission_denied'
            )
        ),

    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK (is_enabled IN (0, 1)),

    platform_access_data_json TEXT,
    added_at INTEGER NOT NULL,
    deleted_at INTEGER
);

CREATE UNIQUE INDEX music_sources_active_uri_uq
ON music_sources(normalized_source_uri)
WHERE deleted_at IS NULL;


-- ============================================================
-- 2. SOURCE SCAN RUNS
-- ============================================================

CREATE TABLE source_scan_runs (
    scan_id TEXT NOT NULL PRIMARY KEY,
    source_id TEXT NOT NULL,

    scan_type TEXT NOT NULL
        CHECK (scan_type IN ('light', 'incremental', 'full')),

    status TEXT NOT NULL
        CHECK (
            status IN (
                'queued',
                'running',
                'paused',
                'completed',
                'failed',
                'cancelled'
            )
        ),

    started_at INTEGER,
    updated_at INTEGER NOT NULL,
    finished_at INTEGER,

    files_discovered INTEGER NOT NULL DEFAULT 0
        CHECK (files_discovered >= 0),

    files_new INTEGER NOT NULL DEFAULT 0
        CHECK (files_new >= 0),

    files_changed INTEGER NOT NULL DEFAULT 0
        CHECK (files_changed >= 0),

    error_count INTEGER NOT NULL DEFAULT 0
        CHECK (error_count >= 0),

    UNIQUE (scan_id, source_id),

    FOREIGN KEY (source_id)
        REFERENCES music_sources(source_id)
        ON DELETE RESTRICT
);

CREATE INDEX source_scan_runs_source_started_idx
ON source_scan_runs(source_id, started_at);


-- ============================================================
-- 3. SOURCE SCAN STATE
-- ============================================================

CREATE TABLE source_scan_state (
    source_id TEXT NOT NULL PRIMARY KEY,

    last_light_check_at INTEGER,
    last_successful_scan_at INTEGER,
    last_full_scan_at INTEGER,
    last_scan_id TEXT,
    resume_checkpoint TEXT,

    FOREIGN KEY (source_id)
        REFERENCES music_sources(source_id)
        ON DELETE CASCADE,

    FOREIGN KEY (last_scan_id, source_id)
        REFERENCES source_scan_runs(scan_id, source_id)
        ON DELETE RESTRICT
);


-- ============================================================
-- 4. TRACKS
-- ============================================================

CREATE TABLE tracks (
    track_id TEXT NOT NULL PRIMARY KEY,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,

    record_status TEXT NOT NULL DEFAULT 'active'
        CHECK (
            record_status IN ('active', 'merged', 'archived')
        )
);


-- ============================================================
-- 5. AUDIO FILES
-- ============================================================

CREATE TABLE audio_files (
    audio_file_id TEXT NOT NULL PRIMARY KEY,

    file_size INTEGER
        CHECK (file_size IS NULL OR file_size >= 0),

    modified_at INTEGER,
    format TEXT,
    codec TEXT,

    duration_ms INTEGER
        CHECK (duration_ms IS NULL OR duration_ms >= 0),

    bitrate INTEGER
        CHECK (bitrate IS NULL OR bitrate > 0),

    sample_rate INTEGER
        CHECK (sample_rate IS NULL OR sample_rate > 0),

    total_samples INTEGER
        CHECK (total_samples IS NULL OR total_samples >= 0),

    channels INTEGER
        CHECK (channels IS NULL OR channels > 0),

    bit_depth INTEGER
        CHECK (bit_depth IS NULL OR bit_depth > 0),

    fingerprint_value TEXT,
    fingerprint_algorithm TEXT,
    fingerprint_version TEXT,
    fingerprinted_at INTEGER,

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,

    CHECK (
        (
            fingerprint_value IS NULL
            AND fingerprint_algorithm IS NULL
            AND fingerprint_version IS NULL
            AND fingerprinted_at IS NULL
        )
        OR
        (
            fingerprint_value IS NOT NULL
            AND fingerprint_algorithm IS NOT NULL
            AND fingerprint_version IS NOT NULL
            AND fingerprinted_at IS NOT NULL
        )
    )
);

CREATE INDEX audio_files_fingerprint_idx
ON audio_files(
    fingerprint_algorithm,
    fingerprint_version,
    fingerprint_value
);


-- ============================================================
-- 6. AUDIO FILE LOCATIONS
-- ============================================================

CREATE TABLE audio_file_locations (
    location_id TEXT NOT NULL PRIMARY KEY,
    audio_file_id TEXT NOT NULL,

    location_uri TEXT NOT NULL,
    normalized_uri TEXT NOT NULL,
    display_name TEXT CHECK (display_name IS NULL OR length(trim(display_name))>0),

    is_current INTEGER NOT NULL
        CHECK (is_current IN (0, 1)),

    valid_from INTEGER NOT NULL,
    valid_to INTEGER,

    UNIQUE (location_id, audio_file_id),

    CHECK (
        (
            is_current = 1
            AND valid_to IS NULL
        )
        OR
        (
            is_current = 0
            AND valid_to IS NOT NULL
        )
    ),

    CHECK (
        valid_to IS NULL
        OR valid_from <= valid_to
    ),

    FOREIGN KEY (audio_file_id)
        REFERENCES audio_files(audio_file_id)
        ON DELETE CASCADE
);

CREATE UNIQUE INDEX audio_file_locations_current_uri_uq
ON audio_file_locations(normalized_uri)
WHERE is_current = 1;

CREATE UNIQUE INDEX audio_file_locations_one_current_per_file_uq
ON audio_file_locations(audio_file_id)
WHERE is_current = 1;

CREATE INDEX audio_file_locations_file_current_idx
ON audio_file_locations(audio_file_id, is_current);


-- ============================================================
-- 7. SOURCE AUDIO FILES
-- ============================================================

CREATE TABLE source_audio_files (
    source_id TEXT NOT NULL,
    audio_file_id TEXT NOT NULL,
    location_id TEXT NOT NULL,

    relative_path TEXT,

    first_seen_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL,
    last_scan_id TEXT,

    presence_status TEXT NOT NULL
        CHECK (
            presence_status IN ('present', 'not_seen', 'unknown')
        ),

    PRIMARY KEY (source_id, location_id),

    CHECK (first_seen_at <= last_seen_at),

    FOREIGN KEY (source_id)
        REFERENCES music_sources(source_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (location_id, audio_file_id)
        REFERENCES audio_file_locations(location_id, audio_file_id)
        ON DELETE CASCADE,

    FOREIGN KEY (last_scan_id, source_id)
        REFERENCES source_scan_runs(scan_id, source_id)
        ON DELETE RESTRICT
);

CREATE INDEX source_audio_files_audio_file_idx
ON source_audio_files(audio_file_id);

CREATE INDEX source_audio_files_location_idx
ON source_audio_files(location_id);

CREATE INDEX source_audio_files_source_presence_idx
ON source_audio_files(source_id, presence_status);


-- ============================================================
-- 8. ARTWORK ASSETS
-- ============================================================

CREATE TABLE artwork_assets (
    artwork_asset_id TEXT NOT NULL PRIMARY KEY,
    storage_path TEXT NOT NULL UNIQUE,
    mime_type TEXT NOT NULL,

    file_size INTEGER
        CHECK (file_size IS NULL OR file_size >= 0),

    width INTEGER
        CHECK (width IS NULL OR width > 0),

    height INTEGER
        CHECK (height IS NULL OR height > 0),

    content_hash TEXT,
    created_at INTEGER NOT NULL
);

CREATE INDEX artwork_assets_content_hash_idx
ON artwork_assets(content_hash);


-- ============================================================
-- 9. AUDIO FILE METADATA
-- ============================================================

CREATE TABLE audio_file_metadata (
    audio_file_id TEXT NOT NULL PRIMARY KEY,

    title TEXT,
    artist TEXT,
    album TEXT,

    track_number INTEGER
        CHECK (track_number IS NULL OR track_number > 0),

    track_total INTEGER
        CHECK (track_total IS NULL OR track_total > 0),

    year INTEGER
        CHECK (year IS NULL OR year > 0),

    artwork_asset_id TEXT,

    cover_mime_type TEXT,
    cover_type TEXT,
    extra_metadata_json TEXT,

    read_at INTEGER NOT NULL,

    FOREIGN KEY (audio_file_id)
        REFERENCES audio_files(audio_file_id)
        ON DELETE CASCADE,

    FOREIGN KEY (artwork_asset_id)
        REFERENCES artwork_assets(artwork_asset_id)
        ON DELETE RESTRICT
);

CREATE INDEX audio_file_metadata_artwork_idx
ON audio_file_metadata(artwork_asset_id);


-- ============================================================
-- 10. TRACK METADATA
-- ============================================================

CREATE TABLE track_metadata (
    track_id TEXT NOT NULL PRIMARY KEY,

    title TEXT,
    title_origin TEXT,
    title_source_segment_id TEXT,

    year INTEGER
        CHECK (year IS NULL OR year > 0),
    year_origin TEXT,
    year_source_segment_id TEXT,

    genre TEXT,
    genre_origin TEXT,
    genre_source_segment_id TEXT,

    comment TEXT,
    comment_origin TEXT,
    comment_source_segment_id TEXT,

    artwork_asset_id TEXT,
    artwork_origin TEXT,
    artwork_source_segment_id TEXT,

    updated_at INTEGER NOT NULL,

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,

    FOREIGN KEY (artwork_asset_id)
        REFERENCES artwork_assets(artwork_asset_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (title_source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (year_source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (genre_source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (comment_source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (artwork_source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT,

    CHECK (
        (title IS NULL AND title_origin IS NULL AND title_source_segment_id IS NULL)
        OR (title IS NOT NULL AND title_origin='user' AND title_source_segment_id IS NULL)
        OR (title IS NOT NULL AND title_origin IN ('embedded','cue') AND title_source_segment_id IS NOT NULL)
    ),

    CHECK (
        (year IS NULL AND year_origin IS NULL AND year_source_segment_id IS NULL)
        OR (year IS NOT NULL AND year_origin='user' AND year_source_segment_id IS NULL)
        OR (year IS NOT NULL AND year_origin IN ('embedded','cue') AND year_source_segment_id IS NOT NULL)
    ),

    CHECK (
        (genre IS NULL AND genre_origin IS NULL AND genre_source_segment_id IS NULL)
        OR (genre IS NOT NULL AND genre_origin='user' AND genre_source_segment_id IS NULL)
        OR (genre IS NOT NULL AND genre_origin IN ('embedded','cue') AND genre_source_segment_id IS NOT NULL)
    ),

    CHECK (
        (comment IS NULL AND comment_origin IS NULL AND comment_source_segment_id IS NULL)
        OR (comment IS NOT NULL AND comment_origin='user' AND comment_source_segment_id IS NULL)
        OR (comment IS NOT NULL AND comment_origin IN ('embedded','cue') AND comment_source_segment_id IS NOT NULL)
    ),

    CHECK (
        (artwork_asset_id IS NULL AND artwork_origin IS NULL AND artwork_source_segment_id IS NULL)
        OR (artwork_asset_id IS NOT NULL AND artwork_origin='user' AND artwork_source_segment_id IS NULL)
        OR (artwork_asset_id IS NOT NULL AND artwork_origin='embedded' AND artwork_source_segment_id IS NOT NULL)
    )
);

CREATE INDEX track_metadata_title_idx
ON track_metadata(title);

CREATE INDEX track_metadata_artwork_idx
ON track_metadata(artwork_asset_id);


-- ============================================================
-- 11. ARTISTS
-- ============================================================

CREATE TABLE artists (
    artist_id TEXT NOT NULL PRIMARY KEY,

    name TEXT NOT NULL,
    normalized_name TEXT NOT NULL,

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

CREATE INDEX artists_normalized_name_idx
ON artists(normalized_name);


-- ============================================================
-- 12. ALBUMS
-- ============================================================

CREATE TABLE albums (
    album_id TEXT NOT NULL PRIMARY KEY,

    title TEXT NOT NULL,
    normalized_title TEXT NOT NULL,
    title_origin TEXT NOT NULL
        CHECK (title_origin IN ('user','cue','legacy')),
    title_source_cue_revision_id TEXT,

    release_year INTEGER
        CHECK (release_year IS NULL OR release_year > 0),

    release_date TEXT,
    album_type TEXT,
    edition TEXT,
    label TEXT,
    catalog_number TEXT,

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,

    CHECK (
        (title_origin='cue' AND title_source_cue_revision_id IS NOT NULL)
        OR
        (title_origin IN ('user','legacy') AND title_source_cue_revision_id IS NULL)
    ),

    FOREIGN KEY (title_source_cue_revision_id)
        REFERENCES cue_sheet_revisions(revision_id)
        ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED
);

CREATE INDEX albums_normalized_title_idx
ON albums(normalized_title);


-- ============================================================
-- 13. TRACK ARTISTS
-- ============================================================

CREATE TABLE track_artists (
    track_id TEXT NOT NULL,
    artist_id TEXT NOT NULL,

    role TEXT NOT NULL,
    position INTEGER NOT NULL DEFAULT 0
        CHECK (position >= 0),

    origin TEXT NOT NULL
        CHECK (origin IN ('embedded','user','cue')),

    source_segment_id TEXT,

    PRIMARY KEY (track_id, artist_id, role),

    CHECK (
        (origin='user' AND source_segment_id IS NULL)
        OR (origin IN ('embedded','cue') AND source_segment_id IS NOT NULL)
    ),

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,

    FOREIGN KEY (artist_id)
        REFERENCES artists(artist_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT
);

CREATE INDEX track_artists_artist_idx
ON track_artists(artist_id);

CREATE INDEX track_artists_track_position_idx
ON track_artists(track_id, position);


-- ============================================================
-- 14. TRACK ALBUMS
-- ============================================================

CREATE TABLE track_albums (
    track_album_id TEXT NOT NULL PRIMARY KEY,

    track_id TEXT NOT NULL,
    album_id TEXT NOT NULL,

    disc_number INTEGER
        CHECK (disc_number IS NULL OR disc_number > 0),

    track_number INTEGER
        CHECK (track_number IS NULL OR track_number > 0),

    origin TEXT NOT NULL
        CHECK (origin IN ('embedded','user','cue')),

    source_segment_id TEXT,

    CHECK (
        (origin='user' AND source_segment_id IS NULL)
        OR (origin IN ('embedded','cue') AND source_segment_id IS NOT NULL)
    ),

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,

    FOREIGN KEY (album_id)
        REFERENCES albums(album_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (source_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT
);

CREATE UNIQUE INDEX track_albums_position_uq
ON track_albums(album_id, disc_number, track_number)
WHERE disc_number IS NOT NULL
  AND track_number IS NOT NULL;

CREATE INDEX track_albums_track_idx
ON track_albums(track_id);

CREATE INDEX track_albums_album_idx
ON track_albums(album_id);


-- ============================================================
-- 15. ALBUM ARTISTS
-- ============================================================

CREATE TABLE album_artists (
    album_id TEXT NOT NULL,
    artist_id TEXT NOT NULL,

    role TEXT NOT NULL,
    position INTEGER NOT NULL DEFAULT 0
        CHECK (position >= 0),

    origin TEXT NOT NULL
        CHECK (origin IN ('user','cue','legacy')),
    source_cue_revision_id TEXT,

    PRIMARY KEY (album_id, artist_id, role),

    CHECK (
        (origin='cue' AND source_cue_revision_id IS NOT NULL)
        OR
        (origin IN ('user','legacy') AND source_cue_revision_id IS NULL)
    ),

    FOREIGN KEY (album_id)
        REFERENCES albums(album_id)
        ON DELETE CASCADE,

    FOREIGN KEY (artist_id)
        REFERENCES artists(artist_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (source_cue_revision_id)
        REFERENCES cue_sheet_revisions(revision_id)
        ON DELETE RESTRICT
);

CREATE INDEX album_artists_artist_idx
ON album_artists(artist_id);

CREATE INDEX album_artists_album_position_idx
ON album_artists(album_id, position);


-- ============================================================
-- 16. PLAYLISTS
-- ============================================================

CREATE TABLE playlists (
    playlist_id TEXT NOT NULL PRIMARY KEY,

    name TEXT NOT NULL,
    description TEXT,

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,

    is_deleted INTEGER NOT NULL DEFAULT 0
        CHECK (is_deleted IN (0, 1)),

    deleted_at INTEGER,

    CHECK (
        (is_deleted = 0 AND deleted_at IS NULL)
        OR
        (is_deleted = 1 AND deleted_at IS NOT NULL)
    )
);

CREATE INDEX playlists_active_updated_idx
ON playlists(is_deleted, updated_at);


-- ============================================================
-- 17. PLAYLIST ITEMS
-- Duplicate Tracks are allowed in the same Playlist.
-- Position is unique within a Playlist.
-- ============================================================

CREATE TABLE playlist_items (
    playlist_item_id TEXT NOT NULL PRIMARY KEY,

    playlist_id TEXT NOT NULL,
    track_id TEXT NOT NULL,

    position INTEGER NOT NULL
        CHECK (position >= 0),

    added_at INTEGER NOT NULL,

    FOREIGN KEY (playlist_id)
        REFERENCES playlists(playlist_id)
        ON DELETE CASCADE,

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE RESTRICT
);

CREATE UNIQUE INDEX playlist_items_position_uq
ON playlist_items(playlist_id, position);

CREATE INDEX playlist_items_track_idx
ON playlist_items(track_id);

-- ============================================================
-- 18. TAGS
-- User-defined tags.
-- ============================================================

CREATE TABLE tags (
    tag_id TEXT NOT NULL PRIMARY KEY,

    name TEXT NOT NULL,
    normalized_name TEXT NOT NULL,

    color TEXT,

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

CREATE UNIQUE INDEX tags_normalized_name_uq
ON tags(normalized_name);


-- ============================================================
-- 19. TRACK TAGS
-- A Track can have multiple Tags.
-- ============================================================

CREATE TABLE track_tags (
    track_id TEXT NOT NULL,
    tag_id TEXT NOT NULL,

    assigned_at INTEGER NOT NULL,

    PRIMARY KEY (track_id, tag_id),

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,

    FOREIGN KEY (tag_id)
        REFERENCES tags(tag_id)
        ON DELETE CASCADE
);

CREATE INDEX track_tags_tag_idx
ON track_tags(tag_id);

-- ============================================================
-- 20. TRACK SEGMENT PREFERENCES
-- Preferred playable segment for a Track.
-- ============================================================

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




-- ============================================================
-- 21. AUDIO FILE USAGE STATS
-- Aggregate usage statistics only.
-- No individual listening history.
-- ============================================================

CREATE TABLE audio_file_usage_stats (
    audio_file_id TEXT NOT NULL PRIMARY KEY,

    play_count INTEGER NOT NULL DEFAULT 0
        CHECK (play_count >= 0),

    total_played_ms INTEGER NOT NULL DEFAULT 0
        CHECK (total_played_ms >= 0),

    last_used_at INTEGER,
    updated_at INTEGER NOT NULL,

    FOREIGN KEY (audio_file_id)
        REFERENCES audio_files(audio_file_id)
        ON DELETE CASCADE
);


-- ============================================================
-- 22. SETTINGS
-- Application settings stored as JSON values.
-- ============================================================

CREATE TABLE settings (
    "key" TEXT NOT NULL PRIMARY KEY,
    value_json TEXT NOT NULL,
    updated_at INTEGER NOT NULL
);


-- ============================================================
-- 23. PLAYBACK STATE
-- Single persistent playback state.
-- ============================================================

CREATE TABLE playback_state (
    state_id INTEGER NOT NULL PRIMARY KEY
        CHECK (state_id = 1),

    current_track_id TEXT,
    current_segment_id TEXT,

    position_ms INTEGER NOT NULL DEFAULT 0
        CHECK (position_ms >= 0),

    volume REAL NOT NULL DEFAULT 1.0
        CHECK (volume >= 0.0 AND volume <= 1.0),

    repeat_mode TEXT NOT NULL DEFAULT 'off'
        CHECK (repeat_mode IN ('off', 'one', 'all')),

    shuffle_enabled INTEGER NOT NULL DEFAULT 0
        CHECK (shuffle_enabled IN (0, 1)),

    was_playing INTEGER NOT NULL DEFAULT 0
        CHECK (was_playing IN (0, 1)),

    updated_at INTEGER NOT NULL,

    CHECK (
        current_segment_id IS NULL
        OR current_track_id IS NOT NULL
    ),

    FOREIGN KEY (current_track_id)
        REFERENCES tracks(track_id)
        ON DELETE SET NULL,

    FOREIGN KEY (current_segment_id, current_track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT
);


-- ============================================================
-- 24. PLAYBACK QUEUE ITEMS
-- Queue entries are independent.
-- Duplicate Tracks are allowed.
-- ============================================================

CREATE TABLE playback_queue_items (
    queue_item_id TEXT NOT NULL PRIMARY KEY,

    track_id TEXT NOT NULL,
    preferred_segment_id TEXT,

    position INTEGER NOT NULL
        CHECK (position >= 0),

    added_at INTEGER NOT NULL,

    FOREIGN KEY (track_id)
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,

    FOREIGN KEY (preferred_segment_id, track_id)
        REFERENCES track_audio_file_segments(segment_id, track_id)
        ON DELETE RESTRICT
);

CREATE UNIQUE INDEX playback_queue_items_position_uq
ON playback_queue_items(position);

CREATE INDEX playback_queue_items_track_idx
ON playback_queue_items(track_id);


-- ============================================================
-- 25. TRACK REDIRECTS
-- Persistent redirects after Track merging.
-- Cycle detection is enforced by application logic.
-- ============================================================

CREATE TABLE track_redirects (
    old_track_id TEXT NOT NULL PRIMARY KEY,
    canonical_track_id TEXT NOT NULL,

    merged_at INTEGER NOT NULL,
    reason TEXT,

    CHECK (old_track_id <> canonical_track_id),

    FOREIGN KEY (old_track_id)
        REFERENCES tracks(track_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (canonical_track_id)
        REFERENCES tracks(track_id)
        ON DELETE RESTRICT
);

CREATE INDEX track_redirects_canonical_idx
ON track_redirects(canonical_track_id);



-- ============================================================
-- SCHEMA v6: Track / AudioFile segments and CUE source model
-- ============================================================

CREATE TABLE track_audio_file_segments (
    segment_id TEXT NOT NULL PRIMARY KEY,
    track_id TEXT NOT NULL,
    audio_file_id TEXT NOT NULL,
    cue_sheet_track_id TEXT UNIQUE,
    start_sample INTEGER,
    end_sample INTEGER,
    is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0,1)),
    created_at INTEGER NOT NULL,

    UNIQUE (segment_id, track_id),

    CHECK (
      (cue_sheet_track_id IS NULL AND start_sample IS NULL AND end_sample IS NULL)
      OR
      (cue_sheet_track_id IS NOT NULL
       AND start_sample IS NOT NULL AND start_sample>=0
       AND (end_sample IS NULL OR end_sample>start_sample))
    ),

    FOREIGN KEY (track_id) REFERENCES tracks(track_id) ON DELETE CASCADE,
    FOREIGN KEY (audio_file_id) REFERENCES audio_files(audio_file_id) ON DELETE CASCADE,
    FOREIGN KEY (cue_sheet_track_id) REFERENCES cue_sheet_tracks(cue_sheet_track_id) ON DELETE RESTRICT
);

CREATE TABLE cue_sheets (
    cue_sheet_id TEXT NOT NULL PRIMARY KEY,
    album_id TEXT,
    source_kind TEXT NOT NULL CHECK (source_kind IN ('external','embedded')),
    source_locator TEXT,
    normalized_source_locator TEXT,
    embedded_audio_file_id TEXT,
    last_applied_revision_id TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,

    UNIQUE (cue_sheet_id,last_applied_revision_id),

    CHECK (
      (source_kind='external' AND source_locator IS NOT NULL
       AND normalized_source_locator IS NOT NULL AND embedded_audio_file_id IS NULL)
      OR
      (source_kind='embedded' AND source_locator IS NULL
       AND normalized_source_locator IS NULL AND embedded_audio_file_id IS NOT NULL)
    ),

    FOREIGN KEY (album_id) REFERENCES albums(album_id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (embedded_audio_file_id) REFERENCES audio_files(audio_file_id) ON DELETE RESTRICT,
    FOREIGN KEY (cue_sheet_id,last_applied_revision_id)
      REFERENCES cue_sheet_revisions(cue_sheet_id,revision_id)
      DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE cue_sheet_revisions (
    revision_id TEXT NOT NULL PRIMARY KEY,
    cue_sheet_id TEXT NOT NULL,
    content_hash TEXT NOT NULL,
    parser_version TEXT NOT NULL CHECK (length(trim(parser_version))>0),
    status TEXT NOT NULL CHECK (status IN (
      'validated','active','active_with_errors','conflict','invalid','unsupported','superseded'
    )),
    diagnostics_json TEXT NOT NULL,
    parsed_at INTEGER NOT NULL,
    raw_content BLOB NOT NULL,
    source_time_unit TEXT NOT NULL CHECK (source_time_unit IN ('cd_frames','samples')),
    source_encoding TEXT,
    lead_out_value INTEGER,
    album_metadata_json TEXT,

    CHECK (
      (source_time_unit='cd_frames'
       AND source_encoding IS NOT NULL
       AND source_encoding IN ('utf8','utf8_bom','unsupported','windows_1251','utf16le_bom','utf16be_bom')
       AND lead_out_value IS NULL)
      OR
      (source_time_unit='samples'
       AND source_encoding IS NULL
       AND lead_out_value IS NOT NULL
       AND lead_out_value>=0)
    ),
    CHECK (length(content_hash)=64 AND content_hash NOT GLOB '*[^0-9a-f]*'),

    UNIQUE (cue_sheet_id,revision_id),
    UNIQUE (cue_sheet_id,content_hash,parser_version),

    FOREIGN KEY (cue_sheet_id) REFERENCES cue_sheets(cue_sheet_id) ON DELETE RESTRICT
);

CREATE TABLE source_cue_sheets (
    source_id TEXT NOT NULL,
    cue_sheet_id TEXT NOT NULL,
    cue_relative_path TEXT,
    first_seen_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL,
    last_scan_id TEXT,
    presence_status TEXT NOT NULL CHECK (presence_status IN ('present','not_seen','unknown')),
    last_resolution_status TEXT NOT NULL CHECK (last_resolution_status IN (
      'eligible','incomplete','ambiguous','conflict','failed','unresolved'
    )),
    last_evaluated_revision_id TEXT,
    last_diagnostics_json TEXT,

    PRIMARY KEY (source_id,cue_sheet_id),
    CHECK (first_seen_at<=last_seen_at),
    CHECK (
      (last_resolution_status='unresolved' AND last_evaluated_revision_id IS NULL)
      OR
      (last_resolution_status<>'unresolved' AND last_evaluated_revision_id IS NOT NULL)
    ),

    FOREIGN KEY (source_id) REFERENCES music_sources(source_id) ON DELETE RESTRICT,
    FOREIGN KEY (cue_sheet_id) REFERENCES cue_sheets(cue_sheet_id) ON DELETE RESTRICT,
    FOREIGN KEY (last_scan_id,source_id) REFERENCES source_scan_runs(scan_id,source_id) ON DELETE RESTRICT,
    FOREIGN KEY (cue_sheet_id,last_evaluated_revision_id)
      REFERENCES cue_sheet_revisions(cue_sheet_id,revision_id)
      ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE cue_sheet_file_references (
    file_reference_id TEXT NOT NULL PRIMARY KEY,
    revision_id TEXT NOT NULL,
    file_ordinal INTEGER NOT NULL CHECK (file_ordinal>=0),
    declared_file_name TEXT NOT NULL CHECK (length(trim(declared_file_name))>0),
    file_type TEXT NOT NULL CHECK (length(trim(file_type))>0),

    UNIQUE (revision_id,file_ordinal),
    UNIQUE (revision_id,file_reference_id),

    FOREIGN KEY (revision_id) REFERENCES cue_sheet_revisions(revision_id) ON DELETE RESTRICT
);

CREATE TABLE cue_sheet_audio_files (
    membership_id TEXT NOT NULL PRIMARY KEY,
    source_id TEXT,
    cue_sheet_id TEXT NOT NULL,
    revision_id TEXT NOT NULL,
    audio_file_id TEXT NOT NULL,

    UNIQUE (source_id,cue_sheet_id,revision_id,audio_file_id),
    UNIQUE (membership_id,cue_sheet_id,revision_id,audio_file_id),

    FOREIGN KEY (cue_sheet_id,revision_id)
      REFERENCES cue_sheet_revisions(cue_sheet_id,revision_id) ON DELETE RESTRICT,
    FOREIGN KEY (audio_file_id) REFERENCES audio_files(audio_file_id) ON DELETE RESTRICT,
    FOREIGN KEY (source_id,cue_sheet_id)
      REFERENCES source_cue_sheets(source_id,cue_sheet_id) ON DELETE RESTRICT
);

CREATE TABLE source_cue_sheet_file_resolutions (
    source_id TEXT NOT NULL,
    cue_sheet_id TEXT NOT NULL,
    revision_id TEXT NOT NULL,
    file_reference_id TEXT NOT NULL,
    resolution_status TEXT NOT NULL CHECK (resolution_status IN (
      'resolved','missing','outside_source','ambiguous','unsupported','failed'
    )),
    audio_file_id TEXT,
    location_id TEXT,
    checked_at INTEGER NOT NULL,
    diagnostics_json TEXT,

    PRIMARY KEY (source_id,cue_sheet_id,revision_id,file_reference_id),

    CHECK (
      (resolution_status='resolved' AND audio_file_id IS NOT NULL AND location_id IS NOT NULL)
      OR
      (resolution_status<>'resolved' AND audio_file_id IS NULL AND location_id IS NULL)
    ),

    FOREIGN KEY (source_id,cue_sheet_id)
      REFERENCES source_cue_sheets(source_id,cue_sheet_id) ON DELETE RESTRICT,
    FOREIGN KEY (cue_sheet_id,revision_id)
      REFERENCES cue_sheet_revisions(cue_sheet_id,revision_id) ON DELETE RESTRICT,
    FOREIGN KEY (revision_id,file_reference_id)
      REFERENCES cue_sheet_file_references(revision_id,file_reference_id) ON DELETE RESTRICT,
    FOREIGN KEY (source_id,location_id)
      REFERENCES source_audio_files(source_id,location_id) ON DELETE RESTRICT,
    FOREIGN KEY (location_id,audio_file_id)
      REFERENCES audio_file_locations(location_id,audio_file_id) ON DELETE RESTRICT,
    FOREIGN KEY (source_id,cue_sheet_id,revision_id,audio_file_id)
      REFERENCES cue_sheet_audio_files(source_id,cue_sheet_id,revision_id,audio_file_id)
      DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE active_cue_sheet_audio_files (
    audio_file_id TEXT NOT NULL PRIMARY KEY,
    membership_id TEXT NOT NULL UNIQUE,
    cue_sheet_id TEXT NOT NULL,
    revision_id TEXT NOT NULL,

    FOREIGN KEY (membership_id,cue_sheet_id,revision_id,audio_file_id)
      REFERENCES cue_sheet_audio_files(membership_id,cue_sheet_id,revision_id,audio_file_id)
      ON DELETE RESTRICT,
    FOREIGN KEY (cue_sheet_id,revision_id)
      REFERENCES cue_sheets(cue_sheet_id,last_applied_revision_id)
      DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE cue_sheet_tracks (
    cue_sheet_track_id TEXT NOT NULL PRIMARY KEY,
    revision_id TEXT NOT NULL,
    file_reference_id TEXT,
    track_number INTEGER NOT NULL CHECK (track_number>0),
    track_type TEXT NOT NULL,
    index00_value INTEGER,
    index01_value INTEGER NOT NULL CHECK (index01_value>=0),
    index_positions_json TEXT NOT NULL,
    pregap_value INTEGER CHECK (pregap_value IS NULL OR pregap_value>=0),
    postgap_value INTEGER CHECK (postgap_value IS NULL OR postgap_value>=0),
    title TEXT,
    performer TEXT,
    songwriter TEXT,
    isrc TEXT,
    flags_json TEXT,
    rem_json TEXT,
    diagnostics_json TEXT,

    UNIQUE (revision_id,track_number),
    CHECK (index00_value IS NULL OR (index00_value>=0 AND index00_value<=index01_value)),

    FOREIGN KEY (revision_id) REFERENCES cue_sheet_revisions(revision_id) ON DELETE RESTRICT,
    FOREIGN KEY (revision_id,file_reference_id)
      REFERENCES cue_sheet_file_references(revision_id,file_reference_id) ON DELETE RESTRICT
);

CREATE UNIQUE INDEX cue_sheets_external_locator_uq
ON cue_sheets(normalized_source_locator)
WHERE source_kind='external';

CREATE UNIQUE INDEX cue_sheets_embedded_audio_uq
ON cue_sheets(embedded_audio_file_id)
WHERE source_kind='embedded';

CREATE UNIQUE INDEX cue_sheet_audio_files_embedded_uq
ON cue_sheet_audio_files(cue_sheet_id,revision_id,audio_file_id)
WHERE source_id IS NULL;

CREATE INDEX source_cue_sheets_cue_presence_idx
ON source_cue_sheets(cue_sheet_id,presence_status);

CREATE INDEX cue_sheet_audio_files_revision_idx
ON cue_sheet_audio_files(cue_sheet_id,revision_id,source_id);

CREATE INDEX source_cue_sheet_file_resolutions_revision_file_idx
ON source_cue_sheet_file_resolutions(cue_sheet_id,revision_id,file_reference_id,source_id);

CREATE INDEX source_cue_sheet_file_resolutions_audio_file_idx
ON source_cue_sheet_file_resolutions(audio_file_id,location_id)
WHERE resolution_status='resolved';

CREATE INDEX track_audio_file_segments_track_active_idx
ON track_audio_file_segments(track_id,is_active);

CREATE INDEX track_audio_file_segments_audio_active_idx
ON track_audio_file_segments(audio_file_id,is_active);

CREATE UNIQUE INDEX track_audio_file_segments_active_whole_file_uq
ON track_audio_file_segments(audio_file_id)
WHERE is_active=1 AND cue_sheet_track_id IS NULL;

CREATE INDEX audio_file_locations_display_name_idx
ON audio_file_locations(audio_file_id,valid_from DESC)
WHERE display_name IS NOT NULL;

CREATE INDEX cue_sheet_tracks_revision_isrc_idx
ON cue_sheet_tracks(revision_id,isrc)
WHERE isrc IS NOT NULL;

CREATE INDEX cue_sheet_tracks_revision_file_index01_idx
ON cue_sheet_tracks(revision_id,file_reference_id,index01_value);

CREATE INDEX track_segment_preferences_segment_idx
ON track_segment_preferences(segment_id);

CREATE INDEX playback_queue_items_preferred_segment_idx
ON playback_queue_items(preferred_segment_id);

