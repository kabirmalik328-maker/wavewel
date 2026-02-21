import 'dart:io';

bool _isQuoteEscaped(String s, int idx) {
  if (idx <= 0) return false;
  int backslashes = 0;
  for (int i = idx - 1; i >= 0; i--) {
    if (s.codeUnitAt(i) == 92) backslashes++; // '\'
    else break;
  }
  return backslashes % 2 == 1;
}

bool _insideStringBefore(String line, int index) {
  int dq = 0, sq = 0;
  for (int i = 0; i < index && i < line.length; i++) {
    final c = line[i];
    if (c == '"' && !_isQuoteEscaped(line, i)) dq++;
    if (c == '\'' && !_isQuoteEscaped(line, i)) sq++;
  }
  return (dq % 2 == 1) || (sq % 2 == 1);
}

String stripCommentsFromContent(String content) {
  final lines = content.split(RegExp(r"\r?\n"));
  final out = <String>[];
  bool inBlock = false;

  for (var raw in lines) {
    var line = raw;
    if (!inBlock) {
      int idx = line.indexOf('/*');
      while (idx != -1 && _insideStringBefore(line, idx)) {
        idx = line.indexOf('/*', idx + 2);
      }
      if (idx != -1) {
        // start of block comment
        int endIdx = line.indexOf('*/', idx + 2);
        if (endIdx != -1) {
          // block ends on same line
          line = line.substring(0, idx) + line.substring(endIdx + 2);
          // continue to check for more /* ... */ on same line
          // loop
          continue;
        } else {
          // remove from idx to end and enter block
          line = line.substring(0, idx);
          inBlock = true;
        }
      }

      // remove // comments (naive but checks for strings)
      int sl = line.indexOf('//');
      while (sl != -1 && _insideStringBefore(line, sl)) {
        sl = line.indexOf('//', sl + 2);
      }
      if (sl != -1) {
        line = line.substring(0, sl);
      }

      // remove leading doc comments (///)
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('///') || trimmed.startsWith('//')) {
        // skip entire line
        line = '';
      }

      out.add(line);
    } else {
      // currently inside block comment
      int endIdx = line.indexOf('*/');
      while (endIdx != -1 && _insideStringBefore(line, endIdx)) {
        endIdx = line.indexOf('*/', endIdx + 2);
      }
      if (endIdx != -1) {
        // leave remainder after */
        final remainder = line.substring(endIdx + 2);
        inBlock = false;
        // process remainder for potential // or /* on same line
        var remainderProcessed = remainder;
        int idx2 = remainderProcessed.indexOf('/*');
        while (idx2 != -1 && _insideStringBefore(remainderProcessed, idx2)) {
          idx2 = remainderProcessed.indexOf('/*', idx2 + 2);
        }
        if (idx2 != -1) {
          remainderProcessed = remainderProcessed.substring(0, idx2);
          inBlock = true;
        }
        int sl2 = remainderProcessed.indexOf('//');
        while (sl2 != -1 && _insideStringBefore(remainderProcessed, sl2)) {
          sl2 = remainderProcessed.indexOf('//', sl2 + 2);
        }
        if (sl2 != -1) remainderProcessed = remainderProcessed.substring(0, sl2);
        final trimmed = remainderProcessed.trimLeft();
        if (trimmed.startsWith('///') || trimmed.startsWith('//')) {
          remainderProcessed = '';
        }
        out.add(remainderProcessed);
      } else {
        // skip line entirely
        out.add('');
      }
    }
  }

  return out.join('\n');
}

void main() async {
  final root = Directory('lib');
  if (!await root.exists()) {
    print('No lib/ directory found. Aborting.');
    exit(1);
  }

  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  for (final f in files) {
    try {
      final orig = await f.readAsString();
      final stripped = stripCommentsFromContent(orig);
      if (stripped != orig) {
        // backup original
        final bak = File('${f.path}.bak');
        if (!await bak.exists()) await bak.writeAsString(orig);
        await f.writeAsString(stripped);
        print('Stripped comments: ${f.path}');
      }
    } catch (e) {
      print('Error processing ${f.path}: $e');
    }
  }

  print('Done. Backups stored as *.bak next to modified files.');
}
