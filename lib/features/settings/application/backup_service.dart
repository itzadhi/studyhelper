import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';

/// Pure local JSON backup/export and import (zero cloud / zero network).
class BackupService {
  static Future<String> exportToJson({
    required StudyHelperHostApi api,
    required ThemeMode themeMode,
    required String localeCode,
    String? dailyGoal,
  }) async {
    final monitored = await api.getMonitoredPackages();
    final antiDoom = await api.getAntiDoomConfig();
    final overnight = await api.getOvernightConfig();

    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'themeMode': themeMode.name,
      'locale': localeCode,
      'dailyGoal': dailyGoal,
      'monitoredPackages': monitored,
      'antiDoom': {
        'enabled': antiDoom.enabled,
        'usageMinutes': antiDoom.usageMinutes,
        'blockMinutes': antiDoom.blockMinutes,
        'reelLimitEnabled': antiDoom.reelLimitEnabled,
        'maxReels': antiDoom.maxReels,
      },
      'overnight': {
        'enabled': overnight.enabled,
        'startHour': overnight.startHour,
        'startMinute': overnight.startMinute,
        'endHour': overnight.endHour,
        'endMinute': overnight.endMinute,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static Future<String?> trySaveToDownloads(String jsonContent) async {
    try {
      final dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) return null;
      final file = File('${dir.path}/studyhelper_backup.json');
      await file.writeAsString(jsonContent);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  static Future<void> importFromJson({
    required String jsonContent,
    required StudyHelperHostApi api,
  }) async {
    final map = jsonDecode(jsonContent) as Map<String, dynamic>;
    final packages = (map['monitoredPackages'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    await api.setMonitoredPackages(packages);

    final antiDoom = map['antiDoom'] as Map<String, dynamic>?;
    if (antiDoom != null) {
      await api.setAntiDoomConfig(
        antiDoom['enabled'] == true,
        (antiDoom['usageMinutes'] as num?)?.toInt() ?? 5,
        (antiDoom['blockMinutes'] as num?)?.toInt() ?? 5,
        antiDoom['reelLimitEnabled'] == true,
        (antiDoom['maxReels'] as num?)?.toInt() ?? 10,
      );
    }

    final overnight = map['overnight'] as Map<String, dynamic>?;
    if (overnight != null) {
      await api.setOvernightConfig(
        overnight['enabled'] == true,
        (overnight['startHour'] as num?)?.toInt() ?? 22,
        (overnight['startMinute'] as num?)?.toInt() ?? 0,
        (overnight['endHour'] as num?)?.toInt() ?? 7,
        (overnight['endMinute'] as num?)?.toInt() ?? 0,
      );
    }
  }
}
