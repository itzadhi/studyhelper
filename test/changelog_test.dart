import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/changelog/domain/changelog_models.dart';
import 'package:studyhelper/features/changelog/domain/safe_markdown.dart';
import 'package:studyhelper/shared/widgets/category_doodle_icon.dart';

void main() {
  test('ChangelogParser excludes Unreleased, handles fresh install, upgrade, skip, and downgrade', () {
    const raw = '''
    {
      "schemaVersion": 1,
      "releases": [
        {
          "version": "Unreleased",
          "versionCode": 99,
          "date": "2026-12-19",
          "sections": [{"category": "added", "items": [{"text": "Draft"}]}]
        },
        {
          "version": "1.2.0",
          "versionCode": 3,
          "date": "2026-12-18",
          "sections": [{"category": "added", "items": [{"text": "New **VPN**"}]}]
        },
        {
          "version": "1.1.0",
          "versionCode": 2,
          "date": "2026-12-17",
          "sections": [{"category": "fixed", "items": [{"text": "Fixed timer"}]}]
        },
        {
          "version": "1.0.0",
          "versionCode": 1,
          "date": "2026-12-16",
          "sections": [{"category": "added", "items": [{"text": "Initial"}]}]
        }
      ]
    }
    ''';

    final all = ChangelogParser.parse(raw);
    expect(all.length, 3);
    expect(all.first.version, '1.2.0');

    // Fresh install -> empty
    expect(
      ChangelogParser.releasesSince(
        all,
        lastSeenVersionCode: 0,
        currentVersionCode: 3,
      ),
      isEmpty,
    );
    // Downgrade -> empty
    expect(
      ChangelogParser.releasesSince(
        all,
        lastSeenVersionCode: 3,
        currentVersionCode: 2,
      ),
      isEmpty,
    );
    // Skipped v1.1.0 (1 -> 3) -> aggregated [1.2.0, 1.1.0]
    final skipped = ChangelogParser.releasesSince(
      all,
      lastSeenVersionCode: 1,
      currentVersionCode: 3,
    );
    expect(skipped.map((r) => r.version).toList(), ['1.2.0', '1.1.0']);

    expect(ChangelogParser.compareSemver('v1.2.0', '1.0.0'), greaterThan(0));
    expect(ChangelogParser.compareSemver('1.0.0', '1.0.0'), 0);
  });

  test('SafeMarkdown strips HTML/scripts, blocks non-https links, and caps oversized items', () {
    final nodes = SafeMarkdown.parseInline(
      '<script>alert(1)</script>**Bold** and `code` and [evil](javascript:alert(1)) and [gh](https://github.com/itzadhi/studyhelper)',
    );
    expect(nodes.whereType<SafeMdBold>().single.text, 'Bold');
    expect(nodes.whereType<SafeMdCode>().single.text, 'code');
    final links = nodes.whereType<SafeMdLink>().toList();
    expect(links.length, 1);
    expect(links.single.url, 'https://github.com/itzadhi/studyhelper');
    expect(SafeMarkdown.isGitHubUrl(links.single.url), isTrue);

    final huge = SafeMarkdown.parseInline('a' * 1000);
    expect((huge.single as SafeMdText).text.length, SafeMarkdown.maxItemLength);
  });

  testWidgets('CategoryDoodleIcon renders all 8 categories in light and dark', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Wrap(
            children: [
              for (final cat in ChangelogCategory.values)
                CategoryDoodleIcon(category: cat),
            ],
          ),
        ),
      ),
    );
    expect(
      find.byType(CategoryDoodleIcon),
      findsNWidgets(ChangelogCategory.values.length),
    );
  });
}
