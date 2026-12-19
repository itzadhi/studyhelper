import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/changelog/application/changelog_controller.dart';
import 'package:studyhelper/features/changelog/domain/changelog_models.dart';
import 'package:studyhelper/features/changelog/presentation/whats_new_sheet.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/features/focus_session/application/focus_session_controller.dart';
import 'package:studyhelper/features/goals/application/daily_goal_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/features/internet_blocker/presentation/restriction_groups_screen.dart';
import 'package:studyhelper/features/nsfw/application/nsfw_controller.dart';
import 'package:studyhelper/features/overnight/application/overnight_controller.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/features/settings/presentation/settings_tab.dart';
import 'package:studyhelper/features/stats/presentation/stats_tab.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/block_card.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/goal_bar.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/pill_nav.dart';
import 'package:studyhelper/shared/widgets/window_chip.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tabIndex = 0;
  late final PageController _pageController;
  bool _checkedWhatsNew = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _tabIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowWhatsNew());
  }

  Future<void> _maybeShowWhatsNew() async {
    if (_checkedWhatsNew || !mounted) return;
    _checkedWhatsNew = true;
    try {
      final info = await ref.read(appVersionInfoProvider.future);
      if (!mounted) return;
      final inv = ref.read(invincibleWindowProvider).valueOrNull;
      if (inv != null && inv.enabled && inv.isOpen) return;
      final releases = await ref.read(changelogReleasesProvider.future);
      final pending = ChangelogParser.releasesSince(
        releases,
        lastSeenVersionCode: info.lastSeenVersionCode,
        currentVersionCode: info.versionCode,
      );
      if (pending.isEmpty || !mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => WhatsNewSheet(
          releases: pending,
          onDismiss: () => ref
              .read(appVersionInfoProvider.notifier)
              .markSeen(info.versionCode),
        ),
      );
    } catch (_) {
      return;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int idx) {
    if (idx == _tabIndex) return;
    setState(() => _tabIndex = idx);
    if (_pageController.hasClients) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(idx);
      } else {
        _pageController.animateToPage(
          idx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tabIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tabIndex != 0) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            PageView(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (idx) {
                if (idx != _tabIndex) {
                  setState(() => _tabIndex = idx);
                }
              },
              children: [
                _KeepAliveTab(
                  child: _DailyCheckInBody(onOpenSettings: () => _selectTab(3)),
                ),
                _KeepAliveTab(
                  child: SafeArea(
                    bottom: false,
                    child: StatsTab(onOpenSettings: () => _selectTab(3)),
                  ),
                ),
                const _KeepAliveTab(
                  child: RestrictionGroupsScreen(embedded: true),
                ),
                const _KeepAliveTab(
                  child: SafeArea(bottom: false, child: SettingsTab()),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
              child: Center(
                child: PillNav(selectedIndex: _tabIndex, onSelect: _selectTab),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepAliveTab extends StatefulWidget {
  const _KeepAliveTab({required this.child});

  final Widget child;

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _DailyCheckInBody extends ConsumerWidget {
  const _DailyCheckInBody({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monitoredApps = ref.watch(monitoredAppsProvider);
    final antiDoom = ref.watch(antiDoomConfigProvider).valueOrNull;
    final antiDoomChip = (antiDoom != null && antiDoom.enabled)
        ? '${antiDoom.usageMinutes}m → ${antiDoom.blockMinutes}m'
        : l10n.fiveMinLimit;
    final focus = ref.watch(focusSessionProvider).valueOrNull;
    final focusChip = (focus != null && focus.active)
        ? formatCountdownMmSs(focus.remainingSeconds)
        : null;
    final overnight = ref.watch(overnightConfigProvider).valueOrNull;
    final nightStreak = overnight?.nightStreak ?? 0;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: MascotHeader(
            headerColor: colors.cardSky,
            mascotAccent: colors.accentSky,
            mascotVariant: MascotVariant.dragonBlue,
            topBar: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : colors.bgCanvas.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: LumiMascot(
                      size: 30,
                      accentColor: colors.accentLavender,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.dailyCheckIn,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const WindowChip(),
                    const SizedBox(width: AppSpacing.xs),
                    Material(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : colors.bgCanvas.withValues(alpha: 0.18),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: l10n.settingsTitle,
                        onPressed: onOpenSettings,
                        icon: Icon(
                          Icons.tune_rounded,
                          color: colors.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            eyebrow: l10n.greeting,
            heading: Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 30),
                children: [
                  TextSpan(text: l10n.goalPromptLine1),
                  TextSpan(
                    text: l10n.goalPromptLine2,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            bottomChild: Consumer(
              builder: (context, ref, _) {
                final goal = ref.watch(dailyGoalProvider);
                final label = goal.goalText == null
                    ? l10n.chooseGoal
                    : (goal.completed ? '✓ ${goal.goalText}' : goal.goalText!);
                return GoalBar(
                  label: label,
                  tintColor: isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : colors.bgCanvas.withValues(alpha: 0.25),
                  onTap: () => _showGoalPickerSheet(context, ref),
                );
              },
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            108 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.list(
            children: [
              AppMonitoringRow(
                monitoredApps: monitoredApps,
                onAddTap: () => context.push('/apps'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: BlockCard(
                      title: l10n.setAntiDoom,
                      cardColor: colors.cardPink,
                      accentColor: colors.accentBlush,
                      doodleKind: DoodleKind.flower,
                      chipLabel: antiDoomChip,
                      onTap: () => context.push('/cooldown'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: BlockCard(
                      title: l10n.blockAllApps,
                      cardColor: colors.cardPeriwinkle,
                      accentColor: colors.accentPeriwinkle,
                      doodleKind: DoodleKind.bunnyMushroom,
                      chipLabel: focusChip,
                      onTap: () => context.push('/focus'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              StreakCard(
                streakCount: nightStreak,
                onTap: () => context.push('/overnight'),
              ),
              const SizedBox(height: AppSpacing.md),
              Consumer(
                builder: (context, ref, _) {
                  final nsfw = ref.watch(nsfwConfigProvider).valueOrNull;
                  final isOn = nsfw?.enabled ?? true;
                  final customCount = nsfw?.customPatterns.length ?? 0;
                  return BlockCard(
                    title: l10n.nsfwBlockerCard,
                    cardColor: colors.cardSky,
                    accentColor: colors.accentSky,
                    doodleKind: DoodleKind.bunnyMushroom,
                    chipLabel: isOn
                        ? (customCount > 0
                              ? '${l10n.statusOn} · $customCount'
                              : '${l10n.statusOn} · 140+')
                        : l10n.statusOff,
                    onTap: () => context.push('/nsfw'),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Consumer(
                builder: (context, ref, _) {
                  final vpn = ref.watch(vpnStateProvider).valueOrNull;
                  final chip = vpn == null
                      ? l10n.localVpn
                      : (!vpn.hasConsent
                            ? l10n.statusSetup
                            : (vpn.isRunning
                                  ? '${vpn.activeBlockedPackages.length} · ${vpn.todayBlockedAttempts}'
                                  : l10n.statusOff));
                  return BlockCard(
                    title: l10n.internetBlockCard,
                    cardColor: colors.cardLavender,
                    accentColor: colors.accentLavender,
                    doodleKind: DoodleKind.cloud,
                    chipLabel: chip,
                    onTap: () => context.push('/vpn'),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showGoalPickerSheet(BuildContext context, WidgetRef ref) async {
    final colors = context.appColors;
    final current = ref.read(dailyGoalProvider);
    final customCtrl = TextEditingController(text: current.goalText ?? '');

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: colors.bgSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.hero),
          ),
        ),
        builder: (ctx) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Daily Check-in Goal',
                      style: Theme.of(ctx).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: DailyGoalController.presets.map((preset) {
                        return ActionChip(
                          label: Text(preset),
                          onPressed: () {
                            ref
                                .read(dailyGoalProvider.notifier)
                                .setGoal(preset);
                            Navigator.pop(ctx);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: customCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Or write your own goal',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        if (current.goalText != null) ...[
                          OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(dailyGoalProvider.notifier)
                                  .toggleCompleted();
                              Navigator.pop(ctx);
                            },
                            child: Text(
                              current.completed ? 'Mark Undone' : 'Mark Done ✓',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              ref
                                  .read(dailyGoalProvider.notifier)
                                  .setGoal(customCtrl.text);
                              Navigator.pop(ctx);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.accentLavender,
                              foregroundColor: colors.onAccent,
                            ),
                            child: const Text('Save Goal'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } finally {
      customCtrl.dispose();
    }
  }
}

class AppMonitoringRow extends StatelessWidget {
  const AppMonitoringRow({
    super.key,
    required this.monitoredApps,
    required this.onAddTap,
  });

  final List<dynamic> monitoredApps;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Flexible(
          child: Text(
            context.l10n.appMonitoring,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onAddTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    color: colors.textPrimary,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: monitoredApps.isEmpty
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAddTap,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tap + to pick apps',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                )
              : SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: monitoredApps.length,
                    itemBuilder: (context, index) {
                      final app = monitoredApps[index];
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.push(
                          '/app-restrictions/${Uri.encodeComponent(app.packageName)}',
                        ),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: AppIconBadge(
                              iconBytes: app.iconBytes,
                              size: 40,
                              label: app.appName,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
