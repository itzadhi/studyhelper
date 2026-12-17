import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/stat_card.dart';

class CooldownScreen extends ConsumerStatefulWidget {
  const CooldownScreen({super.key});

  @override
  ConsumerState<CooldownScreen> createState() => _CooldownScreenState();
}

class _CooldownScreenState extends ConsumerState<CooldownScreen> {
  static const _presets = [1, 2, 3, 5, 10, 15, 20, 30, 45, 60];

  int _usageMinutes = 5;
  int _blockMinutes = 5;
  bool _editingUsage = false;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;
    final configAsync = ref.watch(antiDoomConfigProvider);

    configAsync.whenData((cfg) {
      if (!_initialized) {
        _usageMinutes = cfg.usageMinutes;
        _blockMinutes = cfg.blockMinutes;
        _initialized = true;
      }
    });

    final isEnabled = configAsync.valueOrNull?.enabled ?? false;
    final activeMinutes = _editingUsage ? _usageMinutes : _blockMinutes;
    final sliderIndex = _nearestPresetIndex(activeMinutes);

    final heroBg = isDark
        ? Color.alphaBlend(
            colors.accentLavender.withValues(alpha: 0.18),
            colors.bgSurface,
          )
        : colors.accentLavender.withValues(alpha: 0.85);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                topPadding + AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              decoration: BoxDecoration(
                color: heroBg,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadii.hero),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? colors.accentLavender.withValues(alpha: 0.28)
                        : colors.borderSubtle,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Material(
                        color: colors.bgCanvas.withValues(alpha: 0.22),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Back',
                          onPressed: () => context.pop(),
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.bgCanvas.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: LumiMascot(
                            size: 30,
                            accentColor: colors.accentSky,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keep your bad habits in check',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: colors.textPrimary.withValues(
                                      alpha: 0.78,
                                    ),
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Control Your Scroll,\nNot Algorithms',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      LumiMascot(size: 86, accentColor: colors.accentLavender),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xxxl + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Usage',
                        value: '$_usageMinutes min',
                        accentColor: colors.accentBlush,
                        selected: _editingUsage,
                        onTap: () => setState(() => _editingUsage = true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: StatCard(
                        label: 'Block',
                        value: '$_blockMinutes min',
                        accentColor: colors.accentSky,
                        selected: !_editingUsage,
                        onTap: () => setState(() => _editingUsage = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  '$activeMinutes Min',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _editingUsage
                      ? 'of consecutive monitored app use'
                      : 'of cooldown without apps',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                _RulerTickSlider(
                  count: _presets.length,
                  selectedIndex: sliderIndex,
                  thumbColor: _editingUsage
                      ? colors.accentBlush
                      : colors.accentSky,
                  tickColor: colors.textSecondary.withValues(alpha: 0.45),
                  onChanged: (idx) {
                    setState(() {
                      final chosen = _presets[idx];
                      if (_editingUsage) {
                        _usageMinutes = chosen;
                      } else {
                        _blockMinutes = chosen;
                      }
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'After using your monitored apps $_usageMinutes min consecutively, you will be blocked for $_blockMinutes min.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(antiDoomConfigProvider.notifier)
                        .save(
                          enabled: true,
                          usageMinutes: _usageMinutes,
                          blockMinutes: _blockMinutes,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Anti-Doom Scrolling active: ${_usageMinutes}m limit → ${_blockMinutes}m cooldown.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      context.pop();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentLavender,
                    foregroundColor: colors.bgCanvas,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                  child: Text(
                    isEnabled ? 'Save Changes' : 'Activate',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isEnabled) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(antiDoomConfigProvider.notifier)
                          .save(
                            enabled: false,
                            usageMinutes: _usageMinutes,
                            blockMinutes: _blockMinutes,
                          );
                      if (context.mounted) {
                        context.pop();
                      }
                    },
                    child: Text(
                      'Turn Off Anti-Doom Scrolling',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _nearestPresetIndex(int minutes) {
    var bestIdx = 0;
    var bestDiff = (minutes - _presets[0]).abs();
    for (var i = 1; i < _presets.length; i++) {
      final diff = (minutes - _presets[i]).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIdx = i;
      }
    }
    return bestIdx;
  }
}

/// Custom vertical tick-ruler slider matching the reference Cooldown screen.
class _RulerTickSlider extends StatelessWidget {
  const _RulerTickSlider({
    required this.count,
    required this.selectedIndex,
    required this.thumbColor,
    required this.tickColor,
    required this.onChanged,
  });

  final int count;
  final int selectedIndex;
  final Color thumbColor;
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
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: thumbColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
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
