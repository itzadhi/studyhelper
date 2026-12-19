import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/database/app_database.dart';

/// Shared local Drift SQLite database for daily goals, study reflections,
/// and offline detox score history.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
