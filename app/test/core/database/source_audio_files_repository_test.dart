import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/core/database/contracts/source_audio_files_repository.dart';
import 'package:local_music_player/core/database/database.dart';
import 'package:local_music_player/core/database/database_connection.dart';
import 'package:local_music_player/core/database/models/source_audio_file_record.dart';
import 'package:local_music_player/core/database/models/source_audio_file_scan_state_record.dart';
import 'package:local_music_player/core/database/repositories/drift_source_audio_files_repository.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late SourceAudioFilesRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'lmp_source_audio_files_repository_test_',
    );
    database = AppDatabase(
      openConnection(supportDirectoryProvider: () async => tempDirectory),
    );
    await database.customSelect('SELECT 1').get();
    repository = DriftSourceAudioFilesRepository(database.sourceAudioFilesDao);
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> createSource({
    String sourceId = 'source-1',
    String uri = 'file:///music',
  }) {
    return database.musicSourcesDao.addSource(
      sourceId: sourceId,
      sourceUri: uri,
      normalizedSourceUri: uri,
      displayName: sourceId,
      sourceType: 'folder',
      accessStatus: 'available',
      addedAt: 1000,
    );
  }

  Future<void> createRunningScan({
    String scanId = 'scan-1',
    String sourceId = 'source-1',
    String scanType = 'full',
  }) async {
    await database.sourceScanDao.createScanRun(
      scanId: scanId,
      sourceId: sourceId,
      scanType: scanType,
      createdAt: 2000,
    );
    await database.sourceScanDao.markStarted(scanId: scanId, startedAt: 2100);
  }


  Future<void> seedAssociation() async {
    await createSource();
    await createRunningScan();
    await database.audioFilesDao.createAudioFile(
      audioFileId: 'audio-1',
      createdAt: 1000,
      updatedAt: 1000,
      fileSize: 4096,
      modifiedAt: 2400,
    );
    await database.audioFileLocationsDao.addInitialLocation(
      locationId: 'location-1',
      audioFileId: 'audio-1',
      locationUri: 'file:///music/track.flac',
      normalizedUri: 'file:///music/track.flac',
      validFrom: 1500,
    );
    await database
        .into(database.sourceAudioFiles)
        .insert(
          SourceAudioFilesCompanion.insert(
            sourceId: 'source-1',
            audioFileId: 'audio-1',
            locationId: 'location-1',
            relativePath: const Value('track.flac'),
            firstSeenAt: 2500,
            lastSeenAt: 2500,
            lastScanId: const Value('scan-1'),
            presenceStatus: 'present',
          ),
        );
  }

  test('returns an empty list for a source without associations', () async {
    await createSource();
    expect(await repository.getForSource('source-1'), isEmpty);
  });

  test('returns mapped associations for a source and an Audio File', () async {
    await seedAssociation();

    final bySource = await repository.getForSource('source-1');
    final byAudioFile = await repository.getForAudioFile('audio-1');

    expect(bySource, hasLength(1));
    expect(bySource.single, isA<SourceAudioFileRecord>());
    expect(bySource.single.sourceId, 'source-1');
    expect(bySource.single.audioFileId, 'audio-1');
    expect(bySource.single.locationId, 'location-1');
    expect(bySource.single.relativePath, 'track.flac');
    expect(bySource.single.firstSeenAt, 2500);
    expect(bySource.single.lastSeenAt, 2500);
    expect(bySource.single.lastScanId, 'scan-1');
    expect(
      bySource.single.presenceStatus,
      SourceAudioFilePresenceStatus.present,
    );
    expect(bySource.single.isPresent, isTrue);
    expect(byAudioFile, hasLength(1));
    expect(byAudioFile.single.sourceId, 'source-1');
  });

  test(
    'finds scan state by normalized URI using the current Location',
    () async {
      await seedAssociation();

      final state = await repository.getScanStateForLocation(
        sourceId: 'source-1',
        normalizedUri: 'file:///music/track.flac',
      );

      expect(state, isA<SourceAudioFileScanStateRecord>());
      expect(state?.audioFileId, 'audio-1');
      expect(state?.locationId, 'location-1');
      expect(state?.lastScanId, 'scan-1');
      expect(state?.fileSize, 4096);
      expect(state?.modifiedAt, 2400);
    },
  );

  test(
    'marks a discovered current association present without changing its checkpoint',
    () async {
      await seedAssociation();
      await (database.update(
        database.sourceAudioFiles,
      )..where((row) => row.sourceId.equals('source-1'))).write(
        const SourceAudioFilesCompanion(presenceStatus: Value('not_seen')),
      );

      final updated = await repository.markDiscovered(
        scanId: 'scan-1',
        sourceId: 'source-1',
        normalizedUri: 'file:///music/track.flac',
        observedAt: 3000,
      );

      final association = (await repository.getForSource('source-1')).single;
      expect(updated, isTrue);
      expect(association.presenceStatus, SourceAudioFilePresenceStatus.present);
      expect(association.lastSeenAt, 3000);
      expect(association.lastScanId, 'scan-1');
    },
  );

  test(
    'does not mark an association for another Source or a historical location',
    () async {
      await seedAssociation();

      final wrongSource = await repository.markDiscovered(
        scanId: 'scan-1',
        sourceId: 'source-2',
        normalizedUri: 'file:///music/track.flac',
        observedAt: 3000,
      );
      final missingLocation = await repository.markDiscovered(
        scanId: 'scan-1',
        sourceId: 'source-1',
        normalizedUri: 'file:///music/missing.flac',
        observedAt: 3000,
      );

      expect(wrongSource, isFalse);
      expect(missingLocation, isFalse);
      final association = (await repository.getForSource('source-1')).single;
      expect(association.lastSeenAt, 2500);
      expect(association.presenceStatus, SourceAudioFilePresenceStatus.present);
    },
  );

  test(
    'does not mark a discovered association after its ScanRun is paused',
    () async {
      await seedAssociation();
      await database.sourceScanDao.pauseScan(
        scanId: 'scan-1',
        updatedAt: 2800,
      );

      final updated = await repository.markDiscovered(
        scanId: 'scan-1',
        sourceId: 'source-1',
        normalizedUri: 'file:///music/track.flac',
        observedAt: 3000,
      );

      expect(updated, isFalse);
      final association = (await repository.getForSource('source-1')).single;
      expect(association.lastSeenAt, 2500);
    },
  );

  test(
    'returns null when the source has no matching current association',
    () async {
      await seedAssociation();

      final state = await repository.getScanStateForLocation(
        sourceId: 'source-1',
        normalizedUri: 'file:///music/missing.flac',
      );
      expect(state, isNull);
    },
  );

}
