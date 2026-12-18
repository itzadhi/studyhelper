import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class UsageDiagnosticsScreen extends StatefulWidget {
  const UsageDiagnosticsScreen({super.key});

  @override
  State<UsageDiagnosticsScreen> createState() => _UsageDiagnosticsScreenState();
}

class _UsageDiagnosticsScreenState extends State<UsageDiagnosticsScreen> {
  static const _channel = MethodChannel('dev.studyhelper/usage_diagnostics');
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'getDiagnostics',
      );
      if (mounted) {
        setState(() {
          _data = res;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (!kDebugMode) {
      return const Scaffold(body: Center(child: Text('Debug only')));
    }
    final entries = (_data?['entries'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usage Limit Diagnostics'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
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
                      Text(
                        'Service active: ${_data?['serviceRunning'] == true}',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last event: ${_data?['lastEvents'] ?? 'none'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final e in entries)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${e['packageName']}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Used: ${e['usedMsToday']} ms | Limit: ${e['limitMs']} ms | Source: ${e['dataSource']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          'Launches: ${e['launchCount']}/${e['launchLimit']} | Next check: ${e['nextEnforcementMs']} ms',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          'Decision: ${e['lastDecision']} (${e['lastReason']})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
