import '../contracts/v6_audio_file_registration_repository.dart';
import '../models/v6_audio_file_registration.dart';
import 'v6_audio_file_registration_dao.dart';

/// Public v6 registration adapter. Remains isolated from AppDependencies/v5.
class DriftV6AudioFileRegistrationRepository
    implements V6AudioFileRegistrationRepository {
  DriftV6AudioFileRegistrationRepository(this._dao);

  final V6AudioFileRegistrationDao _dao;

  @override
  Future<V6AudioFileRegistrationResult> registerFile(
    V6AudioFileRegistrationRequest request,
  ) {
    return _dao.registerFile(request);
  }
}
