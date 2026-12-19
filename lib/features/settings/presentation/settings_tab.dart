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
import 'package:studyhelper/features/protection/presentation/invincible_window_sheet.dart';
import 'package:studyhelper/features/settings/application/backup_service.dart';
import 'package:studyhelper/features/settings/application/waiting_room_controller.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';
import 'package:studyhelper/shared/widgets/window_chip.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final perms = ref.watch(permissionStatusProvider).valueOrNull;
    final antiDoom = ref.watch(antiDoomConfigProvider).valueOrNull;
    final monitoredCount = ref.watch(monitoredAppsProvider).length;
    final protection = ref.watch(protectionStateProvider).valueOrNull;
    final locale = ref.watch(localeProvider);
    final vpn = ref.watch(vpnStateProvider).valueOrNull;
    final invincible = ref.watch(invincibleWindowProvider).valueOrNull;
    final versionInfo = ref.watch(appVersionInfoProvider).valueOrNull;
    final waitingRoom = ref.watch(waitingRoomConfigProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                      l10n.settingsTitle,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 32, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const WindowChip(),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.appearance,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              DoodleCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: _ThemePreviewCard(
                        label: l10n.themeSystem,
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
                        label: l10n.themeLight,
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
                        label: l10n.themeDark,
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
                l10n.focusAndEngine,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.hourglass_bottom_rounded,
                    title: l10n.antiDoomTitle,
                    trailingText: (antiDoom != null && antiDoom.enabled)
                        ? '${antiDoom.usageMinutes}m / ${antiDoom.blockMinutes}m'
                        : l10n.statusOff,
                    colors: colors,
                    onTap: () => context.push('/cooldown'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.apps_rounded,
                    title: l10n.monitoredAppsTitle,
                    trailingText: l10n.appsCountLabel(monitoredCount),
                    colors: colors,
                    onTap: () => context.push('/apps'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.nights_stay_outlined,
                    title: l10n.overnightBlockTitle,
                    trailingText: l10n.scheduleLabel,
                    colors: colors,
                    onTap: () => context.push('/overnight'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.wifi_off_rounded,
                    title: l10n.internetBlockerVpnTitle,
                    trailingText: vpn == null
                        ? l10n.openLabel
                        : (vpn.isRunning
                              ? '${vpn.activeBlockedPackages.length}'
                              : l10n.statusOff),
                    colors: colors,
                    onTap: () => context.push('/vpn'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.layers_outlined,
                    title: l10n.restrictionGroupsTitle,
                    trailingText: l10n.groupsCountLabel(
                      vpn?.groups.length ?? 0,
                    ),
                    colors: colors,
                    onTap: () => context.push('/groups'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Waiting Room',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _WaitingRoomSectionCard(
                colors: colors,
                isDark: isDark,
                mindfulEnabled: waitingRoom?.mindfulBreathingEnabled ?? true,
                brainGameEnabled: waitingRoom?.brainGameEnabled ?? false,
                onToggleMindful: (value) async {
                  await _handleWaitingRoomToggle(
                    context,
                    () => ref
                        .read(waitingRoomConfigProvider.notifier)
                        .setMindfulBreathing(value),
                  );
                },
                onToggleBrainGame: (value) async {
                  await _handleWaitingRoomToggle(
                    context,
                    () => ref
                        .read(waitingRoomConfigProvider.notifier)
                        .setBrainGame(value),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.appSettingsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.shield_outlined,
                    title: l10n.protectionTitle,
                    trailingText: switch (protection?.status) {
                      ProtectionLevel.protected => l10n.protectedLabel,
                      ProtectionLevel.requested => l10n.coolingOffLabel,
                      ProtectionLevel.unlockWindow => l10n.unlockWindowLabel,
                      _ => l10n.statusOff,
                    },
                    colors: colors,
                    onTap: () => context.push('/protection'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.timer_outlined,
                    title: l10n.invincibleWindowTitle,
                    trailingText: invincible == null || !invincible.enabled
                        ? l10n.offTapToLockIn
                        : (invincible.isOpen
                              ? '${l10n.openLabel} (${formatMinuteOfDay(context, invincible.windowStartMinute)})'
                              : formatMinuteOfDay(
                                  context,
                                  invincible.windowStartMinute,
                                )),
                    colors: colors,
                    onTap: () => context.push('/invincible-window'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.verified_user_outlined,
                    title: l10n.permissionsTitle,
                    trailingText: perms == null
                        ? l10n.checkLabel
                        : l10n.grantedCountLabel(perms.grantedCount),
                    colors: colors,
                    onTap: () => context.push('/permissions'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.translate_rounded,
                    title: l10n.languageLabel,
                    trailingText: switch (locale) {
                      AppLocale.system => l10n.languageSystem,
                      AppLocale.ta => l10n.languageTamil,
                      AppLocale.en => l10n.languageEnglish,
                    },
                    colors: colors,
                    onTap: () => _showLanguageDialog(context, ref, locale),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.save_alt_rounded,
                    title: l10n.backupLabel,
                    trailingText: 'JSON',
                    colors: colors,
                    onTap: () => _showBackupDialog(context, ref),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.battery_saver_rounded,
                    title: l10n.oemBatteryTitle,
                    trailingText: l10n.openLabel,
                    colors: colors,
                    onTap: () =>
                        ref.read(hostApiProvider).openOemBatterySettings(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.communitySupportTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.auto_awesome_outlined,
                    title: l10n.whatsNewTitle,
                    trailingText: versionInfo == null
                        ? l10n.historyLabel
                        : 'v${versionInfo.versionName}',
                    colors: colors,
                    onTap: () => context.push('/changelog'),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.code_rounded,
                    title: l10n.contributeGithub,
                    trailingText: 'FOSS',
                    colors: colors,
                    onTap: () => ref
                        .read(hostApiProvider)
                        .openExternalUrl(
                          'https://github.com/itzadhi/studyhelper',
                        ),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.lightbulb_outline_rounded,
                    title: l10n.suggestFeature,
                    trailingText: 'GitHub',
                    colors: colors,
                    onTap: () => ref
                        .read(hostApiProvider)
                        .openExternalUrl(
                          'https://github.com/itzadhi/studyhelper/issues/new?template=feature_request.md',
                        ),
                  ),
                  Divider(height: 1, indent: 48, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.bug_report_outlined,
                    title: l10n.reportBug,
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
                      await ref
                          .read(hostApiProvider)
                          .openExternalUrl(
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

  Future<void> _handleWaitingRoomToggle(
    BuildContext context,
    Future<WaitingRoomUpdateResult> Function() action,
  ) async {
    try {
      final result = await action();
      if (!result.isOk && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(result.lockedUntilMessage!)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update Waiting Room: $e')),
        );
      }
    }
  }

  Future<void> _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocale current,
  ) async {
    final colors = context.appColors;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.hero),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.languageLabel,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final option in [
                (AppLocale.system, context.l10n.languageSystem),
                (AppLocale.en, context.l10n.languageEnglish),
                (AppLocale.ta, 'தமிழ் (Tamil)'),
              ])
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.tile),
                  ),
                  title: Text(option.$2),
                  trailing: current == option.$1
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: colors.accentCobalt,
                        )
                      : null,
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale(option.$1);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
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
    if (!context.mounted) return;
    final importCtrl = TextEditingController();

    try {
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
                    final path = await BackupService.trySaveToDownloads(
                      jsonText,
                    );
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
                    backgroundColor: colors.accentCobalt,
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
    } finally {
      importCtrl.dispose();
    }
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
                    color: selected ? colors.accentCobalt : colors.borderSubtle,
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
                      color: colors.accentCobalt,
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
            const SizedBox(width: AppSpacing.md),
            Flexible(
              child: Text(
                trailingText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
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

class _WaitingRoomSectionCard extends StatelessWidget {
  const _WaitingRoomSectionCard({
    required this.colors,
    required this.isDark,
    required this.mindfulEnabled,
    required this.brainGameEnabled,
    required this.onToggleMindful,
    required this.onToggleBrainGame,
  });

  final AppColors colors;
  final bool isDark;
  final bool mindfulEnabled;
  final bool brainGameEnabled;
  final ValueChanged<bool> onToggleMindful;
  final ValueChanged<bool> onToggleBrainGame;

  @override
  Widget build(BuildContext context) {
    final violet = OpalPalette.violet(isDark);
    return DoodleCard(
      fillColor: colors.bgSurface,
      borderColor: colors.borderSubtle,
      child: Column(
        children: [
          _WaitingRoomToggleRow(
            icon: Icons.air_rounded,
            title: 'Mindful Moments',
            subtitle: 'Breathing Exercises',
            value: mindfulEnabled,
            accent: colors.accentTeal,
            colors: colors,
            isDark: isDark,
            onChanged: onToggleMindful,
          ),
          Divider(height: 1, indent: 48, color: colors.borderSubtle),
          _WaitingRoomToggleRow(
            icon: Icons.calculate_outlined,
            title: 'Brain Games',
            subtitle: 'Math Games',
            value: brainGameEnabled,
            accent: violet,
            colors: colors,
            isDark: isDark,
            onChanged: onToggleBrainGame,
          ),
        ],
      ),
    );
  }
}

class _WaitingRoomToggleRow extends StatelessWidget {
  const _WaitingRoomToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.accent,
    required this.colors,
    required this.isDark,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color accent;
  final AppColors colors;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: value
            ? RadialGradient(
                center: const Alignment(0.85, -0.5),
                radius: 1.45,
                colors: [
                  accent.withValues(alpha: isDark ? 0.18 : 0.12),
                  accent.withValues(alpha: 0.0),
                ],
              )
            : null,
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: value
                ? accent.withValues(alpha: isDark ? 0.2 : 0.14)
                : colors.bgSurfaceAlt,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: value ? accent : colors.textSecondary,
          ),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
        ),
        activeTrackColor: accent,
        value: value,
        onChanged: onChanged,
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
    return DoodleCard(
      fillColor: colors.bgSurface,
      borderColor: colors.borderSubtle,
      child: Column(children: children),
    );
  }
}
