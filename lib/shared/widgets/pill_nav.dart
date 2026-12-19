import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Solid capsule 4-tab bottom navigation bar with crisp 1.5dp ink border.
class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const double _slotWidth = 48;
  static const double _circleSize = 42;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final l10n = context.l10n;
    final items = [
      (icon: Icons.home_rounded, label: l10n.navHome),
      (icon: Icons.bar_chart_rounded, label: l10n.navStats),
      (icon: Icons.layers_rounded, label: l10n.navGroups),
      (icon: Icons.settings_rounded, label: l10n.navSettings),
    ];
    final clampedIndex = selectedIndex.clamp(0, items.length - 1);

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: colors.navBg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.navBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SizedBox(
        width: _slotWidth * items.length,
        height: _circleSize,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: disableAnim
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              left: 3 + clampedIndex * _slotWidth,
              top: 0,
              width: _circleSize,
              height: _circleSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.navActiveBg,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++)
                  SizedBox(
                    width: _slotWidth,
                    height: _circleSize,
                    child: Center(
                      child: Semantics(
                        label: items[i].label,
                        selected: clampedIndex == i,
                        button: true,
                        child: InkWell(
                          onTap: () {
                            if (clampedIndex != i) {
                              HapticFeedback.selectionClick();
                            }
                            onSelect(i);
                          },
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: AnimatedContainer(
                            duration: disableAnim
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            width: _circleSize,
                            height: _circleSize,
                            decoration: BoxDecoration(
                              color: clampedIndex == i
                                  ? Colors.transparent
                                  : colors.navInactiveBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              items[i].icon,
                              size: 21,
                              color: clampedIndex == i
                                  ? colors.navActiveFg
                                  : colors.navInactiveFg,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
