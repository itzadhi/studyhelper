import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Floating Opal capsule navigation bar with hairline border, crisp active pill
/// indicator, and smooth icon/label transitions.
class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const double _itemHeight = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final l10n = context.l10n;
    final items = [
      (icon: Icons.home_rounded, label: l10n.navHome),
      (icon: Icons.insights_rounded, label: l10n.navStats),
      (icon: Icons.layers_rounded, label: l10n.navGroups),
      (icon: Icons.tune_rounded, label: l10n.navSettings),
    ];
    final clampedIndex = selectedIndex.clamp(0, items.length - 1);
    final animDuration = disableAnim
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: colors.navBg,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: colors.navBorder, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.10),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            if (isDark)
              BoxShadow(
                color: colors.accentCobalt.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              _NavCapsuleItem(
                icon: items[i].icon,
                label: items[i].label,
                selected: clampedIndex == i,
                duration: animDuration,
                colors: colors,
                onTap: () {
                  if (clampedIndex != i) {
                    HapticFeedback.selectionClick();
                  }
                  onSelect(i);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavCapsuleItem extends StatelessWidget {
  const _NavCapsuleItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.duration,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Duration duration;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? colors.navActiveFg : colors.navInactiveFg;

    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            height: PillNav._itemHeight,
            padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 14),
            decoration: BoxDecoration(
              color: selected ? colors.navActiveBg : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  scale: selected ? 1.0 : 0.94,
                  child: Icon(icon, size: 20, color: fg),
                ),
                AnimatedSize(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.centerLeft,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 7),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 96),
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: fg,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                                height: 1.0,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
