import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/core/utils/time_format.dart';
import 'package:studyhelper/features/overnight/application/overnight_controller.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';
import 'package:studyhelper/shared/widgets/doodle_header.dart';
import 'package:studyhelper/shared/widgets/doodle_motif_background.dart';
import 'package:studyhelper/shared/widgets/pip_doodle.dart';

class OvernightScreen extends ConsumerStatefulWidget {
  const OvernightScreen({super.key});

  @override
  ConsumerState<OvernightScreen> createState() => _OvernightScreenState();
}

class _OvernightScreenState extends ConsumerState<OvernightScreen> {
  TimeOfDay _startTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 7, minute: 0);
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final overnightAsync = ref.watch(overnightConfigProvider);
    final cfg = overnightAsync.valueOrNull;

    if (cfg != null && !_initialized) {
      _startTime = TimeOfDay(hour: cfg.startHour, minute: cfg.startMinute);
      _endTime = TimeOfDay(hour: cfg.endHour, minute: cfg.endMinute);
      _initialized = true;
    }

    final isEnabled = cfg?.enabled ?? false;
    final streak = cfg?.nightStreak ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                eyebrow: 'Protect your sleep',
                titleRegular: 'Overnight ',
                titleBold: 'Block\n& Night Streak',
                pose: PipPose.resting,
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
                DoodleCard(
                  fillColor: colors.cardPeriwinkle,
                  borderColor: colors.borderStrong,
                  motif: DoodleMotif.mug,
                  motifSize: 94,
                  motifLeft: -12,
                  motifBottom: -14,
                  motifOpacity: isDark ? 0.35 : 0.38,
                  padding: const EdgeInsets.fromLTRB(
                    94,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current Streak',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: colors.textPrimary.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '$streak Night Streak',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.nights_stay_rounded,
                        size: 38,
                        color: colors.textPrimary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: _TimePickerCard(
                        label: 'Bedtime',
                        timeText: _format12h(_startTime),
                        colors: colors,
                        onTap: () async {
                          final picked = await showTimePicker12h(
                            context: context,
                            initialTime: _startTime,
                          );
                          if (picked != null) {
                            setState(() => _startTime = picked);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _TimePickerCard(
                        label: 'Wake Up',
                        timeText: _format12h(_endTime),
                        colors: colors,
                        onTap: () async {
                          final picked = await showTimePicker12h(
                            context: context,
                            initialTime: _endTime,
                          );
                          if (picked != null) {
                            setState(() => _endTime = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Blocks distracting apps overnight while keeping Phone, Messages, Maps, and Emergency calls available.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(overnightConfigProvider.notifier)
                        .save(
                          enabled: true,
                          startHour: _startTime.hour,
                          startMinute: _startTime.minute,
                          endHour: _endTime.hour,
                          endMinute: _endTime.minute,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Overnight Block scheduled: ${_format12h(_startTime)} – ${_format12h(_endTime)}.',
                          ),
                        ),
                      );
                      context.pop();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentCobalt,
                    foregroundColor: colors.onAccent,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                  child: Text(
                    isEnabled ? 'Save Schedule' : 'Activate Overnight Block',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isEnabled) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(overnightConfigProvider.notifier)
                          .save(
                            enabled: false,
                            startHour: _startTime.hour,
                            startMinute: _startTime.minute,
                            endHour: _endTime.hour,
                            endMinute: _endTime.minute,
                          );
                      if (context.mounted) {
                        context.pop();
                      }
                    },
                    child: Text(
                      'Turn Off Overnight Block',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _format12h(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }
}

class _TimePickerCard extends StatelessWidget {
  const _TimePickerCard({
    required this.label,
    required this.timeText,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final String timeText;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DoodleCard(
      fillColor: colors.bgSurface,
      borderColor: colors.borderSubtle,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            timeText,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
