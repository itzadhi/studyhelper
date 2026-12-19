import 'package:flutter_test/flutter_test.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/stats/presentation/widgets/focus_score_card.dart';

UsageStatsSnapshot _snapshot({
  required bool hasUsageAccess,
  int todayTotalSeconds = 3600,
  List<DailyUsagePoint> weeklyPoints = const [],
  List<AppUsageSummary> appUsages = const [],
}) {
  return UsageStatsSnapshot(
    hasUsageAccess: hasUsageAccess,
    todayTotalSeconds: todayTotalSeconds,
    todayHourlyMinutes: List<int>.filled(24, 0),
    weeklyPoints: weeklyPoints,
    appUsages: appUsages,
    todaySessions: const [],
  );
}

void main() {
  group('FocusScoreSummary.compute', () {
    test('excludes today and includes zero-minute prior days in 7-day avg', () {
      final snapshot = _snapshot(
        hasUsageAccess: true,
        todayTotalSeconds: 3000,
        weeklyPoints: [
          DailyUsagePoint(dayLabel: 'Thu', totalMinutes: 120),
          DailyUsagePoint(dayLabel: 'Fri', totalMinutes: 0),
          DailyUsagePoint(dayLabel: 'Sat', totalMinutes: 60),
          DailyUsagePoint(dayLabel: 'Sun', totalMinutes: 0),
          DailyUsagePoint(dayLabel: 'Mon', totalMinutes: 90),
          DailyUsagePoint(dayLabel: 'Tue', totalMinutes: 30),
          DailyUsagePoint(dayLabel: 'Wed', totalMinutes: 999), // Today
        ],
        appUsages: [
          AppUsageSummary(
            packageName: 'com.example.social',
            appName: 'Social',
            totalSeconds: 1800,
            isMonitored: true,
          ),
        ],
      );

      final summary = FocusScoreSummary.compute(
        snapshot: snapshot,
        overnight: null,
        focus: null,
        antiDoom: null,
      );

      // (120 + 0 + 60 + 0 + 90 + 30) / 6 = 300 / 6 = 50
      expect(summary.sevenDayAvgMinutes, 50);
      expect(summary.todayMinutes, 50);
      expect(summary.distractingMinutes, 30);
    });

    test('returns null sevenDayAvgMinutes when only today exists', () {
      final snapshot = _snapshot(
        hasUsageAccess: true,
        weeklyPoints: [DailyUsagePoint(dayLabel: 'Wed', totalMinutes: 45)],
      );

      final summary = FocusScoreSummary.compute(
        snapshot: snapshot,
        overnight: null,
        focus: null,
        antiDoom: null,
      );

      expect(summary.sevenDayAvgMinutes, isNull);
    });

    test('returns 0 scores and null average when hasUsageAccess is false', () {
      final snapshot = _snapshot(
        hasUsageAccess: false,
        todayTotalSeconds: 7200,
        weeklyPoints: [
          DailyUsagePoint(dayLabel: 'Mon', totalMinutes: 120),
          DailyUsagePoint(dayLabel: 'Tue', totalMinutes: 60),
        ],
        appUsages: [
          AppUsageSummary(
            packageName: 'com.example.social',
            appName: 'Social',
            totalSeconds: 3600,
            isMonitored: true,
          ),
        ],
      );

      final summary = FocusScoreSummary.compute(
        snapshot: snapshot,
        overnight: OvernightConfig(
          enabled: true,
          startHour: 22,
          startMinute: 0,
          endHour: 7,
          endMinute: 0,
          nightStreak: 5,
          isCurrentlyBlocking: true,
        ),
        focus: FocusSessionState(
          active: true,
          durationMinutes: 25,
          remainingSeconds: 600,
          locked: true,
        ),
        antiDoom: AntiDoomConfig(
          enabled: true,
          usageMinutes: 5,
          blockMinutes: 5,
          cooldownRemainingSeconds: 0,
          reelLimitEnabled: false,
          maxReels: 10,
          currentReelCount: 0,
        ),
      );

      expect(summary.overallScore, 0);
      expect(summary.overnightScore, 0);
      expect(summary.focusScore, 0);
      expect(summary.detoxScore, 0);
      expect(summary.todayMinutes, 0);
      expect(summary.distractingMinutes, 0);
      expect(summary.sevenDayAvgMinutes, isNull);
    });
  });
}
