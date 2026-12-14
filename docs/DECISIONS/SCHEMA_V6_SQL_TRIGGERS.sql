-- LocalMusicPlayer Schema v6 integrity triggers.
-- Preconditions: tables/keys are created as defined in SCHEMA_V6_SQL_CONSTRAINTS.md.
-- These triggers supplement (never replace) FK, UNIQUE and CHECK constraints.

CREATE TRIGGER cue_sheet_revisions_status_insert_guard
BEFORE INSERT ON cue_sheet_revisions
WHEN NEW.status IN ('active','active_with_errors','superseded')
BEGIN
  SELECT RAISE(ABORT,'new CUE revision cannot be inserted as already applied');
END;

CREATE TRIGGER cue_sheet_revisions_source_time_unit_insert
BEFORE INSERT ON cue_sheet_revisions
BEGIN
  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
         AND (NEW.source_time_unit<>'cd_frames' OR NEW.source_encoding IS NULL OR NEW.source_encoding NOT IN ('utf8','utf8_bom','unsupported','windows_1251','utf16le_bom','utf16be_bom') OR NEW.lead_out_value IS NOT NULL)
      THEN RAISE(ABORT,'external CUE revision must use CD frames and a recognized encoding state')
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='embedded'
         AND (NEW.source_time_unit<>'samples' OR NEW.source_encoding IS NOT NULL OR NEW.lead_out_value IS NULL OR NEW.lead_out_value<0)
      THEN RAISE(ABORT,'embedded CUESHEET revision must use samples and no text encoding')
  END;
END;

CREATE TRIGGER cue_sheets_last_applied_revision_no_clear
BEFORE UPDATE OF last_applied_revision_id ON cue_sheets
WHEN OLD.last_applied_revision_id IS NOT NULL
 AND NEW.last_applied_revision_id IS NULL
BEGIN
  SELECT RAISE(ABORT,'last_applied_revision_id is a historical checkpoint and cannot be cleared');
END;

CREATE TRIGGER cue_sheets_source_identity_immutable
BEFORE UPDATE OF source_kind,source_locator,normalized_source_locator,embedded_audio_file_id
ON cue_sheets
WHEN NEW.source_kind IS NOT OLD.source_kind
  OR NEW.normalized_source_locator IS NOT OLD.normalized_source_locator
  OR NEW.embedded_audio_file_id IS NOT OLD.embedded_audio_file_id
BEGIN
  SELECT RAISE(ABORT,'CUE source identity is immutable; normalized locator changes require a new identity');
END;

CREATE TRIGGER cue_sheets_album_id_immutable
BEFORE UPDATE OF album_id ON cue_sheets
WHEN OLD.album_id IS NOT NULL
 AND NEW.album_id IS NOT OLD.album_id
BEGIN
  SELECT RAISE(ABORT,'CUE source Album assignment is immutable once established');
END;

CREATE TRIGGER source_cue_sheets_external_only
BEFORE INSERT ON source_cue_sheets
WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)<>'external'
BEGIN
  SELECT RAISE(ABORT,'Source association exists only for external CUE');
END;

CREATE TRIGGER source_cue_sheets_identity_immutable
BEFORE UPDATE OF source_id,cue_sheet_id ON source_cue_sheets
WHEN NEW.source_id IS NOT OLD.source_id
  OR NEW.cue_sheet_id IS NOT OLD.cue_sheet_id
BEGIN
  SELECT RAISE(ABORT,'Source-CUE association identity is immutable');
END;

CREATE TRIGGER cue_sheet_revisions_unsupported_encoding_status
BEFORE INSERT ON cue_sheet_revisions
WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
 AND NEW.source_encoding='unsupported'
 AND NEW.status<>'unsupported'
BEGIN
  SELECT RAISE(ABORT,'undecodable external CUE must be stored as unsupported');
END;

CREATE TRIGGER cue_sheet_revisions_unsupported_encoding_status_update
BEFORE UPDATE OF status ON cue_sheet_revisions
WHEN OLD.source_encoding='unsupported'
 AND NEW.status<>'unsupported'
BEGIN
  SELECT RAISE(ABORT,'undecodable external CUE revision cannot leave unsupported status; retry with a new parser revision');
END;

CREATE TRIGGER cue_sheet_revisions_applied_status_cannot_reopen
BEFORE UPDATE OF status ON cue_sheet_revisions
WHEN (
  OLD.status='superseded'
  AND NEW.status NOT IN ('superseded','active','active_with_errors')
) OR (
  OLD.status IN ('active','active_with_errors')
  AND NEW.status NOT IN ('active','active_with_errors','superseded','validated')
) OR (
  OLD.status IN ('active','active_with_errors')
  AND NEW.status IN ('superseded','validated')
  AND EXISTS (
    SELECT 1 FROM active_cue_sheet_audio_files a
    WHERE a.cue_sheet_id=OLD.cue_sheet_id
      AND a.revision_id=OLD.revision_id
  )
) OR (
  OLD.status='superseded'
  AND NEW.status IN ('active','active_with_errors')
  AND (
    NOT EXISTS (
      SELECT 1 FROM cue_sheets cs
      WHERE cs.cue_sheet_id=OLD.cue_sheet_id
        AND cs.last_applied_revision_id=OLD.revision_id
    )
    OR NOT EXISTS (
      SELECT 1 FROM active_cue_sheet_audio_files a
      WHERE a.cue_sheet_id=OLD.cue_sheet_id
        AND a.revision_id=OLD.revision_id
    )
  )
)
BEGIN
  SELECT RAISE(ABORT,'applied CUE revision status cannot be reopened or downgraded');
END;

CREATE TRIGGER source_cue_sheet_file_resolutions_external_only
BEFORE INSERT ON source_cue_sheet_file_resolutions
WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)<>'external'
BEGIN
  SELECT RAISE(ABORT,'FILE resolution is external-CUE-only');
END;

CREATE TRIGGER source_cue_sheet_file_resolutions_external_only_update
BEFORE UPDATE OF cue_sheet_id ON source_cue_sheet_file_resolutions
WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)<>'external'
BEGIN
  SELECT RAISE(ABORT,'FILE resolution is external-CUE-only');
END;

CREATE TRIGGER source_cue_sheet_file_resolutions_validate_insert
BEFORE INSERT ON source_cue_sheet_file_resolutions
WHEN NEW.resolution_status='resolved'
 AND NOT EXISTS (
   SELECT 1
   FROM source_audio_files saf
   JOIN audio_file_locations afl
     ON afl.location_id=saf.location_id
    AND afl.audio_file_id=saf.audio_file_id
   WHERE saf.source_id=NEW.source_id
     AND saf.location_id=NEW.location_id
     AND saf.audio_file_id=NEW.audio_file_id
     AND saf.presence_status='present'
     AND afl.is_current=1
 )
BEGIN
  SELECT RAISE(ABORT,'resolved FILE mapping requires a present Source association at a current Location');
END;

CREATE TRIGGER source_cue_sheet_file_resolutions_validate_update
BEFORE UPDATE OF resolution_status,audio_file_id,location_id
ON source_cue_sheet_file_resolutions
WHEN NEW.resolution_status='resolved'
 AND NOT EXISTS (
   SELECT 1
   FROM source_audio_files saf
   JOIN audio_file_locations afl
     ON afl.location_id=saf.location_id
    AND afl.audio_file_id=saf.audio_file_id
   WHERE saf.source_id=NEW.source_id
     AND saf.location_id=NEW.location_id
     AND saf.audio_file_id=NEW.audio_file_id
     AND saf.presence_status='present'
     AND afl.is_current=1
 )
BEGIN
  SELECT RAISE(ABORT,'resolved FILE mapping requires a present Source association at a current Location');
END;

CREATE TRIGGER source_cue_sheet_file_resolutions_immutable
BEFORE UPDATE ON source_cue_sheet_file_resolutions
WHEN OLD.resolution_status='resolved'
 AND (
   NEW.source_id IS NOT OLD.source_id
   OR NEW.cue_sheet_id IS NOT OLD.cue_sheet_id
   OR NEW.revision_id IS NOT OLD.revision_id
   OR NEW.file_reference_id IS NOT OLD.file_reference_id
   OR NEW.resolution_status<>'resolved'
   OR NEW.audio_file_id IS NOT OLD.audio_file_id
 )
BEGIN
  SELECT RAISE(ABORT,'resolved FILE mapping cannot be downgraded or remapped');
END;

CREATE TRIGGER source_cue_sheet_file_resolutions_no_delete_resolved
BEFORE DELETE ON source_cue_sheet_file_resolutions
WHEN OLD.resolution_status='resolved'
BEGIN
  SELECT RAISE(ABORT,'resolved FILE resolution evidence cannot be deleted');
END;

CREATE TRIGGER cue_sheet_audio_files_validate_insert
BEFORE INSERT ON cue_sheet_audio_files
BEGIN
  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
         AND NEW.source_id IS NULL
      THEN RAISE(ABORT,'external membership requires source_id')
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
         AND NOT EXISTS (
           SELECT 1 FROM source_cue_sheets scs
           WHERE scs.source_id=NEW.source_id AND scs.cue_sheet_id=NEW.cue_sheet_id
         )
      THEN RAISE(ABORT,'external membership requires its Source association')
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
         AND NOT EXISTS (
           SELECT 1 FROM source_cue_sheet_file_resolutions r
           WHERE r.source_id=NEW.source_id
             AND r.cue_sheet_id=NEW.cue_sheet_id
             AND r.revision_id=NEW.revision_id
             AND r.audio_file_id=NEW.audio_file_id
             AND r.resolution_status='resolved'
         )
      THEN RAISE(ABORT,'orphan external membership')
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='embedded'
         AND (
           NEW.source_id IS NOT NULL
           OR NEW.audio_file_id IS NOT (
             SELECT embedded_audio_file_id
             FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id
           )
         )
      THEN RAISE(ABORT,'embedded membership must identify its embedded AudioFile and no Source')
  END;
END;

CREATE TRIGGER cue_sheet_audio_files_no_update
BEFORE UPDATE ON cue_sheet_audio_files
BEGIN
  SELECT RAISE(ABORT,'CUE AudioFile membership is immutable');
END;

CREATE TRIGGER cue_sheet_audio_files_no_delete
BEFORE DELETE ON cue_sheet_audio_files
BEGIN
  SELECT RAISE(ABORT,'CUE AudioFile membership is immutable');
END;

CREATE TRIGGER cue_sheet_file_references_external_only
BEFORE INSERT ON cue_sheet_file_references
WHEN (SELECT cs.source_kind
      FROM cue_sheet_revisions r
      JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
      WHERE r.revision_id=NEW.revision_id)<>'external'
BEGIN
  SELECT RAISE(ABORT,'embedded CUESHEET cannot contain FILE declarations');
END;

CREATE TRIGGER cue_sheet_file_references_no_insert_after_activation
BEFORE INSERT ON cue_sheet_file_references
WHEN EXISTS (
  SELECT 1
  FROM cue_sheet_revisions r
  JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
  WHERE r.revision_id=NEW.revision_id
    AND (
      r.status IN ('active','active_with_errors','superseded')
      OR cs.last_applied_revision_id=r.revision_id
    )
)
BEGIN
  SELECT RAISE(ABORT,'CUE revision declarations are immutable after activation; create a new revision');
END;

CREATE TRIGGER cue_sheet_file_references_no_update
BEFORE UPDATE ON cue_sheet_file_references
BEGIN
  SELECT RAISE(ABORT,'CUE FILE declarations are immutable');
END;

CREATE TRIGGER cue_sheet_file_references_no_delete
BEFORE DELETE ON cue_sheet_file_references
BEGIN
  SELECT RAISE(ABORT,'CUE FILE declarations are immutable');
END;

CREATE TRIGGER cue_sheet_tracks_validate_file_reference
BEFORE INSERT ON cue_sheet_tracks
BEGIN
  SELECT CASE
    WHEN (SELECT cs.source_kind
          FROM cue_sheet_revisions r
          JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
          WHERE r.revision_id=NEW.revision_id)='external'
         AND NEW.file_reference_id IS NULL
      THEN RAISE(ABORT,'external CUE TRACK requires a FILE reference')
    WHEN (SELECT cs.source_kind
          FROM cue_sheet_revisions r
          JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
          WHERE r.revision_id=NEW.revision_id)='embedded'
         AND NEW.file_reference_id IS NOT NULL
      THEN RAISE(ABORT,'embedded CUESHEET TRACK cannot have a synthetic FILE reference')
  END;
END;

CREATE TRIGGER cue_sheet_tracks_no_insert_after_activation
BEFORE INSERT ON cue_sheet_tracks
WHEN EXISTS (
  SELECT 1
  FROM cue_sheet_revisions r
  JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
  WHERE r.revision_id=NEW.revision_id
    AND (
      r.status IN ('active','active_with_errors','superseded')
      OR cs.last_applied_revision_id=r.revision_id
    )
)
BEGIN
  SELECT RAISE(ABORT,'CUE revision declarations are immutable after activation; create a new revision');
END;

CREATE TRIGGER cue_sheet_tracks_no_update
BEFORE UPDATE ON cue_sheet_tracks
BEGIN
  SELECT RAISE(ABORT,'CUE TRACK declarations are immutable');
END;

CREATE TRIGGER cue_sheet_tracks_no_delete
BEFORE DELETE ON cue_sheet_tracks
BEGIN
  SELECT RAISE(ABORT,'CUE TRACK declarations are immutable');
END;

CREATE TRIGGER cue_sheet_revisions_source_snapshot_immutable
BEFORE UPDATE OF cue_sheet_id,content_hash,parser_version,parsed_at,raw_content,
                 source_time_unit,source_encoding,lead_out_value,album_metadata_json
ON cue_sheet_revisions
BEGIN
  SELECT RAISE(ABORT,'CUE revision source snapshot is immutable');
END;

CREATE TRIGGER active_cue_sheet_audio_files_no_insert_into_active_layout
BEFORE INSERT ON active_cue_sheet_audio_files
WHEN EXISTS (
  SELECT 1
  FROM cue_sheets cs
  WHERE cs.cue_sheet_id=NEW.cue_sheet_id
    AND cs.last_applied_revision_id=NEW.revision_id
)
BEGIN
  SELECT RAISE(ABORT,'cannot extend the selected CUE revision mapping; create and activate a new revision');
END;

CREATE TRIGGER active_cue_sheet_audio_files_validate_insert
BEFORE INSERT ON active_cue_sheet_audio_files
BEGIN
  SELECT CASE
    WHEN NOT EXISTS (
      SELECT 1 FROM cue_sheet_audio_files m
      WHERE m.membership_id=NEW.membership_id
        AND m.cue_sheet_id=NEW.cue_sheet_id
        AND m.revision_id=NEW.revision_id
        AND m.audio_file_id=NEW.audio_file_id
    )
      THEN RAISE(ABORT,'active mapping does not match membership')
  END;
END;

-- Direct UPDATE is prohibited by active_cue_sheet_audio_files_no_update.
-- Replacement must delete the old mapping after segment deactivation, then INSERT a validated row.

CREATE TRIGGER active_cue_sheet_audio_files_prevent_delete_with_active_segments
BEFORE DELETE ON active_cue_sheet_audio_files
WHEN EXISTS (
  SELECT 1
  FROM track_audio_file_segments s
  WHERE s.audio_file_id=OLD.audio_file_id
    AND s.is_active=1
)
BEGIN
  SELECT RAISE(ABORT,'cannot delete active CUE mapping while active segments remain');
END;

CREATE TRIGGER active_cue_sheet_audio_files_no_update
BEFORE UPDATE ON active_cue_sheet_audio_files
BEGIN
  SELECT RAISE(ABORT,'active CUE mapping is immutable; replace it transactionally after deactivating segments');
END;

CREATE TRIGGER cue_sheets_validate_activation
BEFORE UPDATE OF last_applied_revision_id ON cue_sheets
WHEN NEW.last_applied_revision_id IS NOT NULL
 AND NEW.last_applied_revision_id IS NOT OLD.last_applied_revision_id
BEGIN
  SELECT CASE
    WHEN NOT EXISTS (
      SELECT 1 FROM cue_sheet_revisions r
      WHERE r.cue_sheet_id=NEW.cue_sheet_id
        AND r.revision_id=NEW.last_applied_revision_id
        AND r.status IN ('validated','active_with_errors','superseded')
    )
      THEN RAISE(ABORT,'active revision is missing, invalid or unsupported')
  END;

  SELECT CASE
    WHEN NOT EXISTS (
      SELECT 1 FROM cue_sheet_tracks ct
      WHERE ct.revision_id=NEW.last_applied_revision_id
    )
      OR EXISTS (
        SELECT 1 FROM cue_sheet_tracks ct
        WHERE ct.revision_id=NEW.last_applied_revision_id
          AND ct.track_type<>'AUDIO'
      )
      THEN RAISE(ABORT,'revision must contain playable AUDIO tracks only')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM active_cue_sheet_audio_files a
      JOIN cue_sheet_revisions r ON r.revision_id=a.revision_id
      JOIN cue_sheets cs ON cs.cue_sheet_id=a.cue_sheet_id
      JOIN audio_files af ON af.audio_file_id=a.audio_file_id
      WHERE a.cue_sheet_id=NEW.cue_sheet_id
        AND a.revision_id=NEW.last_applied_revision_id
        AND cs.source_kind='embedded'
        AND af.total_samples IS NOT NULL
        AND r.lead_out_value>af.total_samples
    )
      THEN RAISE(ABORT,'embedded CUESHEET lead-out exceeds AudioFile total_samples')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM active_cue_sheet_audio_files a
      JOIN audio_files af ON af.audio_file_id=a.audio_file_id
      WHERE a.cue_sheet_id=NEW.cue_sheet_id
        AND a.revision_id=NEW.last_applied_revision_id
        AND (af.sample_rate IS NULL OR af.sample_rate<=0)
    )
      THEN RAISE(ABORT,'CUE AudioFiles require a known positive sample_rate')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM track_audio_file_segments s
      JOIN cue_sheet_tracks ct ON ct.cue_sheet_track_id=s.cue_sheet_track_id
      JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
      JOIN audio_files af ON af.audio_file_id=s.audio_file_id
      WHERE ct.revision_id=NEW.last_applied_revision_id
        AND s.is_active=0
        AND s.start_sample IS NOT CASE
          WHEN r.source_time_unit='cd_frames'
            THEN CAST((ct.index01_value*af.sample_rate*2+75)/150 AS INTEGER)
          ELSE ct.index01_value
        END
    )
      THEN RAISE(ABORT,'segment start_sample must equal normalized INDEX 01')
  END;

  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
     AND (
       (SELECT COUNT(*) FROM active_cue_sheet_audio_files a
        WHERE a.cue_sheet_id=NEW.cue_sheet_id
          AND a.revision_id=NEW.last_applied_revision_id)
       <>
       (SELECT COUNT(*) FROM cue_sheet_audio_files m
        WHERE m.cue_sheet_id=NEW.cue_sheet_id
          AND m.revision_id=NEW.last_applied_revision_id
          AND m.source_id=(
            SELECT MIN(m2.source_id)
            FROM active_cue_sheet_audio_files a2
            JOIN cue_sheet_audio_files m2 ON m2.membership_id=a2.membership_id
            WHERE a2.cue_sheet_id=NEW.cue_sheet_id
              AND a2.revision_id=NEW.last_applied_revision_id
          ))
       OR
       (SELECT COUNT(DISTINCT m.source_id)
        FROM active_cue_sheet_audio_files a
        JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
        WHERE a.cue_sheet_id=NEW.cue_sheet_id
          AND a.revision_id=NEW.last_applied_revision_id)<>1
     )
      THEN RAISE(ABORT,'active mapping must cover exactly one selected Source membership')
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='embedded'
     AND (
       (SELECT COUNT(*) FROM active_cue_sheet_audio_files a
        WHERE a.cue_sheet_id=NEW.cue_sheet_id
          AND a.revision_id=NEW.last_applied_revision_id)<>1
       OR NOT EXISTS (
         SELECT 1
         FROM active_cue_sheet_audio_files a
         JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
         WHERE a.cue_sheet_id=NEW.cue_sheet_id
           AND a.revision_id=NEW.last_applied_revision_id
           AND m.source_id IS NULL
           AND m.audio_file_id=NEW.embedded_audio_file_id
       )
     )
      THEN RAISE(ABORT,'embedded layout must map exactly its one embedded AudioFile')
  END;

  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
     AND NOT EXISTS (
       SELECT 1
       FROM source_cue_sheets scs
       JOIN active_cue_sheet_audio_files a
         ON a.cue_sheet_id=scs.cue_sheet_id
        AND a.revision_id=NEW.last_applied_revision_id
       JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
       WHERE scs.cue_sheet_id=NEW.cue_sheet_id
         AND scs.source_id=m.source_id
         AND scs.last_evaluated_revision_id=NEW.last_applied_revision_id
         AND scs.last_resolution_status='eligible'
         AND scs.presence_status='present'
     )
      THEN RAISE(ABORT,'selected Source association is not eligible for this revision')
  END;

  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
     AND (
       NOT EXISTS (
         SELECT 1 FROM cue_sheet_file_references fr
         WHERE fr.revision_id=NEW.last_applied_revision_id
       )
       OR EXISTS (
         SELECT 1 FROM cue_sheet_file_references fr
         WHERE fr.revision_id=NEW.last_applied_revision_id
           AND NOT EXISTS (
             SELECT 1
             FROM active_cue_sheet_audio_files a
             JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
             JOIN source_cue_sheet_file_resolutions r
               ON r.source_id=m.source_id
              AND r.cue_sheet_id=m.cue_sheet_id
              AND r.revision_id=m.revision_id
              AND r.file_reference_id=fr.file_reference_id
             WHERE a.cue_sheet_id=NEW.cue_sheet_id
               AND a.revision_id=NEW.last_applied_revision_id
               AND r.resolution_status='resolved'
           )
       )
       OR EXISTS (
         SELECT 1 FROM cue_sheet_file_references fr
         WHERE fr.revision_id=NEW.last_applied_revision_id
           AND NOT EXISTS (
             SELECT 1 FROM cue_sheet_tracks ct
             WHERE ct.revision_id=fr.revision_id
               AND ct.file_reference_id=fr.file_reference_id
           )
       )
     )
      THEN RAISE(ABORT,'external FILE references are incomplete or unused')
  END;

  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
     AND EXISTS (
       SELECT 1 FROM source_cue_sheets other_s
       WHERE other_s.cue_sheet_id=NEW.cue_sheet_id
         AND other_s.last_evaluated_revision_id=NEW.last_applied_revision_id
         AND other_s.last_resolution_status='eligible'
         AND EXISTS (
           SELECT 1 FROM cue_sheet_file_references fr
           WHERE fr.revision_id=NEW.last_applied_revision_id
             AND NOT EXISTS (
               SELECT 1 FROM source_cue_sheet_file_resolutions r
               WHERE r.source_id=other_s.source_id
                 AND r.cue_sheet_id=NEW.cue_sheet_id
                 AND r.revision_id=NEW.last_applied_revision_id
                 AND r.file_reference_id=fr.file_reference_id
                 AND r.resolution_status='resolved'
             )
         )
     )
      THEN RAISE(ABORT,'eligible Source association has incomplete FILE resolutions')
  END;

  -- Compare all resolved evidence for this revision, even if an association
  -- is incomplete overall. Partial evidence may agree; a different AudioFile
  -- ID is still a real conflict. Different Location IDs are permitted.
  SELECT CASE
    WHEN (SELECT source_kind FROM cue_sheets WHERE cue_sheet_id=NEW.cue_sheet_id)='external'
     AND EXISTS (
       SELECT 1
       FROM source_cue_sheets other_s
       JOIN active_cue_sheet_audio_files selected_a
         ON selected_a.cue_sheet_id=NEW.cue_sheet_id
        AND selected_a.revision_id=NEW.last_applied_revision_id
       JOIN cue_sheet_audio_files selected_m
         ON selected_m.membership_id=selected_a.membership_id
       JOIN source_cue_sheet_file_resolutions other_r
         ON other_r.source_id=other_s.source_id
        AND other_r.cue_sheet_id=NEW.cue_sheet_id
        AND other_r.revision_id=NEW.last_applied_revision_id
        AND other_r.resolution_status='resolved'
       JOIN source_cue_sheet_file_resolutions selected_r
         ON selected_r.source_id=selected_m.source_id
        AND selected_r.cue_sheet_id=NEW.cue_sheet_id
        AND selected_r.revision_id=NEW.last_applied_revision_id
        AND selected_r.file_reference_id=other_r.file_reference_id
        AND selected_r.resolution_status='resolved'
       WHERE other_s.cue_sheet_id=NEW.cue_sheet_id
         AND other_s.last_evaluated_revision_id=NEW.last_applied_revision_id
         AND other_s.source_id<>selected_m.source_id
         AND other_r.audio_file_id IS NOT selected_r.audio_file_id
     )
      THEN RAISE(ABORT,'Source associations contain conflicting resolved AudioFile mappings')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM active_cue_sheet_audio_files a
      JOIN track_audio_file_segments s ON s.audio_file_id=a.audio_file_id
      WHERE a.cue_sheet_id=NEW.cue_sheet_id
        AND a.revision_id=NEW.last_applied_revision_id
        AND s.is_active=1
        AND (
          s.cue_sheet_track_id IS NULL
          OR NOT EXISTS (
            SELECT 1 FROM cue_sheet_tracks old_ct
            WHERE old_ct.cue_sheet_track_id=s.cue_sheet_track_id
              AND old_ct.revision_id=NEW.last_applied_revision_id
          )
        )
    )
      THEN RAISE(ABORT,'new CUE layout overlaps an active previous layout or whole-file segment')
  END;

  SELECT CASE
    WHEN (
      SELECT COUNT(*) FROM cue_sheet_tracks ct
      WHERE ct.revision_id=NEW.last_applied_revision_id
    ) <> (
      SELECT COUNT(*)
      FROM track_audio_file_segments s
      JOIN cue_sheet_tracks ct ON ct.cue_sheet_track_id=s.cue_sheet_track_id
      WHERE ct.revision_id=NEW.last_applied_revision_id
        AND s.is_active=0
    )
      THEN RAISE(ABORT,'pending segment set does not cover every CUE TRACK')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM track_audio_file_segments s
      JOIN cue_sheet_tracks ct ON ct.cue_sheet_track_id=s.cue_sheet_track_id
      JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
      JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
      JOIN audio_files af ON af.audio_file_id=s.audio_file_id
      WHERE ct.revision_id=NEW.last_applied_revision_id
        AND s.is_active=0
        AND EXISTS (
          SELECT 1
          FROM track_audio_file_segments next_s
          JOIN cue_sheet_tracks next_ct
            ON next_ct.cue_sheet_track_id=next_s.cue_sheet_track_id
          JOIN cue_sheet_revisions next_r
            ON next_r.revision_id=next_ct.revision_id
          WHERE next_ct.revision_id=NEW.last_applied_revision_id
            AND next_s.audio_file_id=s.audio_file_id
            AND next_s.start_sample>s.start_sample
            AND s.end_sample IS NOT (
              SELECT CASE
                WHEN next_ct2.index00_value IS NULL THEN next_s2.start_sample
                WHEN next_r2.source_time_unit='cd_frames'
                  THEN CAST((next_ct2.index00_value*af.sample_rate*2+75)/150 AS INTEGER)
                ELSE next_ct2.index00_value
              END
              FROM track_audio_file_segments next_s2
              JOIN cue_sheet_tracks next_ct2
                ON next_ct2.cue_sheet_track_id=next_s2.cue_sheet_track_id
              JOIN cue_sheet_revisions next_r2
                ON next_r2.revision_id=next_ct2.revision_id
              WHERE next_ct2.revision_id=NEW.last_applied_revision_id
                AND next_s2.audio_file_id=s.audio_file_id
                AND next_s2.start_sample>s.start_sample
              ORDER BY next_s2.start_sample
              LIMIT 1
            )
        )
    )
      THEN RAISE(ABORT,'segment end must match next INDEX 00/01 boundary')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM track_audio_file_segments s
      JOIN cue_sheet_tracks ct ON ct.cue_sheet_track_id=s.cue_sheet_track_id
      WHERE ct.revision_id=NEW.last_applied_revision_id
        AND s.is_active=0
        AND EXISTS (
          SELECT 1
          FROM track_audio_file_segments other_s
          JOIN cue_sheet_tracks other_ct
            ON other_ct.cue_sheet_track_id=other_s.cue_sheet_track_id
          WHERE other_ct.revision_id=NEW.last_applied_revision_id
            AND other_s.audio_file_id=s.audio_file_id
            AND other_s.segment_id<>s.segment_id
            AND s.start_sample<COALESCE(other_s.end_sample,9223372036854775807)
            AND other_s.start_sample<COALESCE(s.end_sample,9223372036854775807)
        )
    )
      THEN RAISE(ABORT,'pending CUE segment intervals overlap')
  END;

  SELECT CASE
    WHEN EXISTS (
      SELECT 1
      FROM track_audio_file_segments s
      JOIN cue_sheet_tracks ct ON ct.cue_sheet_track_id=s.cue_sheet_track_id
      JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
      JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
      JOIN audio_files af ON af.audio_file_id=s.audio_file_id
      WHERE ct.revision_id=NEW.last_applied_revision_id
        AND s.is_active=0
        AND (
          (s.end_sample IS NULL AND af.total_samples IS NOT NULL)
          OR
          (s.end_sample IS NOT NULL
            AND af.total_samples IS NOT NULL
            AND s.end_sample>af.total_samples)
          OR
          (s.end_sample IS NULL AND EXISTS (
            SELECT 1
            FROM track_audio_file_segments later_s
            JOIN cue_sheet_tracks later_ct
              ON later_ct.cue_sheet_track_id=later_s.cue_sheet_track_id
            WHERE later_s.audio_file_id=s.audio_file_id
              AND later_ct.revision_id=NEW.last_applied_revision_id
              AND later_s.start_sample>s.start_sample
          ))
          OR
          (
            NOT EXISTS (
              SELECT 1
              FROM track_audio_file_segments later_s
              JOIN cue_sheet_tracks later_ct
                ON later_ct.cue_sheet_track_id=later_s.cue_sheet_track_id
              WHERE later_s.audio_file_id=s.audio_file_id
                AND later_ct.revision_id=NEW.last_applied_revision_id
                AND later_s.start_sample>s.start_sample
            )
            AND (
              (cs.source_kind='external' AND af.total_samples IS NOT NULL AND s.end_sample IS NOT af.total_samples)
              OR
              (cs.source_kind='external' AND af.total_samples IS NULL AND s.end_sample IS NOT NULL)
              OR
              (cs.source_kind='embedded' AND s.end_sample IS NOT r.lead_out_value)
            )
          )
        )
    )
      THEN RAISE(ABORT,'segment EOF or last-segment boundary is invalid')
  END;
END;

CREATE TRIGGER track_audio_file_segments_start_matches_index01
BEFORE INSERT ON track_audio_file_segments
WHEN NEW.cue_sheet_track_id IS NOT NULL
BEGIN
  SELECT CASE
    WHEN NOT EXISTS (
      SELECT 1
      FROM cue_sheet_tracks ct
      JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
      JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
      JOIN audio_files af ON af.audio_file_id=NEW.audio_file_id
      WHERE ct.cue_sheet_track_id=NEW.cue_sheet_track_id
        AND af.sample_rate IS NOT NULL
        AND af.sample_rate>0
        AND NEW.start_sample=CASE
          WHEN r.source_time_unit='cd_frames'
            THEN CAST((ct.index01_value*af.sample_rate*2+75)/150 AS INTEGER)
          ELSE ct.index01_value
        END
    )
      THEN RAISE(ABORT,'segment start_sample must equal normalized INDEX 01')
  END;
END;

CREATE TRIGGER track_audio_file_segments_validate_insert
BEFORE INSERT ON track_audio_file_segments
BEGIN
  SELECT CASE
    WHEN NEW.cue_sheet_track_id IS NOT NULL
     AND NOT EXISTS (
       SELECT 1
       FROM cue_sheet_tracks ct
       JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
       JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
       JOIN active_cue_sheet_audio_files a
         ON a.audio_file_id=NEW.audio_file_id
        AND a.cue_sheet_id=cs.cue_sheet_id
        AND a.revision_id=ct.revision_id
       JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
       WHERE ct.cue_sheet_track_id=NEW.cue_sheet_track_id
         AND (
           (cs.source_kind='external'
             AND ct.file_reference_id IS NOT NULL
             AND m.source_id IS NOT NULL
             AND EXISTS (
               SELECT 1 FROM source_cue_sheet_file_resolutions sr
               WHERE sr.source_id=m.source_id
                 AND sr.cue_sheet_id=cs.cue_sheet_id
                 AND sr.revision_id=ct.revision_id
                 AND sr.file_reference_id=ct.file_reference_id
                 AND sr.resolution_status='resolved'
                 AND sr.audio_file_id=NEW.audio_file_id
             ))
           OR
           (cs.source_kind='embedded'
             AND ct.file_reference_id IS NULL
             AND m.source_id IS NULL
             AND cs.embedded_audio_file_id=NEW.audio_file_id)
         )
     )
      THEN RAISE(ABORT,'CUE segment does not match active layout resolution')
    WHEN NEW.cue_sheet_track_id IS NOT NULL
     AND NEW.is_active=1
     AND NOT EXISTS (
       SELECT 1
       FROM cue_sheet_tracks ct
       JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
       JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
       WHERE ct.cue_sheet_track_id=NEW.cue_sheet_track_id
         AND cs.last_applied_revision_id=ct.revision_id
     )
      THEN RAISE(ABORT,'cannot insert active segment for inactive CUE revision')
    WHEN NEW.cue_sheet_track_id IS NULL
     AND NEW.is_active=1
     AND EXISTS (
       SELECT 1 FROM active_cue_sheet_audio_files a
       WHERE a.audio_file_id=NEW.audio_file_id
     )
      THEN RAISE(ABORT,'whole-file segment cannot coexist with active CUE mapping')
  END;
END;

CREATE TRIGGER track_audio_file_segments_validate_update
BEFORE UPDATE OF is_active,audio_file_id,cue_sheet_track_id
ON track_audio_file_segments
BEGIN
  SELECT CASE
    WHEN NEW.cue_sheet_track_id IS NOT NULL
     AND NEW.is_active=1
     AND NOT EXISTS (
       SELECT 1
       FROM cue_sheet_tracks ct
       JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
       JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
       JOIN active_cue_sheet_audio_files a
         ON a.audio_file_id=NEW.audio_file_id
        AND a.cue_sheet_id=cs.cue_sheet_id
        AND a.revision_id=ct.revision_id
       JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
       WHERE ct.cue_sheet_track_id=NEW.cue_sheet_track_id
         AND cs.last_applied_revision_id=ct.revision_id
         AND (
           (cs.source_kind='external'
             AND ct.file_reference_id IS NOT NULL
             AND m.source_id IS NOT NULL
             AND EXISTS (
               SELECT 1 FROM source_cue_sheet_file_resolutions sr
               WHERE sr.source_id=m.source_id
                 AND sr.cue_sheet_id=cs.cue_sheet_id
                 AND sr.revision_id=ct.revision_id
                 AND sr.file_reference_id=ct.file_reference_id
                 AND sr.resolution_status='resolved'
                 AND sr.audio_file_id=NEW.audio_file_id
             ))
           OR
           (cs.source_kind='embedded'
             AND ct.file_reference_id IS NULL
             AND m.source_id IS NULL
             AND cs.embedded_audio_file_id=NEW.audio_file_id)
         )
     )
      THEN RAISE(ABORT,'cannot activate segment for inactive or mismatched CUE layout')
    WHEN NEW.cue_sheet_track_id IS NULL
     AND NEW.is_active=1
     AND EXISTS (
       SELECT 1 FROM active_cue_sheet_audio_files a
       WHERE a.audio_file_id=NEW.audio_file_id
     )
      THEN RAISE(ABORT,'whole-file segment cannot coexist with active CUE mapping')
  END;
END;

CREATE TRIGGER track_audio_file_segments_prevent_delete_active_cue
BEFORE DELETE ON track_audio_file_segments
WHEN OLD.is_active=1 AND OLD.cue_sheet_track_id IS NOT NULL
BEGIN
  SELECT RAISE(ABORT,'active CUE segment must be deactivated before deletion');
END;

CREATE TRIGGER track_audio_file_segments_no_overlap_insert
BEFORE INSERT ON track_audio_file_segments
WHEN NEW.is_active=1
 AND EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.audio_file_id=NEW.audio_file_id
     AND s.is_active=1
     AND (
       NEW.cue_sheet_track_id IS NULL
       OR s.cue_sheet_track_id IS NULL
       OR (
         NEW.start_sample<COALESCE(s.end_sample,9223372036854775807)
         AND s.start_sample<COALESCE(NEW.end_sample,9223372036854775807)
       )
     )
 )
BEGIN
  SELECT RAISE(ABORT,'active segment intervals overlap');
END;

CREATE TRIGGER track_audio_file_segments_no_overlap_update
BEFORE UPDATE OF is_active,start_sample,end_sample,audio_file_id,cue_sheet_track_id
ON track_audio_file_segments
WHEN NEW.is_active=1
 AND EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.audio_file_id=NEW.audio_file_id
     AND s.is_active=1
     AND s.segment_id<>NEW.segment_id
     AND (
       NEW.cue_sheet_track_id IS NULL
       OR s.cue_sheet_track_id IS NULL
       OR (
         NEW.start_sample<COALESCE(s.end_sample,9223372036854775807)
         AND s.start_sample<COALESCE(NEW.end_sample,9223372036854775807)
       )
     )
 )
BEGIN
  SELECT RAISE(ABORT,'active segment intervals overlap');
END;

CREATE TRIGGER track_audio_file_segments_bounds_insert
BEFORE INSERT ON track_audio_file_segments
WHEN NEW.cue_sheet_track_id IS NOT NULL
BEGIN
  SELECT CASE
    WHEN (SELECT total_samples FROM audio_files WHERE audio_file_id=NEW.audio_file_id) IS NOT NULL
     AND (
       NEW.end_sample IS NULL
       OR NEW.end_sample>(SELECT total_samples FROM audio_files WHERE audio_file_id=NEW.audio_file_id)
       OR NEW.start_sample>=(SELECT total_samples FROM audio_files WHERE audio_file_id=NEW.audio_file_id)
     )
      THEN RAISE(ABORT,'CUE segment boundaries exceed known AudioFile EOF')
  END;
END;

CREATE TRIGGER track_audio_file_segments_bounds_update
BEFORE UPDATE OF start_sample,end_sample,audio_file_id,cue_sheet_track_id
ON track_audio_file_segments
WHEN NEW.cue_sheet_track_id IS NOT NULL
BEGIN
  SELECT CASE
    WHEN (SELECT total_samples FROM audio_files WHERE audio_file_id=NEW.audio_file_id) IS NOT NULL
     AND (
       NEW.end_sample IS NULL
       OR NEW.end_sample>(SELECT total_samples FROM audio_files WHERE audio_file_id=NEW.audio_file_id)
       OR NEW.start_sample>=(SELECT total_samples FROM audio_files WHERE audio_file_id=NEW.audio_file_id)
     )
      THEN RAISE(ABORT,'CUE segment boundaries exceed known AudioFile EOF')
  END;
END;

CREATE TRIGGER audio_files_sample_rate_change_requires_revalidation
BEFORE UPDATE OF sample_rate ON audio_files
WHEN OLD.sample_rate IS NOT NULL
 AND NEW.sample_rate IS NOT OLD.sample_rate
 AND EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.audio_file_id=OLD.audio_file_id
     AND s.is_active=1
     AND s.cue_sheet_track_id IS NOT NULL
 )
BEGIN
  SELECT RAISE(ABORT,'changing sample_rate requires CUE layout revalidation');
END;

CREATE TRIGGER audio_files_total_samples_validate_embedded_leadout
BEFORE UPDATE OF total_samples ON audio_files
WHEN NEW.total_samples IS NOT NULL
 AND EXISTS (
   SELECT 1
   FROM active_cue_sheet_audio_files a
   JOIN cue_sheets cs ON cs.cue_sheet_id=a.cue_sheet_id
   JOIN cue_sheet_revisions r ON r.revision_id=a.revision_id
   WHERE a.audio_file_id=OLD.audio_file_id
     AND cs.source_kind='embedded'
     AND r.lead_out_value>NEW.total_samples
 )
BEGIN
  SELECT RAISE(ABORT,'new total_samples is shorter than active embedded CUESHEET lead-out');
END;

CREATE TRIGGER audio_files_total_samples_change_requires_revalidation
BEFORE UPDATE OF total_samples ON audio_files
WHEN OLD.total_samples IS NOT NULL
 AND NEW.total_samples IS NOT OLD.total_samples
 AND EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.audio_file_id=OLD.audio_file_id
     AND s.is_active=1
     AND s.cue_sheet_track_id IS NOT NULL
 )
BEGIN
  SELECT RAISE(ABORT,'changing known total_samples requires CUE layout revalidation');
END;

CREATE TRIGGER audio_files_total_samples_fill_final_segment
AFTER UPDATE OF total_samples ON audio_files
WHEN OLD.total_samples IS NULL
 AND NEW.total_samples IS NOT NULL
BEGIN
  UPDATE track_audio_file_segments
  SET end_sample=NEW.total_samples
  WHERE audio_file_id=NEW.audio_file_id
    AND is_active=1
    AND cue_sheet_track_id IS NOT NULL
    AND end_sample IS NULL
    AND EXISTS (
      SELECT 1
      FROM cue_sheet_tracks ct
      JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
      JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
      WHERE ct.cue_sheet_track_id=track_audio_file_segments.cue_sheet_track_id
        AND cs.source_kind='external'
    )
    AND NOT EXISTS (
      SELECT 1 FROM track_audio_file_segments later_s
      WHERE later_s.audio_file_id=NEW.audio_file_id
        AND later_s.is_active=1
        AND later_s.start_sample>track_audio_file_segments.start_sample
    );
END;


-- CUE-origin Track metadata must point to a CUE-derived segment.
-- Historical/inactive CUE segments remain valid provenance snapshots.
CREATE TRIGGER track_metadata_cue_origin_insert
BEFORE INSERT ON track_metadata
WHEN
  (NEW.title_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.title_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
  OR
  (NEW.year_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.year_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
  OR
  (NEW.genre_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.genre_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
  OR
  (NEW.comment_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.comment_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
BEGIN
  SELECT RAISE(ABORT,'CUE metadata origin must reference a CUE segment of the same Track');
END;

CREATE TRIGGER track_metadata_cue_origin_update
BEFORE UPDATE ON track_metadata
WHEN
  (NEW.title_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.title_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
  OR
  (NEW.year_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.year_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
  OR
  (NEW.genre_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.genre_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
  OR
  (NEW.comment_origin='cue' AND NOT EXISTS (
    SELECT 1 FROM track_audio_file_segments s
    WHERE s.segment_id=NEW.comment_source_segment_id
      AND s.track_id=NEW.track_id
      AND s.cue_sheet_track_id IS NOT NULL
  ))
BEGIN
  SELECT RAISE(ABORT,'CUE metadata origin must reference a CUE segment of the same Track');
END;

CREATE TRIGGER track_artists_cue_origin_insert
BEFORE INSERT ON track_artists
WHEN NEW.origin='cue'
 AND NOT EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.segment_id=NEW.source_segment_id
     AND s.track_id=NEW.track_id
     AND s.cue_sheet_track_id IS NOT NULL
 )
BEGIN
  SELECT RAISE(ABORT,'CUE artist origin must reference a CUE segment of the same Track');
END;

CREATE TRIGGER track_artists_cue_origin_update
BEFORE UPDATE ON track_artists
WHEN NEW.origin='cue'
 AND NOT EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.segment_id=NEW.source_segment_id
     AND s.track_id=NEW.track_id
     AND s.cue_sheet_track_id IS NOT NULL
 )
BEGIN
  SELECT RAISE(ABORT,'CUE artist origin must reference a CUE segment of the same Track');
END;

CREATE TRIGGER track_albums_cue_origin_insert
BEFORE INSERT ON track_albums
WHEN NEW.origin='cue'
 AND NOT EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.segment_id=NEW.source_segment_id
     AND s.track_id=NEW.track_id
     AND s.cue_sheet_track_id IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM cue_sheet_tracks ct
       JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
       JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
       WHERE ct.cue_sheet_track_id=s.cue_sheet_track_id
         AND cs.album_id=NEW.album_id
     )
 )
BEGIN
  SELECT RAISE(ABORT,'CUE album origin must reference a CUE segment of the same Track and Album');
END;

CREATE TRIGGER track_albums_cue_origin_update
BEFORE UPDATE ON track_albums
WHEN NEW.origin='cue'
 AND NOT EXISTS (
   SELECT 1 FROM track_audio_file_segments s
   WHERE s.segment_id=NEW.source_segment_id
     AND s.track_id=NEW.track_id
     AND s.cue_sheet_track_id IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM cue_sheet_tracks ct
       JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
       JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
       WHERE ct.cue_sheet_track_id=s.cue_sheet_track_id
         AND cs.album_id=NEW.album_id
     )
 )
BEGIN
  SELECT RAISE(ABORT,'CUE album origin must reference a CUE segment of the same Track and Album');
END;

-- Segment boundaries and physical identity are immutable after insertion.
-- An EOF end_sample may be filled once when total_samples becomes known.
CREATE TRIGGER track_audio_file_segments_boundaries_immutable
BEFORE UPDATE OF track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample
ON track_audio_file_segments
WHEN
  NEW.track_id IS NOT OLD.track_id
  OR NEW.audio_file_id IS NOT OLD.audio_file_id
  OR NEW.cue_sheet_track_id IS NOT OLD.cue_sheet_track_id
  OR NEW.start_sample IS NOT OLD.start_sample
  OR (
    NEW.end_sample IS NOT OLD.end_sample
    AND NOT (
      OLD.is_active=1
      AND OLD.end_sample IS NULL
      AND NEW.end_sample=(
        SELECT total_samples FROM audio_files
        WHERE audio_file_id=OLD.audio_file_id
      )
      AND NEW.end_sample IS NOT NULL
      AND EXISTS (
        SELECT 1
        FROM cue_sheet_tracks ct
        JOIN cue_sheet_revisions r ON r.revision_id=ct.revision_id
        JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
        WHERE ct.cue_sheet_track_id=OLD.cue_sheet_track_id
          AND cs.source_kind='external'
      )
      AND NOT EXISTS (
        SELECT 1 FROM track_audio_file_segments later_s
        WHERE later_s.audio_file_id=OLD.audio_file_id
          AND later_s.is_active=1
          AND later_s.start_sample>OLD.start_sample
      )
    )
  )
BEGIN
  SELECT RAISE(ABORT,'segment identity/boundaries are immutable except final EOF completion');
END;

-- An active CUE Track is part of the selected layout and cannot be deleted
-- independently. A replacement revision must deactivate its segment first.
CREATE TRIGGER tracks_prevent_delete_with_active_cue_segments
BEFORE DELETE ON tracks
WHEN EXISTS (
  SELECT 1
  FROM track_audio_file_segments s
  WHERE s.track_id=OLD.track_id
    AND s.is_active=1
    AND s.cue_sheet_track_id IS NOT NULL
)
BEGIN
  SELECT RAISE(ABORT,'Track with active CUE segments must be removed through CUE layout reconciliation');
END;

-- Replace v5 triggers: Track deletion clears both logical and physical selection.
DROP TRIGGER IF EXISTS clear_playback_state_before_track_delete;
CREATE TRIGGER clear_playback_state_before_track_delete
BEFORE DELETE ON tracks
BEGIN
  UPDATE playback_state
  SET current_track_id=NULL,
      current_segment_id=NULL
  WHERE current_track_id=OLD.track_id;
END;

-- AudioFile deletion clears only the selected Segment; the logical Track and
-- resume position remain available as an unavailable/resumable state.
DROP TRIGGER IF EXISTS clear_playback_audio_file_before_delete;
DROP TRIGGER IF EXISTS clear_playback_segment_before_audio_file_delete;
CREATE TRIGGER clear_playback_segment_before_audio_file_delete
BEFORE DELETE ON audio_files
BEGIN
  UPDATE playback_state
  SET current_segment_id=NULL,
      updated_at=CAST(strftime('%s','now') AS INTEGER)*1000
  WHERE current_segment_id IN (
    SELECT segment_id FROM track_audio_file_segments
    WHERE audio_file_id=OLD.audio_file_id
  );
END;


-- Album-level CUE provenance must come from a revision belonging to that Album.
CREATE TRIGGER albums_cue_title_source_insert
BEFORE INSERT ON albums
WHEN NEW.title_origin='cue'
 AND NOT EXISTS (
   SELECT 1
   FROM cue_sheet_revisions r
   JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
   WHERE r.revision_id=NEW.title_source_cue_revision_id
     AND cs.album_id=NEW.album_id
 )
BEGIN
  SELECT RAISE(ABORT,'CUE album title revision must belong to this Album');
END;

CREATE TRIGGER albums_cue_title_source_update
BEFORE UPDATE OF title_origin,title_source_cue_revision_id,album_id
ON albums
WHEN NEW.title_origin='cue'
 AND NOT EXISTS (
   SELECT 1
   FROM cue_sheet_revisions r
   JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
   WHERE r.revision_id=NEW.title_source_cue_revision_id
     AND cs.album_id=NEW.album_id
 )
BEGIN
  SELECT RAISE(ABORT,'CUE album title revision must belong to this Album');
END;

CREATE TRIGGER album_artists_cue_source_insert
BEFORE INSERT ON album_artists
WHEN NEW.origin='cue'
 AND NOT EXISTS (
   SELECT 1
   FROM cue_sheet_revisions r
   JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
   WHERE r.revision_id=NEW.source_cue_revision_id
     AND cs.album_id=NEW.album_id
 )
BEGIN
  SELECT RAISE(ABORT,'CUE Album Artist revision must belong to this Album');
END;

CREATE TRIGGER album_artists_cue_source_update
BEFORE UPDATE OF origin,source_cue_revision_id,album_id
ON album_artists
WHEN NEW.origin='cue'
 AND NOT EXISTS (
   SELECT 1
   FROM cue_sheet_revisions r
   JOIN cue_sheets cs ON cs.cue_sheet_id=r.cue_sheet_id
   WHERE r.revision_id=NEW.source_cue_revision_id
     AND cs.album_id=NEW.album_id
 )
BEGIN
  SELECT RAISE(ABORT,'CUE Album Artist revision must belong to this Album');
END;
