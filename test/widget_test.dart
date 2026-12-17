import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyhelper/app/app.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

class _FakeHostApi extends StudyHelperHostApi {
  _FakeHostApi(this._status);

  final PermissionStatus _status;
  final List<PermissionType> requested = [];

  @override
  Future<PermissionStatus> getPermissionStatus() async => _status;

  @override
  Future<void> requestPermission(PermissionType type) async {
    requested.add(type);
  }

  @override
  Future<void> openOemBatterySettings() async {}
}

void main() {
  testWidgets('Onboarding renders privacy promise and permission wizard', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: false,
        overlay: false,
        notifications: false,
        batteryOptimization: false,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Control Your Scroll,\nNot Algorithms'), findsOneWidget);
    expect(find.text('Accessibility & Privacy Promise'), findsOneWidget);
    expect(find.text('Usage Access'), findsOneWidget);
    expect(find.text('Granted'), findsOneWidget);
    await tester.ensureVisible(find.text('Accessibility Service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accessibility Service'));
    await tester.pump();
    expect(fakeApi.requested, contains(PermissionType.accessibility));

    await tester.ensureVisible(find.text('1 of 6 permissions enabled'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 permissions enabled'), findsOneWidget);
  });

  test('PermissionStatusX.coreGranted requires all 5 core permissions', () {
    final partial = PermissionStatus(
      usageAccess: true,
      accessibility: true,
      overlay: true,
      notifications: true,
      batteryOptimization: false,
      deviceAdmin: true,
    );
    expect(partial.coreGranted, isFalse);
    expect(partial.grantedCount, 5);

    final complete = PermissionStatus(
      usageAccess: true,
      accessibility: true,
      overlay: true,
      notifications: true,
      batteryOptimization: true,
      deviceAdmin: false,
    );
    expect(complete.coreGranted, isTrue);
    expect(complete.grantedCount, 5);
  });

  testWidgets('Theme toggle switches between dark and light', (tester) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: false,
        accessibility: false,
        overlay: false,
        notifications: false,
        batteryOptimization: false,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
