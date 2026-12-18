import 'package:material_ui/material_ui.dart';

/// Custom vertical tick-ruler slider shared by Cooldown and Focus screens.
class RulerTickSlider extends StatelessWidget {
  const RulerTickSlider({
    super.key,
    required this.count,
    required this.selectedIndex,
    required this.thumbColor,
    required this.ringColor,
    required this.tickColor,
    required this.onChanged,
  });

  final int count;
  final int selectedIndex;
  final Color thumbColor;
  final Color ringColor;
  final Color tickColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const horizontalPad = 18.0;
        final usable = (width - horizontalPad * 2).clamp(1.0, double.infinity);

        void handleOffset(double dx) {
          final ratio = ((dx - horizontalPad) / usable).clamp(0.0, 1.0);
          final idx = (ratio * (count - 1)).round().clamp(0, count - 1);
          if (idx != selectedIndex) {
            onChanged(idx);
          }
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => handleOffset(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => handleOffset(d.localPosition.dx),
          child: SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < count; i++)
                        Container(
                          width: 1.5,
                          height: i == selectedIndex ? 0 : 14,
                          color: tickColor,
                        ),
                    ],
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 120),
                  left:
                      horizontalPad +
                      (usable * selectedIndex / (count - 1)) -
                      17,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: thumbColor.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: thumbColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: ringColor, width: 3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
