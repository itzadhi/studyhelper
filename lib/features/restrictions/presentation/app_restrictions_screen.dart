import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/features/protection/presentation/invincible_window_sheet.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/invincible_lock_banner.dart';
import 'package:studyhelper/shared/widgets/restriction_row.dart';
import 'package:studyhelper/shared/widgets/usage_ring.dart';
import 'package:studyhelper/shared/widgets/window_chip.dart';

final perAppRestrictionProvider =
    FutureProvider.family<PerAppRestrictionState, String>((ref, pkg) async {
      final api = ref.watch(hostApiProvider);
      return api.getPerAppRestriction(pkg);
    });

class AppRestrictionsScreen extends ConsumerWidget {
  const AppRestrictionsScreen({super.key, required this.packageName});

  final String packageName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final stateAsync = ref.watch(perAppRestrictionProvider(packageName));
    final invincible = ref.watch(invincibleWindowProvider).valueOrNull;
    final vpn = ref.watch(vpnStateProvider).valueOrNull;
    final apps =
        ref.watch(installedAppsProvider).valueOrNull ?? const <AppInfo>[];
    final appInfo = apps.where((a) => a.packageName == packageName).firstOrNull;
    final invincibleEnabled = invincible?.enabled ?? false;
    final isLocked = invincibleEnabled && !(invincible?.isOpen ?? true);
    final opensAt = invincible != null
        ? formatMinuteOfDay(context, invincible.windowStartMinute)
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(stateAsync.valueOrNull?.appName ?? packageName),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: WindowChip(),
          ),
        ],
      ),
      body: stateAsync.when(
        data: (rule) {
          final usedMin = rule.todayUsedSeconds ~/ 60;
          final timerProgress = rule.dailyTimerMinutes > 0
              ? (rule.todayUsedSeconds / (rule.dailyTimerMinutes * 60)).clamp(
                  0.0,
                  1.0,
                )
              : 0.0;
          final groupName = vpn?.groups
              .where((g) => g.id == rule.groupId)
              .firstOrNull
              ?.name;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxxl + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              const InvincibleLockBanner(),
              Material(
                color: colors.cardSky,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      UsageRing(
                        progress: timerProgress,
                        size: 58,
                        strokeWidth: 5,
                        color: colors.accentLavender,
                        child: AppIconBadge(
                          label: rule.appName,
                          iconBytes: appInfo?.iconBytes,
                          size: 44,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rule.appName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rule.dailyTimerMinutes > 0
                                  ? '${usedMin}m used today / ${rule.dailyTimerMinutes}m limit'
                                  : '${usedMin}m used today · No limit',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: colors.textPrimary.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const MascotSvg(
                        variant: MascotVariant.dragonPurple,
                        size: 46,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Restrictions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsGroupCard(
                children: [
                  RestrictionRow(
                    icon: Icons.hourglass_bottom_rounded,
                    title: 'App timer',
                    subtitle: rule.dailyTimerMinutes > 0
                        ? (invincibleEnabled
                              ? '${rule.dailyTimerMinutes} minutes (lowering only)'
                              : '${rule.dailyTimerMinutes} minutes')
                        : 'Not set',
                    lockedOpensAt: isLocked ? opensAt : null,
                    onTap: () => isLocked
                        ? _showLocked(context, opensAt)
                        : _editTimer(context, ref, rule, invincibleEnabled),
                  ),
                  RestrictionRow(
                    icon: Icons.notifications_active_outlined,
                    title: 'Usage reminder',
                    subtitle: switch (rule.reminderStyle) {
                      AppReminderStyle.toast => 'Toast (preference)',
                      AppReminderStyle.notification =>
                        'Notification (preference)',
                      AppReminderStyle.off => 'Off (preference)',
                    },
                    onTap: () => _editReminder(context, ref, rule),
                  ),
                  RestrictionRow(
                    icon: Icons.rocket_launch_outlined,
                    title: 'Launch limit',
                    subtitle: rule.launchLimit > 0
                        ? '${rule.todayLaunchCount} / ${rule.launchLimit} opens today'
                        : 'Launched ${rule.todayLaunchCount} times today',
                    lockedOpensAt: isLocked ? opensAt : null,
                    onTap: () => isLocked
                        ? _showLocked(context, opensAt)
                        : _editLaunchLimit(
                            context,
                            ref,
                            rule,
                            invincibleEnabled,
                          ),
                  ),
                  RestrictionRow(
                    icon: Icons.wb_sunny_outlined,
                    title: 'Active period',
                    subtitle:
                        rule.activeStartMinute >= 0 && rule.activeEndMinute >= 0
                        ? (invincibleEnabled
                              ? 'Allowed ${_fmtMin(rule.activeStartMinute)} – ${_fmtMin(rule.activeEndMinute)} (narrowing only)'
                              : 'Allowed ${_fmtMin(rule.activeStartMinute)} – ${_fmtMin(rule.activeEndMinute)}')
                        : 'Not set',
                    lockedOpensAt: isLocked ? opensAt : null,
                    onTap: () => isLocked
                        ? _showLocked(context, opensAt)
                        : _editActivePeriod(
                            context,
                            ref,
                            rule,
                            invincibleEnabled,
                          ),
                  ),
                  RestrictionRow(
                    icon: Icons.wifi_off_rounded,
                    title: 'Internet access',
                    subtitle: rule.internetBlocked
                        ? (invincibleEnabled
                              ? 'Blocked (Active · one-way)'
                              : 'Blocked (tap to allow)')
                        : 'Tap to cut internet access',
                    lockedOpensAt: isLocked
                        ? opensAt
                        : (invincibleEnabled && rule.internetBlocked
                              ? 'Active'
                              : null),
                    trailing: Switch(
                      value: rule.internetBlocked,
                      onChanged:
                          (isLocked ||
                              (invincibleEnabled && rule.internetBlocked))
                          ? null
                          : (v) async {
                              await _saveRule(
                                context,
                                ref,
                                _copyRule(rule, internetBlocked: v),
                              );
                            },
                    ),
                    onTap: () {
                      if (isLocked) {
                        _showLocked(context, opensAt);
                      } else if (invincibleEnabled && rule.internetBlocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'One-way policy: internet block cannot be switched off directly.',
                            ),
                          ),
                        );
                      } else {
                        _saveRule(
                          context,
                          ref,
                          _copyRule(
                            rule,
                            internetBlocked: !rule.internetBlocked,
                          ),
                        );
                      }
                    },
                  ),
                  RestrictionRow(
                    icon: Icons.layers_outlined,
                    title: 'Restriction group',
                    subtitle: groupName ?? 'Not set (tap to join)',
                    lockedOpensAt: isLocked ? opensAt : null,
                    onTap: () => isLocked
                        ? _showLocked(context, opensAt)
                        : _joinGroup(
                            context,
                            ref,
                            rule,
                            vpn?.groups ?? const [],
                            invincibleEnabled,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Quick actions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsGroupCard(
                children: [
                  RestrictionRow(
                    icon: Icons.open_in_new_rounded,
                    title: 'Launch app',
                    subtitle: 'Open ${rule.appName}',
                    onTap: () =>
                        ref.read(hostApiProvider).launchApp(rule.packageName),
                  ),
                  RestrictionRow(
                    icon: Icons.settings_applications_outlined,
                    title: 'Go to app settings',
                    subtitle: 'Manage system storage & notifications',
                    onTap: () => ref
                        .read(hostApiProvider)
                        .openAppSystemSettings(rule.packageName),
                  ),
                ],
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  void _showLocked(BuildContext context, String? opensAt) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opensAt != null
              ? 'Locked until $opensAt (Invincible Window).'
              : 'Locked outside Invincible Window.',
        ),
      ),
    );
  }

  Future<void> _saveRule(
    BuildContext context,
    WidgetRef ref,
    PerAppRestrictionState updated,
  ) async {
    final ok = await ref.read(hostApiProvider).savePerAppRestriction(updated);
    if (ok && updated.internetBlocked) {
      final vpn = ref.read(vpnStateProvider).valueOrNull;
      if (vpn != null && !vpn.hasConsent) {
        await ref.read(vpnStateProvider.notifier).requestConsent();
      }
    }
    ref.invalidate(perAppRestrictionProvider(packageName));
    ref.invalidate(vpnStateProvider);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'One-way policy rejected loosening or locked outside window.',
          ),
        ),
      );
    }
  }

  Future<void> _editTimer(
    BuildContext context,
    WidgetRef ref,
    PerAppRestrictionState rule,
    bool invincibleEnabled,
  ) async {
    final maxAllowed = (invincibleEnabled && rule.dailyTimerMinutes > 0)
        ? rule.dailyTimerMinutes
        : 180;
    var val = rule.dailyTimerMinutes > 0 ? rule.dailyTimerMinutes : 45;
    if (val > maxAllowed) val = maxAllowed;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Daily App Timer',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                (invincibleEnabled && rule.dailyTimerMinutes > 0)
                    ? 'Current: ${rule.dailyTimerMinutes}m (lowering only)'
                    : 'Choose daily limit (minutes)',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$val min',
                style: Theme.of(ctx).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Slider(
                min: 5,
                max: maxAllowed.toDouble().clamp(5, 180),
                divisions: ((maxAllowed - 5) ~/ 5).clamp(1, 35),
                value: val.toDouble().clamp(5, maxAllowed.toDouble()),
                onChanged: (d) => setSheet(() => val = (d / 5).round() * 5),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (!invincibleEnabled && rule.dailyTimerMinutes > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _saveRule(
                            context,
                            ref,
                            _copyRule(rule, dailyTimerMinutes: 0),
                          );
                        },
                        child: const Text('Clear Limit'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _saveRule(
                          context,
                          ref,
                          _copyRule(rule, dailyTimerMinutes: val),
                        );
                      },
                      child: const Text('Save Timer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editReminder(
    BuildContext context,
    WidgetRef ref,
    PerAppRestrictionState rule,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Usage Reminder Style',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final style in AppReminderStyle.values)
              ListTile(
                title: Text(style.name.toUpperCase()),
                trailing: rule.reminderStyle == style
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  await _saveRule(
                    context,
                    ref,
                    _copyRule(rule, reminderStyle: style),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _editLaunchLimit(
    BuildContext context,
    WidgetRef ref,
    PerAppRestrictionState rule,
    bool invincibleEnabled,
  ) async {
    final maxAllowed = (invincibleEnabled && rule.launchLimit > 0)
        ? rule.launchLimit
        : 100;
    var val = rule.launchLimit > 0 ? rule.launchLimit : 5;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Daily Launch Limit',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: val > 1 ? () => setSheet(() => val--) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  Text(
                    '$val opens',
                    style: Theme.of(ctx).textTheme.headlineSmall,
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  IconButton.filledTonal(
                    onPressed: val < maxAllowed
                        ? () => setSheet(() => val++)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  if (!invincibleEnabled && rule.launchLimit > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _saveRule(
                            context,
                            ref,
                            _copyRule(rule, launchLimit: 0),
                          );
                        },
                        child: const Text('Clear Limit'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _saveRule(
                          context,
                          ref,
                          _copyRule(rule, launchLimit: val),
                        );
                      },
                      child: const Text('Save Limit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editActivePeriod(
    BuildContext context,
    WidgetRef ref,
    PerAppRestrictionState rule,
    bool invincibleEnabled,
  ) async {
    var startMin = rule.activeStartMinute >= 0
        ? rule.activeStartMinute
        : 9 * 60;
    var endMin = rule.activeEndMinute >= 0 ? rule.activeEndMinute : 21 * 60;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Allowed Active Period',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                invincibleEnabled
                    ? 'App is allowed only inside these hours (narrowing only).'
                    : 'App is allowed only inside these hours.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final p = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay(
                            hour: startMin ~/ 60,
                            minute: startMin % 60,
                          ),
                        );
                        if (p != null) {
                          setSheet(() => startMin = p.hour * 60 + p.minute);
                        }
                      },
                      child: Text('From ${_fmtMin(startMin)}'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final p = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay(
                            hour: endMin ~/ 60,
                            minute: endMin % 60,
                          ),
                        );
                        if (p != null) {
                          setSheet(() => endMin = p.hour * 60 + p.minute);
                        }
                      },
                      child: Text('Until ${_fmtMin(endMin)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  if (!invincibleEnabled &&
                      rule.activeStartMinute >= 0 &&
                      rule.activeEndMinute >= 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _saveRule(
                            context,
                            ref,
                            _copyRule(
                              rule,
                              activeStartMinute: -1,
                              activeEndMinute: -1,
                            ),
                          );
                        },
                        child: const Text('Clear Period'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _saveRule(
                          context,
                          ref,
                          _copyRule(
                            rule,
                            activeStartMinute: startMin,
                            activeEndMinute: endMin,
                          ),
                        );
                      },
                      child: const Text('Save Active Period'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _joinGroup(
    BuildContext context,
    WidgetRef ref,
    PerAppRestrictionState rule,
    List<VpnGroup> groups,
    bool invincibleEnabled,
  ) async {
    if (invincibleEnabled && rule.groupId != null && rule.groupId!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'One-way policy: cannot leave a restriction group directly.',
          ),
        ),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Join Restriction Group',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            if (groups.isEmpty)
              const Text('No restriction groups created yet.')
            else
              for (final g in groups)
                ListTile(
                  title: Text(g.name),
                  subtitle: Text('${g.packages.length} apps'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final nextPkgs = {...g.packages, rule.packageName}.toList();
                    await ref
                        .read(vpnStateProvider.notifier)
                        .saveGroup(
                          VpnGroup(
                            id: g.id,
                            name: g.name,
                            packages: nextPkgs,
                            enabled: g.enabled,
                            scheduleEnabled: g.scheduleEnabled,
                            startMinute: g.startMinute,
                            endMinute: g.endMinute,
                            dailyLimitMinutes: g.dailyLimitMinutes,
                            daysMask: g.daysMask,
                            cutInternet: g.cutInternet,
                          ),
                        );
                    if (!context.mounted) return;
                    await _saveRule(
                      context,
                      ref,
                      _copyRule(rule, groupId: g.id),
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }

  PerAppRestrictionState _copyRule(
    PerAppRestrictionState r, {
    int? dailyTimerMinutes,
    int? launchLimit,
    int? activeStartMinute,
    int? activeEndMinute,
    AppReminderStyle? reminderStyle,
    bool? internetBlocked,
    String? groupId,
  }) {
    return PerAppRestrictionState(
      packageName: r.packageName,
      appName: r.appName,
      dailyTimerMinutes: dailyTimerMinutes ?? r.dailyTimerMinutes,
      todayUsedSeconds: r.todayUsedSeconds,
      launchLimit: launchLimit ?? r.launchLimit,
      todayLaunchCount: r.todayLaunchCount,
      activeStartMinute: activeStartMinute ?? r.activeStartMinute,
      activeEndMinute: activeEndMinute ?? r.activeEndMinute,
      reminderStyle: reminderStyle ?? r.reminderStyle,
      internetBlocked: internetBlocked ?? r.internetBlocked,
      groupId: groupId ?? r.groupId,
    );
  }

  String _fmtMin(int m) {
    final h = (m ~/ 60).toString().padLeft(2, '0');
    final min = (m % 60).toString().padLeft(2, '0');
    return '$h:$min';
  }
}
