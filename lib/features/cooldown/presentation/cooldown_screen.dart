import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/shared/widgets/custom_minutes_dialog.dart';
import 'package:studyhelper/shared/widgets/doodle_header.dart';
import 'package:studyhelper/shared/widgets/pip_doodle.dart';
import 'package:studyhelper/shared/widgets/stat_card.dart';
import 'package:studyhelper/shared/widgets/tick_slider.dart';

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
    final configAsync = ref.watch(antiDoomConfigProvider);

    configAsync.whenData((cfg) {
      if (!_initialized) {
        _usageMinutes = cfg.usageMinutes;
        _blockMinutes = cfg.blockMinutes;
        _initialized = true;
      }
    });

    final isEnabled = configAsync.valueOrNull?.enabled ?? false;
    final activeValue = _editingUsage ? _usageMinutes : _blockMinutes;
    final sliderIndex = _nearestIndex(activeValue, _presets);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: colors.bgSurface,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.sm,
                AppSpacing.xl,
                0,
              ),
              child: Row(
                children: [
                  Material(
                    color: colors.bgSurfaceAlt,
                    shape: CircleBorder(
                      side: BorderSide(color: colors.borderStrong, width: 1.2),
                    ),
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: const DoodleHeader(
                eyebrow: 'Keep your bad habits in check',
                titleRegular: 'Control ',
                titleBold: 'Your Scroll,\nNot Algorithms',
                pose: PipPose.timer,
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
                        value: formatMinutesLabel(_usageMinutes),
                        accentColor: colors.accentCoral,
                        selected: _editingUsage,
                        onTap: () => setState(() => _editingUsage = true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: StatCard(
                        label: 'Block',
                        value: formatMinutesLabel(_blockMinutes),
                        accentColor: colors.accentTeal,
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
                      title: _editingUsage
                          ? 'Custom Usage Limit'
                          : 'Custom Block Duration',
                      initialMinutes: activeValue,
                      minMinutes: 1,
                      maxMinutes: 1440,
                    );
                    if (custom != null) {
                      setState(() {
                        if (_editingUsage) {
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
                        formatMinutesLabel(activeValue),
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
                  _editingUsage
                      ? 'of consecutive monitored app use (tap number for custom)'
                      : 'of cooldown without apps (tap number for custom)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                RulerTickSlider(
                  count: _presets.length,
                  selectedIndex: sliderIndex,
                  thumbColor: _editingUsage
                      ? colors.accentCoral
                      : colors.accentTeal,
                  ringColor: colors.bgSurface,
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
                const SizedBox(height: AppSpacing.xl),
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
                        ),
                      );
                      context.pop();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentCobalt,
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
