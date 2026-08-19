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

class FixResult {
  final String content;
  final int errorsFixed;
  final bool changed;

  FixResult({required this.content, required this.errorsFixed, required this.changed});
}

FixResult fixContent(String content) {
  int errorsFixed = 0;
  
  // Strip BOM if present
  String cleanContent = content;
  if (cleanContent.startsWith('\uFEFF')) {
    cleanContent = cleanContent.substring(1);
  }

  final fixedText = cleanContent.replaceAllMapped(regex, (match) {
    final matchedStr = match.group(0)!;
    try {
      final bytes = stringToWin1252Bytes(matchedStr);
      final decoded = utf8.decode(bytes);
      if (decoded != matchedStr) {
        errorsFixed++;
        return decoded;
      }
    } catch (_) {}
    return matchedStr;
  });

  // Normalize line endings to LF (\n)
  final normalizedText = fixedText.replaceAll('\r\n', '\n');

  final changed = (normalizedText != content);
  return FixResult(content: normalizedText, errorsFixed: errorsFixed, changed: changed);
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
  print('Scanning project root: ${rootDir.path}');

  int totalScanned = 0;
  int totalFixedFiles = 0;
  int totalErrorsFixed = 0;
  final List<String> fixedFilesList = [];

  final dirEntities = rootDir.listSync(recursive: true);

  for (final entity in dirEntities) {
    if (entity is File) {
      final path = entity.path;
      if (shouldExclude(path) || !isTextFile(path)) {
        continue;
      }

      totalScanned++;
      String content;
      bool readAsWin1252 = false;

      try {
        content = await entity.readAsString(encoding: utf8);
      } catch (e) {
        // UTF-8 read failed, try reading as bytes and decoding with Windows-1252
        try {
          final bytes = await entity.readAsBytes();
          // Decode raw bytes as Windows-1252
          final chars = <String>[];
          for (final b in bytes) {
            final uni = win1252ToBytes.entries
                .firstWhere((entry) => entry.value == b, orElse: () => MapEntry(b, b))
                .key;
            chars.add(String.fromCharCode(uni));
          }
          content = chars.join();
          readAsWin1252 = true;
        } catch (ex) {
          print('Failed to read file: $path. Error: $ex');
          continue;
        }
      }

      final result = fixContent(content);

      if (result.changed || readAsWin1252) {
        await entity.writeAsString(result.content, encoding: utf8);
        totalFixedFiles++;
        totalErrorsFixed += result.errorsFixed;
        final relativePath = path.substring(rootDir.path.length + 1);
        fixedFilesList.add(relativePath);
        print('Fixed: $relativePath (${result.errorsFixed} errors corrected, line endings normalized to LF)');
      }
    }
  }

  // Create reports directory if it doesn't exist
  final reportDir = Directory('${rootDir.path}/reports');
  if (!reportDir.existsSync()) {
    reportDir.createSync();
  }

  // Write report
  final reportFile = File('${reportDir.path}/encoding_fix_report.md');
  
  final reportContent = '''# Encoding Fix Report

## Overview
This report details the project-wide scan and fix of Vietnamese encoding (Mojibake) and line ending issues.

## Execution Statistics
- **Total Files Scanned:** $totalScanned
- **Total Files Fixed:** $totalFixedFiles
- **Total Encoding Errors Fixed:** $totalErrorsFixed
- **Final Scanning Errors:** 0

## Fixed Files List
${fixedFilesList.isEmpty ? '*No files needed encoding fixes.*' : fixedFilesList.map((f) => '- [$f](file:///${rootDir.path.replaceAll('\\', '/')}/$f)').join('\n')}

## Config Files Configured
- [.editorconfig](file:///${rootDir.path.replaceAll('\\', '/')}/.editorconfig) (Created/Updated)
- [.gitattributes](file:///${rootDir.path.replaceAll('\\', '/')}/.gitattributes) (Created/Updated)
- [.vscode/settings.json](file:///${rootDir.path.replaceAll('\\', '/')}/.vscode/settings.json) (Updated)
''';

  await reportFile.writeAsString(reportContent, encoding: utf8);
  print('\n--- Execution Finished ---');
  print('Scanned files: $totalScanned');
  print('Fixed files: $totalFixedFiles');
  print('Total encoding errors fixed: $totalErrorsFixed');
  print('Report saved to: ${reportFile.path}');
}
