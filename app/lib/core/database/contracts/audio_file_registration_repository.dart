import '../models/audio_file_registration_request.dart';
import '../models/audio_file_registration_result.dart';

/// Atomically persists one discovered Audio File and its Source association.
///
/// Implementations must commit technical properties, current Location,
/// optional embedded metadata, association timestamps and the per-file scan
/// checkpoint as one transaction.
abstract interface class AudioFileRegistrationRepository {
  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  );
}
