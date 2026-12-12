import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/media_library/data/default_track_identity_resolver.dart';

void main() {
  group('DefaultTrackIdentityResolver', () {
    test('preserves an existing Audio File Track ID', () async {
      var generated = false;
      final resolver = DefaultTrackIdentityResolver(createId: () { generated = true; return 'new-track'; });
      final decision = await resolver.resolve(existingTrackId: 'existing-track');
      expect(decision.trackId, 'existing-track');
      expect(decision.createTrack, isFalse);
      expect(generated, isFalse);
    });
    test('creates a Track for an unassigned Audio File', () async {
      final resolver = DefaultTrackIdentityResolver(createId: () => 'new-track');
      final decision = await resolver.resolve(existingTrackId: null);
      expect(decision.trackId, 'new-track');
      expect(decision.createTrack, isTrue);
    });
    test('rejects an empty generated Track ID', () async {
      final resolver = DefaultTrackIdentityResolver(createId: () => '  ');
      await expectLater(resolver.resolve(existingTrackId: null), throwsStateError);
    });
  });
}
