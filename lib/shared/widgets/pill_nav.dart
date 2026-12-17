import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const items = [
      (icon: Icons.sentiment_satisfied_rounded, label: 'Home'),
      (icon: Icons.bar_chart_rounded, label: 'Stats'),
      (icon: Icons.settings_rounded, label: 'Settings'),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: colors.navBg.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: colors.navBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Semantics(
                    label: items[i].label,
                    selected: selectedIndex == i,
                    button: true,
                    child: InkWell(
                      onTap: () => onSelect(i),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: selectedIndex == i
                              ? colors.accentLavender
                              : colors.navInactiveBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          items[i].icon,
                          size: 21,
                          color: selectedIndex == i
                              ? colors.onAccent
                              : colors.navInactiveFg,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
