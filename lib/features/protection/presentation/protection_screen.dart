import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/protection/application/protection_controller.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class ProtectionScreen extends ConsumerStatefulWidget {
  const ProtectionScreen({super.key});

  @override
  ConsumerState<ProtectionScreen> createState() => _ProtectionScreenState();
}

class _ProtectionScreenState extends ConsumerState<ProtectionScreen> {
  static const _commitmentPhrase = 'I COMMIT TO 30 DAYS';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final protectionAsync = ref.watch(protectionStateProvider);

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
              eyebrow: 'Friction, not a fortress',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium,
                  children: const [
                    TextSpan(text: '30-Day '),
                    TextSpan(
                      text: 'Protection',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '\n& Cooling-Off'),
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
                protectionAsync.when(
                  data: (state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StatusBannerCard(state: state, colors: colors),
                      const SizedBox(height: AppSpacing.lg),
                      _PrimaryActionSection(
                        state: state,
                        colors: colors,
                        onEnable: () => _showEnableDialog(context),
                        onRequestDisable: () => _showRequestDialog(context),
                        onForgotPin: () => _showForgotPinDialog(context),
                        onCancelRequest: () => ref
                            .read(protectionStateProvider.notifier)
                            .cancelRequest(),
                        onCompleteDisable: () =>
                            _showCompleteDisableDialog(context),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.card),
                          side: BorderSide(color: colors.borderSubtle),
                        ),
                        tileColor: colors.bgSurface,
                        leading: Icon(
                          Icons.terminal_rounded,
                          color: colors.accentPeriwinkle,
                        ),
                        title: const Text(
                          'Enhanced Protection (Shell Service)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Built-in Shizuku-style self-heal, ADB lockdown & audit log',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/protection/enhanced'),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _PowerSetupCard(
                        granted: state.hasWriteSecureSettings,
                        colors: colors,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _LogsSection(colors: colors),
                    ],
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => Text(
                    'Could not load protection status: $e',
                    style: TextStyle(color: colors.accentBlush),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEnableDialog(BuildContext context) async {
    final pinCtrl = TextEditingController();
    final phraseCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          title: const Text('Enable 30-Day Protection'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'If you turn this on, you cannot switch StudyHelper off or uninstall it for 30 days after you request it.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Create PIN (4+ digits)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: phraseCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Type: $_commitmentPhrase',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            FilledButton(
              onPressed: () {
                if (pinCtrl.text.trim().length < 4 ||
                    phraseCtrl.text.trim().toUpperCase() != _commitmentPhrase) {
                  return;
                }
                Navigator.pop(ctx, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: colors.accentLavender,
                foregroundColor: colors.onAccent,
              ),
              child: const Text('Enable'),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await ref
          .read(protectionStateProvider.notifier)
          .enableProtection(pinCtrl.text.trim());
    }
  }

  Future<void> _showRequestDialog(BuildContext context) async {
    final pinCtrl = TextEditingController();
    final phraseCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          title: const Text('Request to Turn Off'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Guards stay active for 30 days of trusted elapsed time. You can cancel anytime.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Enter PIN'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: phraseCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Type: $_commitmentPhrase',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.accentBlush,
                foregroundColor: colors.onAccent,
              ),
              child: const Text('File Request'),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      final success = await ref
          .read(protectionStateProvider.notifier)
          .requestDisable(pinCtrl.text.trim(), phraseCtrl.text.trim());
      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect PIN or commitment phrase.')),
        );
      }
    }
  }

  Future<void> _showForgotPinDialog(BuildContext context) async {
    final phraseCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          title: const Text('Forgot PIN (30-Day Reset)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Resetting a forgotten PIN uses the same 30-day cooling-off period.',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: phraseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Type: $_commitmentPhrase',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Start 30-Day Reset'),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      final success = await ref
          .read(protectionStateProvider.notifier)
          .requestPinReset(phraseCtrl.text.trim());
      if (!success && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Phrase did not match.')));
      }
    }
  }

  Future<void> _showCompleteDisableDialog(BuildContext context) async {
    final pinCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disable Protection'),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Confirm PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Disable'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref
          .read(protectionStateProvider.notifier)
          .completeDisable(pinCtrl.text.trim());
    }
  }
}

class _StatusBannerCard extends StatelessWidget {
  const _StatusBannerCard({required this.state, required this.colors});

  final ProtectionState state;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, cardColor, chip) = switch (state.status) {
      ProtectionLevel.protected => (
        'Protection Active',
        'Accessibility & Device Admin guards are locked. A 30-day request is required to turn them off.',
        colors.cardLavender,
        'Protected',
      ),
      ProtectionLevel.requested => (
        'Cooling-Off Countdown',
        'Guards remain active. You can cancel this request instantly at any time.',
        colors.cardPink,
        '${formatDaysHoursMinutes(state.remainingSeconds)} left',
      ),
      ProtectionLevel.unlockWindow => (
        'Unlock Window Open',
        'Guards are relaxed. Disable Accessibility / Device Admin now or it auto-relocks.',
        colors.cardSky,
        '${formatDaysHoursMinutes(state.unlockWindowRemainingSeconds)} left',
      ),
      ProtectionLevel.unprotected => (
        'Protection Off',
        'Enable 30-Day Protection Mode to prevent impulsive disabling of StudyHelper.',
        colors.bgSurface,
        'Off',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TimerChip(label: chip, icon: Icons.shield_outlined),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textPrimary.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionSection extends StatelessWidget {
  const _PrimaryActionSection({
    required this.state,
    required this.colors,
    required this.onEnable,
    required this.onRequestDisable,
    required this.onForgotPin,
    required this.onCancelRequest,
    required this.onCompleteDisable,
  });

  final ProtectionState state;
  final AppColors colors;
  final VoidCallback onEnable;
  final VoidCallback onRequestDisable;
  final VoidCallback onForgotPin;
  final VoidCallback onCancelRequest;
  final VoidCallback onCompleteDisable;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      ProtectionLevel.unprotected => FilledButton(
        onPressed: onEnable,
        style: FilledButton.styleFrom(
          backgroundColor: colors.accentLavender,
          foregroundColor: colors.onAccent,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
        ),
        child: const Text(
          'Enable 30-Day Protection',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      ProtectionLevel.protected => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: onRequestDisable,
            style: FilledButton.styleFrom(
              backgroundColor: colors.bgSurfaceAlt,
              foregroundColor: colors.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            child: const Text('Request to Turn Off Protection'),
          ),
          TextButton(
            onPressed: onForgotPin,
            child: Text(
              'Forgot PIN? Start 30-day reset',
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
        ],
      ),
      ProtectionLevel.requested => FilledButton(
        onPressed: onCancelRequest,
        style: FilledButton.styleFrom(
          backgroundColor: colors.accentLavender,
          foregroundColor: colors.onAccent,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
        ),
        child: const Text(
          'Cancel Request (Restore Protection)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      ProtectionLevel.unlockWindow => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: onCompleteDisable,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accentBlush,
              foregroundColor: colors.onAccent,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            child: const Text('Turn Off Protection Now'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: onCancelRequest,
            child: Text(
              'Re-Lock Immediately',
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    };
  }
}

class _PowerSetupCard extends StatelessWidget {
  const _PowerSetupCard({required this.granted, required this.colors});

  final bool granted;
  final AppColors colors;

  static const _adbCmd =
      'adb shell pm grant dev.studyhelper.studyhelper android.permission.WRITE_SECURE_SETTINGS';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
                child: Text(
                  'Optional Power Setup (Self-Heal)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TimerChip(
                label: granted ? 'Granted' : 'Optional',
                icon: Icons.terminal_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            granted
                ? 'WRITE_SECURE_SETTINGS is granted. StudyHelper can auto-restore Accessibility if turned off.'
                : 'Grant WRITE_SECURE_SETTINGS once via ADB so StudyHelper can auto-restore Accessibility if disabled:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (!granted) ...[
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: () {
                Clipboard.setData(const ClipboardData(text: _adbCmd));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ADB command copied')),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.bgSurfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                ),
                child: Text(
                  _adbCmd,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: colors.accentSky,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogsSection extends ConsumerWidget {
  const _LogsSection({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<(List<String>, List<String>)>(
      future: () async {
        final ctrl = ref.read(protectionStateProvider.notifier);
        return (await ctrl.getTamperLog(), await ctrl.getClockEvents());
      }(),
      builder: (context, snap) {
        final tamper = snap.data?.$1 ?? const [];
        final clock = snap.data?.$2 ?? const [];
        if (tamper.isEmpty && clock.isEmpty) {
          return const SizedBox.shrink();
        }
        return Container(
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
                'Protection & Clock Log',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final line in [...tamper.take(5), ...clock.take(5)])
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• $line',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
