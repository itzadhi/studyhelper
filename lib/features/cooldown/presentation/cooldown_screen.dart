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
            colors.accentLavender.withValues(alpha: 0.16),
            colors.bgSurface,
          )
        : colors.accentLavender.withValues(alpha: 0.78);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Anti-Doom Scrolling',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: heroBg,
                      borderRadius: BorderRadius.circular(AppRadii.hero),
                      border: Border.all(
                        color: isDark
                            ? colors.accentLavender.withValues(alpha: 0.28)
                            : colors.borderSubtle,
                      ),
                    ),
                    child: Row(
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
                                        alpha: 0.8,
                                      ),
                                    ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Control Your Scroll,\nNot Algorithms',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                            ],
                          ),
                        ),
                        LumiMascot(
                          size: 76,
                          accentColor: colors.accentLavender,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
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
                  const SizedBox(height: AppSpacing.lg),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _editingUsage
                          ? colors.accentBlush
                          : colors.accentSky,
                      inactiveTrackColor: colors.bgSurfaceAlt,
                      thumbColor: _editingUsage
                          ? colors.accentBlush
                          : colors.accentSky,
                      overlayColor:
                          (_editingUsage
                                  ? colors.accentBlush
                                  : colors.accentSky)
                              .withValues(alpha: 0.2),
                      tickMarkShape: const RoundSliderTickMarkShape(
                        tickMarkRadius: 2.5,
                      ),
                      activeTickMarkColor: colors.textPrimary,
                      inactiveTickMarkColor: colors.textSecondary,
                    ),
                    child: Slider(
                      value: sliderIndex.toDouble(),
                      min: 0,
                      max: (_presets.length - 1).toDouble(),
                      divisions: _presets.length - 1,
                      onChanged: (v) {
                        final chosen = _presets[v.round()];
                        setState(() {
                          if (_editingUsage) {
                            _usageMinutes = chosen;
                          } else {
                            _blockMinutes = chosen;
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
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
