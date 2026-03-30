import 'dart:convert';
import 'dart:io';

void main() {
  final enFile = File(
    'c:/Work/design/dashboard_design/afiawellness/assets/translations/en.json',
  );
  final arFile = File(
    'c:/Work/design/dashboard_design/afiawellness/assets/translations/ar.json',
  );

  if (!enFile.existsSync() || !arFile.existsSync()) {
    print('Files not found');
    exit(1);
  }

  final en = json.decode(enFile.readAsStringSync()) as Map<String, dynamic>;
  final ar = json.decode(arFile.readAsStringSync()) as Map<String, dynamic>;

  bool updated = false;
  en.forEach((key, value) {
    if (!ar.containsKey(key)) {
      ar[key] = value;
      updated = true;
    }
  });

  if (updated) {
    arFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(ar));
    print('Updated ar.json with missing keys');
  } else {
    print('ar.json is already up to date');
  }
}
