import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/features/protection/presentation/invincible_window_sheet.dart';

class InvincibleLockBanner extends ConsumerWidget {
  const InvincibleLockBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final st = ref.watch(invincibleWindowProvider).valueOrNull;
    if (st == null || !st.enabled) return const SizedBox.shrink();

    final isOpen = st.isOpen;
    final twoMinWarning = isOpen && st.remainingSeconds <= 120;
    final mins = (st.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (st.remainingSeconds % 60).toString().padLeft(2, '0');
    final opensAt = formatMinuteOfDay(context, st.windowStartMinute);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: isOpen
            ? (twoMinWarning ? colors.cardPink : colors.cardSky)
            : colors.cardPink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(
            color: twoMinWarning
                ? colors.accentBlush
                : (isOpen ? colors.accentSky : colors.borderSubtle),
          ),
        ),
        child: InkWell(
          onTap: () => context.push('/invincible-window'),
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(
                  isOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: colors.textPrimary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOpen
                            ? (twoMinWarning
                                  ? 'Invincible Window closing · $mins:$secs left'
                                  : 'Invincible Window Open · $mins:$secs left')
                            : 'Invincible Mode Locked · Opens at $opensAt',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isOpen
                            ? 'Changes apply on save. Unsaved drafts are discarded when the window closes.'
                            : 'Configuration is read-only until your daily 10-minute window.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.textPrimary.withValues(alpha: 0.8),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
