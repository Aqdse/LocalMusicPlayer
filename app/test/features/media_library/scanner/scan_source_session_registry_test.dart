import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/scanner/scan_source_session_registry.dart';

void main() {
  group('ScanSourceSessionRegistry', () {
    test('reserves a Source for one ScanRun', () {
      final registry = ScanSourceSessionRegistry();

      expect(
        registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-1'),
        isTrue,
      );
      expect(registry.isSourceActive('source-1'), isTrue);
      expect(registry.activeScanIdForSource('source-1'), 'scan-1');
    });

    test('rejects a second session for the same Source', () {
      final registry = ScanSourceSessionRegistry();

      expect(
        registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-1'),
        isTrue,
      );
      expect(
        registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-2'),
        isFalse,
      );
      expect(
        registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-1'),
        isFalse,
      );
      expect(registry.activeScanIdForSource('source-1'), 'scan-1');
    });

    test('allows scans of different Sources concurrently', () {
      final registry = ScanSourceSessionRegistry();

      expect(
        registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-1'),
        isTrue,
      );
      expect(
        registry.tryAcquire(sourceId: 'source-2', scanId: 'scan-2'),
        isTrue,
      );
      expect(registry.activeScanIdForSource('source-1'), 'scan-1');
      expect(registry.activeScanIdForSource('source-2'), 'scan-2');
    });

    test('only the owning ScanRun can release a Source', () {
      final registry = ScanSourceSessionRegistry();
      registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-1');

      expect(
        registry.release(sourceId: 'source-1', scanId: 'scan-2'),
        isFalse,
      );
      expect(registry.activeScanIdForSource('source-1'), 'scan-1');

      expect(
        registry.release(sourceId: 'source-1', scanId: 'scan-1'),
        isTrue,
      );
      expect(registry.isSourceActive('source-1'), isFalse);
      expect(registry.activeScanIdForSource('source-1'), isNull);
    });

    test('allows a new session after the previous lease is released', () {
      final registry = ScanSourceSessionRegistry();
      registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-1');
      expect(
        registry.release(sourceId: 'source-1', scanId: 'scan-1'),
        isTrue,
      );

      expect(
        registry.tryAcquire(sourceId: 'source-1', scanId: 'scan-2'),
        isTrue,
      );
      expect(registry.activeScanIdForSource('source-1'), 'scan-2');
    });

    test('rejects empty identifiers', () {
      final registry = ScanSourceSessionRegistry();

      expect(
        () => registry.tryAcquire(sourceId: '', scanId: 'scan-1'),
        throwsArgumentError,
      );
      expect(
        () => registry.tryAcquire(sourceId: 'source-1', scanId: ''),
        throwsArgumentError,
      );
    });

    test('cannot release a Source without an active lease', () {
      final registry = ScanSourceSessionRegistry();

      expect(
        registry.release(sourceId: 'source-1', scanId: 'scan-1'),
        isFalse,
      );
    });
  });
}
