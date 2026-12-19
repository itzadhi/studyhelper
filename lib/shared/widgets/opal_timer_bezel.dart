import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';

/// Skeuomorphic dark-glass LCD countdown bezel with `-` / duration / `+`
/// steppers, a gradient Start pill, and an optional Block Apps status chip.
class OpalTimerBezel extends StatelessWidget {
  const OpalTimerBezel({
    super.key,
    required this.durationMinutes,
    this.remainingSeconds,
    this.minMinutes = 5,
    this.maxMinutes = 180,
    this.stepMinutes = 5,
    this.isRunning = false,
    this.showBlockAppsChip = true,
    this.isBlockingApps = true,
    this.blockAppsLabel = 'Block Apps',
    this.startLabel = 'Start',
    this.stopLabel = 'End Session',
    this.onDurationChanged,
    this.onStart,
    this.onStop,
    this.onToggleBlockApps,
  });

  final int durationMinutes;
  final int? remainingSeconds;
  final int minMinutes;
  final int maxMinutes;
  final int stepMinutes;
  final bool isRunning;
  final bool showBlockAppsChip;
  final bool isBlockingApps;
  final String blockAppsLabel;
  final String startLabel;
  final String stopLabel;
  final ValueChanged<int>? onDurationChanged;
  final VoidCallback? onStart;
  final VoidCallback? onStop;
  final VoidCallback? onToggleBlockApps;

  String _formatClock(int totalSeconds) {
    final safe = totalSeconds.clamp(0, 359999);
    final h = safe ~/ 3600;
    final m = (safe % 3600) ~/ 60;
    final s = safe % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    if (h > 0) return '$h:${two(m)}:${two(s)}';
    return '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displaySeconds = remainingSeconds ?? (durationMinutes * 60);
    final clockText = _formatClock(displaySeconds);
    final canDecrement =
        !isRunning && onDurationChanged != null && durationMinutes > minMinutes;
    final canIncrement =
        !isRunning && onDurationChanged != null && durationMinutes < maxMinutes;
    final statusColor = isRunning ? colors.accentMint : colors.accentCobalt;

    return DoodleCard(
      borderRadius: AppRadii.hero,
      glowColor: statusColor,
      glowAlignment: const Alignment(0, -0.7),
      glowRadius: 1.25,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Recessed dark-glass LCD display bezel
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.card),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  OpalPalette.bezelTop,
                  OpalPalette.bezelMid,
                  OpalPalette.bezelBottom,
                ],
              ),
              border: Border.all(color: OpalPalette.bezelBorder, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Subtle diagonal/top glass sheen (no blur filter)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 52,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.08),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Faint hardware dot matrix texture
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _LcdGridPainter()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: isRunning
                                  ? colors.accentMint
                                  : OpalPalette.bezelMuted,
                              shape: BoxShape.circle,
                              boxShadow: isRunning
                                  ? [
                                      BoxShadow(
                                        color: colors.accentMint.withValues(
                                          alpha: 0.65,
                                        ),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isRunning ? 'ACTIVE' : 'FOCUS TIMER',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: OpalPalette.bezelMuted,
                            ),
                          ),
                          const Spacer(),
                          if (showBlockAppsChip)
                            _BlockAppsChip(
                              label: blockAppsLabel,
                              enabled: isBlockingApps,
                              accent: colors.accentMint,
                              onTap: isRunning ? null : onToggleBlockApps,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        label: 'Timer $clockText',
                        liveRegion: isRunning,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            clockText,
                            style: TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.0,
                              height: 1.0,
                              color: OpalPalette.bezelDigit,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              shadows: [
                                Shadow(
                                  color: statusColor.withValues(alpha: 0.35),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Stepper controls: - / duration / +
          Row(
            children: [
              _StepperButton(
                icon: Icons.remove_rounded,
                semanticLabel: 'Decrease duration by $stepMinutes minutes',
                enabled: canDecrement,
                colors: colors,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onDurationChanged!(
                    (durationMinutes - stepMinutes).clamp(
                      minMinutes,
                      maxMinutes,
                    ),
                  );
                },
              ),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm + 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bgSurfaceAlt,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(color: colors.borderSubtle, width: 1),
                    ),
                    child: Text(
                      '$durationMinutes min',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              _StepperButton(
                icon: Icons.add_rounded,
                semanticLabel: 'Increase duration by $stepMinutes minutes',
                enabled: canIncrement,
                colors: colors,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onDurationChanged!(
                    (durationMinutes + stepMinutes).clamp(
                      minMinutes,
                      maxMinutes,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Gradient Start / Stop action pill
          Semantics(
            button: true,
            enabled: (isRunning ? onStop : onStart) != null,
            label: isRunning ? stopLabel : startLabel,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: (isRunning ? onStop : onStart) == null
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        if (isRunning) {
                          onStop!();
                        } else {
                          onStart!();
                        }
                      },
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: Ink(
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    gradient: isRunning
                        ? null
                        : LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              colors.accentCobalt,
                              OpalPalette.violet(isDark),
                            ],
                          ),
                    color: isRunning ? colors.bgSurfaceAlt : null,
                    border: isRunning
                        ? Border.all(color: colors.borderStrong, width: 1.0)
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isRunning
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        size: 20,
                        color: isRunning ? colors.textPrimary : colors.onAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isRunning ? stopLabel : startLabel,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.1,
                          color: isRunning
                              ? colors.textPrimary
                              : colors.onAccent,
                        ),
                      ),
                    ],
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

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Material(
        color: colors.bgSurfaceAlt,
        shape: CircleBorder(
          side: BorderSide(color: colors.borderSubtle, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(
              icon,
              size: 20,
              color: enabled
                  ? colors.textPrimary
                  : colors.textSecondary.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _BlockAppsChip extends StatelessWidget {
  const _BlockAppsChip({
    required this.label,
    required this.enabled,
    required this.accent,
    this.onTap,
  });

  final String label;
  final bool enabled;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = enabled ? accent : OpalPalette.bezelMuted;
    return Semantics(
      toggled: enabled,
      button: onTap != null,
      label: label,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: enabled
                ? accent.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: enabled
                  ? accent.withValues(alpha: 0.45)
                  : OpalPalette.bezelBorder,
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                enabled ? Icons.shield_rounded : Icons.shield_outlined,
                size: 12,
                color: fg,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LcdGridPainter extends CustomPainter {
  const _LcdGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1.0;
    const step = 14.0;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LcdGridPainter oldDelegate) => false;
}
