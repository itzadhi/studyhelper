import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/shared/widgets/custom_minutes_dialog.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/stat_card.dart';
import 'package:studyhelper/shared/widgets/tick_slider.dart';

class CooldownScreen extends ConsumerStatefulWidget {
  const CooldownScreen({super.key});

  @override
  ConsumerState<CooldownScreen> createState() => _CooldownScreenState();
}

class _CooldownScreenState extends ConsumerState<CooldownScreen> {
  static const _presets = [1, 2, 3, 5, 10, 15, 20, 30, 45, 60];
  static const _reelPresets = [3, 5, 10, 15, 20, 25, 30, 40, 50, 75];

  int _usageMinutes = 5;
  int _blockMinutes = 5;
  bool _reelLimitEnabled = false;
  int _maxReels = 10;
  bool _editingUsage = false;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final configAsync = ref.watch(antiDoomConfigProvider);

    configAsync.whenData((cfg) {
      if (!_initialized) {
        _usageMinutes = cfg.usageMinutes;
        _blockMinutes = cfg.blockMinutes;
        _reelLimitEnabled = cfg.reelLimitEnabled;
        _maxReels = cfg.maxReels;
        _initialized = true;
      }
    });

    final isEnabled = configAsync.valueOrNull?.enabled ?? false;
    final editingReels = _reelLimitEnabled && _editingUsage;
    final activeValue = editingReels
        ? _maxReels
        : (_editingUsage ? _usageMinutes : _blockMinutes);
    final activePresets = editingReels ? _reelPresets : _presets;
    final sliderIndex = _nearestIndex(activeValue, activePresets);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardLavender,
              mascotAccent: Theme.of(context).brightness == Brightness.dark
                  ? colors.accentLavender
                  : colors.accentSky,
              mascotVariant: MascotVariant.starPurple,
              topBar: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Material(
                    color: colors.bgCanvas.withValues(alpha: 0.18),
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
                      color: colors.bgCanvas.withValues(alpha: 0.18),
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
              eyebrow: 'Keep your bad habits in check',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium,
                  children: const [
                    TextSpan(text: 'Control '),
                    TextSpan(
                      text: 'Your Scroll,',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '\nNot Algorithms'),
                  ],
                ),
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
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _reelLimitEnabled = false;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: !_reelLimitEnabled
                                ? colors.cardLavender
                                : colors.bgSurface,
                            borderRadius: BorderRadius.circular(AppRadii.tile),
                            border: Border.all(
                              color: !_reelLimitEnabled
                                  ? colors.accentLavender
                                  : colors.borderSubtle,
                              width: !_reelLimitEnabled ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 20,
                                color: !_reelLimitEnabled
                                    ? colors.accentLavender
                                    : colors.textSecondary,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'By Time Usage',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _reelLimitEnabled = true;
                          _editingUsage = true;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: _reelLimitEnabled
                                ? colors.cardPink
                                : colors.bgSurface,
                            borderRadius: BorderRadius.circular(AppRadii.tile),
                            border: Border.all(
                              color: _reelLimitEnabled
                                  ? colors.accentBlush
                                  : colors.borderSubtle,
                              width: _reelLimitEnabled ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.play_circle_outline_rounded,
                                size: 20,
                                color: _reelLimitEnabled
                                    ? colors.accentBlush
                                    : colors.textSecondary,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'By Reel Count',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_reelLimitEnabled) ...[
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xD90D0B0A),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFCDB4F5),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Dynamic Island preview · Reels 0 / $_maxReels',
                            style: const TextStyle(
                              color: Color(0xFFF2EAE4),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: _reelLimitEnabled ? 'Reels' : 'Usage',
                        value: _reelLimitEnabled
                            ? '$_maxReels reels'
                            : formatMinutesLabel(_usageMinutes),
                        accentColor: colors.accentBlush,
                        selected: _editingUsage,
                        onTap: () => setState(() => _editingUsage = true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: StatCard(
                        label: 'Block',
                        value: formatMinutesLabel(_blockMinutes),
                        accentColor: colors.accentSky,
                        selected: !_editingUsage,
                        onTap: () => setState(() => _editingUsage = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                GestureDetector(
                  onTap: () async {
                    final custom = await showCustomMinutesDialog(
                      context: context,
                      title: editingReels
                          ? 'Custom Reels Limit'
                          : (_editingUsage
                                ? 'Custom Usage Limit'
                                : 'Custom Block Duration'),
                      initialMinutes: activeValue,
                      minMinutes: 1,
                      maxMinutes: editingReels ? 200 : 1440,
                    );
                    if (custom != null) {
                      setState(() {
                        if (editingReels) {
                          _maxReels = custom;
                        } else if (_editingUsage) {
                          _usageMinutes = custom;
                        } else {
                          _blockMinutes = custom;
                        }
                      });
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        editingReels
                            ? '$_maxReels Reels'
                            : formatMinutesLabel(activeValue),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.edit_rounded,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  editingReels
                      ? 'before Dynamic Island triggers cooldown (tap to edit)'
                      : (_editingUsage
                            ? 'of consecutive monitored app use (tap number for custom)'
                            : 'of cooldown without apps (tap number for custom)'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                RulerTickSlider(
                  count: activePresets.length,
                  selectedIndex: sliderIndex,
                  thumbColor: _editingUsage
                      ? colors.accentBlush
                      : colors.accentSky,
                  ringColor: colors.bgSurface,
                  tickColor: colors.textSecondary.withValues(alpha: 0.45),
                  onChanged: (idx) {
                    setState(() {
                      final chosen = activePresets[idx];
                      if (editingReels) {
                        _maxReels = chosen;
                      } else if (_editingUsage) {
                        _usageMinutes = chosen;
                      } else {
                        _blockMinutes = chosen;
                      }
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  _reelLimitEnabled
                      ? 'After watching $_maxReels reels in monitored apps, you will be blocked for $_blockMinutes min.'
                      : 'After using your monitored apps $_usageMinutes min consecutively, you will be blocked for $_blockMinutes min.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Reels Counter (Dynamic Island)',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _reelLimitEnabled
                                      ? 'Block after $_maxReels reels/shorts with live top pill'
                                      : 'Count reels in real time & block at limit',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _reelLimitEnabled,
                            onChanged: (v) =>
                                setState(() => _reelLimitEnabled = v),
                          ),
                        ],
                      ),
                      if (_reelLimitEnabled) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          children: [5, 10, 15, 20, 30].map((count) {
                            final selected = _maxReels == count;
                            return ChoiceChip(
                              label: Text('$count reels'),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _maxReels = count),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(antiDoomConfigProvider.notifier)
                        .save(
                          enabled: true,
                          usageMinutes: _usageMinutes,
                          blockMinutes: _blockMinutes,
                          reelLimitEnabled: _reelLimitEnabled,
                          maxReels: _maxReels,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Anti-Doom Scrolling active: ${_usageMinutes}m limit → ${_blockMinutes}m cooldown.',
                          ),
                        ),
                      );
                      context.pop();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentLavender,
                    foregroundColor: colors.onAccent,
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

  int _nearestIndex(int value, List<int> presets) {
    var bestIdx = 0;
    var bestDiff = (value - presets[0]).abs();
    for (var i = 1; i < presets.length; i++) {
      final diff = (value - presets[i]).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIdx = i;
      }
    }
    return bestIdx;
  }
}

class _RulerTickSlider extends StatelessWidget {
  const _RulerTickSlider({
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
