import 'dart:io';

void main() async {
  final appStringsFile = File('lib/core/utils/app_strings.dart');
  if (!await appStringsFile.exists()) {
    print('app_strings.dart not found');
    return;
  }
  final appContent = await appStringsFile.readAsString();
  final regex = RegExp(r"static const String\s+(\w+)\s*=\s*'([^']*)'\s*;",
      multiLine: true);
  final matches = regex.allMatches(appContent).toList();
  final map = <String, String>{};
  for (final m in matches) {
    final key = m.group(1)!;
    final val = m.group(2)!;
    if (val.trim().isEmpty) continue;
    map[key] = val;
  }
  print('Found ${map.length} app string keys');

  final root = Directory('lib');
  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  for (final f in files) {
    var content = await f.readAsString();
    var original = content;
    var modified = content;
    var changed = false;
    for (final entry in map.entries) {
      final key = entry.key;
      final val = entry.value;
      // find single- or double-quoted occurrences of the value (case-insensitive)
      final dq = '"' + val + '"';
      final sq = "'" + val + "'";
      // case-insensitive: use regex
      final dqRe = RegExp('"' + RegExp.escape(val) + '"', caseSensitive: false);
      final sqRe = RegExp("'" + RegExp.escape(val) + "'", caseSensitive: false);
      modified = modified.replaceAllMapped(dqRe, (m) {
        // avoid replacing if already AppStrings used on same line
        final line = _getLineForIndex(modified, m.start);
        if (line.contains('AppStrings.') || line.contains('.tr(')) return m.group(0)!;
        changed = true;
        return 'AppStrings.$key.tr()';
      });
      modified = modified.replaceAllMapped(sqRe, (m) {
        final line = _getLineForIndex(modified, m.start);
        if (line.contains('AppStrings.') || line.contains('.tr(')) return m.group(0)!;
        changed = true;
        return 'AppStrings.$key.tr()';
      });
    }
    if (changed && modified != original) {
      // add package import if not present
      if (!modified.contains("app_strings.dart") && !modified.contains("AppStrings")) {
        // shouldn't happen
      }
      if (modified.contains('AppStrings.') && !original.contains("app_strings.dart")) {
        // add package import after other imports
        final importLine = "import 'package:afiawellness/core/utils/app_strings.dart';\n";
        final insertAt = _findImportInsertPosition(modified);
        modified = modified.substring(0, insertAt) + importLine + modified.substring(insertAt);
      }
      final bak = File(f.path + '.appstrings.bak');
      if (!await bak.exists()) await bak.writeAsString(original);
      await f.writeAsString(modified);
      print('Patched ${f.path}');
    }
  }
  print('Done');
}

String _getLineForIndex(String s, int idx) {
  final start = s.lastIndexOf('\n', idx);
  final end = s.indexOf('\n', idx);
  final a = start == -1 ? 0 : start + 1;
  final b = end == -1 ? s.length : end;
  return s.substring(a, b);
}

int _findImportInsertPosition(String content) {
  // after the last import statement; fallback to start
  final lastImport = content.lastIndexOf('\nimport ');
  if (lastImport == -1) return 0;
  final end = content.indexOf('\n', lastImport + 1);
  return end == -1 ? content.length : end + 1;
}
