import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';
import 'package:studyhelper/shared/widgets/doodle_motif_background.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

export 'package:studyhelper/shared/widgets/streak_card.dart';

/// Highlighter-tinted sketchbook action card with a 1.5dp ink border and
/// subtle margin doodle motif.
class BlockCard extends StatelessWidget {
  const BlockCard({
    super.key,
    required this.title,
    required this.cardColor,
    required this.accentColor,
    required this.motif,
    required this.onTap,
    this.chipLabel,
    this.subtitle,
  });

  final String title;
  final Color cardColor;
  final Color accentColor;
  final DoodleMotif motif;
  final VoidCallback onTap;
  final String? chipLabel;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _PressableBlockCard(
      child: DoodleCard(
        fillColor: cardColor,
        borderColor: colors.borderStrong,
        motif: motif,
        motifSize: 82,
        motifLeft: -12,
        motifBottom: -12,
        motifOpacity: isDark ? 0.26 : 0.22,
        motifColor: isDark ? accentColor : colors.textPrimary,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 168),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isDark ? accentColor : colors.textPrimary,
                      fontWeight: FontWeight.w700,
                      height: 1.22,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textSecondary),
                    ),
                  ],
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
          ),
        ),
      ),
    );
  }
}

class _PressableBlockCard extends StatefulWidget {
  const _PressableBlockCard({required this.child});

  final Widget child;

  @override
  State<_PressableBlockCard> createState() => _PressableBlockCardState();
}

class _PressableBlockCardState extends State<_PressableBlockCard> {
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
