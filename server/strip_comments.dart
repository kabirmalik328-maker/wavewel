import 'dart:io';

void main() async {
  final root = Directory('lib/features');
  if (!await root.exists()) {
    print('Directory lib/features not found');
    return;
  }
  await for (final entity in root.list(recursive: true, followLinks: false)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      try {
        var txt = await entity.readAsString();
        // remove block comments
        txt = txt.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
        // remove full-line single-line comments
        txt = txt.replaceAll(RegExp(r'^\s*//.*\n?', multiLine: true), '');
        // normalize trailing spaces
        txt = txt.split('\n').map((l) => l.replaceAll(RegExp(r'\s+\$'), '')).join('\n');
        await entity.writeAsString(txt);
        print('Stripped: ${entity.path}');
      } catch (e) {
        print('Failed ${entity.path}: $e');
      }
    }
  }
  print('Done');
}
