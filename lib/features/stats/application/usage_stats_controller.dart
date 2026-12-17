import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final usageStatsProvider =
    AsyncNotifierProvider<UsageStatsController, UsageStatsSnapshot>(
      UsageStatsController.new,
    );

class UsageStatsController extends AsyncNotifier<UsageStatsSnapshot> {
  @override
  Future<UsageStatsSnapshot> build() async {
    return ref.read(hostApiProvider).getUsageStats();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getUsageStats(),
    );
  }

  /// Refreshes stats in place without flashing a loading spinner.
  Future<void> refreshSilently() async {
    final next = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getUsageStats(),
    );
    if (next.hasValue) {
      state = next;
    }
  }
}

String formatDurationSeconds(int totalSeconds) {
  if (totalSeconds < 60) return '${totalSeconds}s';
  final totalMinutes = totalSeconds ~/ 60;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '${minutes}m';
  return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
}
