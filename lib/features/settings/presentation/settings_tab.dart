import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final perms = ref.watch(permissionStatusProvider).valueOrNull;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            108 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.list(
            children: [
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '100% offline • Zero telemetry • Open source',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              _SectionCard(
                colors: colors,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Appearance',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Study Dark (charcoal) or Pastel Calm Light',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                label: Text('System'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                label: Text('Light'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                              ),
                            ],
                            selected: {themeMode},
                            onSelectionChanged: (set) => ref
                                .read(themeModeProvider.notifier)
                                .setMode(set.first),
                            showSelectedIcon: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _SectionCard(
                colors: colors,
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.verified_user_outlined,
                      color: colors.textPrimary,
                    ),
                    title: const Text('Permissions & Engine Setup'),
                    subtitle: Text(
                      perms == null
                          ? 'Check Android permissions'
                          : '${perms.grantedCount} of 6 permissions enabled',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/permissions'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  ListTile(
                    leading: Icon(
                      Icons.apps_rounded,
                      color: colors.textPrimary,
                    ),
                    title: const Text('Monitored Apps'),
                    subtitle: Text(
                      'Choose which apps StudyHelper tracks',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/apps'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  ListTile(
                    leading: Icon(
                      Icons.battery_saver_rounded,
                      color: colors.textPrimary,
                    ),
                    title: const Text('OEM Battery & Autostart'),
                    subtitle: Text(
                      'Open Android App Info to prevent background kill',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () =>
                        ref.read(hostApiProvider).openOemBatterySettings(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _SectionCard(
                colors: colors,
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.lock_outline_rounded,
                      color: colors.textPrimary,
                    ),
                    title: const Text('Privacy & Threat Model'),
                    subtitle: Text(
                      'No INTERNET permission. Accessibility reads package names only.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.colors, required this.children});

  final AppColors colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
