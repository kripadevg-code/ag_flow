import 'package:ag_flow/ag_flow.dart';
import 'package:sample_app/modules/profile/controllers/profile_controller.dart';
import 'package:sample_app/modules/profile/repos/profile_repo.dart';
import 'package:sample_app/modules/profile/services/profile_service.dart';

class ProfileBinding extends AgBinding {
  @override
  void dependencies() {
    lazyPut(() => ProfileService(AgLocator.find()));
    lazyPut(() => ProfileRepo(AgLocator.find()));
    lazyPut(() => ProfileController(AgLocator.find()));
  }
}
