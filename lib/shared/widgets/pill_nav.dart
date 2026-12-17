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
      (icon: Icons.person_outline_rounded, label: 'Settings'),
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFF18161B),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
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
                          : const Color(0xFF28242C),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      items[i].icon,
                      size: 21,
                      color: selectedIndex == i
                          ? const Color(0xFF18161B)
                          : const Color(0xFFF5EFEA),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
