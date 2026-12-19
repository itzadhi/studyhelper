import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

Future<int?> showCustomMinutesDialog({
  required BuildContext context,
  required String title,
  required int initialMinutes,
  int minMinutes = 1,
  int maxMinutes = 1440,
}) async {
  final hoursCtrl = TextEditingController(
    text: (initialMinutes ~/ 60).toString(),
  );
  final minsCtrl = TextEditingController(
    text: (initialMinutes % 60).toString(),
  );

  try {
    return await showDialog<int>(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          title: Text(title),
          content: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: hoursCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Hours',
                    suffixText: 'hr',
                    filled: true,
                    fillColor: colors.bgSurfaceAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.tile),
                      borderSide: BorderSide(
                        color: colors.borderSubtle,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: minsCtrl,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Minutes',
                    suffixText: 'min',
                    filled: true,
                    fillColor: colors.bgSurfaceAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.tile),
                      borderSide: BorderSide(
                        color: colors.borderSubtle,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            FilledButton(
              onPressed: () {
                final h = int.tryParse(hoursCtrl.text.trim()) ?? 0;
                final m = int.tryParse(minsCtrl.text.trim()) ?? 0;
                final total = (h * 60) + m;
                if (total <= 0) {
                  Navigator.of(ctx).pop(minMinutes);
                  return;
                }
                Navigator.of(ctx).pop(total.clamp(minMinutes, maxMinutes));
              },
              style: FilledButton.styleFrom(
                backgroundColor: colors.accentCobalt,
                foregroundColor: colors.onAccent,
              ),
              child: const Text('Set'),
            ),
          ],
        );
      },
    );
  } finally {
    hoursCtrl.dispose();
    minsCtrl.dispose();
  }
}

String formatMinutesLabel(int totalMinutes) {
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '$h hr';
  return '${h}h ${m}m';
}
