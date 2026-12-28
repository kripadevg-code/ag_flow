import 'package:ag_flow/ag_flow.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sample_app/modules/profile/components/profile/profile_appbar.dart';
import 'package:sample_app/modules/profile/components/profile/profile_empty.dart';
import 'package:sample_app/modules/profile/components/profile/profile_error.dart';
import 'package:sample_app/modules/profile/components/profile/profile_loading.dart';
import 'package:sample_app/modules/profile/controllers/profile_controller.dart';

class ProfilePage extends AgBasePage<ProfileController> {
  const ProfilePage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => ProfileAppBar();

  @override
  WidgetBuilder? get loadingBuilder =>
      (context) => const ProfileLoading();

  @override
  Widget Function(BuildContext, Object, StackTrace?, VoidCallback)?
  get errorBuilder =>
      (context, error, stackTrace, retry) =>
          ProfileError(error: error, onRetry: retry);

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const ProfileEmpty();

  @override
  Widget buildSuccess(BuildContext context) {
    final data = controller.state.dataOrNull;
    // TODO: replace with the real UI.
    return Center(child: Text(data.toString()));
  }
}
