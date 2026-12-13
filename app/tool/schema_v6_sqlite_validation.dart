import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void main() {
  final root = _findRoot();
  final db = sqlite3.openInMemory();
  try {
    db.execute('PRAGMA foreign_keys=ON;');
    db.execute(File('${root.path}/docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql').readAsStringSync());
    db.execute(File('${root.path}/docs/DECISIONS/SCHEMA_V6_SQL_TRIGGERS.sql').readAsStringSync());

    final tables = db.select("""
      SELECT name FROM sqlite_master
      WHERE type='table' AND name NOT LIKE 'sqlite_%'
    """).map((r) => r['name'] as String).toSet();
    _check(tables.length == 34, '34 target tables');
    _check(tables.contains('source_cue_sheet_file_resolutions'), 'Source-specific FILE resolution');
    _check(tables.contains('track_segment_preferences'), 'segment preferences table');

    final audioColumns = db.select('PRAGMA table_info(audio_files)')
        .map((r) => r['name'] as String).toSet();
    _check(!audioColumns.contains('track_id'), 'audio_files has no track_id');
    _check(audioColumns.contains('total_samples'), 'audio_files.total_samples exists');

    _insertExternalFixture(db);
    db.execute("INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-other',1,1)");

    _fails('active CUE mapping cannot be deleted while its segments are active', () {
      db.execute("DELETE FROM active_cue_sheet_audio_files WHERE audio_file_id='af-ext'");
    });
    _fails('active CUE mapping cannot be updated directly', () {
      db.execute("""
        UPDATE active_cue_sheet_audio_files
        SET membership_id='membership-ext'
        WHERE audio_file_id='af-ext'
      """);
    });
    _fails('active CUE segment cannot be deleted directly', () {
      db.execute("DELETE FROM track_audio_file_segments WHERE segment_id='seg-ext'");
    });
    _fails('Track with an active CUE segment cannot be deleted directly', () {
      db.execute("DELETE FROM tracks WHERE track_id='track-ext'");
    });
    _fails('whole-file segment cannot coexist with active CUE mapping', () {
      db.execute("""
        INSERT INTO track_audio_file_segments(
          segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at
        ) VALUES ('seg-whole-conflict','track-other','af-ext',NULL,NULL,NULL,1,14)
      """);
    });
    _check(
      db.select("SELECT segment_id FROM track_audio_file_segments WHERE segment_id='seg-ext' AND is_active=1").length == 1,
      'external CUE activation and segment start/end validation',
    );

    db.execute("""
      INSERT INTO track_metadata(track_id,title,title_origin,title_source_segment_id,updated_at)
      VALUES ('track-ext','CUE title','cue','seg-ext',10)
    """);
    _fails('metadata source segment must belong to the same Track', () {
      db.execute("""
        INSERT INTO track_metadata(track_id,title,title_origin,title_source_segment_id,updated_at)
        VALUES ('track-other','Wrong owner','cue','seg-ext',11)
      """);
    });
    _fails('segment preference must belong to the same Track', () {
      db.execute("""
        INSERT INTO track_segment_preferences(track_id,segment_id,selected_at)
        VALUES ('track-other','seg-ext',12)
      """);
    });
    _fails('playback state must pair the matching Track and segment', () {
      db.execute("""
        INSERT INTO playback_state(state_id,current_track_id,current_segment_id,position_ms,updated_at)
        VALUES (1,'track-other','seg-ext',0,13)
      """);
    });

    db.execute("""
      INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at)
      VALUES ('af-whole',44100,44100,1,1);
      INSERT INTO track_audio_file_segments(
        segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at
      ) VALUES ('seg-whole','track-other','af-whole',NULL,NULL,NULL,1,15);
      INSERT INTO playback_state(
        state_id,current_track_id,current_segment_id,position_ms,updated_at
      ) VALUES (1,'track-other','seg-whole',321,16);
      DELETE FROM tracks WHERE track_id='track-other';
    """);
    _check(
      db.select("""
        SELECT 1 FROM playback_state
        WHERE current_track_id IS NULL AND current_segment_id IS NULL AND position_ms=321
      """).length == 1,
      'Track deletion clears both playback references and preserves position',
    );

    _insertEmbeddedFixture(db);
    _check(
      db.select("SELECT segment_id FROM track_audio_file_segments WHERE segment_id='seg-emb' AND end_sample=90000 AND is_active=1").length == 1,
      'embedded CUESHEET uses its explicit lead-out boundary',
    );

    _fails('undecodable external CUE cannot be marked validated', () {
      db.execute('BEGIN');
      try {
        db.execute("""
          INSERT INTO cue_sheets(cue_sheet_id,source_kind,source_locator,normalized_source_locator,created_at,updated_at)
          VALUES ('cue-bad','external','C:/Music/bad.cue','c:/music/bad.cue',1,1);
          INSERT INTO cue_sheet_revisions(
            revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,
            parsed_at,raw_content,source_time_unit,source_encoding
          ) VALUES (
            'rev-bad','cue-bad',
            'cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc',
            '1.0','validated','{}',1,X'FF','cd_frames','unsupported'
          );
        """);
        db.execute('ROLLBACK');
        throw StateError('Expected unsupported encoding trigger to reject the revision.');
      } on SqliteException {
        db.execute('ROLLBACK');
        rethrow;
      }
    });

    _check(db.select('PRAGMA foreign_key_check').isEmpty, 'foreign_key_check is clean');
    _check(
      db.select('PRAGMA integrity_check').first['integrity_check'] == 'ok',
      'integrity_check is ok',
    );
    stdout.writeln('Schema v6 SQLite smoke validation: ALL CHECKS PASSED');
  } finally {
    db.close();
  }
}

Directory _findRoot() {
  var d = Directory.current.absolute;
  for (var i = 0; i < 5; i++) {
    if (File('${d.path}/docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql').existsSync()) return d;
    d = d.parent;
  }
  throw StateError('Run from repository root or app directory.');
}

void _insertExternalFixture(Database db) {
  db.execute('BEGIN');
  db.execute("""
    INSERT INTO music_sources(source_id,source_uri,normalized_source_uri,display_name,source_type,access_status,is_enabled,added_at)
    VALUES ('src-ext','C:/Music','c:/music','Music','folder','available',1,1);
    INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at)
    VALUES ('af-ext',44100,117600,1,1);
    INSERT INTO audio_file_locations(location_id,audio_file_id,location_uri,normalized_uri,display_name,is_current,valid_from)
    VALUES ('loc-ext','af-ext','C:/Music/track.flac','c:/music/track.flac','track.flac',1,1);
    INSERT INTO source_audio_files(source_id,audio_file_id,location_id,relative_path,first_seen_at,last_seen_at,presence_status)
    VALUES ('src-ext','af-ext','loc-ext','track.flac',1,1,'present');
    INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-ext',1,1);
    INSERT INTO cue_sheets(cue_sheet_id,source_kind,source_locator,normalized_source_locator,created_at,updated_at)
    VALUES ('cue-ext','external','C:/Music/album.cue','c:/music/album.cue',1,1);
    INSERT INTO cue_sheet_revisions(
      revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,
      raw_content,source_time_unit,source_encoding
    ) VALUES (
      'rev-ext','cue-ext','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
      '1.0','validated','{}',1,X'43','cd_frames','utf8'
    );
    INSERT INTO source_cue_sheets(
      source_id,cue_sheet_id,cue_relative_path,first_seen_at,last_seen_at,
      presence_status,last_resolution_status,last_evaluated_revision_id
    ) VALUES ('src-ext','cue-ext','album.cue',1,1,'present','eligible','rev-ext');
    INSERT INTO cue_sheet_file_references(file_reference_id,revision_id,file_ordinal,declared_file_name,file_type)
    VALUES ('file-ref-ext','rev-ext',0,'track.flac','WAVE');
    INSERT INTO cue_sheet_tracks(
      cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,
      index01_value,index_positions_json,title
    ) VALUES ('cue-track-ext','rev-ext','file-ref-ext',1,'AUDIO',0,'{"01":0}','Track');
    INSERT INTO source_cue_sheet_file_resolutions(
      source_id,cue_sheet_id,revision_id,file_reference_id,resolution_status,audio_file_id,location_id,checked_at
    ) VALUES ('src-ext','cue-ext','rev-ext','file-ref-ext','resolved','af-ext','loc-ext',1);
    INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
    VALUES ('membership-ext','src-ext','cue-ext','rev-ext','af-ext');
    INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
    VALUES ('af-ext','membership-ext','cue-ext','rev-ext');
    INSERT INTO track_audio_file_segments(
      segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at
    ) VALUES ('seg-ext','track-ext','af-ext','cue-track-ext',0,117600,0,1);
    UPDATE cue_sheets SET last_applied_revision_id='rev-ext' WHERE cue_sheet_id='cue-ext';
    UPDATE cue_sheet_revisions SET status='active' WHERE revision_id='rev-ext';
    UPDATE track_audio_file_segments SET is_active=1 WHERE segment_id='seg-ext';
    COMMIT;
  """);
}

void _insertEmbeddedFixture(Database db) {
  db.execute('BEGIN');
  db.execute("""
    INSERT INTO audio_files(audio_file_id,sample_rate,total_samples,created_at,updated_at)
    VALUES ('af-emb',48000,100000,1,1);
    INSERT INTO tracks(track_id,created_at,updated_at) VALUES ('track-emb',1,1);
    INSERT INTO cue_sheets(cue_sheet_id,source_kind,embedded_audio_file_id,created_at,updated_at)
    VALUES ('cue-emb','embedded','af-emb',1,1);
    INSERT INTO cue_sheet_revisions(
      revision_id,cue_sheet_id,content_hash,parser_version,status,diagnostics_json,parsed_at,
      raw_content,source_time_unit,source_encoding,lead_out_value
    ) VALUES (
      'rev-emb','cue-emb','bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
      '1.0','validated','{}',1,X'01','samples',NULL,90000
    );
    INSERT INTO cue_sheet_audio_files(membership_id,source_id,cue_sheet_id,revision_id,audio_file_id)
    VALUES ('membership-emb',NULL,'cue-emb','rev-emb','af-emb');
    INSERT INTO active_cue_sheet_audio_files(audio_file_id,membership_id,cue_sheet_id,revision_id)
    VALUES ('af-emb','membership-emb','cue-emb','rev-emb');
    INSERT INTO cue_sheet_tracks(
      cue_sheet_track_id,revision_id,file_reference_id,track_number,track_type,index01_value,index_positions_json,title
    ) VALUES ('cue-track-emb','rev-emb',NULL,1,'AUDIO',100,'{"01":100}','Embedded track');
    INSERT INTO track_audio_file_segments(
      segment_id,track_id,audio_file_id,cue_sheet_track_id,start_sample,end_sample,is_active,created_at
    ) VALUES ('seg-emb','track-emb','af-emb','cue-track-emb',100,90000,0,1);
    UPDATE cue_sheets SET last_applied_revision_id='rev-emb' WHERE cue_sheet_id='cue-emb';
    UPDATE cue_sheet_revisions SET status='active' WHERE revision_id='rev-emb';
    UPDATE track_audio_file_segments SET is_active=1 WHERE segment_id='seg-emb';
    COMMIT;
  """);
}

void _check(bool ok, String label) {
  if (!ok) throw StateError('FAILED: $label');
  stdout.writeln('PASS: $label');
}

void _fails(String label, void Function() action) {
  try {
    action();
  } on SqliteException {
    stdout.writeln('PASS: $label');
    return;
  }
  throw StateError('FAILED: expected SQL rejection: $label');
}
