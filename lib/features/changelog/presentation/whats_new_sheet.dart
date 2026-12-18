import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/changelog/domain/changelog_models.dart';
import 'package:studyhelper/features/changelog/presentation/safe_markdown_text.dart';
import 'package:studyhelper/shared/widgets/category_doodle_icon.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class WhatsNewSheet extends ConsumerWidget {
  const WhatsNewSheet({
    super.key,
    required this.releases,
    required this.onDismiss,
  });

  final List<ChangelogRelease> releases;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final latest = releases.first;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.92,
      builder: (ctx, scrollCtrl) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.paddingOf(ctx).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const MascotSvg(variant: MascotVariant.dragonPurple, size: 46),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "What's New in ${latest.version}",
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      Text(
                        latest.date,
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () {
                    onDismiss();
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                children: [
                  _ReleaseSectionsList(release: latest),
                  if (releases.length > 1) ...[
                    const SizedBox(height: AppSpacing.md),
                    for (final older in releases.skip(1))
                      ExpansionTile(
                        title: Text('Version ${older.version} (${older.date})'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: _ReleaseSectionsList(release: older),
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      onDismiss();
                      Navigator.pop(ctx);
                      context.push('/changelog');
                    },
                    child: const Text('View full changelog'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accentLavender,
                      foregroundColor: colors.onAccent,
                    ),
                    onPressed: () {
                      onDismiss();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseSectionsList extends ConsumerWidget {
  const _ReleaseSectionsList({required this.release});

  final ChangelogRelease release;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final sec in release.sections) ...[
          Row(
            children: [
              CategoryDoodleIcon(category: sec.category, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Text(
                sec.category.name.toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: CategoryDoodleIcon.accentFor(context, sec.category),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final item in sec.items)
            Padding(
              padding: const EdgeInsets.only(left: 34, bottom: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SafeMarkdownText(
                    text: item.localizedText(
                      Localizations.localeOf(context).languageCode,
                    ),
                  ),
                  if (item.scope != null || item.refs.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (item.scope != null) TimerChip(label: item.scope!),
                        for (final r in item.refs)
                          ActionChip(
                            label: Text(r),
                            onPressed: () {
                              final url = r.startsWith('#')
                                  ? 'https://github.com/itzadhi/studyhelper/issues/${r.substring(1)}'
                                  : 'https://github.com/itzadhi/studyhelper/commit/$r';
                              SafeMarkdownText.openSafeExternalLink(
                                context,
                                ref,
                                url,
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
