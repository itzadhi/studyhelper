import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';
import 'package:studyhelper/shared/widgets/doodle_motif_background.dart';

/// Sketchbook card displaying the user's overnight block streak.
class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.streakCount, required this.onTap});

  final int streakCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _PressableWrapper(
      child: DoodleCard(
        fillColor: colors.cardPeriwinkle,
        borderColor: colors.borderStrong,
        motif: DoodleMotif.mug,
        motifSize: 88,
        motifLeft: -8,
        motifBottom: -14,
        motifOpacity: isDark ? 0.28 : 0.22,
        motifColor: isDark ? colors.accentCobalt : colors.textPrimary,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 136),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.overnightBlockCard,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: isDark
                                  ? colors.accentCobalt
                                  : colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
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
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          context.l10n.nightStreakWord,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const CircleArrowButton(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PressableWrapper extends StatefulWidget {
  const _PressableWrapper({required this.child});

  final Widget child;

  @override
  State<_PressableWrapper> createState() => _PressableWrapperState();
}

class _PressableWrapperState extends State<_PressableWrapper> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: disableAnim
            ? Duration.zero
            : const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
