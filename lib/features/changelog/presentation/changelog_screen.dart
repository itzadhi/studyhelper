import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/changelog/application/changelog_controller.dart';
import 'package:studyhelper/features/changelog/domain/changelog_models.dart';
import 'package:studyhelper/features/changelog/presentation/safe_markdown_text.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/shared/widgets/category_doodle_icon.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class ChangelogScreen extends ConsumerStatefulWidget {
  const ChangelogScreen({super.key});

  @override
  ConsumerState<ChangelogScreen> createState() => _ChangelogScreenState();
}

class _ChangelogScreenState extends ConsumerState<ChangelogScreen> {
  ChangelogCategory? _selectedCategory;
  bool _checkingNow = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final releasesAsync = ref.watch(changelogReleasesProvider);
    final versionInfo = ref.watch(appVersionInfoProvider).valueOrNull;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardLavender,
              mascotAccent: colors.accentLavender,
              mascotVariant: MascotVariant.starPurple,
              topBar: Row(
                children: [
                  Material(
                    color: colors.bgCanvas.withValues(alpha: 0.2),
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
                  const Spacer(),
                  if (versionInfo != null)
                    TimerChip(label: 'v${versionInfo.versionName}'),
                ],
              ),
              eyebrow: 'Release History',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontSize: 30),
                  children: const [
                    TextSpan(text: "What's "),
                    TextSpan(
                      text: 'New',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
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
                if (versionInfo != null &&
                    versionInfo.onlineCheckSupported) ...[
                  _OnlineUpdateCard(
                    versionInfo: versionInfo,
                    checking: _checkingNow,
                    onCheckNow: () async {
                      setState(() => _checkingNow = true);
                      await ref
                          .read(appVersionInfoProvider.notifier)
                          .checkNow();
                      if (mounted) setState(() => _checkingNow = false);
                    },
                    onToggleAuto: (v) => ref
                        .read(appVersionInfoProvider.notifier)
                        .setAutoCheck(v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      for (final cat in ChangelogCategory.values) ...[
                        FilterChip(
                          label: Text(cat.name),
                          selected: _selectedCategory == cat,
                          onSelected: (v) => setState(
                            () => _selectedCategory = v ? cat : null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                releasesAsync.when(
                  data: (releases) {
                    if (releases.isEmpty) {
                      return const Text('No releases bundled yet.');
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < releases.length; i++) ...[
                          _ReleaseCard(
                            release: releases[i],
                            isLatest: i == 0,
                            isNew:
                                versionInfo != null &&
                                releases[i].versionCode >
                                    versionInfo.lastSeenVersionCode,
                            filter: _selectedCategory,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Failed to load changelog: $err'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnlineUpdateCard extends ConsumerWidget {
  const _OnlineUpdateCard({
    required this.versionInfo,
    required this.checking,
    required this.onCheckNow,
    required this.onToggleAuto,
  });

  final dynamic versionInfo;
  final bool checking;
  final VoidCallback onCheckNow;
  final ValueChanged<bool> onToggleAuto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final remote = versionInfo.cachedRemoteRelease;
    final hasUpdate =
        remote != null &&
        ChangelogParser.compareSemver(remote.tagName, versionInfo.versionName) >
            0;

    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    hasUpdate
                        ? 'Update available: ${remote.tagName}'
                        : 'Optional GitHub Update Check',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                FilledButton(
                  onPressed: checking ? null : onCheckNow,
                  child: Text(checking ? 'Checking...' : 'Check for updates'),
                ),
              ],
            ),
            if (hasUpdate) ...[
              const SizedBox(height: AppSpacing.sm),
              SafeMarkdownText(text: remote.body),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(hostApiProvider).openExternalUrl(remote.htmlUrl),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Open release on GitHub'),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Check automatically once a day'),
              subtitle: const Text(
                'Contacts api.github.com over HTTPS. GitHub can see your IP address. '
                'No identifiers or usage data are sent.',
              ),
              value: versionInfo.autoCheckEnabled as bool,
              onChanged: onToggleAuto,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseCard extends ConsumerWidget {
  const _ReleaseCard({
    required this.release,
    required this.isLatest,
    required this.isNew,
    required this.filter,
  });

  final ChangelogRelease release;
  final bool isLatest;
  final bool isNew;
  final ChangelogCategory? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final sections = filter == null
        ? release.sections
        : release.sections.where((s) => s.category == filter).toList();
    if (sections.isEmpty) return const SizedBox.shrink();

    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TimerChip(label: 'v${release.version}'),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  release.date,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (isNew) ...[
                  const SizedBox(width: AppSpacing.sm),
                  const TimerChip(label: 'New'),
                ],
                const Spacer(),
                if (isLatest)
                  const MascotSvg(variant: MascotVariant.dragonBlue, size: 32),
                IconButton(
                  tooltip: 'Copy notes',
                  onPressed: () {
                    final text = sections
                        .expand(
                          (s) => s.items.map(
                            (i) => '- [${s.category.name}] ${i.text}',
                          ),
                        )
                        .join('\n');
                    Clipboard.setData(
                      ClipboardData(
                        text: 'StudyHelper v${release.version}\n$text',
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Release notes copied')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ],
            ),
            if (release.localizedTitle(
                      Localizations.localeOf(context).languageCode,
                    ) !=
                    null &&
                release
                    .localizedTitle(
                      Localizations.localeOf(context).languageCode,
                    )!
                    .isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                release.localizedTitle(
                  Localizations.localeOf(context).languageCode,
                )!,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            for (final sec in sections) ...[
              Row(
                children: [
                  CategoryDoodleIcon(category: sec.category, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    sec.category.name.toUpperCase(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: CategoryDoodleIcon.accentFor(
                        context,
                        sec.category,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final item in sec.items)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 34,
                    bottom: AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SafeMarkdownText(
                        text: item.localizedText(
                          Localizations.localeOf(context).languageCode,
                        ),
                      ),
                      if (item.scope != null) ...[
                        const SizedBox(height: 4),
                        TimerChip(label: item.scope!),
                      ],
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
