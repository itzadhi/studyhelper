import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/focus_session/application/focus_session_controller.dart';
import 'package:studyhelper/shared/widgets/custom_minutes_dialog.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/stat_card.dart';
import 'package:studyhelper/shared/widgets/tick_slider.dart';

class FocusSessionScreen extends ConsumerStatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  ConsumerState<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends ConsumerState<FocusSessionScreen> {
  static const _presets = [5, 10, 15, 25, 45, 60, 90, 120, 240, 480];
  int _selectedMinutes = 25;
  bool _strictLock = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focusAsync = ref.watch(focusSessionProvider);
    final focusState = focusAsync.valueOrNull;
    final isActive = focusState?.active ?? false;
    final sliderIndex = _nearestPresetIndex(_selectedMinutes);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardPeriwinkle,
              mascotAccent: colors.accentPeriwinkle,
              mascotVariant: MascotVariant.dragonBook,
              topBar: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Material(
                    color: colors.bgCanvas.withValues(alpha: 0.18),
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
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.bgCanvas.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: LumiMascot(
                        size: 30,
                        accentColor: colors.accentLavender,
                      ),
                    ),
                  ),
                ],
              ),
              eyebrow: 'Deep focus session',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium,
                  children: const [
                    TextSpan(text: 'Block '),
                    TextSpan(
                      text: 'All Apps',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '\nRight Now'),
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
            sliver: SliverList.list(
              children: [
                if (isActive && focusState != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      decoration: BoxDecoration(
                        color: colors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        border: Border.all(
                          color: colors.accentPeriwinkle,
                          width: 2,
                        ),
                      ),
                      child: Stack(
                        children: [
                          DoodleBackground(
                            kind: DoodleKind.bunnyMushroom,
                            size: 86,
                            right: -12,
                            bottom: -14,
                            opacity: 0.30,
                            color: isDark
                                ? colors.accentPeriwinkle
                                : colors.textPrimary,
                          ),
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  'FOCUS SESSION RUNNING',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.1,
                                    color: colors.accentPeriwinkle,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  formatCountdownMmSs(
                                    focusState.remainingSeconds,
                                  ),
                                  style: TextStyle(
                                    fontSize: 44,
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
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ] else ...[
                  StatCard(
                    label: 'Focus Duration',
                    value: formatMinutesLabel(_selectedMinutes),
                    accentColor: colors.accentPeriwinkle,
                    selected: true,
                    onTap: () => _pickCustom(context),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  GestureDetector(
                    onTap: () => _pickCustom(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          formatMinutesLabel(_selectedMinutes),
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'of distraction-free focus (tap number for custom hr/min)',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  RulerTickSlider(
                    count: _presets.length,
                    selectedIndex: sliderIndex,
                    thumbColor: colors.accentPeriwinkle,
                    ringColor: colors.bgSurface,
                    tickColor: colors.textSecondary.withValues(alpha: 0.45),
                    onChanged: (idx) =>
                        setState(() => _selectedMinutes = _presets[idx]),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Distracting apps will be blocked for ${formatMinutesLabel(_selectedMinutes)}.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Material(
                    color: colors.bgSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      side: BorderSide(color: colors.borderSubtle),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      secondary: Icon(
                        Icons.lock_outline_rounded,
                        color: colors.textPrimary,
                      ),
                      title: const Text("Lock Session (Can't end early)"),
                      subtitle: Text(
                        'Once started, this session runs until the timer finishes',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      value: _strictLock,
                      onChanged: (v) => setState(() => _strictLock = v),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
                if (isActive && (focusState?.locked ?? false))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bgSurfaceAlt,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          size: 18,
                          color: colors.accentLavender,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Strict Lock active — cannot end early',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  FilledButton(
                    onPressed: () async {
                      if (isActive) {
                        await ref.read(focusSessionProvider.notifier).stop();
                      } else {
                        await ref
                            .read(focusSessionProvider.notifier)
                            .start(_selectedMinutes, locked: _strictLock);
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isActive
                                  ? 'Focus session ended.'
                                  : 'Focus session started for ${formatMinutesLabel(_selectedMinutes)}.',
                            ),
                          ),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: isActive
                          ? colors.accentBlush
                          : colors.accentLavender,
                      foregroundColor: colors.onAccent,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.lg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                    child: Text(
                      isActive
                          ? 'End Focus Session'
                          : 'Start ${formatMinutesLabel(_selectedMinutes)} Focus',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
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

  int _nearestPresetIndex(int minutes) {
    var bestIdx = 0;
    var bestDiff = (minutes - _presets[0]).abs();
    for (var i = 1; i < _presets.length; i++) {
      final diff = (minutes - _presets[i]).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIdx = i;
      }
    }
    return bestIdx;
  }
}
