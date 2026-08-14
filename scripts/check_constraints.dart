import 'dart:io';

// List of forbidden packages for neumorphism and glassmorphism
const forbiddenPackages = [
  'glassmorphism',
  'flutter_neumorphic',
  'neumorphic',
  'neumorphic_ui',
];

// List of commonly hardcoded English UI strings to check for (case-insensitive)
const forbiddenEnglishUIWords = [
  'save', 'cancel', 'delete', 'edit', 'add', 'update', 'submit', 'confirm',
  'close', 'back', 'next', 'finish', 'home', 'family', 'community', 'medicine',
  'health', 'profile', 'chat', 'settings', 'search', 'notifications', 'loading',
  'empty', 'error', 'offline', 'success', 'sync'
];

bool isSnakeCase(String name) {
  // Regex to check if a name is snake_case (lowercase, digits, underscores, and dots for extension)
  final regExp = RegExp(r'^[a-z0-9_]+(\.[a-z0-9_]+)*$');
  return regExp.hasMatch(name);
}

bool shouldExclude(String path) {
  final parts = path.split(Platform.pathSeparator);
  final excludeDirs = {
    '.git', '.dart_tool', '.idea', 'build', 'android', 'ios',
    'windows', 'macos', 'linux', 'web', 'node_modules', 'docs', 'reports', 'scripts', 'test'
  };
  for (final part in parts) {
    if (excludeDirs.contains(part)) {
      return true;
    }
  }
  // Exclude generated files
  if (path.endsWith('.g.dart') || path.endsWith('.freezed.dart') || path.endsWith('.mocks.dart')) {
    return true;
  }
  return false;
}

void main() async {
  final rootDir = Directory.current;
  print('==================================================');
  print('🔍 RUNNING CONSTRAINT CHECKS IN: ${rootDir.path}');
  print('==================================================\n');

  int totalFiles = 0;
  int namingViolations = 0;
  int suffixViolations = 0;
  int gradientViolations = 0;
  int hardcodedViolations = 0;
  int libraryViolations = 0;
  int tempFileViolations = 0;
  int worktreeViolations = 0;

  final List<String> errors = [];

  // 1. Check pubspec.yaml for forbidden packages
  final pubspecFile = File('${rootDir.path}${Platform.pathSeparator}pubspec.yaml');
  if (await pubspecFile.exists()) {
    final content = await pubspecFile.readAsString();
    for (final pkg in forbiddenPackages) {
      if (content.contains(RegExp('\\b$pkg\\b'))) {
        errors.add('[ERROR] pubspec.yaml: Cấm sử dụng thư viện "$pkg" (Ràng buộc: Không sử dụng Glassmorphism hoặc Neumorphism)');
        libraryViolations++;
      }
    }
  } else {
    print('[WARNING] Không tìm thấy pubspec.yaml ở thư mục hiện tại.');
  }

  // 2. Scan lib directory
  final libDir = Directory('${rootDir.path}${Platform.pathSeparator}lib');
  if (await libDir.exists()) {
    final dirEntities = libDir.listSync(recursive: true);

    for (final entity in dirEntities) {
      final relativePath = entity.path.substring(rootDir.path.length + 1);
      
      if (shouldExclude(entity.path)) {
        continue;
      }

      // Check directory name casing
      if (entity is Directory) {
        final dirName = entity.uri.pathSegments.reversed.skip(1).first;
        if (dirName.isNotEmpty && !isSnakeCase(dirName)) {
          errors.add('[ERROR] Thư mục: "$relativePath" không tuân thủ snake_case');
          namingViolations++;
        }
        continue;
      }

      if (entity is File) {
        final fileName = entity.uri.pathSegments.last;
        if (!fileName.endsWith('.dart')) {
          continue;
        }
        totalFiles++;

        // Check file name casing
        if (!isSnakeCase(fileName)) {
          errors.add('[ERROR] Tệp tin: "$relativePath" không tuân thủ snake_case');
          namingViolations++;
        }

        final content = await entity.readAsString();

        // Check Class definitions inside the file
        // Match class declarations, including generics and inheritance
        final classRegExp = RegExp(r'\bclass\s+(\w+)\b');
        final matches = classRegExp.allMatches(content);
        final List<String> classes = matches.map((m) => m.group(1)!).toList();

        for (final className in classes) {
          if (className.startsWith('_') || className.startsWith('Mock')) {
            continue;
          }
          // Check screen suffix
          if (className.endsWith('Screen') && !fileName.endsWith('_screen.dart')) {
            errors.add('[ERROR] Quy tắc hậu tố: Lớp "$className" trong "$relativePath" phải nằm trong tệp kết thúc bằng "_screen.dart"');
            suffixViolations++;
          }
          if (fileName.endsWith('_screen.dart') && !className.endsWith('Screen')) {
            // Wait, a screen file might contain state or private classes, we check if at least one class ends with Screen
            final hasScreenClass = classes.any((c) => c.endsWith('Screen'));
            if (!hasScreenClass) {
              errors.add('[ERROR] Quy tắc hậu tố: Tệp tin "$relativePath" kết thúc bằng "_screen.dart" nhưng không chứa lớp nào kết thúc bằng "Screen"');
              suffixViolations++;
              break; // Only report once per file
            }
          }

          // Check other suffixes
          final suffixMappings = {
            'Provider': '_provider.dart',
            'RepositoryImpl': '_repository_impl.dart',
            'Repository': '_repository.dart',
            'Model': '_model.dart',
            'BottomSheet': '_bottom_sheet.dart',
            'Card': '_card.dart',
            'Dialog': '_dialog.dart',
            'Button': '_button.dart',
          };

          suffixMappings.forEach((suffix, expectedEnd) {
            if (className.endsWith(suffix)) {
              // Special case: if suffix is Repository, make sure it doesn't end with RepositoryImpl to avoid double match
              if (suffix == 'Repository' && className.endsWith('RepositoryImpl')) {
                return;
              }
              if (!fileName.endsWith(expectedEnd)) {
                errors.add('[ERROR] Quy tắc hậu tố: Lớp "$className" trong "$relativePath" phải nằm trong tệp kết thúc bằng "$expectedEnd"');
                suffixViolations++;
              }
            }
          });
        }

        // 3. Gradient Check (Forbidden for Button and Card)
        final isButtonOrCardFile = fileName.endsWith('_button.dart') ||
            fileName.endsWith('_card.dart') ||
            classes.any((c) => c.endsWith('Button') || c.endsWith('Card'));

        if (isButtonOrCardFile) {
          if (content.contains(RegExp(r'\bLinearGradient\b|\bRadialGradient\b|\bSweepGradient\b|\bGradient\b'))) {
            errors.add('[ERROR] Ràng buộc thiết kế: Tệp tin "$relativePath" đại diện cho Button hoặc Card nhưng có sử dụng Gradient (Gradient bị cấm trên Button và Card)');
            gradientViolations++;
          }
        }

        // 4. Hardcoded Localization & English strings check
        // Check only presentation files under lib/features/
        final isPresentationFile = relativePath.contains('presentation');
        if (isPresentationFile) {
          // Look for hardcoded string literals inside Text widgets or similar UI properties
          // E.g.: Text('something'), Text("something"), hintText: "something", labelText: "something"
          // We will find occurrences of Text("...") or Text('...')
          final textWidgetRegExp = RegExp(r'''\bText\(\s*r?["']([^"']+)["']\s*\)|hintText:\s*r?["']([^"']+)["']|labelText:\s*r?["']([^"']+)["']|title:\s*Text\(\s*r?["']([^"']+)["']\s*\)''');
          final uiMatches = textWidgetRegExp.allMatches(content);
          for (final match in uiMatches) {
            // Find which group matched
            String? literal;
            for (int i = 1; i <= match.groupCount; i++) {
              if (match.group(i) != null) {
                literal = match.group(i);
                break;
              }
            }

            if (literal != null && literal.trim().isNotEmpty) {
              // It's a hardcoded string literal in UI!
              errors.add('[WARNING] Địa phương hóa (Localization): Tệp "$relativePath" chứa chuỗi UI cứng "$literal" thay vì dùng AppLocalizations.of(context)');
              hardcodedViolations++;

              // Also check if this hardcoded string is in English (ignoring string interpolations like $var or ${var})
              final cleanedLiteral = literal.replaceAll(RegExp(r'\$\{[^}]+\}'), '').replaceAll(RegExp(r'\$[a-zA-Z0-9_]+'), '');
              final words = cleanedLiteral.toLowerCase().split(RegExp(r'[^a-zA-Z]+'));
              for (final w in words) {
                if (w.isNotEmpty && forbiddenEnglishUIWords.contains(w)) {
                  errors.add('[ERROR] Quy tắc ngôn ngữ: Chuỗi giao diện cứng trong "$relativePath" chứa từ tiếng Anh "$w" ("$literal")');
                  hardcodedViolations++;
                  break;
                }
              }
            }
          }
        }
      }
    }
  } else {
    print('[WARNING] Không tìm thấy thư mục lib.');
  }

  // 3. Check for temporary files in the project directory
  final tempFileExtensions = {'.tmp', '.temp', '.log', '.bak'};
  final rootEntities = rootDir.listSync(recursive: true);
  for (final entity in rootEntities) {
    if (entity is File) {
      if (shouldExclude(entity.path)) {
        continue;
      }
      final path = entity.path;
      final fileName = entity.uri.pathSegments.last.toLowerCase();
      final hasTempExtension = tempFileExtensions.any((ext) => fileName.endsWith(ext));
      final isTempResultFile = (fileName.contains('check_result') || fileName.contains('check_constraints')) && fileName.endsWith('.txt');

      if (hasTempExtension || isTempResultFile) {
        final relativePath = path.substring(rootDir.path.length + 1);
        errors.add('[ERROR] Tệp tạm: Tệp "$relativePath" là tệp tạm chưa được dọn dẹp (Ràng buộc: Phải xóa file tạm sau khi sử dụng).');
        tempFileViolations++;
      }
    }
  }

  // 4. Check Git worktree cleanliness
  try {
    final result = await Process.run('git', ['status', '--porcelain']);
    if (result.exitCode == 0) {
      final output = result.stdout.toString().trim();
      if (output.isNotEmpty) {
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          final status = line.substring(0, 2).trim();
          final filePath = line.substring(2).trim();
          errors.add('[ERROR] Git Worktree bẩn: Phát hiện tệp chưa cam kết hoặc tệp rác: "$filePath" [Trạng thái: $status] (Ràng buộc: Luôn giữ worktree sạch).');
          worktreeViolations++;
        }
      }
    } else {
      print('[WARNING] Không thể chạy lệnh "git status". Hãy chắc chắn rằng dự án đã được khởi tạo Git.');
    }
  } catch (e) {
    print('[WARNING] Lỗi khi kiểm tra Git Worktree: $e');
  }

  print('==================================================');
  print('📊 KẾT QUẢ KIỂM TRA');
  print('==================================================');
  print('Tổng số tệp quét: $totalFiles');
  print('Lỗi đặt tên snake_case: $namingViolations');
  print('Lỗi quy tắc hậu tố (Suffix): $suffixViolations');
  print('Lỗi sử dụng Gradient: $gradientViolations');
  print('Lỗi thư viện bị cấm: $libraryViolations');
  print('Lỗi chuỗi UI cứng / Tiếng Anh: $hardcodedViolations');
  print('Lỗi tệp tạm chưa xóa: $tempFileViolations');
  print('Lỗi Git Worktree bẩn: $worktreeViolations');
  print('==================================================\n');

  if (errors.isNotEmpty) {
    print('DANH SÁCH CHI TIẾT CÁC LỖI VI PHẠM RÀNG BUỘC:');
    for (final err in errors) {
      print(err);
    }
    
    // Check if there are critical errors (ERRORS) vs warnings
    final hasCriticalError = errors.any((err) => err.startsWith('[ERROR]'));
    if (hasCriticalError) {
      print('\n[FAILED] Hệ thống phát hiện các vi phạm ràng buộc nghiêm trọng.');
      exit(1);
    }
  }

  print('[SUCCESS] Chúc mừng! Dự án tuân thủ đầy đủ các ràng buộc thiết kế và lập trình.');
  exit(0);
}
