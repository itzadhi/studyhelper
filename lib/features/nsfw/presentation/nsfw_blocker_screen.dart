import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/nsfw/application/nsfw_controller.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class NsfwBlockerScreen extends ConsumerStatefulWidget {
  const NsfwBlockerScreen({super.key});

  @override
  ConsumerState<NsfwBlockerScreen> createState() => _NsfwBlockerScreenState();
}

class _NsfwBlockerScreenState extends ConsumerState<NsfwBlockerScreen> {
  final _patternCtrl = TextEditingController();

  @override
  void dispose() {
    _patternCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final nsfwAsync = ref.watch(nsfwConfigProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardPink,
              mascotAccent: colors.accentBlush,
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
                  TimerChip(
                    label: nsfwAsync.valueOrNull?.enabled == true
                        ? 'Active'
                        : 'Off',
                    icon: Icons.shield_outlined,
                  ),
                ],
              ),
              eyebrow: '100% Offline Browser Guard',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium,
                  children: const [
                    TextSpan(text: 'NSFW '),
                    TextSpan(
                      text: 'Website\nBlocker',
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
            sliver: nsfwAsync.when(
              data: (cfg) => SliverList.list(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Block Adult & NSFW Websites',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Blocks 140+ adult domains, adult TLDs (.xxx, .porn), and mirrors across Chrome, Samsung Internet, Firefox & Brave.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: cfg.enabled,
                          onChanged: (v) => ref
                              .read(nsfwConfigProvider.notifier)
                              .setEnabled(v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Custom Domains & Regex Patterns',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enter a domain (e.g. reddit.com) or wrap regex in slashes (e.g. /.*shorts.*/).',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _patternCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'domain.com or /regex/',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            FilledButton(
                              onPressed: () async {
                                final val = _patternCtrl.text.trim();
                                if (val.isEmpty) return;
                                await ref
                                    .read(nsfwConfigProvider.notifier)
                                    .addPattern(val);
                                _patternCtrl.clear();
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.accentBlush,
                                foregroundColor: colors.onAccent,
                              ),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                        if (cfg.customPatterns.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: cfg.customPatterns.map((pat) {
                              return Chip(
                                label: Text(pat),
                                onDeleted: () => ref
                                    .read(nsfwConfigProvider.notifier)
                                    .removePattern(pat),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => SliverToBoxAdapter(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
