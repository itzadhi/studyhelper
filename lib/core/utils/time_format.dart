import 'package:material_ui/material_ui.dart';

/// Formats [minuteOfDay] (0..1439) in strict 12-hour `h:mm AM/PM` format.
String formatTime12h(int minuteOfDay) {
  final clamped = ((minuteOfDay % 1440) + 1440) % 1440;
  final h24 = clamped ~/ 60;
  final min = (clamped % 60).toString().padLeft(2, '0');
  final period = h24 >= 12 ? 'PM' : 'AM';
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  return '$h12:$min $period';
}

/// Formats a [TimeOfDay] in strict 12-hour `h:mm AM/PM` format.
String formatTimeOfDay12h(TimeOfDay time) =>
    formatTime12h(time.hour * 60 + time.minute);

/// Formats a [DateTime] in strict 12-hour `h:mm AM/PM` format.
String formatDateTime12h(DateTime dt) =>
    formatTime12h(dt.hour * 60 + dt.minute);

/// Opens [showTimePicker] forced to 12-hour AM/PM mode regardless of OS 24h setting.
Future<TimeOfDay?> showTimePicker12h({
  required BuildContext context,
  required TimeOfDay initialTime,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (ctx, child) {
      return MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      );
    },
  );
}
