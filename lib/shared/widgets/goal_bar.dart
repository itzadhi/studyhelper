import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';

class GoalBar extends StatelessWidget {
  const GoalBar({
    super.key,
    required this.label,
    required this.onTap,
    this.tintColor,
  });

  final String label;
  final VoidCallback onTap;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bg = tintColor ?? colors.bgSurfaceAlt;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs + 2,
            AppSpacing.xs + 2,
            AppSpacing.xs + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: colors.borderSubtle.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const CircleArrowButton(size: 38),
            ],
          ),
        ),
      ),
    );
  }
}
