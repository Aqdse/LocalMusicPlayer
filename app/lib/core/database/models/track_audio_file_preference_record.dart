class TrackAudioFilePreferenceRecord {
  const TrackAudioFilePreferenceRecord({
    required this.trackId,
    required this.audioFileId,
    required this.selectedAt,
  });

  final String trackId;
  final String audioFileId;
  final int selectedAt;
}
