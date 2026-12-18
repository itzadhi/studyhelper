import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/changelog/domain/safe_markdown.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

class SafeMarkdownText extends ConsumerWidget {
  const SafeMarkdownText({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final baseStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: colors.textPrimary);
    final nodes = SafeMarkdown.parseInline(text);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (final node in nodes)
            switch (node) {
              SafeMdText(:final text) => TextSpan(text: text),
              SafeMdBold(:final text) => TextSpan(
                text: text,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              SafeMdItalic(:final text) => TextSpan(
                text: text,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              SafeMdCode(:final text) => WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bgSurfaceAlt,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: colors.accentLavender,
                    ),
                  ),
                ),
              ),
              SafeMdLink(:final label, :final url) => TextSpan(
                text: label,
                style: TextStyle(
                  color: colors.accentSky,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => openSafeExternalLink(context, ref, url),
              ),
            },
        ],
      ),
    );
  }

  static Future<void> openSafeExternalLink(
    BuildContext context,
    WidgetRef ref,
    String url,
  ) async {
    if (!SafeMarkdown.isSafeHttpsUrl(url)) return;
    if (SafeMarkdown.isGitHubUrl(url)) {
      await ref.read(hostApiProvider).openExternalUrl(url);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Open external link?'),
        content: Text(url),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(hostApiProvider).openExternalUrl(url);
    }
  }
}
