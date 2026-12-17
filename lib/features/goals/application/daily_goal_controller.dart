import 'package:flutter_riverpod/flutter_riverpod.dart';

class DailyGoalState {
  const DailyGoalState({this.goalText, this.completed = false});

  final String? goalText;
  final bool completed;

  DailyGoalState copyWith({
    String? goalText,
    bool? completed,
    bool clearGoal = false,
  }) {
    return DailyGoalState(
      goalText: clearGoal ? null : (goalText ?? this.goalText),
      completed: completed ?? this.completed,
    );
  }
}

final dailyGoalProvider = NotifierProvider<DailyGoalController, DailyGoalState>(
  DailyGoalController.new,
);

class DailyGoalController extends Notifier<DailyGoalState> {
  static const List<String> presets = [
    'Study 2h uninterrupted',
    'No reels or shorts before 6 PM',
    'Finish 1 chapter today',
    'Phone away before 10:30 PM',
  ];

  @override
  DailyGoalState build() => const DailyGoalState();

  void setGoal(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    state = DailyGoalState(goalText: trimmed, completed: false);
  }

  void toggleCompleted() {
    if (state.goalText == null) return;
    state = state.copyWith(completed: !state.completed);
  }

  void clearGoal() {
    state = const DailyGoalState();
  }
}
