import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class InternetBlockerScreen extends ConsumerStatefulWidget {
  const InternetBlockerScreen({super.key});

  @override
  ConsumerState<InternetBlockerScreen> createState() =>
      _InternetBlockerScreenState();
}

class _InternetBlockerScreenState extends ConsumerState<InternetBlockerScreen>
    with WidgetsBindingObserver {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(vpnStateProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final vpnAsync = ref.watch(vpnStateProvider);
    final hardeningAsync = ref.watch(vpnHardeningProvider);
    final appsAsync = ref.watch(installedAppsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Internet Blocker'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.read(vpnStateProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: vpnAsync.when(
        data: (vpn) {
          final hardening = hardeningAsync.valueOrNull;
          final apps = appsAsync.valueOrNull ?? const <AppInfo>[];
          final filteredApps = apps.where((a) {
            if (_searchQuery.isEmpty) return true;
            final q = _searchQuery.toLowerCase();
            return a.appName.toLowerCase().contains(q) ||
                a.packageName.toLowerCase().contains(q);
          }).toList();

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              _StatusHeroCard(
                vpn: vpn,
                onPrimaryAction: () async {
                  final ctrl = ref.read(vpnStateProvider.notifier);
                  if (!vpn.hasConsent) {
                    await ctrl.requestConsent();
                  } else {
                    final ok = await ctrl.setQuickToggle(!vpn.quickBlockEnabled);
                    if (!ok && context.mounted) {
                      _showLockedSnack(context);
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              if (!vpn.editWindowOpen) ...[
                _EditWindowLockedCard(
                  onUnlockTap: () => _promptEditWindowPin(context),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (vpn.sharedUidWarnings.isNotEmpty) ...[
                _SharedUidBanner(warnings: vpn.sharedUidWarnings),
                const SizedBox(height: AppSpacing.md),
              ],
              _HardeningChecklistCard(
                hardening: hardening,
                onOpenVpnSettings: () =>
                    ref.read(vpnStateProvider.notifier).openVpnSettings(),
              ),
              const SizedBox(height: AppSpacing.md),
              _TriggersCard(
                vpn: vpn,
                onChanged: (usage, overnight, focus) async {
                  final ok = await ref
                      .read(vpnStateProvider.notifier)
                      .setTriggers(
                        blockOnUsageLimit: usage,
                        blockOnOvernight: overnight,
                        blockOnFocus: focus,
                      );
                  if (!ok && context.mounted) _showLockedSnack(context);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _GroupsCard(
                groups: vpn.groups,
                apps: apps,
                onAddGroup: () => _showNewGroupDialog(context, apps),
                onToggleGroup: (g, enabled) async {
                  final ok = await ref.read(vpnStateProvider.notifier).saveGroup(
                        VpnGroup(
                          id: g.id,
                          name: g.name,
                          packages: g.packages,
                          enabled: enabled,
                          scheduleEnabled: g.scheduleEnabled,
                          startMinute: g.startMinute,
                          endMinute: g.endMinute,
                        ),
                      );
                  if (!ok && context.mounted) _showLockedSnack(context);
                },
                onDeleteGroup: (id) async {
                  final ok = await ref
                      .read(vpnStateProvider.notifier)
                      .deleteGroup(id);
                  if (!ok && context.mounted) _showLockedSnack(context);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Per-App Internet Block',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Only chosen apps are routed through the local blackhole VPN. '
                'No traffic ever leaves your phone.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search apps...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: colors.bgSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    borderSide: BorderSide(color: colors.borderSubtle),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final app in filteredApps)
                _AppInternetTile(
                  app: app,
                  blocked: vpn.blockedPackages.contains(app.packageName),
                  activeNow:
                      vpn.activeBlockedPackages.contains(app.packageName),
                  onToggle: (val) async {
                    final ok = await ref
                        .read(vpnStateProvider.notifier)
                        .toggleApp(app.packageName, val);
                    if (!ok && context.mounted) _showLockedSnack(context);
                  },
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Failed to load VPN state: $err')),
      ),
    );
  }

  void _showLockedSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Loosening rules is locked. Unlock the 10-minute Edit Window with your PIN first.',
        ),
      ),
    );
  }

  Future<void> _promptEditWindowPin(BuildContext context) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unlock 10-Min Edit Window'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Protection PIN',
            hintText: 'Enter your PIN',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final verified = await ref
                  .read(vpnStateProvider.notifier)
                  .openEditWindow(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx, verified);
            },
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
    if (ok == false && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect PIN.')),
      );
    }
  }

  Future<void> _showNewGroupDialog(
    BuildContext context,
    List<AppInfo> apps,
  ) async {
    final nameCtrl = TextEditingController();
    var scheduleEnabled = true;
    var startHour = 22;
    var endHour = 7;
    final selected = <String>{};

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            maxChildSize: 0.92,
            builder: (ctx, scrollCtrl) => Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New Restriction Group',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Group name (e.g. Social Media)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Schedule active window'),
                    subtitle: Text(
                      scheduleEnabled
                          ? '${startHour.toString().padLeft(2, '0')}:00 – ${endHour.toString().padLeft(2, '0')}:00'
                          : 'Always active',
                    ),
                    value: scheduleEnabled,
                    onChanged: (v) => setSheetState(() => scheduleEnabled = v),
                  ),
                  if (scheduleEnabled)
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: startHour,
                            decoration: const InputDecoration(labelText: 'Start'),
                            items: [
                              for (var h = 0; h < 24; h++)
                                DropdownMenuItem(
                                  value: h,
                                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setSheetState(() => startHour = v);
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: endHour,
                            decoration: const InputDecoration(labelText: 'End'),
                            items: [
                              for (var h = 0; h < 24; h++)
                                DropdownMenuItem(
                                  value: h,
                                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setSheetState(() => endHour = v);
                            },
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: apps.length,
                      itemBuilder: (ctx, i) {
                        final app = apps[i];
                        final checked = selected.contains(app.packageName);
                        return CheckboxListTile(
                          value: checked,
                          onChanged: (v) {
                            setSheetState(() {
                              if (v == true) {
                                selected.add(app.packageName);
                              } else {
                                selected.remove(app.packageName);
                              }
                            });
                          },
                          secondary: AppIconBadge(
                            label: app.appName,
                            iconBytes: app.iconBytes,
                            size: 36,
                          ),
                          title: Text(app.appName),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final name = nameCtrl.text.trim();
                        if (name.isEmpty || selected.isEmpty) return;
                        final id = 'grp_${DateTime.now().millisecondsSinceEpoch}';
                        await ref.read(vpnStateProvider.notifier).saveGroup(
                              VpnGroup(
                                id: id,
                                name: name,
                                packages: selected.toList(),
                                enabled: true,
                                scheduleEnabled: scheduleEnabled,
                                startMinute: startHour * 60,
                                endMinute: endHour * 60,
                              ),
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Save Group'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusHeroCard extends StatelessWidget {
  const _StatusHeroCard({
    required this.vpn,
    required this.onPrimaryAction,
  });

  final VpnState vpn;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusLabel = !vpn.hasConsent
        ? 'Needs VPN Permission'
        : (vpn.isRunning ? 'Active (Local Blackhole)' : 'Not Connected');
    final actionLabel = !vpn.hasConsent
        ? 'Grant Local VPN Permission'
        : (vpn.quickBlockEnabled
            ? 'Pause Quick Internet Block'
            : 'Resume Quick Internet Block');

    return Container(
      decoration: BoxDecoration(
        color: colors.cardPeriwinkle,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: isDark
              ? colors.accentPeriwinkle.withValues(alpha: 0.25)
              : Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          DoodleBackground(
            kind: DoodleKind.cloud,
            size: 112,
            left: -12,
            bottom: -16,
            opacity: isDark ? 0.34 : 0.36,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TimerChip(label: statusLabel),
                    const Spacer(),
                    Text(
                      '${vpn.todayBlockedAttempts} blocked today',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${vpn.activeBlockedPackages.length} app(s) offline right now',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark ? colors.accentPeriwinkle : colors.textPrimary,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'IPv4 + IPv6 blackhole tunnel. Packets are discarded on-device; '
                  'no INTERNET permission.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: colors.textPrimary.withValues(alpha: 0.8)),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onPrimaryAction,
                    child: Text(actionLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditWindowLockedCard extends StatelessWidget {
  const _EditWindowLockedCard({required this.onUnlockTap});

  final VoidCallback onUnlockTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.cardPink,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_rounded, color: colors.textPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'You can add stricter blocks anytime. Unlock Edit Window to remove or weaken rules.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          TextButton(
            onPressed: onUnlockTap,
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
  }
}

class _SharedUidBanner extends StatelessWidget {
  const _SharedUidBanner({required this.warnings});

  final List<VpnSharedUidWarning> warnings;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final joined = warnings.map((w) => w.packages.join(', ')).join(' • ');
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: colors.accentSky),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Shared Android UID detected: $joined. Android blocks apps sharing a UID together.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _HardeningChecklistCard extends StatelessWidget {
  const _HardeningChecklistCard({
    required this.hardening,
    required this.onOpenVpnSettings,
  });

  final VpnHardeningStatus? hardening;
  final VoidCallback onOpenVpnSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final h = hardening;
    final items = [
      ('Local VPN permission granted', h?.hasConsent ?? false),
      ('Always-on VPN enabled in Android', h?.isAlwaysOn ?? false),
      ('Block connections without VPN', h?.isLockdown ?? false),
      ('Battery optimization exempt', h?.batteryExempt ?? false),
      ('Settings Guard protecting VPN dialog', h?.settingsGuardActive ?? false),
      ('Rule store HMAC integrity valid', h?.rulesIntegrityValid ?? true),
    ];

    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Make It Stronger',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    item.$2
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: item.$2 ? colors.accentSky : colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      item.$1,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: onOpenVpnSettings,
            icon: const Icon(Icons.vpn_key_rounded, size: 18),
            label: const Text('Open Android VPN Settings'),
          ),
        ],
      ),
      ),
    );
  }
}

class _TriggersCard extends StatelessWidget {
  const _TriggersCard({required this.vpn, required this.onChanged});

  final VpnState vpn;
  final void Function(bool usage, bool overnight, bool focus) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Automatic Triggers',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cut internet on Anti-Doom limit'),
            subtitle: const Text('Also block monitored apps online during cooldown'),
            value: vpn.blockOnUsageLimit,
            onChanged: (v) =>
                onChanged(v, vpn.blockOnOvernight, vpn.blockOnFocus),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cut internet during Overnight Block'),
            subtitle: const Text('Stop background sync/notifications at night'),
            value: vpn.blockOnOvernight,
            onChanged: (v) =>
                onChanged(vpn.blockOnUsageLimit, v, vpn.blockOnFocus),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cut internet during Focus Session'),
            subtitle: const Text('Keep monitored apps offline during Block All Apps Now'),
            value: vpn.blockOnFocus,
            onChanged: (v) =>
                onChanged(vpn.blockOnUsageLimit, vpn.blockOnOvernight, v),
          ),
        ],
      ),
      ),
    );
  }
}

class _GroupsCard extends StatelessWidget {
  const _GroupsCard({
    required this.groups,
    required this.apps,
    required this.onAddGroup,
    required this.onToggleGroup,
    required this.onDeleteGroup,
  });

  final List<VpnGroup> groups;
  final List<AppInfo> apps;
  final VoidCallback onAddGroup;
  final void Function(VpnGroup group, bool enabled) onToggleGroup;
  final void Function(String id) onDeleteGroup;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Restriction Groups & Schedules',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: onAddGroup,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New'),
              ),
            ],
          ),
          if (groups.isEmpty)
            Text(
              'Group apps (e.g. Social Media) and block their internet on a schedule.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colors.textSecondary),
            )
          else
            for (final g in groups)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(g.name),
                subtitle: Text(
                  g.scheduleEnabled
                      ? '${g.packages.length} apps · ${_fmtMin(g.startMinute)}–${_fmtMin(g.endMinute)}'
                      : '${g.packages.length} apps · Always active',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: g.enabled,
                      onChanged: (v) => onToggleGroup(g, v),
                    ),
                    IconButton(
                      tooltip: 'Delete group',
                      onPressed: () => onDeleteGroup(g.id),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              ),
        ],
      ),
      ),
    );
  }

  String _fmtMin(int m) {
    final h = (m ~/ 60).toString().padLeft(2, '0');
    final min = (m % 60).toString().padLeft(2, '0');
    return '$h:$min';
  }
}

class _AppInternetTile extends StatelessWidget {
  const _AppInternetTile({
    required this.app,
    required this.blocked,
    required this.activeNow,
    required this.onToggle,
  });

  final AppInfo app;
  final bool blocked;
  final bool activeNow;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: AppIconBadge(
        label: app.appName,
        iconBytes: app.iconBytes,
        size: 40,
      ),
      title: Text(app.appName),
      subtitle: Text(
        activeNow ? 'Offline now' : app.packageName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: activeNow ? colors.accentBlush : colors.textSecondary,
            ),
      ),
      trailing: Switch(
        value: blocked,
        onChanged: onToggle,
      ),
    );
  }
}
