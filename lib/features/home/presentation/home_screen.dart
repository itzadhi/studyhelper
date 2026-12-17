import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/features/settings/presentation/settings_tab.dart';
import 'package:studyhelper/features/stats/presentation/stats_tab.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/block_card.dart';
import 'package:studyhelper/shared/widgets/goal_bar.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/pill_nav.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            if (_tabIndex == 0)
              _DailyCheckInBody(
                isDark: themeMode == ThemeMode.dark,
                onOpenSettings: () => setState(() => _tabIndex = 2),
                onToggleTheme: () {
                  ref
                      .read(themeModeProvider.notifier)
                      .state = themeMode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark;
                },
              )
            else if (_tabIndex == 1)
              const StatsTab()
            else
              const SettingsTab(),
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.lg,
              child: Center(
                child: PillNav(
                  selectedIndex: _tabIndex,
                  onSelect: (idx) => setState(() => _tabIndex = idx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyCheckInBody extends ConsumerWidget {
  const _DailyCheckInBody({
    required this.isDark,
    required this.onOpenSettings,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onOpenSettings;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final monitoredApps = ref.watch(monitoredAppsProvider);
    final antiDoom = ref.watch(antiDoomConfigProvider).valueOrNull;
    final antiDoomChip = (antiDoom != null && antiDoom.enabled)
        ? '${antiDoom.usageMinutes}m → ${antiDoom.blockMinutes}m'
        : 'Tap to set';

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            108,
          ),
          sliver: SliverList.list(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Settings',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.bgSurfaceAlt,
                      foregroundColor: colors.textPrimary,
                    ),
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.tune_rounded, size: 20),
                  ),
                  Text(
                    'Daily check in',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton.filledTonal(
                    tooltip: isDark
                        ? 'Switch to Light theme'
                        : 'Switch to Dark theme',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.bgSurfaceAlt,
                      foregroundColor: colors.textPrimary,
                    ),
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _GreetingHeroCard(colors: colors),
              const SizedBox(height: AppSpacing.xl),
              _AppMonitoringRow(
                monitoredApps: monitoredApps,
                onAddTap: () => context.push('/apps'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: BlockCard(
                      title: 'Set Anti-Doom\nScrolling',
                      accentColor: colors.accentBlush,
                      icon: Icons.hourglass_bottom_rounded,
                      chipLabel: antiDoomChip,
                      onTap: () => context.push('/cooldown'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: BlockCard(
                      title: 'Block All Apps\nNow',
                      accentColor: colors.accentSky,
                      icon: Icons.lock_clock_outlined,
                      onTap: () => _showComingSoon(
                        context,
                        'Block All Apps Now focus session arrives in Milestone 5.',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              StreakCard(
                streakCount: 0,
                onTap: () => _showComingSoon(
                  context,
                  'Overnight Block & Night Streak counter arrive in Milestone 6.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _GreetingHeroCard extends StatelessWidget {
  const _GreetingHeroCard({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? Color.alphaBlend(
            colors.accentSky.withValues(alpha: 0.14),
            colors.bgSurface,
          )
        : colors.accentSky.withValues(alpha: 0.72);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: Border.all(
          color: isDark
              ? colors.accentSky.withValues(alpha: 0.28)
              : colors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ready to focus',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'What is your\ngoal for today?',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              LumiMascot(size: 76, accentColor: colors.accentSky),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          GoalBar(
            label: 'Choose a goal',
            tintColor: colors.bgCanvas.withValues(alpha: 0.25),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Daily check-in goal picker arrives in Milestone 7.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AppMonitoringRow extends StatelessWidget {
  const _AppMonitoringRow({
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
        Text('App Monitoring', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(width: AppSpacing.md),
        Material(
          color: colors.bgSurface,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onAddTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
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
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: monitoredApps.isEmpty
              ? GestureDetector(
                  onTap: onAddTap,
                  child: Text(
                    'Tap + to pick apps',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: monitoredApps.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final app = monitoredApps[index];
                      return GestureDetector(
                        onTap: onAddTap,
                        child: AppIconBadge(
                          iconBytes: app.iconBytes,
                          size: 40,
                          label: app.appName,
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

class _TabStub extends StatelessWidget {
  const _TabStub({
    required this.title,
    required this.subtitle,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          decoration: BoxDecoration(
            color: colors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
