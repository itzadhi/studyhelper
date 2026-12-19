import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';

/// Visual flow indicator shown inside each bento rule card.
enum OpalRuleFlowType { lockToShield, calendarToShield }

/// Data model for one card in [OpalRulesBentoGrid].
@immutable
class OpalRuleItem {
  const OpalRuleItem({
    required this.id,
    required this.title,
    required this.badgeLabel,
    required this.flowType,
    this.isActive = true,
    this.glowColor,
    this.appIcons = const [],
    this.appCount = 0,
    this.fallbackGlyphs = const [],
    this.onTap,
  });

  final String id;
  final String title;
  final String badgeLabel;
  final OpalRuleFlowType flowType;
  final bool isActive;
  final Color? glowColor;
  final List<Uint8List?> appIcons;
  final int appCount;
  final List<IconData> fallbackGlyphs;
  final VoidCallback? onTap;
}

/// 2x2 bento grid displaying active focus rules with flow icons, remaining or
/// schedule pills, titles, and target app icon stacks.
class OpalRulesBentoGrid extends StatelessWidget {
  const OpalRulesBentoGrid({
    super.key,
    required this.rules,
    this.spacing = AppSpacing.md,
  });

  final List<OpalRuleItem> rules;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (rules.isEmpty) return const SizedBox.shrink();

    final rows = <Widget>[];
    for (var i = 0; i < rules.length; i += 2) {
      final first = rules[i];
      final second = (i + 1 < rules.length) ? rules[i + 1] : null;
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _RuleBentoCard(item: first)),
              SizedBox(width: spacing),
              Expanded(
                child: second != null
                    ? _RuleBentoCard(item: second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _RuleBentoCard extends StatelessWidget {
  const _RuleBentoCard({required this.item});

  final OpalRuleItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent =
        item.glowColor ??
        (item.flowType == OpalRuleFlowType.lockToShield
            ? colors.accentCobalt
            : OpalPalette.violet(isDark));
    final leadIcon = item.flowType == OpalRuleFlowType.lockToShield
        ? Icons.lock_rounded
        : Icons.calendar_today_rounded;

    return Semantics(
      button: item.onTap != null,
      label: '${item.title}, ${item.badgeLabel}',
      child: DoodleCard(
        glowColor: item.isActive ? accent : null,
        glowAlignment: const Alignment(-0.7, -0.8),
        glowRadius: 1.2,
        borderColor: item.isActive
            ? accent.withValues(alpha: isDark ? 0.35 : 0.28)
            : colors.borderSubtle,
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        onTap: item.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top row: flow icon pill + remaining/schedule badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: item.isActive
                        ? accent.withValues(alpha: isDark ? 0.16 : 0.12)
                        : colors.bgSurfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        leadIcon,
                        size: 11,
                        color: item.isActive ? accent : colors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 10,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.shield_rounded,
                        size: 11,
                        color: item.isActive ? accent : colors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.bgSurfaceAlt,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: colors.borderSubtle,
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        item.badgeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: item.isActive
                              ? colors.textPrimary
                              : colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.25,
                color: item.isActive
                    ? colors.textPrimary
                    : colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _TargetAppStack(
              appIcons: item.appIcons,
              appCount: item.appCount,
              fallbackGlyphs: item.fallbackGlyphs,
              accent: accent,
              colors: colors,
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetAppStack extends StatelessWidget {
  const _TargetAppStack({
    required this.appIcons,
    required this.appCount,
    required this.fallbackGlyphs,
    required this.accent,
    required this.colors,
  });

  final List<Uint8List?> appIcons;
  final int appCount;
  final List<IconData> fallbackGlyphs;
  final Color accent;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final total = math.max(
      appCount,
      math.max(appIcons.length, fallbackGlyphs.length),
    );
    final shown = total == 0 ? 0 : math.min(3, total);
    final overflow = total - shown;
    final defaultGlyphs = [
      Icons.apps_rounded,
      Icons.play_arrow_rounded,
      Icons.chat_bubble_rounded,
    ];

    if (shown == 0) {
      return Text(
        'All monitored',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.textSecondary),
      );
    }

    return Row(
      children: [
        SizedBox(
          width: shown * 17.0 + 7.0,
          height: 24,
          child: Stack(
            children: [
              for (var i = 0; i < shown; i++)
                Positioned(
                  left: i * 17.0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: colors.bgSurfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.bgSurface, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child:
                        i < appIcons.length &&
                            appIcons[i] != null &&
                            appIcons[i]!.isNotEmpty
                        ? Image.memory(
                            appIcons[i]!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          )
                        : Icon(
                            i < fallbackGlyphs.length
                                ? fallbackGlyphs[i]
                                : defaultGlyphs[i % defaultGlyphs.length],
                            size: 12,
                            color: accent,
                          ),
                  ),
                ),
            ],
          ),
        ),
        if (overflow > 0) ...[
          const SizedBox(width: 6),
          Text(
            '+$overflow',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}
