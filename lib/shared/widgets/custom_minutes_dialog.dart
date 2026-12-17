import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

Future<int?> showCustomMinutesDialog({
  required BuildContext context,
  required String title,
  required int initialMinutes,
  int minMinutes = 1,
  int maxMinutes = 480,
}) async {
  final controller = TextEditingController(text: initialMinutes.toString());
  return showDialog<int>(
    context: context,
    builder: (ctx) {
      final colors = ctx.appColors;
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            suffixText: 'min',
            hintText: '$minMinutes – $maxMinutes',
            filled: true,
            fillColor: colors.bgSurfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.tile),
              borderSide: BorderSide(color: colors.borderSubtle),
            ),
          ),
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
              final parsed = int.tryParse(controller.text.trim());
              if (parsed == null) {
                Navigator.of(ctx).pop();
                return;
              }
              Navigator.of(ctx).pop(parsed.clamp(minMinutes, maxMinutes));
            },
            style: FilledButton.styleFrom(
              backgroundColor: colors.accentLavender,
              foregroundColor: colors.onAccent,
            ),
            child: const Text('Set'),
          ),
        ],
      );
    },
  );
}
