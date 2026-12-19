import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/glass_container.dart';
import 'package:studyhelper/shared/widgets/invincible_lock_banner.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';
import 'package:studyhelper/shared/widgets/window_chip.dart';

class InternetBlockerScreen extends ConsumerStatefulWidget {
  const InternetBlockerScreen({super.key});

  @override
  ConsumerState<InternetBlockerScreen> createState() =>
      _InternetBlockerScreenState();
}

enum _AppFilter { all, blocked, monitored }

class _InternetBlockerScreenState extends ConsumerState<InternetBlockerScreen>
    with WidgetsBindingObserver {
  String _searchQuery = '';
  _AppFilter _filter = _AppFilter.all;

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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardPeriwinkle,
              mascotAccent: colors.accentPeriwinkle,
              mascotVariant: MascotVariant.dragonPurple,
              topBar: Row(
                children: [
                  Material(
                    color: colors.bgCanvas.withValues(alpha: 0.2),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const WindowChip(),
                  const SizedBox(width: AppSpacing.xs),
                  if (kDebugMode) ...[
                    Material(
                      color: colors.bgCanvas.withValues(alpha: 0.2),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'VPN Diagnostics',
                        onPressed: () => context.push('/vpn-diagnostics'),
                        icon: Icon(
                          Icons.bug_report_outlined,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Material(
                    color: colors.bgCanvas.withValues(alpha: 0.2),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Refresh',
                      onPressed: () =>
                          ref.read(vpnStateProvider.notifier).refresh(),
                      icon: Icon(
                        Icons.refresh_rounded,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              eyebrow: '100% Offline Blackhole VPN',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontSize: 30),
                  children: const [
                    TextSpan(text: 'Internet '),
                    TextSpan(
                      text: 'Blocker',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xxxl + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: vpnAsync.when(
              data: (vpn) {
                final hardening = hardeningAsync.valueOrNull;
                final apps = appsAsync.valueOrNull ?? const <AppInfo>[];
                final monitoredSet = ref
                    .watch(monitoredAppsProvider)
                    .map((a) => a.packageName)
                    .toSet();
                final filteredApps = apps.where((a) {
                  final matchesFilter = switch (_filter) {
                    _AppFilter.all => true,
                    _AppFilter.blocked =>
                      vpn.blockedPackages.contains(a.packageName) ||
                          vpn.activeBlockedPackages.contains(a.packageName),
                    _AppFilter.monitored => monitoredSet.contains(
                      a.packageName,
                    ),
                  };
                  if (!matchesFilter) return false;
                  if (_searchQuery.isEmpty) return true;
                  final q = _searchQuery.toLowerCase();
                  return a.appName.toLowerCase().contains(q) ||
                      a.packageName.toLowerCase().contains(q);
                }).toList();

                return SliverMainAxisGroup(
                  slivers: [
                    SliverList.list(
                      children: [
                        const InvincibleLockBanner(),
                        _StatusHeroCard(
                          vpn: vpn,
                          onPrimaryAction: () async {
                            final ctrl = ref.read(vpnStateProvider.notifier);
                            if (!vpn.hasConsent) {
                              await ctrl.requestConsent();
                            } else {
                              final ok = await ctrl.setQuickToggle(
                                !vpn.quickBlockEnabled,
                              );
                              if (!ok && context.mounted) {
                                _showLockedSnack(context);
                              }
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (vpn.sharedUidWarnings.isNotEmpty) ...[
                          _SharedUidBanner(warnings: vpn.sharedUidWarnings),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        _GroupsEntryCard(
                          groupCount: vpn.groups.length,
                          enabledCount: vpn.groups
                              .where((g) => g.enabled)
                              .length,
                          onTap: () => context.push('/groups'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _HardeningChecklistCard(
                          hardening: hardening,
                          onOpenVpnSettings: () => ref
                              .read(vpnStateProvider.notifier)
                              .openVpnSettings(),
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
                            if (!ok && context.mounted) {
                              _showLockedSnack(context);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Per-App Internet Block',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Only chosen apps route through the local blackhole VPN. '
                          'No traffic ever leaves your phone.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          onChanged: (v) =>
                              setState(() => _searchQuery = v.trim()),
                          decoration: const InputDecoration(
                            hintText: 'Search apps...',
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            ChoiceChip(
                              label: Text('All (${apps.length})'),
                              selected: _filter == _AppFilter.all,
                              onSelected: (_) =>
                                  setState(() => _filter = _AppFilter.all),
                            ),
                            ChoiceChip(
                              label: Text(
                                'Blocked (${vpn.blockedPackages.length})',
                              ),
                              selected: _filter == _AppFilter.blocked,
                              onSelected: (_) =>
                                  setState(() => _filter = _AppFilter.blocked),
                            ),
                            ChoiceChip(
                              label: Text('Monitored (${monitoredSet.length})'),
                              selected: _filter == _AppFilter.monitored,
                              onSelected: (_) => setState(
                                () => _filter = _AppFilter.monitored,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                    if (filteredApps.isEmpty)
                      SliverToBoxAdapter(
                        child: GlassContainer(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Row(
                            children: [
                              Icon(
                                _searchQuery.isNotEmpty
                                    ? Icons.search_off_rounded
                                    : Icons.apps_rounded,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? 'No apps match "$_searchQuery"'
                                          : switch (_filter) {
                                              _AppFilter.blocked =>
                                                'No blocked apps yet',
                                              _AppFilter.monitored =>
                                                'No monitored apps yet',
                                              _AppFilter.all => 'No apps found',
                                            },
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? 'Try a different app name or package.'
                                          : switch (_filter) {
                                              _AppFilter.blocked => 'Toggle any app in All to cut its internet access.',
                                              _AppFilter.monitored => 'Add monitored apps from the home screen to manage them here.',
                                              _AppFilter.all => 'Installed apps will appear here.',
                                            },
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverList.builder(
                        itemCount: filteredApps.length,
                        itemBuilder: (context, i) {
                          final app = filteredApps[i];
                          final isFirst = i == 0;
                          final isLast = i == filteredApps.length - 1;
                          final isDark =
                              Theme.of(context).brightness == Brightness.dark;
                          final borderRadius = BorderRadius.vertical(
                            top: isFirst
                                ? const Radius.circular(AppRadii.card)
                                : Radius.zero,
                            bottom: isLast
                                ? const Radius.circular(AppRadii.card)
                                : Radius.zero,
                          );
                          return ClipRRect(
                            borderRadius: borderRadius,
                            clipBehavior: Clip.antiAlias,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.bgSurface.withValues(
                                  alpha: isDark ? 0.80 : 1.0,
                                ),
                                border: Border(
                                  left: BorderSide(color: colors.borderSubtle),
                                  right: BorderSide(color: colors.borderSubtle),
                                  top: isFirst
                                      ? BorderSide(color: colors.borderSubtle)
                                      : BorderSide.none,
                                  bottom: BorderSide(
                                    color: colors.borderSubtle,
                                  ),
                                ),
                                borderRadius: borderRadius,
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: _AppInternetTile(
                                  app: app,
                                  blocked: vpn.blockedPackages.contains(
                                    app.packageName,
                                  ),
                                  activeNow: vpn.activeBlockedPackages.contains(
                                    app.packageName,
                                  ),
                                  onToggle: (val) async {
                                    final ok = await ref
                                        .read(vpnStateProvider.notifier)
                                        .toggleApp(app.packageName, val);
                                    if (!ok && context.mounted) {
                                      _showLockedSnack(context);
                                    }
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (err, _) => SliverToBoxAdapter(
                child: Text('Failed to load VPN state: $err'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLockedSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Locked outside Invincible Window or blocked by one-way policy.',
        ),
      ),
    );
  }
}

class _StatusHeroCard extends StatelessWidget {
  const _StatusHeroCard({required this.vpn, required this.onPrimaryAction});

  final VpnState vpn;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusLabel = !vpn.hasConsent
        ? 'Needs VPN Permission'
        : (vpn.isRunning
              ? 'Active (${vpn.activeBlockedPackages.length} blocked)'
              : (vpn.blockedPackages.isEmpty
                    ? 'Ready · Pick apps below'
                    : 'Paused'));
    final actionLabel = !vpn.hasConsent
        ? 'Grant Local VPN Permission'
        : (vpn.quickBlockEnabled
              ? 'Pause Quick Internet Block'
              : 'Resume Quick Internet Block');

    return Material(
      color: colors.cardLavender.withValues(alpha: isDark ? 0.80 : 1.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(
          color: isDark
              ? colors.accentLavender.withValues(alpha: 0.24)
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TimerChip(label: statusLabel),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        '${vpn.todayBlockedAttempts} blocked today',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${vpn.activeBlockedPackages.length} app(s) offline right now',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? colors.accentLavender : colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'IPv4 + IPv6 blackhole tunnel. Packets are discarded on-device; '
                  'zero INTERNET permission.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textPrimary.withValues(alpha: 0.8),
                  ),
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

class _GroupsEntryCard extends StatelessWidget {
  const _GroupsEntryCard({
    required this.groupCount,
    required this.enabledCount,
    required this.onTap,
  });

  final int groupCount;
  final int enabledCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: colors.cardSky,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(
          color: isDark
              ? colors.accentSky.withValues(alpha: 0.24)
              : Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Restriction Groups & Schedules',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isDark ? colors.accentSky : colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      groupCount == 0
                          ? 'Create timed app bundles (Sleep, Study, Work)'
                          : '$enabledCount of $groupCount group(s) active',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const CircleArrowButton(),
            ],
          ),
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final joined = warnings.map((w) => w.packages.join(', ')).join(' • ');
    return Material(
      color: colors.bgSurface.withValues(alpha: isDark ? 0.80 : 1.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      color: colors.bgSurface.withValues(alpha: isDark ? 0.80 : 1.0),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: colors.bgSurface.withValues(alpha: isDark ? 0.80 : 1.0),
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
              subtitle: const Text(
                'Also block monitored apps online during cooldown',
              ),
              value: vpn.blockOnUsageLimit,
              onChanged: (v) =>
                  onChanged(v, vpn.blockOnOvernight, vpn.blockOnFocus),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Cut internet during Overnight Block'),
              subtitle: const Text(
                'Stop background sync/notifications at night',
              ),
              value: vpn.blockOnOvernight,
              onChanged: (v) =>
                  onChanged(vpn.blockOnUsageLimit, v, vpn.blockOnFocus),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Cut internet during Focus Session'),
              subtitle: const Text(
                'Keep monitored apps offline during Block All Apps Now',
              ),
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
      onTap: () => onToggle(!blocked),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
      trailing: Switch(value: blocked, onChanged: onToggle),
    );
  }
}
