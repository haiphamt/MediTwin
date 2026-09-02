import 'dart:io';
import 'dart:convert';

// Map Windows-1252 special unicode characters back to their raw byte values
final Map<int, int> win1252ToBytes = {
  0x20AC: 0x80, // €
  0x201A: 0x82, // ‚
  0x0192: 0x83, // ƒ
  0x201E: 0x84, // „
  0x2026: 0x85, // …
  0x2020: 0x86, // †
  0x2021: 0x87, // ‡
  0x02C6: 0x88, // ˆ
  0x2030: 0x89, // ‰
  0x0160: 0x8A, // Š
  0x2039: 0x8B, // ‹
  0x0152: 0x8C, // Œ
  0x017D: 0x8E, // Ž
  0x2018: 0x91, // ‘
  0x2019: 0x92, // ’
  0x201C: 0x93, // “
  0x201D: 0x94, // ”
  0x2022: 0x95, // •
  0x2013: 0x96, // –
  0x2014: 0x97, // —
  0x02DC: 0x98, // ˜
  0x2122: 0x99, // ™
  0x0161: 0x9A, // š
  0x203A: 0x9B, // ›
  0x0153: 0x9C, // œ
  0x017E: 0x9E, // ž
  0x0178: 0x9F, // Ÿ
};

// Regex matches any sequence of Latin-1 supplement characters or Windows-1252 special characters
final regex = RegExp(
  r'(?:[\u0080-\u00FF]|\u20AC|\u201A|\u0192|\u201E|\u2026|\u2020|\u2021|\u02C6|\u2030|\u0160|\u2039|\u0152|\u017D|\u2018|\u2019|\u201C|\u201D|\u2022|\u2013|\u2014|\u02DC|\u2122|\u0161|\u203A|\u0153|\u017E|\u0178)+'
);

List<int> stringToWin1252Bytes(String str) {
  final bytes = <int>[];
  for (int i = 0; i < str.length; i++) {
    final code = str.codeUnitAt(i);
    if (win1252ToBytes.containsKey(code)) {
      bytes.add(win1252ToBytes[code]!);
    } else if (code <= 0xFF) {
      bytes.add(code);
    } else {
      throw FormatException('Character outside Windows-1252 range: $str');
    }
  }
  return bytes;
}

bool hasMojibake(String content) {
  bool found = false;
  content.replaceAllMapped(regex, (match) {
    final matchedStr = match.group(0)!;
    try {
      final bytes = stringToWin1252Bytes(matchedStr);
      final decoded = utf8.decode(bytes);
      if (decoded != matchedStr) {
        found = true;
      }
    } catch (_) {}
    return matchedStr;
  });
  return found;
}

bool isTextFile(String path) {
  final ext = path.split('.').last.toLowerCase();
  final textExtensions = {
    'dart', 'arb', 'json', 'yaml', 'yml', 'md', 'txt', 'html', 'js', 'ts', 'css',
    'editorconfig', 'gitattributes', 'gitignore'
  };
  return textExtensions.contains(ext);
}

bool shouldExclude(String path) {
  final parts = path.split(Platform.pathSeparator);
  final excludeDirs = {
    '.git', '.dart_tool', '.idea', 'build', 'android', 'ios',
    'windows', 'macos', 'linux', 'web', 'node_modules', 'docs', 'reports', 'scripts'
  };
  for (final part in parts) {
    if (excludeDirs.contains(part)) {
      return true;
    }
  }
  return false;
}

void main() async {
  final rootDir = Directory.current;
  print('Running Encoding Check in: ${rootDir.path}');

  int totalFiles = 0;
  int errorsFound = 0;
  final List<String> errorFiles = [];

  final dirEntities = rootDir.listSync(recursive: true);

  for (final entity in dirEntities) {
    if (entity is File) {
      final path = entity.path;
      if (shouldExclude(path) || !isTextFile(path)) {
        continue;
      }

      totalFiles++;
      String content;
      bool isUtf8 = true;

      try {
        content = await entity.readAsString(encoding: utf8);
        
        // Check for Byte Order Mark (BOM)
        if (content.startsWith('\uFEFF')) {
          isUtf8 = false;
        }
      } catch (e) {
        isUtf8 = false;
        content = '';
      }

      final relativePath = path.substring(rootDir.path.length + 1);

      if (!isUtf8) {
        errorsFound++;
        errorFiles.add('$relativePath (Error: File is not valid UTF-8 encoding or contains BOM)');
        print('FAILED: $relativePath - Not valid UTF-8/Contains BOM');
        continue;
      }

      if (hasMojibake(content)) {
        errorsFound++;
        errorFiles.add('$relativePath (Error: Contains Mojibake encoding characters)');
        print('FAILED: $relativePath - Contains Mojibake');
        continue;
      }
    }
  }

  print('\n--- Scan Completed ---');
  print('Scanned files: $totalFiles');
  print('Files with issues: $errorsFound');

  if (errorsFound > 0) {
    print('\nFiles with issues list:');
    for (final err in errorFiles) {
      print('- $err');
    }
    print('\n[ERROR] Encoding check failed. Please run "dart run scripts/fix_encoding.dart" to fix all errors.');
    exit(1);
  } else {
    print('\n[SUCCESS] All files are properly encoded in UTF-8 and clean.');
    exit(0);
  }
}
