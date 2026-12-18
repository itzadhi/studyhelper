import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/features/protection/presentation/invincible_window_sheet.dart';

class WindowChip extends ConsumerWidget {
  const WindowChip({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final st = ref.watch(invincibleWindowProvider).valueOrNull;
    if (st == null || !st.enabled) return const SizedBox.shrink();

    final isOpen = st.isOpen;
    final mins = (st.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (st.remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = isOpen ? (st.remainingSeconds / 600.0).clamp(0.0, 1.0) : 0.0;
    final opensAt = formatMinuteOfDay(context, st.windowStartMinute);
    final label = isOpen
        ? 'Window open, $mins:$secs left'
        : 'Window opens $opensAt';

    return Material(
      color: colors.bgSurface.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        side: BorderSide(
          color: isOpen ? colors.accentSky : colors.borderSubtle,
        ),
      ),
      child: InkWell(
        onTap: onTap ?? () => showInvincibleWindowSheet(context, ref),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: isOpen
                    ? CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 2,
                        color: colors.accentSky,
                        backgroundColor: colors.bgSurfaceAlt,
                      )
                    : Icon(
                        Icons.lock_clock_rounded,
                        size: 14,
                        color: colors.accentLavender,
                      ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
