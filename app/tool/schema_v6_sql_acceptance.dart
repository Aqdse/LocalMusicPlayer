import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final root = _root();
  _immutableEvidence(root);
  _technicalChanges(root);
  _overlapAndBounds(root);
  _incompleteMultiFileActivation(root);
  _replacementRollback(root);
  stdout.writeln('Schema v6 SQL acceptance: ALL CHECKS PASSED');
}

void _immutableEvidence(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    _reject('resolved FILE evidence cannot be downgraded/remapped', () => db.execute("""
      UPDATE source_cue_sheet_file_resolutions
      SET resolution_status='missing',audio_file_id=NULL,location_id=NULL
      WHERE source_id='src' AND file_reference_id='fr'
    """));
    _reject('resolved FILE evidence cannot be deleted', () => db.execute("""
      DELETE FROM source_cue_sheet_file_resolutions
      WHERE source_id='src' AND file_reference_id='fr'
    """));
    _reject('CUE raw revision snapshot cannot be changed', () => db.execute("""
      UPDATE cue_sheet_revisions SET raw_content=X'44' WHERE revision_id='rev'
    """));
    _reject('CUE FILE declarations cannot be changed', () => db.execute("""
      UPDATE cue_sheet_file_references SET declared_file_name='other.flac' WHERE file_reference_id='fr'
    """));
    _reject('CUE TRACK declarations cannot be changed', () => db.execute("""
      UPDATE cue_sheet_tracks SET title='Changed' WHERE cue_sheet_track_id='ct'
    """));
  } finally { db.dispose(); }
}

void _technicalChanges(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    _reject('sample_rate change requires layout revalidation', () =>
      db.execute("UPDATE audio_files SET sample_rate=48000 WHERE audio_file_id='af'"));
    _reject('total_samples change requires layout revalidation', () =>
      db.execute("UPDATE audio_files SET total_samples=117599 WHERE audio_file_id='af'"));
    _check(db.select("SELECT 1 FROM audio_files WHERE audio_file_id='af' AND sample_rate=44100 AND total_samples=117600").isNotEmpty,
      'rejected technical changes preserve AudioFile snapshot');
  } finally { db.dispose(); }
}

void _overlapAndBounds(Directory root) {
  final db = _db(root);
  try {
    _external(db);
    db.execute("""
      INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
      VALUES ('ct-overlap','rev','fr',2,'AUDIO',10,'{"01":10}','Overlap');
      INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-overlap',1,1);
      INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
      VALUES ('seg-overlap','track-overlap','af','ct-overlap',5880,117600,0,1);
    """);
    _reject('overlapping active intervals are rejected', () =>
      db.execute("UPDATE track_audio_file_segments SET is_active=1 WHERE segment_id='seg-overlap'"));
    db.execute("""
      INSERT INTO cue_sheet_tracks(cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title)
      VALUES ('ct-oob','rev','fr',3,'AUDIO',199,'{"01":199}','Out of bounds');
      INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-oob',1,1);
    """);
    _reject('segment beyond known EOF is rejected', () => db.execute("""
      INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
      VALUES ('seg-oob','track-oob','af','ct-oob',117012,117601,0,1)
    """));
  } finally { db.dispose(); }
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
        () => db.execute("UPDATE cue_sheets SET last_applied_revision_id='rev' WHERE cue_sheet_id='cue'"),
      );
      _check(
        db.select("SELECT 1 FROM cue_sheets WHERE cue_sheet_id='cue' AND last_applied_revision_id IS NULL").isNotEmpty,
        secondFileResolved
            ? 'incomplete active mapping leaves revision pointer unchanged'
            : 'unresolved FILE leaves revision pointer unchanged',
      );
    } finally {
      db.dispose();
    }
  }
}

void _multiFilePendingLayout(Database db, {required bool secondFileResolved}) {
  db.execute("""
    BEGIN;
    INSERT INTO music_sources(source_id,source_uri,normalized_source_uri,display_name,source_type,access_status,is_enabled,added_at)
    VALUES ('src','C:/Music','c:/music','Music','folder','available',1,1);
    INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at)
    VALUES ('af1',44100,44100,1,1),('af2',44100,44100,1,1);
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
    VALUES ('ct1','rev','fr1',1,'AUDIO',0,'{"01":0}','One'),('ct2','rev','fr2',2,'AUDIO',0,'{"01":0}','Two');
    INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
    VALUES ('src','cue','rev','fr1','resolved','af1','loc1',1);
    INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
    VALUES ('m1','src','cue','rev','af1');
    INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
    VALUES ('af1','m1','cue','rev');
    INSERT INTO track_audio_file_segments(segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at)
    VALUES ('s1','t1','af1','ct1',0,44100,0,1);
  """);
  if (secondFileResolved) {
    db.execute("""
      INSERT INTO source_cue_sheet_file_resolutions(source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at)
      VALUES ('src','cue','rev','fr2','resolved','af2','loc2',1);
      INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
      VALUES ('m2','src','cue','rev','af2');
    """);
  }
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
               ('ct2-missing','rev2','fr2',2,'AUDIO',10,'{"01":10}','Missing segment');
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
      _reject('activation rejects incomplete pending segment set', () =>
        db.execute("UPDATE cue_sheets SET last_applied_revision_id='rev2' WHERE cue_sheet_id='cue'"));
      db.execute('ROLLBACK');
    } on Object {
      try { db.execute('ROLLBACK'); } on Object {}
      rethrow;
    }
    _check(db.select("SELECT 1 FROM cue_sheets WHERE cue_sheet_id='cue' AND last_applied_revision_id='rev'").isNotEmpty,
      'failed replacement preserves previous revision pointer');
    _check(db.select("SELECT 1 FROM active_cue_sheet_audio_files WHERE audio_file_id='af' AND membership_id='m' AND revision_id='rev'").isNotEmpty,
      'failed replacement restores previous active mapping');
    _check(db.select("SELECT 1 FROM track_audio_file_segments WHERE segment_id='seg' AND is_active=1").isNotEmpty,
      'failed replacement restores previous active segment');
  } finally { db.dispose(); }
}

void _external(Database db) {
  db.execute("""
    INSERT INTO music_sources(source_id,source_uri,normalized_source_uri,display_name,source_type,access_status,is_enabled,added_at)
    VALUES ('src','C:/Music','c:/music','Music','folder','available',1,1);
    INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at) VALUES ('af',44100,117600,1,1);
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
    VALUES ('seg','track','af','ct',0,117600,0,1);
    UPDATE cue_sheets SET last_applied_revision_id='rev' WHERE cue_sheet_id='cue';
    UPDATE cue_sheet_revisions SET status='active' WHERE revision_id='rev';
    UPDATE track_audio_file_segments SET is_active=1 WHERE segment_id='seg';
    COMMIT;
  """);
}

Database _db(Directory root) {
  final db = sqlite3.openInMemory();
  db.execute('PRAGMA foreign_keys=ON');
  db.execute(File('${root.path}/docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql').readAsStringSync());
  db.execute(File('${root.path}/docs/DECISIONS/SCHEMA_V6_SQL_TRIGGERS.sql').readAsStringSync());
  return db;
}

Directory _root() {
  var d = Directory.current.absolute;
  for (var i = 0; i < 5; i++) {
    if (File('${d.path}/docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql').existsSync()) return d;
    d = d.parent;
  }
  throw StateError('Run from repository root or app directory.');
}

void _check(bool ok, String label) {
  if (!ok) throw StateError('FAILED: $label');
  stdout.writeln('PASS: $label');
}

void _reject(String label, void Function() action) {
  try { action(); } on SqliteException {
    stdout.writeln('PASS: $label');
    return;
  }
  throw StateError('FAILED: expected SQL rejection: $label');
}
