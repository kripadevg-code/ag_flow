import 'package:ag_flow/ag_flow.dart';
import 'package:sample_app/modules/profile/repos/profile_repo.dart';

/// Loads this module's one record through the Repo; a write goes to the
/// same record and shows the result.
class ProfileController extends AgBaseController<dynamic>
    with AgRetrieve<dynamic> {
  ProfileController(this._repo);

  final ProfileRepo _repo;

  @override
  Future<dynamic> retrieve() => _repo.retrieve();

  Future<void> update(dynamic item) async {
    emit(AgPageState.success(await _repo.update(item)));
  }
}
