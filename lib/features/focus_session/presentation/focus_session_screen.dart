import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/focus_session/application/focus_session_controller.dart';
import 'package:studyhelper/shared/widgets/custom_minutes_dialog.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';

class FocusSessionScreen extends ConsumerStatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  ConsumerState<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends ConsumerState<FocusSessionScreen> {
  static const _durations = [15, 25, 45, 60, 90, 120];
  int _selectedMinutes = 25;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final focusAsync = ref.watch(focusSessionProvider);
    final focusState = focusAsync.valueOrNull;
    final isActive = focusState?.active ?? false;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardPeriwinkle,
              mascotAccent: colors.accentPeriwinkle,
              mascotVariant: MascotVariant.starBlue,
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
                        accentColor: colors.accentLavender,
                      ),
                    ),
                  ),
                ],
              ),
              eyebrow: 'Deep focus session',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium,
                  children: const [
                    TextSpan(text: 'Block '),
                    TextSpan(
                      text: 'All Apps',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '\nRight Now'),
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
                if (isActive && focusState != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      border: Border.all(
                        color: colors.accentPeriwinkle,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'FOCUS SESSION RUNNING',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: colors.accentPeriwinkle,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          formatCountdownMmSs(focusState.remainingSeconds),
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Only essential apps are accessible',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ] else ...[
                  Text(
                    'Choose Duration',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final mins in _durations)
                        ChoiceChip(
                          label: Text('$mins min'),
                          selected: _selectedMinutes == mins,
                          onSelected: (_) =>
                              setState(() => _selectedMinutes = mins),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.edit_rounded, size: 15),
                        label: Text(
                          _durations.contains(_selectedMinutes)
                              ? 'Custom'
                              : formatMinutesLabel(_selectedMinutes),
                        ),
                        onPressed: () async {
                          final custom = await showCustomMinutesDialog(
                            context: context,
                            title: 'Custom Focus Duration',
                            initialMinutes: _selectedMinutes,
                            minMinutes: 1,
                            maxMinutes: 720,
                          );
                          if (custom != null) {
                            setState(() => _selectedMinutes = custom);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: colors.accentMint,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Always Whitelisted',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Phone dialer, Messages, Maps, and Emergency calls stay accessible so you are never stranded.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: () async {
                    if (isActive) {
                      await ref.read(focusSessionProvider.notifier).stop();
                    } else {
                      await ref
                          .read(focusSessionProvider.notifier)
                          .start(_selectedMinutes);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isActive
                                ? 'Focus session ended.'
                                : 'Focus session started for $_selectedMinutes min.',
                          ),
                        ),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: isActive
                        ? colors.accentBlush
                        : colors.accentLavender,
                    foregroundColor: colors.onAccent,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                  child: Text(
                    isActive
                        ? 'End Focus Session'
                        : 'Start ${formatMinutesLabel(_selectedMinutes)} Focus',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
