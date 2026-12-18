import 'dart:convert';

enum ChangelogCategory {
  added,
  changed,
  fixed,
  security,
  performance,
  removed,
  deprecated,
  docs,
}

class ChangelogItem {
  const ChangelogItem({
    required this.text,
    this.textTa,
    this.scope,
    this.refs = const [],
  });

  final String text;
  final String? textTa;
  final String? scope;
  final List<String> refs;

  String localizedText(String langCode) =>
      (langCode == 'ta' && textTa != null && textTa!.isNotEmpty)
      ? textTa!
      : text;
}

class ChangelogSection {
  const ChangelogSection({required this.category, required this.items});

  final ChangelogCategory category;
  final List<ChangelogItem> items;
}

class ChangelogRelease {
  const ChangelogRelease({
    required this.version,
    required this.versionCode,
    required this.date,
    this.title,
    this.titleTa,
    this.highlights = const [],
    this.highlightsTa = const [],
    required this.sections,
    this.compareUrl,
    this.releaseUrl,
  });

  final String version;
  final int versionCode;
  final String date;
  final String? title;
  final String? titleTa;
  final List<String> highlights;
  final List<String> highlightsTa;
  final List<ChangelogSection> sections;
  final String? compareUrl;
  final String? releaseUrl;

  String? localizedTitle(String langCode) =>
      (langCode == 'ta' && titleTa != null && titleTa!.isNotEmpty)
      ? titleTa
      : title;

  List<String> localizedHighlights(String langCode) =>
      (langCode == 'ta' && highlightsTa.isNotEmpty) ? highlightsTa : highlights;
}

class ChangelogParser {
  static const int maxJsonBytes = 64 * 1024;

  static int compareSemver(String a, String b) {
    final pa = _parseVer(a);
    final pb = _parseVer(b);
    for (var i = 0; i < 3; i++) {
      if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
    }
    return 0;
  }

  static List<int> _parseVer(String v) {
    final clean = v.trim().replaceFirst(RegExp(r'^v'), '').split('-').first;
    final parts = clean.split('.');
    return List<int>.generate(
      3,
      (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
    );
  }

  static List<ChangelogRelease> parse(String rawJson) {
    if (rawJson.length > maxJsonBytes) {
      throw const FormatException('changelog.json exceeds 64 KB cap');
    }
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return const [];
    final rawList = decoded['releases'];
    if (rawList is! List) return const [];

    final out = <ChangelogRelease>[];
    for (final entry in rawList) {
      if (entry is! Map<String, dynamic>) continue;
      final version = (entry['version'] as String? ?? '').trim();
      if (version.isEmpty || version.toLowerCase().contains('unreleased')) {
        continue;
      }
      final versionCode = (entry['versionCode'] as num?)?.toInt() ?? 0;
      if (versionCode <= 0) continue;
      final date = (entry['date'] as String? ?? '').trim();
      final title = (entry['title'] as String?)?.trim();
      final titleTa = (entry['titleTa'] as String?)?.trim();
      final highlights = (entry['highlights'] as List? ?? const [])
          .whereType<String>()
          .toList();
      final highlightsTa = (entry['highlightsTa'] as List? ?? const [])
          .whereType<String>()
          .toList();
      final sections = <ChangelogSection>[];
      for (final sec in (entry['sections'] as List? ?? const [])) {
        if (sec is! Map<String, dynamic>) continue;
        final catName = (sec['category'] as String? ?? '').toLowerCase();
        final cat = ChangelogCategory.values
            .where((c) => c.name == catName)
            .firstOrNull;
        if (cat == null) continue;
        final items = <ChangelogItem>[];
        for (final it in (sec['items'] as List? ?? const [])) {
          if (it is! Map<String, dynamic>) continue;
          final text = (it['text'] as String? ?? '').trim();
          if (text.isEmpty) continue;
          final textTa = (it['textTa'] as String?)?.trim();
          final scope = (it['scope'] as String?)?.trim();
          final refs = (it['refs'] as List? ?? const [])
              .whereType<String>()
              .toList();
          items.add(
            ChangelogItem(text: text, textTa: textTa, scope: scope, refs: refs),
          );
        }
        if (items.isNotEmpty) {
          sections.add(ChangelogSection(category: cat, items: items));
        }
      }
      out.add(
        ChangelogRelease(
          version: version,
          versionCode: versionCode,
          date: date,
          title: title,
          titleTa: titleTa,
          highlights: highlights,
          highlightsTa: highlightsTa,
          sections: sections,
          compareUrl: entry['compareUrl'] as String?,
          releaseUrl: entry['releaseUrl'] as String?,
        ),
      );
    }
    return out;
  }

  /// Returns releases newer than `lastSeenVersionCode` up to `currentVersionCode`.
  /// Returns empty on fresh install (`lastSeenVersionCode <= 0`) or downgrade.
  static List<ChangelogRelease> releasesSince(
    List<ChangelogRelease> all, {
    required int lastSeenVersionCode,
    required int currentVersionCode,
  }) {
    if (lastSeenVersionCode <= 0 || currentVersionCode <= lastSeenVersionCode) {
      return const [];
    }
    return all
        .where(
          (r) =>
              r.versionCode > lastSeenVersionCode &&
              r.versionCode <= currentVersionCode,
        )
        .toList();
  }
}
