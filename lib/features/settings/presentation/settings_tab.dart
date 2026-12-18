import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/changelog/application/changelog_controller.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/features/goals/application/daily_goal_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/features/protection/application/protection_controller.dart';
import 'package:studyhelper/features/settings/application/backup_service.dart';
import 'package:studyhelper/shared/widgets/window_chip.dart';

final nsfwBlockProvider = AsyncNotifierProvider<NsfwBlockController, bool>(
  NsfwBlockController.new,
);

class NsfwBlockController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.read(hostApiProvider).getNsfwBlockEnabled();

  Future<void> toggle() async {
    final next = !(state.valueOrNull ?? true);
    await ref.read(hostApiProvider).setNsfwBlockEnabled(next);
    state = AsyncData(next);
  }
}

final invisibleWindowProvider =
    AsyncNotifierProvider<InvisibleWindowController, bool>(
      InvisibleWindowController.new,
    );

class InvisibleWindowController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.read(hostApiProvider).getInvisibleWindow();

  Future<void> toggle() async {
    final next = !(state.valueOrNull ?? false);
    await ref.read(hostApiProvider).setInvisibleWindow(next);
    state = AsyncData(next);
  }
}

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final perms = ref.watch(permissionStatusProvider).valueOrNull;
    final antiDoom = ref.watch(antiDoomConfigProvider).valueOrNull;
    final monitoredCount = ref.watch(monitoredAppsProvider).length;
    final protection = ref.watch(protectionStateProvider).valueOrNull;
    final locale = ref.watch(localeProvider);
    final strings = AppStrings(locale);
    final nsfwEnabled = ref.watch(nsfwBlockProvider).valueOrNull ?? true;
    final invisibleWindow = ref.watch(invisibleWindowProvider).valueOrNull ?? false;
    final vpn = ref.watch(vpnStateProvider).valueOrNull;
    final invincible = ref.watch(invincibleWindowProvider).valueOrNull;
    final versionInfo = ref.watch(appVersionInfoProvider).valueOrNull;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            116 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.settingsTitle,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 32, fontWeight: FontWeight.w700),
                    ),
                  ),
                  WindowChip(
                    onTap: () => _showInvincibleDialog(context, ref, invincible),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                strings.appearance,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ThemePreviewCard(
                        label: strings.themeSystem,
                        mode: ThemeMode.system,
                        selected: themeMode == ThemeMode.system,
                        colors: colors,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setMode(ThemeMode.system),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _ThemePreviewCard(
                        label: strings.themeLight,
                        mode: ThemeMode.light,
                        selected: themeMode == ThemeMode.light,
                        colors: colors,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setMode(ThemeMode.light),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _ThemePreviewCard(
                        label: strings.themeDark,
                        mode: ThemeMode.dark,
                        selected: themeMode == ThemeMode.dark,
                        colors: colors,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setMode(ThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                strings.focusAndEngine,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.hourglass_bottom_rounded,
                    title: strings.antiDoomTitle,
                    trailingText: (antiDoom != null && antiDoom.enabled)
                        ? '${antiDoom.usageMinutes}m / ${antiDoom.blockMinutes}m'
                        : 'Off',
                    colors: colors,
                    onTap: () => context.push('/cooldown'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.apps_rounded,
                    title: strings.monitoredAppsTitle,
                    trailingText: '$monitoredCount apps',
                    colors: colors,
                    onTap: () => context.push('/apps'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.nights_stay_outlined,
                    title: strings.overnightBlockTitle,
                    trailingText: 'Schedule',
                    colors: colors,
                    onTap: () => context.push('/overnight'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.block_rounded,
                    title: 'NSFW Website Blocker',
                    trailingText: nsfwEnabled ? 'On' : 'Off',
                    colors: colors,
                    onTap: () => ref.read(nsfwBlockProvider.notifier).toggle(),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.wifi_off_rounded,
                    title: 'Internet Blocker (Local VPN)',
                    trailingText: vpn == null
                        ? 'Open'
                        : (vpn.isRunning
                              ? '${vpn.activeBlockedPackages.length} offline'
                              : 'Off'),
                    colors: colors,
                    onTap: () => context.push('/vpn'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.layers_outlined,
                    title: 'Restriction Groups',
                    trailingText: '${vpn?.groups.length ?? 0} groups',
                    colors: colors,
                    onTap: () => context.push('/groups'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                strings.appSettingsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.shield_outlined,
                    title: strings.protectionTitle,
                    trailingText: switch (protection?.status) {
                      ProtectionLevel.protected => 'Protected',
                      ProtectionLevel.requested => 'Cooling off',
                      ProtectionLevel.unlockWindow => 'Unlock window',
                      _ => 'Off',
                    },
                    colors: colors,
                    onTap: () => context.push('/protection'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.timer_outlined,
                    title: 'Invincible Window',
                    trailingText: invincible == null || !invincible.enabled
                        ? 'Off · Tap to lock in'
                        : (invincible.isOpen
                              ? 'Open (${invincible.opensAtLabel})'
                              : 'Locked · ${invincible.opensAtLabel}'),
                    colors: colors,
                    onTap: () => _showInvincibleDialog(context, ref, invincible),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.verified_user_outlined,
                    title: 'Permissions & Engine',
                    trailingText: perms == null
                        ? 'Check'
                        : '${perms.grantedCount}/6 granted',
                    colors: colors,
                    onTap: () => context.push('/permissions'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.translate_rounded,
                    title: strings.languageLabel,
                    trailingText: locale == AppLocale.ta ? 'தமிழ்' : 'English',
                    colors: colors,
                    onTap: () {
                      final next = locale == AppLocale.en
                          ? AppLocale.ta
                          : AppLocale.en;
                      ref.read(localeProvider.notifier).setLocale(next);
                    },
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.save_alt_rounded,
                    title: strings.backupLabel,
                    trailingText: 'JSON',
                    colors: colors,
                    onTap: () => _showBackupDialog(context, ref),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.visibility_off_outlined,
                    title: 'Invisible Window',
                    trailingText: invisibleWindow ? 'Hidden' : 'Off',
                    colors: colors,
                    onTap: () =>
                        ref.read(invisibleWindowProvider.notifier).toggle(),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.battery_saver_rounded,
                    title: 'OEM Battery & Autostart',
                    trailingText: 'System',
                    colors: colors,
                    onTap: () =>
                        ref.read(hostApiProvider).openOemBatterySettings(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Community & Support',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.auto_awesome_outlined,
                    title: "What's New & Changelog",
                    trailingText: versionInfo == null
                        ? 'History'
                        : 'v${versionInfo.versionName}',
                    colors: colors,
                    onTap: () => context.push('/changelog'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.code_rounded,
                    title: 'Contribute on GitHub',
                    trailingText: 'FOSS',
                    colors: colors,
                    onTap: () => ref.read(hostApiProvider).openExternalUrl(
                      'https://github.com/itzadhi/studyhelper',
                    ),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.lightbulb_outline_rounded,
                    title: 'Suggest a Feature',
                    trailingText: 'Idea',
                    colors: colors,
                    onTap: () => ref.read(hostApiProvider).openExternalUrl(
                      'https://github.com/itzadhi/studyhelper/issues/new?template=feature_request.md',
                    ),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.bug_report_outlined,
                    title: 'Report a Bug / Bug Fix',
                    trailingText: 'GitHub',
                    colors: colors,
                    onTap: () async {
                      final diag =
                          'StudyHelper Diagnostics\n'
                          '- Theme: ${themeMode.name}\n'
                          '- Permissions: ${perms?.grantedCount ?? 0}/6\n'
                          '- Monitored apps: $monitoredCount\n'
                          '- VPN consent: ${vpn?.hasConsent ?? false}, running: ${vpn?.isRunning ?? false}';
                      await Clipboard.setData(ClipboardData(text: diag));
                      await ref.read(hostApiProvider).openExternalUrl(
                        'https://github.com/itzadhi/studyhelper/issues/new?template=bug_report.md',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Diagnostics copied to clipboard. Opening GitHub issue page...',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showInvincibleDialog(
    BuildContext context,
    WidgetRef ref,
    InvincibleWindowState? current,
  ) async {
    final colors = context.appColors;
    final initialMin = current?.windowStartMinute ?? 21 * 60;
    var pickedTime = TimeOfDay(hour: initialMin ~/ 60, minute: initialMin % 60);
    final phraseCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final formatted = pickedTime.format(ctx);
          final enabled = current?.enabled ?? false;
          final isOpen = current?.isOpen ?? true;
          return AlertDialog(
            backgroundColor: colors.bgSurface,
            title: const Text('Invincible Window (10 min/day)'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enabled
                        ? (isOpen
                              ? 'Window is currently OPEN. You can schedule a new time (takes effect in 24h).'
                              : 'Locked until ${current?.opensAtLabel}. Changes are blocked outside the window.')
                        : 'Lock all settings except during one 10-minute daily window.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: (!enabled || isOpen)
                        ? () async {
                            final chosen = await showTimePicker(
                              context: ctx,
                              initialTime: pickedTime,
                            );
                            if (chosen != null) {
                              setDialogState(() => pickedTime = chosen);
                            }
                          }
                        : null,
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text('Window Time: $formatted'),
                  ),
                  if (current != null && current.pendingStartMinute >= 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Pending change: ${(current.pendingStartMinute ~/ 60).toString().padLeft(2, '0')}:${(current.pendingStartMinute % 60).toString().padLeft(2, '0')} from tomorrow',
                      style: Theme.of(ctx).textTheme.bodySmall
                          ?.copyWith(color: colors.accentSky),
                    ),
                  ],
                  if (!enabled) ...[
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: phraseCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Type LOCK IN to enable',
                        hintText: 'LOCK IN',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              if (!enabled)
                FilledButton(
                  onPressed: () async {
                    final mins = pickedTime.hour * 60 + pickedTime.minute;
                    final ok = await ref
                        .read(invincibleWindowProvider.notifier)
                        .enableMode(
                          startMinute: mins,
                          timezoneId: DateTime.now().timeZoneName,
                          phrase: phraseCtrl.text,
                        );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Invincible Mode locked in ($formatted daily).'
                                : 'Type LOCK IN exactly to enable.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Lock In'),
                )
              else if (isOpen)
                FilledButton(
                  onPressed: () async {
                    final mins = pickedTime.hour * 60 + pickedTime.minute;
                    final ok = await ref
                        .read(invincibleWindowProvider.notifier)
                        .scheduleWindowTime(mins);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'New window ($formatted) will apply after 24h.'
                                : 'Locked outside Invincible Window.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Save Time'),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showBackupDialog(BuildContext context, WidgetRef ref) async {
    final colors = context.appColors;
    final api = ref.read(hostApiProvider);
    final jsonText = await BackupService.exportToJson(
      api: api,
      themeMode: ref.read(themeModeProvider),
      localeCode: ref.read(localeProvider).name,
      dailyGoal: ref.read(dailyGoalProvider).goalText,
    );
    final importCtrl = TextEditingController();
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.bgSurface,
        title: const Text('Local Backup & Restore'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Export your settings as local JSON (zero cloud), or paste JSON below to restore.',
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: jsonText));
                  final path = await BackupService.trySaveToDownloads(jsonText);
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text(
                          path != null
                              ? 'Saved to $path & copied'
                              : 'Backup JSON copied to clipboard',
                        ),
                      ),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accentLavender,
                  foregroundColor: colors.onAccent,
                ),
                child: const Text('Export Local JSON'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: importCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Paste Backup JSON to Restore',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await BackupService.importFromJson(
                  jsonContent: importCtrl.text,
                  api: api,
                );
                ref.invalidate(monitoredAppsProvider);
                ref.invalidate(antiDoomConfigProvider);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Backup restored locally')),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(
                    ctx,
                  ).showSnackBar(SnackBar(content: Text('Invalid JSON: $e')));
                }
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.label,
    required this.mode,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final ThemeMode mode;
  final bool selected;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 82,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                  border: Border.all(
                    color: selected
                        ? colors.accentLavender
                        : colors.borderSubtle,
                    width: selected ? 2.2 : 1.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _PhoneMockupPreview(mode: mode),
              ),
              if (selected)
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: colors.accentLavender,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: colors.onAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: selected ? colors.textPrimary : colors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneMockupPreview extends StatelessWidget {
  const _PhoneMockupPreview({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    if (mode == ThemeMode.system) {
      return Row(
        children: [
          Expanded(child: _HalfMockup(isDark: false)),
          Expanded(child: _HalfMockup(isDark: true)),
        ],
      );
    }
    return _HalfMockup(isDark: mode == ThemeMode.dark);
  }
}

class _HalfMockup extends StatelessWidget {
  const _HalfMockup({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.dark.bgCanvas : AppColors.light.bgCanvas;
    final card = isDark
        ? AppColors.dark.bgSurfaceAlt
        : AppColors.light.bgSurface;
    final bar = isDark
        ? AppColors.dark.borderSubtle
        : AppColors.light.borderSubtle;

    return Container(
      color: bg,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 18,
            height: 4,
            decoration: BoxDecoration(
              color: bar,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 22,
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.trailingText,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailingText;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.textPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(trailingText, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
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
