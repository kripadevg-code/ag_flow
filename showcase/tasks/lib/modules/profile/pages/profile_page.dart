import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/modules/profile/controllers/profile_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Profile screen — uses [AgBuilder] directly rather than [AgBasePage]
/// because there is no async loading state (data is synchronous from
/// [AuthService]).
///
/// Demonstrates [AgBuilder] as a lightweight listener when you need
/// reactive rebuilds without the full AgBasePage loading/error machinery.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ProfileController.find;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Text('Profile', style: theme.textTheme.headlineSmall),
      ),
      body: AgBuilder(
        listenable: controller,
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: theme.colorScheme.onPrimary,
                    child: Text(
                      controller.displayName.isEmpty
                          ? '?'
                          : controller.displayName[0].toUpperCase(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      controller.displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.info_outline_rounded),
                    title: Text('About this demo'),
                    subtitle: Text(
                      'Built with AG Flow. Your changes live in memory and reset when the '
                      'app restarts.',
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.logout_rounded, color: theme.colorScheme.error),
                    title: Text('Sign out', style: TextStyle(color: theme.colorScheme.error)),
                    onTap: controller.signOut,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
