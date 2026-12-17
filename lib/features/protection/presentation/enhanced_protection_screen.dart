import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/protection/application/protection_controller.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class EnhancedProtectionScreen extends ConsumerWidget {
  const EnhancedProtectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final backendAsync = ref.watch(enhancedBackendProvider);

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
                  if (backendAsync.valueOrNull?.isDevMode == true)
                    const TimerChip(
                      label: 'DEV MODE',
                      icon: Icons.bug_report_outlined,
                    ),
                ],
              ),
              eyebrow: 'Privileged Shell Service',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium,
                  children: const [
                    TextSpan(text: 'Enhanced '),
                    TextSpan(
                      text: 'Protection',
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
            sliver: backendAsync.when(
              data: (state) => SliverList.list(
                children: [
                  _StatusCard(state: state, colors: colors),
                  const SizedBox(height: AppSpacing.lg),
                  _SetupStepperCard(
                    state: state,
                    colors: colors,
                    onStartSetup: () async {
                      final launched = await ref
                          .read(enhancedBackendProvider.notifier)
                          .startGuidedSetup();
                      if (!launched && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Install StudyHelper Link APK or run the ADB command below.',
                            ),
                          ),
                        );
                      }
                    },
                    onReactivate: () async {
                      final ok = await ref
                          .read(enhancedBackendProvider.notifier)
                          .reactivate();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok ? 'Privileged backend active!' : 'Backend not running yet. Complete setup above.',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _FeatureTogglesCard(
                    state: state,
                    colors: colors,
                    onToggle: (feature, val) => ref
                        .read(enhancedBackendProvider.notifier)
                        .setFeature(feature, val),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _AuditLogCard(colors: colors),
                ],
              ),
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => SliverToBoxAdapter(
                child: Text(
                  'Failed to load backend state: $err',
                  style: TextStyle(color: colors.accentBlush),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state, required this.colors});

  final EnhancedBackendState state;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch ((state.isRunning, state.kind)) {
      (true, PrivilegedBackendKind.builtIn) =>
        'Running (Built-in UID ${state.uid})',
      (true, PrivilegedBackendKind.externalShizuku) =>
        'Active via Shizuku (UID ${state.uid})',
      (false, _) when state.companionInstalled => 'Paired / Ready to Start',
      _ => 'Not Set Up (Friction-only)',
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.cardPeriwinkle,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  statusLabel,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TimerChip(
                label: state.isRunning ? 'Online' : 'Offline',
                icon: state.isRunning
                    ? Icons.bolt_rounded
                    : Icons.shield_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            state.isDevMode
                ? 'DEV MODE active: ADB lockdown & Developer options guard are disabled so contributors are never locked out.'
                : state.restoreSettingsSummary,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SetupStepperCard extends StatelessWidget {
  const _SetupStepperCard({
    required this.state,
    required this.colors,
    required this.onStartSetup,
    required this.onReactivate,
  });

  final EnhancedBackendState state;
  final AppColors colors;
  final VoidCallback onStartSetup;
  final VoidCallback onReactivate;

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
          Text(
            'Guided Setup',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Option A (Wireless Debugging): Use StudyHelper Link (loopback-only) to pair and start the shell-server on-device.\n'
            'Option B (PC ADB): Run the one-line command below over USB.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onStartSetup,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentPeriwinkle,
                    foregroundColor: colors.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                  child: Text(
                    state.companionInstalled
                        ? 'Open StudyHelper Link'
                        : 'Guided Setup',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                onPressed: onReactivate,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.borderSubtle),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
                child: const Text('Re-activate'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: state.adbStartCommand));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ADB start command copied')),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.bgSurfaceAlt,
                borderRadius: BorderRadius.circular(AppRadii.tile),
              ),
              child: Text(
                state.adbStartCommand,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTogglesCard extends StatelessWidget {
  const _FeatureTogglesCard({
    required this.state,
    required this.colors,
    required this.onToggle,
  });

  final EnhancedBackendState state;
  final AppColors colors;
  final void Function(String feature, bool enabled) onToggle;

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
          Text(
            'Whitelisted Abilities',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          _FeatureSwitchRow(
            title: 'Self-heal Accessibility',
            subtitle: 'Self-grants WRITE_SECURE_SETTINGS and restores service',
            value: state.selfHealA11y,
            onChanged: (v) => onToggle('self_heal_a11y', v),
          ),
          _FeatureSwitchRow(
            title: 'ADB Lockdown (Release only)',
            subtitle:
                'Keeps USB/Wireless debugging & Dev options off while locked',
            value: state.adbLockdown,
            onChanged: (v) => onToggle('adb_lockdown', v),
          ),
          _FeatureSwitchRow(
            title: 'Developer Options Guard',
            subtitle:
                'Guards Developer options & StudyHelper Link while locked',
            value: state.devOptionsGuard,
            onChanged: (v) => onToggle('dev_options_guard', v),
          ),
          _FeatureSwitchRow(
            title: 'AppOps Keeper',
            subtitle: 'Keeps Usage Access & Overlay AppOps allowed',
            value: state.appOpsKeeper,
            onChanged: (v) => onToggle('appops_keeper', v),
          ),
        ],
      ),
    );
  }
}

class _FeatureSwitchRow extends StatelessWidget {
  const _FeatureSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _AuditLogCard extends ConsumerStatefulWidget {
  const _AuditLogCard({required this.colors});

  final AppColors colors;

  @override
  ConsumerState<_AuditLogCard> createState() => _AuditLogCardState();
}

class _AuditLogCardState extends ConsumerState<_AuditLogCard> {
  List<String> _logs = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final logs = await ref
        .read(enhancedBackendProvider.notifier)
        .getPrivilegedLog();
    if (mounted) setState(() => _logs = logs);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: widget.colors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: widget.colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Privileged Audit Log',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Refresh log',
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
              ),
            ],
          ),
          if (_logs.isEmpty)
            Text(
              'No privileged operations recorded yet.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: widget.colors.textSecondary),
            )
          else
            ..._logs
                .take(12)
                .map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      line,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
