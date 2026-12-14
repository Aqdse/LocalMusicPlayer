import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void main() {
  final root = _root();
  _sourceLocatorRepresentation(root);
  _finalEofCompletion(root);
  _immutableEvidence(root);
  _historicalCheckpointAfterSupersession(root);
  _sameSourceRollbackAtoBtoA(root);
  _crossSourceSupersession(root);
  _idempotentActivation(root);
  _unsupportedRevisionStatus(root);
  _technicalChanges(root);
  _pendingSampleRateRevalidation(root);
  _overlapAndBounds(root);
  _incompleteMultiFileActivation(root);
  _replacementRollback(root);
  stdout.writeln('Schema v6 SQL acceptance: ALL CHECKS PASSED');
}

void _finalEofCompletion(Directory root) {
  final activeDb = _db(root);
  try {
    _external(activeDb, unknownEof: true);
    activeDb.execute(
      "UPDATE audio_files SET total_samples=117600 WHERE audio_file_id='af'",
    );
    _check(
      activeDb
          .select(
            "SELECT 1 FROM track_audio_file_segments WHERE segment_id='seg' AND end_sample=117600",
          )
          .isNotEmpty,
      'newly known EOF completes the active final external CUE segment',
    );
  } finally {
    activeDb.close();
  }

  final inactiveDb = _db(root);
  try {
    _external(inactiveDb, unknownEof: true);
    inactiveDb.execute(
      "UPDATE track_audio_file_segments SET is_active=0 WHERE segment_id='seg'",
    );
    inactiveDb.execute(
      "UPDATE audio_files SET total_samples=117600 WHERE audio_file_id='af'",
    );
    _check(
      inactiveDb
          .select(
            "SELECT 1 FROM track_audio_file_segments WHERE segment_id='seg' AND end_sample IS NULL AND is_active=0",
          )
          .isNotEmpty,
      'EOF discovery leaves inactive historical CUE segment boundaries unchanged',
    );
    _reject(
      'inactive historical CUE segment cannot receive EOF completion',
      'segment identity/boundaries are immutable except final EOF completion',
      () => inactiveDb.execute(
        "UPDATE track_audio_file_segments SET end_sample=117600 WHERE segment_id='seg'",
      ),
    );
  } finally {
    inactiveDb.close();
  }
}

void _sourceLocatorRepresentation(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute(
      "UPDATE cue_sheets SET source_locator='C:\\Music\\album.cue' WHERE cue_sheet_id='cue'",
    );
    _check(
      db
          .select(
            "SELECT 1 FROM cue_sheets WHERE cue_sheet_id='cue' AND source_locator='C:\\Music\\album.cue' AND normalized_source_locator='c:/music/album.cue'",
          )
          .isNotEmpty,
      'raw CUE locator representation may change while normalized identity is stable',
    );
    _reject(
      'normalized CUE source identity cannot be changed',
      'CUE source identity is immutable',
      () => db.execute(
        "UPDATE cue_sheets SET normalized_source_locator='c:/music/renamed.cue' WHERE cue_sheet_id='cue'",
      ),
    );
  } finally {
    db.close();
  }
}

void _sameSourceRollbackAtoBtoA(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute('BEGIN');
    db.execute("""
      UPDATE track_audio_file_segments SET is_active=0 WHERE segment_id='seg';
      DELETE FROM active_cue_sheet_audio_files WHERE audio_file_id='af';
      INSERT INTO cue_sheet_revisions(
        revision_id,cue_sheet_id,content_hash,parser_version,status,
        diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding
      ) VALUES (
        'rev-b','cue',
        'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
        '1','validated','{}',2,X'42','cd_frames','utf8'
      );
      UPDATE source_cue_sheets
      SET last_resolution_status='eligible',last_evaluated_revision_id='rev-b'
      WHERE source_id='src' AND cue_sheet_id='cue';
      INSERT INTO cue_sheet_file_references(
        file_reference_id,revision_id,file_ordinal,declared_file_name,file_type
      ) VALUES ('fr-b','rev-b',0,'track.flac','WAVE');
      INSERT INTO cue_sheet_tracks(
        cue_sheet_track_id,revision_id,file_reference_id,track_number,
        track_type,index01_value,index_positions_json,title
      ) VALUES ('ct-b','rev-b','fr-b',1,'AUDIO',0,'{"01":0}','Revision B');
      INSERT INTO source_cue_sheet_file_resolutions(
        source_id,cue_sheet_id,revision_id,file_reference_id,
        resolution_status,audio_file_id,location_id,checked_at
      ) VALUES ('src','cue','rev-b','fr-b','resolved','af','loc',2);
      INSERT INTO cue_sheet_audio_files(
        membership_id,source_id,cue_sheet_id,revision_id,audio_file_id
      ) VALUES ('m-b','src','cue','rev-b','af');
      INSERT INTO active_cue_sheet_audio_files(
        audio_file_id,membership_id,cue_sheet_id,revision_id
      ) VALUES ('af','m-b','cue','rev-b');
      INSERT INTO tracks(track_id,created_at,updated_at)
      VALUES ('track-b',2,2);
      INSERT INTO track_audio_file_segments(
        segment_id,track_id,audio_file_id,cue_sheet_track_id,
        start_sample,end_sample,is_active,created_at
      ) VALUES ('seg-b','track-b','af','ct-b',0,117600,0,2);
      UPDATE cue_sheets
      SET last_applied_revision_id='rev-b'
      WHERE cue_sheet_id='cue';
      UPDATE track_audio_file_segments SET is_active=1
      WHERE segment_id='seg-b';
      UPDATE cue_sheet_revisions SET status='superseded'
      WHERE revision_id='rev';
      UPDATE cue_sheet_revisions SET status='active'
      WHERE revision_id='rev-b';
    """);

    _check(
      db.select("""
        SELECT 1
        FROM cue_sheets cs
        JOIN cue_sheet_revisions r
          ON r.revision_id=cs.last_applied_revision_id
        JOIN active_cue_sheet_audio_files a
          ON a.cue_sheet_id=cs.cue_sheet_id
         AND a.revision_id=r.revision_id
        JOIN track_audio_file_segments s
          ON s.audio_file_id=a.audio_file_id
         AND s.is_active=1
        WHERE cs.cue_sheet_id='cue'
          AND cs.last_applied_revision_id='rev-b'
          AND r.status='active'
          AND s.segment_id='seg-b'
      """).isNotEmpty,
      'same-source replacement selects revision B and its active layout',
    );

    db.execute("""
      UPDATE track_audio_file_segments SET is_active=0
      WHERE segment_id='seg-b';
      DELETE FROM active_cue_sheet_audio_files
      WHERE audio_file_id='af' AND revision_id='rev-b';
      INSERT INTO active_cue_sheet_audio_files(
        audio_file_id,membership_id,cue_sheet_id,revision_id
      ) VALUES ('af','m','cue','rev');
      UPDATE source_cue_sheets
      SET last_resolution_status='eligible',last_evaluated_revision_id='rev'
      WHERE source_id='src' AND cue_sheet_id='cue';
      UPDATE cue_sheets
      SET last_applied_revision_id='rev'
      WHERE cue_sheet_id='cue';
      UPDATE track_audio_file_segments SET is_active=1
      WHERE segment_id='seg';
      UPDATE cue_sheet_revisions SET status='superseded'
      WHERE revision_id='rev-b';
      UPDATE cue_sheet_revisions SET status='active'
      WHERE revision_id='rev';
    """);
    _check(
      db.select("""
        SELECT 1
        FROM cue_sheets cs
        JOIN cue_sheet_revisions selected
          ON selected.revision_id=cs.last_applied_revision_id
        JOIN active_cue_sheet_audio_files a
          ON a.cue_sheet_id=cs.cue_sheet_id
         AND a.revision_id=selected.revision_id
        JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
        JOIN track_audio_file_segments s
          ON s.audio_file_id=a.audio_file_id
         AND s.cue_sheet_track_id='ct'
        WHERE cs.cue_sheet_id='cue'
          AND cs.last_applied_revision_id='rev'
          AND selected.status='active'
          AND m.source_id='src'
          AND s.segment_id='seg'
          AND s.is_active=1
      """).isNotEmpty,
      'same-source rollback A-to-B-to-A reactivates immutable revision A and its original segment',
    );
    _check(
      db.select("""
        SELECT 1 FROM cue_sheet_revisions
        WHERE revision_id='rev-b' AND status='superseded'
      """).isNotEmpty,
      'same-source rollback preserves revision B as superseded history',
    );
  } finally {
    db.close();
  }
}

void _crossSourceSupersession(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute('BEGIN');
    db.execute("""
      INSERT INTO music_sources(
        source_id,source_uri,normalized_source_uri,display_name,
        source_type,access_status,is_enabled,added_at
      ) VALUES (
        'src2','D:/Music','d:/music','Second Music Source',
        'folder','available',1,2
      );
      INSERT INTO source_audio_files(
        source_id,audio_file_id,location_id,relative_path,
        first_seen_at,last_seen_at,presence_status
      ) VALUES ('src2','af','loc','track.flac',2,2,'present');
      INSERT INTO cue_sheets(
        cue_sheet_id,source_kind,source_locator,normalized_source_locator,
        created_at,updated_at
      ) VALUES (
        'cue2','external','D:/Music/album.cue','d:/music/album.cue',2,2
      );
      INSERT INTO cue_sheet_revisions(
        revision_id,cue_sheet_id,content_hash,parser_version,status,
        diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding
      ) VALUES (
        'rev2','cue2',
        'cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc',
        '1','validated','{}',2,X'44','cd_frames','utf8'
      );
      INSERT INTO source_cue_sheets(
        source_id,cue_sheet_id,cue_relative_path,first_seen_at,last_seen_at,
        presence_status,last_resolution_status,last_evaluated_revision_id
      ) VALUES ('src2','cue2','album.cue',2,2,'present','eligible','rev2');
      INSERT INTO cue_sheet_file_references(
        file_reference_id,revision_id,file_ordinal,declared_file_name,file_type
      ) VALUES ('fr2','rev2',0,'track.flac','WAVE');
      INSERT INTO cue_sheet_tracks(
        cue_sheet_track_id,revision_id,file_reference_id,track_number,
        track_type,index01_value,index_positions_json,title
      ) VALUES ('ct2','rev2','fr2',1,'AUDIO',0,'{"01":0}','Source 2 layout');
      INSERT INTO source_cue_sheet_file_resolutions(
        source_id,cue_sheet_id,revision_id,file_reference_id,
        resolution_status,audio_file_id,location_id,checked_at
      ) VALUES ('src2','cue2','rev2','fr2','resolved','af','loc',2);
      INSERT INTO cue_sheet_audio_files(
        membership_id,source_id,cue_sheet_id,revision_id,audio_file_id
      ) VALUES ('m2','src2','cue2','rev2','af');
      INSERT INTO tracks(track_id,created_at,updated_at)
      VALUES ('track2',2,2);

      UPDATE track_audio_file_segments SET is_active=0
      WHERE segment_id='seg';
      DELETE FROM active_cue_sheet_audio_files
      WHERE audio_file_id='af' AND cue_sheet_id='cue';
      UPDATE cue_sheet_revisions SET status='superseded'
      WHERE revision_id='rev';

      INSERT INTO active_cue_sheet_audio_files(
        audio_file_id,membership_id,cue_sheet_id,revision_id
      ) VALUES ('af','m2','cue2','rev2');
      INSERT INTO track_audio_file_segments(
        segment_id,track_id,audio_file_id,cue_sheet_track_id,
        start_sample,end_sample,is_active,created_at
      ) VALUES ('seg2','track2','af','ct2',0,117600,0,2);
      UPDATE cue_sheets SET last_applied_revision_id='rev2'
      WHERE cue_sheet_id='cue2';
      UPDATE track_audio_file_segments SET is_active=1
      WHERE segment_id='seg2';
      UPDATE cue_sheet_revisions SET status='active'
      WHERE revision_id='rev2';
    """);
    _check(
      db.select("""
        SELECT 1
        FROM cue_sheets old_cs
        JOIN cue_sheet_revisions old_r
          ON old_r.revision_id=old_cs.last_applied_revision_id
        WHERE old_cs.cue_sheet_id='cue'
          AND old_cs.last_applied_revision_id='rev'
          AND old_r.status='superseded'
      """).isNotEmpty,
      'cross-source supersession retains the displaced CUE source historical checkpoint',
    );
    _check(
      db.select("""
        SELECT 1
        FROM active_cue_sheet_audio_files a
        JOIN cue_sheet_audio_files m ON m.membership_id=a.membership_id
        JOIN track_audio_file_segments s
          ON s.audio_file_id=a.audio_file_id AND s.is_active=1
        WHERE a.audio_file_id='af'
          AND a.cue_sheet_id='cue2'
          AND a.revision_id='rev2'
          AND m.source_id='src2'
          AND s.segment_id='seg2'
      """).isNotEmpty,
      'cross-source supersession atomically transfers the active AudioFile layout to the winning Source',
    );
    _check(
      db.select("""
        SELECT 1 FROM active_cue_sheet_audio_files
        WHERE audio_file_id='af' AND cue_sheet_id='cue'
      """).isEmpty,
      'cross-source supersession leaves no active mapping for the displaced CUE source',
    );
  } finally {
    db.close();
  }
}

void _idempotentActivation(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute(
      "UPDATE cue_sheets SET last_applied_revision_id='rev' WHERE cue_sheet_id='cue'",
    );
    _check(
      db
          .select(
            "SELECT 1 FROM cue_sheets WHERE cue_sheet_id='cue' AND last_applied_revision_id='rev'",
          )
          .isNotEmpty,
      'reapplying the selected CUE revision is an idempotent no-op',
    );
  } finally {
    db.close();
  }
}

void _historicalCheckpointAfterSupersession(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute("""
      UPDATE track_audio_file_segments
      SET is_active=0
      WHERE segment_id='seg';
      DELETE FROM active_cue_sheet_audio_files
      WHERE audio_file_id='af';
      UPDATE cue_sheet_revisions
      SET status='validated'
      WHERE revision_id='rev';
    """);
    _check(
      db.select("""
        SELECT 1
        FROM cue_sheets cs
        JOIN cue_sheet_revisions r
          ON r.revision_id=cs.last_applied_revision_id
        WHERE cs.cue_sheet_id='cue'
          AND cs.last_applied_revision_id='rev'
          AND r.status='validated'
      """).isNotEmpty,
      'superseded layout returns revision to validated while preserving historical checkpoint',
    );
    db.execute(
      "UPDATE cue_sheet_revisions SET status='superseded' WHERE revision_id='rev'",
    );
    _reject(
      'superseded CUE revision cannot become active without a selected mapping',
      'applied CUE revision status cannot be reopened or downgraded',
      () => db.execute(
        "UPDATE cue_sheet_revisions SET status='active' WHERE revision_id='rev'",
      ),
    );
    _reject(
      'historical checkpoint still protects immutable CUE declarations',
      'CUE revision declarations are immutable after activation',
      () => db.execute("""
        INSERT INTO cue_sheet_file_references(
          file_reference_id,revision_id,file_ordinal,declared_file_name,file_type
        ) VALUES ('fr-late','rev',1,'late.flac','WAVE')
      """),
    );
  } finally {
    db.close();
  }
}

void _immutableEvidence(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    _reject(
      'resolved FILE evidence cannot be downgraded/remapped',
      'resolved FILE mapping cannot be downgraded or remapped',
      () => db.execute("""
      UPDATE source_cue_sheet_file_resolutions
      SET resolution_status='missing',audio_file_id=NULL,location_id=NULL
      WHERE source_id='src' AND file_reference_id='fr'
    """),
    );
    _reject(
      'Source-CUE association identity cannot be reassigned',
      'Source-CUE association identity is immutable',
      () => db.execute("""
      UPDATE source_cue_sheets SET cue_sheet_id='cue-other'
      WHERE source_id='src' AND cue_sheet_id='cue'
    """),
    );
    _reject(
      'resolved FILE evidence identity cannot be reassigned',
      'resolved FILE mapping cannot be downgraded or remapped',
      () => db.execute("""
      UPDATE source_cue_sheet_file_resolutions
      SET file_reference_id='other'
      WHERE source_id='src' AND file_reference_id='fr'
    """),
    );
    _reject(
      'resolved FILE evidence cannot be deleted',
      'resolved FILE resolution evidence cannot be deleted',
      () => db.execute("""
      DELETE FROM source_cue_sheet_file_resolutions
      WHERE source_id='src' AND file_reference_id='fr'
    """),
    );
    _reject(
      'CUE raw revision snapshot cannot be changed',
      'CUE revision source snapshot is immutable',
      () => db.execute("""
      UPDATE cue_sheet_revisions SET raw_content=X'44' WHERE revision_id='rev'
    """),
    );
    db.execute("""
      UPDATE cue_sheet_revisions SET diagnostics_json='{"review":"updated"}'
      WHERE revision_id='rev'
    """);
    _check(
      db
          .select(
            "SELECT 1 FROM cue_sheet_revisions WHERE revision_id='rev' AND diagnostics_json='{\"review\":\"updated\"}'",
          )
          .isNotEmpty,
      'CUE revision diagnostics remain updateable',
    );
    _reject(
      'CUE FILE declarations cannot be changed',
      'CUE FILE declarations are immutable',
      () => db.execute("""
      UPDATE cue_sheet_file_references SET declared_file_name='other.flac' WHERE file_reference_id='fr'
    """),
    );
    _reject(
      'CUE TRACK declarations cannot be changed',
      'CUE TRACK declarations are immutable',
      () => db.execute("""
      UPDATE cue_sheet_tracks SET title='Changed' WHERE cue_sheet_track_id='ct'
    """),
    );
    _reject(
      'active CUE revision cannot be reopened as validated',
      'applied CUE revision status cannot be reopened',
      () => db.execute("""
      UPDATE cue_sheet_revisions SET status='validated' WHERE revision_id='rev'
    """),
    );
    _reject(
      'active CUE FILE declarations cannot be extended',
      'CUE revision declarations are immutable after activation',
      () => db.execute("""
      INSERT INTO cue_sheet_file_references(file_reference_id,revision_id,file_ordinal,declared_file_name,file_type)
      VALUES ('fr-late','rev',1,'late.flac','WAVE')
    """),
    );
    _reject(
      'active CUE TRACK declarations cannot be extended',
      'CUE revision declarations are immutable after activation',
      () => db.execute("""
      INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
      VALUES ('ct-late','rev','fr',2,'AUDIO',10,'{"01":10}','Late track')
    """),
    );
    db.execute("""
      BEGIN;
      INSERT INTO music_sources(source_id,source_uri,normalized_source_uri,display_name,source_type,access_status,is_enabled,added_at)
      VALUES ('src2','D:/Music','d:/music','Second Music Source','folder','available',1,1);
      INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at)
      VALUES ('af2',44100,117600,1,1);
      INSERT INTO audio_file_locations(location_id,audio_file_id,location_uri,normalized_uri,display_name,is_current,valid_from)
      VALUES ('loc2','af2','D:/Music/track.flac','d:/music/track.flac','track.flac',1,1);
      INSERT INTO source_audio_files(source_id,audio_file_id,location_id,relative_path,first_seen_at,last_seen_at,presence_status)
      VALUES ('src2','af2','loc2','track.flac',1,1,'present');
      INSERT INTO source_cue_sheets(source_id,cue_sheet_id,cue_relative_path,first_seen_at,last_seen_at,presence_status,last_resolution_status,last_evaluated_revision_id)
      VALUES ('src2','cue','album.cue',1,1,'present','eligible','rev');
      INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
      VALUES ('src2','cue','rev','fr','resolved','af2','loc2',1);
      INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
      VALUES ('m2','src2','cue','rev','af2');
      COMMIT;
    """);
    db.execute(
      "UPDATE track_audio_file_segments SET is_active=0 WHERE segment_id='seg'",
    );
    _reject(
      'selected CUE revision mapping cannot be extended after segment deactivation',
      'cannot extend the selected CUE revision mapping',
      () => db.execute("""
      INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
      VALUES ('af2','m2','cue','rev')
    """),
    );
    db.execute("""
      INSERT INTO cue_sheets(cue_sheet_id,source_kind,source_locator,normalized_source_locator,created_at,updated_at)
      VALUES ('cue-old','external','C:/Music/old.cue','c:/music/old.cue',1,1);
    """);
    _reject(
      'new CUE revision cannot be inserted as already superseded',
      'new CUE revision cannot be inserted as already applied',
      () => db.execute("""
      INSERT INTO cue_sheet_revisions(revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding)
      VALUES ('rev-old','cue-old','ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff','1','superseded','{}',1,X'46','cd_frames','utf8')
    """),
    );
    db.execute("""
      INSERT INTO cue_sheet_revisions(revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding)
      VALUES ('rev-old','cue-old','ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff','1','conflict','{}',1,X'46','cd_frames','utf8');
      UPDATE cue_sheet_revisions SET status='superseded' WHERE revision_id='rev-old';
    """);
    _reject(
      'superseded CUE revision cannot be reopened as validated',
      'applied CUE revision status cannot be reopened',
      () => db.execute("""
      UPDATE cue_sheet_revisions SET status='validated' WHERE revision_id='rev-old'
    """),
    );
    _reject(
      'superseded CUE FILE declarations remain immutable',
      'CUE revision declarations are immutable after activation',
      () => db.execute("""
      INSERT INTO cue_sheet_file_references(file_reference_id,revision_id,file_ordinal,declared_file_name,file_type)
      VALUES ('fr-old','rev-old',0,'old.flac','WAVE')
    """),
    );
  } finally {
    db.close();
  }
}

void _unsupportedRevisionStatus(Directory root) {
  final db = _db(root);
  try {
    db.execute("""
      INSERT INTO cue_sheets(cue_sheet_id,source_kind,source_locator,normalized_source_locator,created_at,updated_at)
      VALUES ('cue-unsupported','external','C:/Music/unsupported.cue','c:/music/unsupported.cue',1,1);
      INSERT INTO cue_sheet_revisions(revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding)
      VALUES ('rev-unsupported','cue-unsupported','bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb','decoder-none','unsupported','{}',1,X'42','cd_frames','unsupported');
    """);
    _reject(
      'unsupported CUE revision cannot be marked validated by UPDATE',
      'undecodable external CUE revision cannot leave unsupported status',
      () => db.execute("""
        UPDATE cue_sheet_revisions SET status='validated'
        WHERE revision_id='rev-unsupported'
      """),
    );
  } finally {
    db.close();
  }
}

void _technicalChanges(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    _reject(
      'sample_rate change requires layout revalidation',
      'changing sample_rate requires CUE layout revalidation',
      () => db.execute(
        "UPDATE audio_files SET sample_rate=48000 WHERE audio_file_id='af'",
      ),
    );
    _reject(
      'total_samples change requires layout revalidation',
      'changing known total_samples requires CUE layout revalidation',
      () => db.execute(
        "UPDATE audio_files SET total_samples=117599 WHERE audio_file_id='af'",
      ),
    );
    _check(
      db
          .select(
            "SELECT 1 FROM audio_files WHERE audio_file_id='af' AND sample_rate=44100 AND total_samples=117600",
          )
          .isNotEmpty,
      'rejected technical changes preserve AudioFile snapshot',
    );
  } finally {
    db.close();
  }
}

void _pendingSampleRateRevalidation(Directory root) {
  final db = _db(root);
  try {
    _multiFilePendingLayout(db, secondFileResolved: true);
    db.execute("""
      INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
      VALUES ('af2','m2','cue','rev');
      INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
      VALUES ('s2','t2','af2','ct2',0,44100,0,1);
      UPDATE audio_files SET sample_rate=48000 WHERE audio_file_id='af1';
    """);
    _reject(
      'pending CUE start boundary is revalidated after sample_rate change',
      'segment start_sample must equal normalized INDEX 01',
      () => db.execute(
        "UPDATE cue_sheets SET last_applied_revision_id='rev' WHERE cue_sheet_id='cue'",
      ),
    );
    db.execute('ROLLBACK');
  } finally {
    db.close();
  }
}

void _overlapAndBounds(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    _reject(
      'CUE segment Track identity cannot be reassigned',
      'segment identity/boundaries are immutable except final EOF completion',
      () => db.execute("""
      UPDATE track_audio_file_segments
      SET track_id='different-track'
      WHERE segment_id='seg'
    """),
    );
    _reject(
      'segment beyond known EOF is rejected',
      'CUE segment boundaries exceed known AudioFile EOF',
      () => db.execute("""
      INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
      VALUES ('seg-oob-attempt','track-oob','af','ct-oob',0,117601,0,2)
    """),
    );
  } finally {
    db.close();
  }
}

void _incompleteMultiFileActivation(Directory root) {
  for (final secondFileResolved in [false, true]) {
    final db = _db(root);
    try {
      _multiFilePendingLayout(db, secondFileResolved: secondFileResolved);
      _reject(
        secondFileResolved
            ? 'multi-file CUE cannot activate with missing active membership mapping'
            : 'multi-file CUE cannot activate with an unresolved FILE reference',
        secondFileResolved
            ? 'active mapping must cover exactly one selected Source membership'
            : 'external FILE references are incomplete or unused',
        () => db.execute(
          "UPDATE cue_sheets SET last_applied_revision_id='rev' WHERE cue_sheet_id='cue'",
        ),
      );
      _check(
        db
            .select(
              "SELECT 1 FROM cue_sheets WHERE cue_sheet_id='cue' AND last_applied_revision_id IS NULL",
            )
            .isNotEmpty,
        secondFileResolved
            ? 'incomplete active mapping leaves revision pointer unchanged'
            : 'unresolved FILE leaves revision pointer unchanged',
      );
      // The pending active mappings intentionally violate the deferred
      // revision-pointer FK until activation succeeds. The activation trigger
      // must reject this incomplete layout before the transaction can commit.
      db.execute('ROLLBACK');
    } finally {
      db.close();
    }
  }
}

void _multiFilePendingLayout(Database db, {required bool secondFileResolved}) {
  db.execute("""
    BEGIN;
    INSERT INTO music_sources(source_id,source_uri,normalized_source_uri,display_name,source_type,access_status,is_enabled,added_at)
    VALUES ('src','C:/Music','c:/music','Music','folder','available',1,1);
    INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at)
    VALUES ('af1',44100,88200,1,1),('af2',44100,44100,1,1);
    INSERT INTO audio_file_locations(location_id,audio_file_id,location_uri,normalized_uri,display_name,is_current,valid_from)
    VALUES ('loc1','af1','C:/Music/one.flac','c:/music/one.flac','one.flac',1,1),
           ('loc2','af2','C:/Music/two.flac','c:/music/two.flac','two.flac',1,1);
    INSERT INTO source_audio_files(source_id,audio_file_id,location_id,relative_path,first_seen_at,last_seen_at,presence_status)
    VALUES ('src','af1','loc1','one.flac',1,1,'present'),('src','af2','loc2','two.flac',1,1,'present');
    INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('t1',1,1),('t2',1,1);
    INSERT INTO cue_sheets(cue_sheet_id,source_kind,source_locator,normalized_source_locator,created_at,updated_at)
    VALUES ('cue','external','C:/Music/album.cue','c:/music/album.cue',1,1);
    INSERT INTO cue_sheet_revisions(revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding)
    VALUES ('rev','cue','eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee','1','validated','{}',1,X'45','cd_frames','utf8');
    INSERT INTO source_cue_sheets(source_id,cue_sheet_id,cue_relative_path,first_seen_at,last_seen_at,presence_status,last_resolution_status,last_evaluated_revision_id)
    VALUES ('src','cue','album.cue',1,1,'present','eligible','rev');
    INSERT INTO cue_sheet_file_references(file_reference_id,revision_id,file_ordinal,declared_file_name,file_type)
    VALUES ('fr1','rev',0,'one.flac','WAVE'),('fr2','rev',1,'two.flac','WAVE');
    INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
    VALUES ('ct1','rev','fr1',1,'AUDIO',75,'{"01":75}','One'),('ct2','rev','fr2',2,'AUDIO',0,'{"01":0}','Two');
    INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
    VALUES ('src','cue','rev','fr1','resolved','af1','loc1',1);
    INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
    VALUES ('m1','src','cue','rev','af1');
    INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
    VALUES ('af1','m1','cue','rev');
    INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
    VALUES ('s1','t1','af1','ct1',44100,88200,0,1);
  """);
  if (secondFileResolved) {
    db.execute("""
      INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
      VALUES ('src','cue','rev','fr2','resolved','af2','loc2',1);
      INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
      VALUES ('m2','src','cue','rev','af2');
    """);
  }
  // Keep the transaction open: activation is tested by the caller, and the
  // deferred FK is expected to remain unresolved until the revision pointer
  // is switched. The caller rolls back after asserting rejection.
}

void _replacementRollback(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute('BEGIN');
    try {
      db.execute("""
        UPDATE track_audio_file_segments SET is_active=0 WHERE segment_id='seg';
        DELETE FROM active_cue_sheet_audio_files WHERE audio_file_id='af';
        INSERT INTO cue_sheet_revisions(revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding)
        VALUES ('rev2','cue','dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd','1','validated','{}',2,X'44','cd_frames','utf8');
        UPDATE source_cue_sheets SET last_resolution_status='eligible',last_evaluated_revision_id='rev2'
        WHERE source_id='src' AND cue_sheet_id='cue';
        INSERT INTO cue_sheet_file_references(file_reference_id,revision_id,file_ordinal,declared_file_name,file_type)
        VALUES ('fr2','rev2',0,'track.flac','WAVE');
        INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
        VALUES ('ct2','rev2','fr2',1,'AUDIO',0,'{"01":0}','Replacement'),
               ('ct2-missing','rev2','fr2',2,'AUDIO',0,'{"01":0}','Missing segment');
        INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
        VALUES ('src','cue','rev2','fr2','resolved','af','loc',2);
        INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
        VALUES ('m2','src','cue','rev2','af');
        INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
        VALUES ('af','m2','cue','rev2');
      """);
      db.execute("""
        INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
        VALUES ('s2','track','af','ct2',0,117600,0,2)
      """);
      _reject(
        'activation rejects incomplete pending segment set',
        'pending segment set does not cover every CUE TRACK',
        () => db.execute(
          "UPDATE cue_sheets SET last_applied_revision_id='rev2' WHERE cue_sheet_id='cue'",
        ),
      );
      db.execute("""
        INSERT INTO tracks(track_id,created_at,updated_at)
        VALUES ('track2-missing',2,2);
        INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
        VALUES ('s2-missing','track2-missing','af','ct2-missing',0,117600,0,2);
      """);
      _reject(
        'activation rejects overlapping pending CUE intervals',
        'pending CUE segment intervals overlap',
        () => db.execute(
          "UPDATE cue_sheets SET last_applied_revision_id='rev2' WHERE cue_sheet_id='cue'",
        ),
      );
      db.execute('ROLLBACK');
    } on Object {
      try {
        db.execute('ROLLBACK');
      } on Object {
        /* Rollback may already have completed; preserve the original error. */
      }
      rethrow;
    }
    _check(
      db
          .select(
            "SELECT 1 FROM cue_sheets WHERE cue_sheet_id='cue' AND last_applied_revision_id='rev'",
          )
          .isNotEmpty,
      'failed replacement preserves previous revision pointer',
    );
    _check(
      db
          .select(
            "SELECT 1 FROM active_cue_sheet_audio_files WHERE audio_file_id='af' AND membership_id='m' AND revision_id='rev'",
          )
          .isNotEmpty,
      'failed replacement restores previous active mapping',
    );
    _check(
      db
          .select(
            "SELECT 1 FROM track_audio_file_segments WHERE segment_id='seg' AND is_active=1",
          )
          .isNotEmpty,
      'failed replacement restores previous active segment',
    );
  } finally {
    db.close();
  }
}

void _external(
  Database db, {
  bool includeBoundaryTracks = false,
  bool unknownEof = false,
}) {
  db.execute("""
    BEGIN;
    INSERT INTO music_sources(source_id,source_uri,normalized_source_uri,display_name,source_type,access_status,is_enabled,added_at)
    VALUES ('src','C:/Music','c:/music','Music','folder','available',1,1);
    INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at) VALUES ('af',44100,${unknownEof ? 'NULL' : '117600'},1,1);
    INSERT INTO audio_file_locations(location_id,audio_file_id,location_uri,normalized_uri,display_name,is_current,valid_from)
    VALUES ('loc','af','C:/Music/track.flac','c:/music/track.flac','track.flac',1,1);
    INSERT INTO source_audio_files(source_id,audio_file_id,location_id,relative_path,first_seen_at,last_seen_at,presence_status)
    VALUES ('src','af','loc','track.flac',1,1,'present');
    INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track',1,1);
    INSERT INTO cue_sheets(cue_sheet_id,source_kind,source_locator,normalized_source_locator,created_at,updated_at)
    VALUES ('cue','external','C:/Music/album.cue','c:/music/album.cue',1,1);
    INSERT INTO cue_sheet_revisions(revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,raw_content,source_time_unit,source_encoding)
    VALUES ('rev','cue','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','1','validated','{}',1,X'43','cd_frames','utf8');
    INSERT INTO source_cue_sheets(source_id,cue_sheet_id,cue_relative_path,first_seen_at,last_seen_at,presence_status,last_resolution_status,last_evaluated_revision_id)
    VALUES ('src','cue','album.cue',1,1,'present','eligible','rev');
    INSERT INTO cue_sheet_file_references(file_reference_id,revision_id,file_ordinal,declared_file_name,file_type)
    VALUES ('fr','rev',0,'track.flac','WAVE');
    INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
    VALUES ('ct','rev','fr',1,'AUDIO',0,'{"01":0}','Track');
    INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
    VALUES ('src','cue','rev','fr','resolved','af','loc',1);
    INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
    VALUES ('m','src','cue','rev','af');
    INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
    VALUES ('af','m','cue','rev');
    INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
    VALUES ('seg','track','af','ct',0,${unknownEof ? 'NULL' : '117600'},0,1);
    ${includeBoundaryTracks ? """
    INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
    VALUES ('ct-overlap','rev','fr',2,'AUDIO',0,'{"01":0}','Overlap');
    INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-overlap',1,1);
    INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
    VALUES ('seg-overlap','track-overlap','af','ct-overlap',0,117600,0,1);
    INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
    VALUES ('ct-oob','rev','fr',3,'AUDIO',0,'{"01":0}','Out of bounds');
    INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-oob',1,1);
    INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
    VALUES ('seg-oob','track-oob','af','ct-oob',0,117600,0,1);
    """ : ""}
    UPDATE cue_sheets SET last_applied_revision_id='rev' WHERE cue_sheet_id='cue';
    UPDATE cue_sheet_revisions SET status='active' WHERE revision_id='rev';
    UPDATE track_audio_file_segments SET is_active=1 WHERE segment_id='seg';
    COMMIT;
  """);
}

Database _db(Directory root) {
  final db = sqlite3.openInMemory();
  db.execute('PRAGMA foreign_keys=ON');
  db.execute(
    File('${root.path}/docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql')
        .readAsStringSync(),
  );
  db.execute(
    File('${root.path}/docs/DECISIONS/SCHEMA_V6_SQL_TRIGGERS.sql')
        .readAsStringSync(),
  );
  return db;
}

Directory _root() {
  var d = Directory.current.absolute;
  for (var i = 0; i < 5; i++) {
    if (File('${d.path}/docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql')
        .existsSync()) {
      return d;
    }
    d = d.parent;
  }
  throw StateError('Run from repository root or app directory.');
}

void _check(bool ok, String label) {
  if (!ok) throw StateError('FAILED: $label');
  stdout.writeln('PASS: $label');
}

void _reject(String label, String expectedMessage, void Function() action) {
  try {
    action();
  } on SqliteException catch (error) {
    if (!error.message.contains(expectedMessage)) {
      throw StateError(
        'FAILED: $label. Expected "$expectedMessage", '
        'got "${error.message}"',
      );
    }
    stdout.writeln('PASS: $label');
    return;
  }
  throw StateError('FAILED: expected SQL rejection: $label');
}
