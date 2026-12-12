/// Selects the logical Track associated with a successfully processed Audio File.
///
/// This boundary is owned by Media Library. Scanner supplies only the existing
/// persisted assignment; it does not compare filenames, paths or fingerprints.
abstract interface class TrackIdentityResolver {
  Future<TrackIdentityDecision> resolve({required String? existingTrackId});
}

/// Explicit identity decision passed to atomic Database registration.
class TrackIdentityDecision {
  const TrackIdentityDecision({required this.trackId, required this.createTrack});
  final String trackId;
  final bool createTrack;
}
