import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.iconBytes,
    this.size = 40,
    this.label,
  });

  final Uint8List? iconBytes;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.bgSurfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(color: colors.borderSubtle, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: iconBytes != null && iconBytes!.isNotEmpty
            ? Image.memory(
                iconBytes!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              )
            : Icon(
                Icons.apps_rounded,
                size: size * 0.52,
                color: colors.textSecondary,
              ),
      ),
    );
  }
}
