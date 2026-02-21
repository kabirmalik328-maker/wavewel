import 'dart:io';
import 'dart:convert';

final skipPatterns = [
  RegExp(r"assets/"),
  RegExp(r"\.png|\.svg|\.jpg|\.jpeg|\.gif"),
  RegExp(r"http(s)?://"),
  RegExp(r"\\n|\\t|\\r"),
  RegExp(r"package:"),
  RegExp(r"/"),
  RegExp(r"\.dart$")
];

bool looksLikeUIString(String s) {
  if (s.trim().isEmpty) return false;
  if (s.length == 1) return RegExp(r"[A-Za-z]").hasMatch(s);
  if (!RegExp(r"[A-Za-z]").hasMatch(s)) return false;
  for (final p in skipPatterns) {
    if (p.hasMatch(s)) return false;
  }
  // prefer strings with spaces or punctuation (likely UI text)
  if (s.contains(' ') || s.contains('.') || s.contains(',')) return true;
  // also include short words >2 chars
  return s.length > 2;
}

String proposeKey(String s, Map<String, int> counts) {
  var key = s.toLowerCase();
  key = key.replaceAll(RegExp(r"[^a-z0-9]+"), '_');
  key = key.replaceAll(RegExp(r"_{2,}"), '_');
  key = key.trim();
  if (key.startsWith('_')) key = key.substring(1);
  if (key.endsWith('_')) key = key.substring(0, key.length - 1);
  if (key.isEmpty) key = 'text';
  if (key.length > 40) key = key.substring(0, 40);
  var base = key;
  var idx = counts[base] ?? 0;
  if (idx > 0) key = '${base}_$idx';
  counts[base] = idx + 1;
  return key;
}

void main() async {
  final root = Directory('lib');
  if (!await root.exists()) {
    print('lib/ not found');
    exit(1);
  }
  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  final occurrences = <String, List<Map<String, dynamic>>>{};
  final counts = <String, int>{};

  final dqRegex = RegExp(r'"([^"\\]{1,200})"');
  final sqRegex = RegExp(r"'([^'\\]{1,200})'");

  for (final f in files) {
    final lines = await f.readAsLines();
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      for (final m in dqRegex.allMatches(line)) {
        final raw = m.group(1) ?? '';
        if (!looksLikeUIString(raw)) continue;
        occurrences.putIfAbsent(raw, () => []).add({
          'file': f.path.replaceAll('\\', '/'),
          'line': i + 1,
          'snippet': line.trim(),
        });
      }
      for (final m in sqRegex.allMatches(line)) {
        final raw = m.group(1) ?? '';
        if (!looksLikeUIString(raw)) continue;
        occurrences.putIfAbsent(raw, () => []).add({
          'file': f.path.replaceAll('\\', '/'),
          'line': i + 1,
          'snippet': line.trim(),
        });
      }
    }
  }

  final mapKeys = <String, String>{};
  occurrences.forEach((text, occs) {
    final key = proposeKey(text, counts);
    mapKeys[text] = key;
  });

  final report = {
    'generated_at': DateTime.now().toIso8601String(),
    'entries': occurrences.entries.map((e) {
      return {
        'text': e.key,
        'key': mapKeys[e.key],
        'occurrences': e.value,
      };
    }).toList()
  };

  final jsonOut = File('tool/strings_report.json');
  await jsonOut.writeAsString(JsonEncoder.withIndent('  ').convert(report));

  // Also write a markdown for easier review
  final md = StringBuffer();
  md.writeln('# Extracted strings report');
  md.writeln('Generated: ${DateTime.now()}');
  md.writeln('');
  for (final e in report['entries'] as List) {
    md.writeln('## ${e['key']}');
    md.writeln('**Text:** ${e['text']}');
    md.writeln('**Occurrences:**');
    for (final o in e['occurrences'] as List) {
      md.writeln('- ${o['file']} (line ${o['line']}): `${o['snippet']}`');
    }
    md.writeln('');
  }

  final mdFile = File('tool/strings_report.md');
  await mdFile.writeAsString(md.toString());

  print('Report written to tool/strings_report.json and tool/strings_report.md');
}
