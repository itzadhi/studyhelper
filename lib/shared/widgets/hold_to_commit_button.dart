import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Long-press (900ms) commitment button with horizontal fill progress,
/// haptic feedback, and a consequence caption below.
class HoldToCommitButton extends StatefulWidget {
  const HoldToCommitButton({
    super.key,
    required this.onCommitted,
    this.label = 'Hold to Commit',
    this.completedLabel = 'Committed',
    this.consequenceCaption =
        "You won't be able to cancel, bypass, or edit this.",
    this.holdDuration = const Duration(milliseconds: 900),
    this.enabled = true,
    this.accentColor,
  });

  final VoidCallback onCommitted;
  final String label;
  final String completedLabel;
  final String consequenceCaption;
  final Duration holdDuration;
  final bool enabled;
  final Color? accentColor;

  @override
  State<HoldToCommitButton> createState() => _HoldToCommitButtonState();
}

class _HoldToCommitButtonState extends State<HoldToCommitButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _resetTimer;
  bool _holding = false;
  bool _crossedMidpoint = false;
  bool _committed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    );
    _controller.addListener(_onProgressChanged);
    _controller.addStatusListener(_onStatusChanged);
  }

  @override
  void didUpdateWidget(covariant HoldToCommitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.holdDuration != widget.holdDuration) {
      _controller.duration = widget.holdDuration;
    }
    if (!widget.enabled && _holding) {
      _cancelHold();
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _controller.removeListener(_onProgressChanged);
    _controller.removeStatusListener(_onStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onProgressChanged() {
    if (_holding && !_crossedMidpoint && _controller.value >= 0.5) {
      _crossedMidpoint = true;
      HapticFeedback.selectionClick();
    }
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_committed) {
      setState(() {
        _committed = true;
        _holding = false;
      });
      HapticFeedback.heavyImpact();
      widget.onCommitted();
      _resetTimer?.cancel();
      _resetTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => _committed = false);
        _controller.animateBack(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  void _startHold() {
    if (!widget.enabled || _committed) return;
    _resetTimer?.cancel();
    setState(() {
      _holding = true;
      _crossedMidpoint = false;
    });
    HapticFeedback.mediumImpact();
    _controller.forward(from: _controller.value);
  }

  void _cancelHold() {
    if (!_holding || _committed) return;
    setState(() => _holding = false);
    _controller.animateBack(
      0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final fillColor = widget.accentColor ?? colors.accentCobalt;
    final endColor = widget.accentColor ?? OpalPalette.violet(isDark);
    final activeFg = colors.onAccent;
    final baseFg = widget.enabled
        ? colors.textPrimary
        : colors.textSecondary.withValues(alpha: 0.55);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          enabled: widget.enabled,
          label: _committed ? widget.completedLabel : widget.label,
          hint: widget.consequenceCaption,
          onLongPress: widget.enabled && !_committed
              ? () {
                  HapticFeedback.heavyImpact();
                  widget.onCommitted();
                }
              : null,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => _startHold(),
            onPointerUp: (_) => _cancelHold(),
            onPointerCancel: (_) => _cancelHold(),
            child: AnimatedScale(
              duration: disableAnim
                  ? Duration.zero
                  : const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              scale: _holding ? 0.985 : 1.0,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: colors.bgSurfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: _holding || _committed
                        ? fillColor
                        : colors.borderStrong,
                    width: 1.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final progress = _controller.value.clamp(0.0, 1.0);
                    final showOnAccentText = progress >= 0.52 || _committed;
                    final fg = showOnAccentText ? activeFg : baseFg;

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Smooth horizontal fill progress bar
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            heightFactor: 1.0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [fillColor, endColor],
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: progress > 0.02 && progress < 0.99
                                    ? Container(
                                        width: 3,
                                        color: Colors.white.withValues(
                                          alpha: 0.45,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _committed
                                  ? Icons.check_circle_rounded
                                  : Icons.lock_rounded,
                              size: 18,
                              color: fg,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _committed ? widget.completedLabel : widget.label,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                                color: fg,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, size: 13, color: colors.textSecondary),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                widget.consequenceCaption,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
