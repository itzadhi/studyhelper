import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';

final hostApiProvider = Provider<StudyHelperHostApi>((ref) {
  return StudyHelperHostApi();
});

final permissionStatusProvider =
    AsyncNotifierProvider<PermissionController, PermissionStatus>(
      PermissionController.new,
    );

class PermissionController extends AsyncNotifier<PermissionStatus> {
  @override
  Future<PermissionStatus> build() async {
    return ref.read(hostApiProvider).getPermissionStatus();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getPermissionStatus(),
    );
  }

  Future<void> request(PermissionType type) async {
    await ref.read(hostApiProvider).requestPermission(type);
  }
}

extension PermissionStatusX on PermissionStatus {
  /// Core permissions required for reliable app monitoring and blocking.
  bool get coreGranted =>
      usageAccess &&
      accessibility &&
      overlay &&
      notifications &&
      batteryOptimization;

  int get grantedCount {
    var count = 0;
    if (usageAccess) count++;
    if (accessibility) count++;
    if (overlay) count++;
    if (notifications) count++;
    if (batteryOptimization) count++;
    if (deviceAdmin) count++;
    return count;
  }
}
