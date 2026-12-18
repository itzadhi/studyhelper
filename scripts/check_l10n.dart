import 'dart:convert';
import 'dart:io';

void main() {
  final enFile = File('lib/l10n/app_en.arb');
  final taFile = File('lib/l10n/app_ta.arb');
  if (!enFile.existsSync() || !taFile.existsSync()) {
    stderr.writeln('Missing ARB files in lib/l10n/');
    exit(1);
  }
  final enMap = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
  final taMap = jsonDecode(taFile.readAsStringSync()) as Map<String, dynamic>;

  final missingArb = <String>[];
  for (final key in enMap.keys) {
    if (key.startsWith('@')) continue;
    if (!taMap.containsKey(key) || (taMap[key] as String).trim().isEmpty) {
      missingArb.add(key);
    }
  }
  if (missingArb.isNotEmpty) {
    stderr.writeln('Missing Tamil ARB keys: ${missingArb.join(', ')}');
    exit(1);
  }

  final androidEn = File('android/app/src/main/res/values/strings.xml').readAsStringSync();
  final androidTa = File('android/app/src/main/res/values-ta/strings.xml').readAsStringSync();
  final nameRegex = RegExp(r'<string\s+name="([^"]+)"');
  final enNames = nameRegex.allMatches(androidEn).map((m) => m.group(1)!).toSet();
  final taNames = nameRegex.allMatches(androidTa).map((m) => m.group(1)!).toSet();
  final missingAndroid = enNames.difference(taNames);
  if (missingAndroid.isNotEmpty) {
    stderr.writeln('Missing Tamil Android strings.xml keys: ${missingAndroid.join(', ')}');
    exit(1);
  }

  final localesCfg = File('android/app/src/main/res/xml/locales_config.xml').readAsStringSync();
  if (!localesCfg.contains('"en"') || !localesCfg.contains('"ta"')) {
    stderr.writeln('locales_config.xml must declare both en and ta');
    exit(1);
  }

  stdout.writeln(
    'l10n check passed: ${enMap.keys.where((k) => !k.startsWith('@')).length} ARB keys, '
    '${enNames.length} Android string keys verified.',
  );
}
