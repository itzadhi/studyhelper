import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final overnightConfigProvider =
    AsyncNotifierProvider<OvernightController, OvernightConfig>(
      OvernightController.new,
    );

class OvernightController extends AsyncNotifier<OvernightConfig> {
  @override
  Future<OvernightConfig> build() async {
    return ref.read(hostApiProvider).getOvernightConfig();
  }

  Future<void> save({
    required bool enabled,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) async {
    await ref
        .read(hostApiProvider)
        .setOvernightConfig(
          enabled,
          startHour,
          startMinute,
          endHour,
          endMinute,
        );
    state = AsyncData(await ref.read(hostApiProvider).getOvernightConfig());
  }
}
