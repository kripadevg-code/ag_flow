import 'package:ag_flow/ag_flow.dart';
import 'package:sample_app/modules/profile/services/profile_service.dart';

/// The one Repo for this module: it decides where data comes from. Today
/// every method delegates to the Service; add caching or offline support
/// here without touching anything above it. [guard] turns Service errors
/// into an [AgRepoException], so controllers never see HTTP details.
class ProfileRepo extends AgBaseRepo {
  ProfileRepo(this._service);

  final ProfileService _service;

  Future<dynamic> retrieve() => guard(_service.retrieve);

  Future<dynamic> update(dynamic item) => guard(() => _service.update(item));
}
