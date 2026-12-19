import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/glass_container.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class BlockCard extends StatelessWidget {
  const BlockCard({
    super.key,
    required this.title,
    required this.cardColor,
    required this.accentColor,
    required this.doodleKind,
    required this.onTap,
    this.chipLabel,
  });

  final String title;
  final Color cardColor;
  final Color accentColor;
  final DoodleKind doodleKind;
  final VoidCallback onTap;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _PressableCard(
      child: GlassContainer(
        tintColor: cardColor,
        borderColor: isDark ? colors.borderStrong : colors.borderSubtle,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 168),
              child: IntrinsicHeight(
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // Layer 1: Cropped hand-drawn SVG doodle at bottom-left, sized clear of title
                    DoodleBackground(
                      kind: doodleKind,
                      size: 84,
                      left: -14,
                      bottom: -14,
                      opacity: isDark ? 0.30 : 0.34,
                      color: isDark ? accentColor : colors.textPrimary,
                    ),
                    // Layer 2: Title + action chip / button above the doodle
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: isDark
                                      ? accentColor
                                      : colors.textPrimary,
                                  height: 1.22,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Spacer(),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: chipLabel != null
                                ? TimerChip(label: chipLabel!)
                                : const CircleArrowButton(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.streakCount, required this.onTap});

  final int streakCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _PressableCard(
      child: GlassContainer(
        tintColor: colors.cardLavender,
        borderColor: isDark ? colors.borderStrong : colors.borderSubtle,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 136),
              child: IntrinsicHeight(
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    DoodleBackground(
                      kind: DoodleKind.cloud,
                      size: 88,
                      left: -8,
                      bottom: -14,
                      opacity: isDark ? 0.36 : 0.38,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.overnightBlockCard,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? colors.accentLavender
                                        : colors.textPrimary,
                                  ),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '$streakCount',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    context.l10n.nightStreakWord,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: colors.textPrimary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              const CircleArrowButton(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PressableCard extends StatefulWidget {
  const _PressableCard({required this.child});

  final Widget child;

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.972 : 1.0,
        duration: disableAnim
            ? Duration.zero
            : const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
