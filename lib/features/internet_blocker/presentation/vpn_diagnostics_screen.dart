import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/core/utils/time_format.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';

class VpnDiagnosticsScreen extends ConsumerWidget {
  const VpnDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final diagAsync = ref.watch(vpnDiagnosticsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('VPN Diagnostics (Debug)'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(vpnDiagnosticsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: diagAsync.when(
        data: (d) {
          final rows = [
            ('VPN Consent Granted', '${d.hasConsent}'),
            ('Tunnel Established', '${d.isRunning}'),
            ('Allowed Packages Count', '${d.allowedPackageCount}'),
            ('Packets Read', '${d.packetsRead}'),
            ('Packets Dropped', '${d.packetsDropped}'),
            ('Fast-Fail Replies Sent', '${d.fastFailSent}'),
            ('Another VPN Active', '${d.anotherVpnActive}'),
            (
              'Last Sync Time',
              d.lastSyncEpochMs == 0
                  ? 'Never'
                  : formatDateTime12h(
                      DateTime.fromMillisecondsSinceEpoch(d.lastSyncEpochMs),
                    ),
            ),
            (
              'Last Exception',
              d.lastException.isEmpty ? 'None' : d.lastException,
            ),
          ];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Material(
                color: colors.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  side: BorderSide(color: colors.borderSubtle),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      for (final r in rows)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                r.$1,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Flexible(
                                child: Text(
                                  r.$2,
                                  textAlign: TextAlign.end,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: colors.textPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Active Rule Set (${d.activeRuleSet.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (d.activeRuleSet.isEmpty)
                const Text('No packages currently in active VPN rule set.')
              else
                for (final pkg in d.activeRuleSet)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      pkg,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
