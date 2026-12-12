import '../domain/track_identity_resolver.dart';

/// Conservative MVP policy: preserve an existing assignment, otherwise create
/// one new logical Track. It deliberately performs no fuzzy matching or merge.
class DefaultTrackIdentityResolver implements TrackIdentityResolver {
  DefaultTrackIdentityResolver({required String Function() createId}) : _createId = createId;
  final String Function() _createId;

  @override
  Future<TrackIdentityDecision> resolve({required String? existingTrackId}) async {
    if (existingTrackId != null) {
      if (existingTrackId.trim().isEmpty) throw StateError('The existing Track ID is empty.');
      return TrackIdentityDecision(trackId: existingTrackId, createTrack: false);
    }
    final trackId = _createId();
    if (trackId.trim().isEmpty) throw StateError('The Track ID provider returned an empty identifier.');
    return TrackIdentityDecision(trackId: trackId, createTrack: true);
  }
}
