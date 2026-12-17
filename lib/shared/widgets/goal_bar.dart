import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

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
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.textPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.north_east_rounded,
                  size: 18,
                  color: colors.bgCanvas,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
