import '../models/v6_audio_file_registration.dart';

/// Atomic v6 registration of a physical AudioFile, its Location and the
/// discovering Source association. Track/Segment assignment is separate.
abstract interface class V6AudioFileRegistrationRepository {
  Future<V6AudioFileRegistrationResult> registerFile(
    V6AudioFileRegistrationRequest request,
  );
}
