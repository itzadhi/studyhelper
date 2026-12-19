import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';

class GoalBar extends StatelessWidget {
  const GoalBar({
    super.key,
    required this.label,
    required this.onTap,
    this.tintColor,
    this.isCompleted = false,
    this.onToggleComplete,
  });

  final String label;
  final VoidCallback onTap;
  final Color? tintColor;
  final bool isCompleted;
  final VoidCallback? onToggleComplete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bg =
        tintColor ?? (isCompleted ? colors.cardSage : colors.bgSurfaceAlt);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs + 2,
            AppSpacing.xs + 2,
            AppSpacing.xs + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: colors.borderStrong, width: 1.5),
          ),
          child: Row(
            children: [
              if (onToggleComplete != null) ...[
                Semantics(
                  button: true,
                  checked: isCompleted,
                  label: label,
                  child: InkWell(
                    onTap: onToggleComplete,
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22,
                        color: isCompleted
                            ? colors.accentMint
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const CircleArrowButton(size: 38),
            ],
          ),
        ),
      ),
    );
  }
}
