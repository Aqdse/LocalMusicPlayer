/// Domain-level conflict raised when an active Source already owns a URI.
///
/// This exception keeps SQLite and Drift details out of the public repository
/// contract.
class MusicSourceUriConflictException implements Exception {
  const MusicSourceUriConflictException(this.normalizedSourceUri);

  final String normalizedSourceUri;

  @override
  String toString() => 'A music source with this location already exists.';
}
