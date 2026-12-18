import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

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
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final l10n = context.l10n;
    final items = [
      (icon: Icons.sentiment_satisfied_rounded, label: l10n.navHome),
      (icon: Icons.bar_chart_rounded, label: l10n.navStats),
      (icon: Icons.layers_rounded, label: l10n.navGroups),
      (icon: Icons.settings_rounded, label: l10n.navSettings),
    ];
    final clampedIndex = selectedIndex.clamp(0, items.length - 1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? null
                : colors.navBg.withValues(alpha: 0.92),
            gradient: Theme.of(context).brightness == Brightness.dark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      colors.navBg.withValues(alpha: 0.72),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: colors.navBorder),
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
                      color: colors.accentLavender,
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
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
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
                                      ? colors.onAccent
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
        ),
      ),
    );
  }
}
