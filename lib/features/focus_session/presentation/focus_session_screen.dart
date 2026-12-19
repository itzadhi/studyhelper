import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/focus_session/application/focus_session_controller.dart';
import 'package:studyhelper/shared/widgets/custom_minutes_dialog.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';
import 'package:studyhelper/shared/widgets/doodle_header.dart';
import 'package:studyhelper/shared/widgets/hold_to_commit_button.dart';
import 'package:studyhelper/shared/widgets/opal_timer_bezel.dart';
import 'package:studyhelper/shared/widgets/pip_doodle.dart';

class FocusSessionScreen extends ConsumerStatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  ConsumerState<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends ConsumerState<FocusSessionScreen> {
  int _selectedMinutes = 30;
  FocusDifficulty _difficulty = FocusDifficulty.easy;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final focusAsync = ref.watch(focusSessionProvider);
    final focusState = focusAsync.valueOrNull;
    final isActive = focusState?.active ?? false;
    final isLocked = isActive && (focusState?.locked ?? false);
    final activeDifficulty = isActive
        ? (focusState?.difficulty ?? _difficulty)
        : _difficulty;
    final monitoredCount = ref.watch(monitoredAppsProvider).length;
    final isHardSelected = !isActive && _difficulty == FocusDifficulty.hard;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: colors.bgSurface,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.sm,
                AppSpacing.xl,
                0,
              ),
              child: Row(
                children: [
                  Material(
                    color: colors.bgSurfaceAlt,
                    shape: CircleBorder(
                      side: BorderSide(color: colors.borderStrong, width: 1.2),
                    ),
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: const DoodleHeader(
                eyebrow: 'Deep focus session',
                titleRegular: 'Block ',
                titleBold: 'All Apps\nRight Now',
                pose: PipPose.timer,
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
            sliver: SliverList.list(
              children: [
                if (isActive) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.radio_button_checked_rounded,
                        size: 14,
                        color: colors.accentMint,
                      ),
                      const SizedBox(width: AppSpacing.xs + 2),
                      Expanded(
                        child: Text(
                          'FOCUS SESSION RUNNING',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: colors.accentMint,
                          ),
                        ),
                      ),
                      _DifficultyBadge(
                        difficulty: activeDifficulty,
                        colors: colors,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Focus Duration',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _pickCustom(context),
                        icon: const Icon(Icons.edit_rounded, size: 15),
                        label: const Text('Custom'),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.textSecondary,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                OpalTimerBezel(
                  durationMinutes: isActive && focusState != null
                      ? focusState.durationMinutes
                      : _selectedMinutes,
                  remainingSeconds: isActive && focusState != null
                      ? focusState.remainingSeconds
                      : null,
                  minMinutes: 5,
                  maxMinutes: 480,
                  stepMinutes: 5,
                  isRunning: isActive,
                  showBlockAppsChip: true,
                  isBlockingApps: true,
                  blockAppsLabel: monitoredCount > 0
                      ? 'Block Apps ($monitoredCount)'
                      : 'Block Apps',
                  startLabel: isHardSelected ? 'Hold to Commit Below' : 'Start',
                  stopLabel: 'End Session',
                  onDurationChanged: isActive
                      ? null
                      : (mins) => setState(() => _selectedMinutes = mins),
                  onToggleBlockApps: () => context.push('/apps'),
                  onStart: isActive || isHardSelected
                      ? null
                      : () => _startSession(context),
                  onStop: isActive && !isLocked
                      ? () => _stopSession(context)
                      : null,
                ),
                if (isLocked) ...[
                  const SizedBox(height: AppSpacing.md),
                  DoodleCard(
                    fillColor: colors.bgSurfaceAlt,
                    borderColor: colors.accentCoral.withValues(alpha: 0.4),
                    borderRadius: AppRadii.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: colors.accentCoral,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            'Hard Mode active — cannot end early',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Difficulty',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                _DifficultySelectorCard(
                  selected: activeDifficulty,
                  enabled: !isActive,
                  onChanged: (next) => setState(() => _difficulty = next),
                ),
                if (isHardSelected) ...[
                  const SizedBox(height: AppSpacing.xl),
                  HoldToCommitButton(
                    label: 'Hold to Commit (${_selectedMinutes}m)',
                    completedLabel: 'Session Locked',
                    consequenceCaption:
                        "You won't be able to cancel, bypass, or edit this.",
                    accentColor: colors.accentCoral,
                    onCommitted: () => _startSession(context),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startSession(BuildContext context) async {
    final locked = _difficulty == FocusDifficulty.hard;
    await ref
        .read(focusSessionProvider.notifier)
        .start(_selectedMinutes, locked: locked, difficulty: _difficulty);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Focus session started for ${formatMinutesLabel(_selectedMinutes)}.',
        ),
      ),
    );
  }

  Future<void> _stopSession(BuildContext context) async {
    await ref.read(focusSessionProvider.notifier).stop();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Focus session ended.')));
  }

  Future<void> _pickCustom(BuildContext context) async {
    final custom = await showCustomMinutesDialog(
      context: context,
      title: 'Custom Focus Duration',
      initialMinutes: _selectedMinutes,
      minMinutes: 1,
      maxMinutes: 1440,
    );
    if (custom != null) {
      setState(() => _selectedMinutes = custom);
    }
  }
}

class _DifficultyBadge extends StatelessWidget {
  const _DifficultyBadge({required this.difficulty, required this.colors});

  final FocusDifficulty difficulty;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, color) = switch (difficulty) {
      FocusDifficulty.easy => ('Easy', colors.accentMint),
      FocusDifficulty.increasing => ('Increasing', colors.accentAmber),
      FocusDifficulty.hard => ('Hard Mode', colors.accentCoral),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.0),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _DifficultySelectorCard extends StatelessWidget {
  const _DifficultySelectorCard({
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final FocusDifficulty selected;
  final bool enabled;
  final ValueChanged<FocusDifficulty> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tiers = [
      (
        value: FocusDifficulty.easy,
        title: 'Easy',
        description: 'Normal session. End early whenever you need.',
        icon: Icons.spa_rounded,
        accent: colors.accentMint,
      ),
      (
        value: FocusDifficulty.increasing,
        title: 'Increasing',
        description: 'Longer pause each time you try to leave early.',
        icon: Icons.trending_up_rounded,
        accent: colors.accentAmber,
      ),
      (
        value: FocusDifficulty.hard,
        title: 'Hard Mode',
        description: 'Strictly locked until the timer finishes.',
        icon: Icons.lock_rounded,
        accent: colors.accentCoral,
      ),
    ];

    return DoodleCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          for (var i = 0; i < tiers.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs + 2),
            _DifficultyTierTile(
              title: tiers[i].title,
              description: tiers[i].description,
              icon: tiers[i].icon,
              accent: tiers[i].accent,
              selected: selected == tiers[i].value,
              enabled: enabled,
              onTap: () => onChanged(tiers[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _DifficultyTierTile extends StatelessWidget {
  const _DifficultyTierTile({
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      button: enabled,
      selected: selected,
      enabled: enabled,
      label: '$title difficulty. $description',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.tile),
              color: selected ? colors.bgSurfaceAlt : Colors.transparent,
              gradient: selected
                  ? RadialGradient(
                      center: const Alignment(-0.85, -0.7),
                      radius: 1.5,
                      colors: [
                        accent.withValues(alpha: isDark ? 0.18 : 0.12),
                        accent.withValues(alpha: 0.0),
                      ],
                    )
                  : null,
              border: Border.all(
                color: selected
                    ? accent.withValues(alpha: isDark ? 0.5 : 0.4)
                    : colors.borderSubtle.withValues(alpha: 0.6),
                width: selected ? 1.25 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected
                        ? accent.withValues(alpha: isDark ? 0.2 : 0.14)
                        : colors.bgSurfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: selected ? accent : colors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? colors.textPrimary
                              : colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected
                      ? accent
                      : colors.textSecondary.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
