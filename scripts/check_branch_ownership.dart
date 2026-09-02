import 'dart:io';

void main(List<String> args) {
  print('====================================================');
  print('  MediTwin Branch Ownership & Scope Validator       ');
  print('====================================================');

  // 1. Determine Branch Name
  String branchName = '';
  String baseRef = '';

  for (final arg in args) {
    if (arg.startsWith('--branch=')) {
      branchName = arg.substring('--branch='.length).trim();
    } else if (arg.startsWith('--base=')) {
      baseRef = arg.substring('--base='.length).trim();
    }
  }

  if (branchName.isEmpty) {
    branchName = Platform.environment['GITHUB_HEAD_REF'] ?? '';
  }
  if (branchName.isEmpty) {
    branchName = Platform.environment['GITHUB_REF_NAME'] ?? '';
  }
  if (branchName.isEmpty) {
    // Fallback to git branch command
    final result = Process.runSync('git', ['rev-parse', '--abbrev-ref', 'HEAD']);
    if (result.exitCode == 0) {
      branchName = (result.stdout as String).trim();
    }
  }

  if (baseRef.isEmpty) {
    baseRef = Platform.environment['GITHUB_BASE_REF'] ?? '';
  }
  if (baseRef.isEmpty) {
    baseRef = 'origin/main';
  }

  print('Current Branch: $branchName');
  print('Base Reference: $baseRef');

  // If we are on main, develop, or master, bypass ownership check (monorepo integration branch)
  final bypassBranches = ['main', 'master', 'dev', 'develop'];
  if (bypassBranches.contains(branchName.toLowerCase())) {
    print('[INFO] Branch "$branchName" is a core integration branch. All component changes permitted.');
    exit(0);
  }

  // 2. Get Changed Files
  List<String> changedFiles = [];
  
  // Try git diff with baseRef
  var diffRes = Process.runSync('git', ['diff', '--name-only', '$baseRef...HEAD']);
  if (diffRes.exitCode != 0 || (diffRes.stdout as String).trim().isEmpty) {
    // Try git diff against baseRef directly
    diffRes = Process.runSync('git', ['diff', '--name-only', baseRef, 'HEAD']);
  }
  if (diffRes.exitCode != 0 || (diffRes.stdout as String).trim().isEmpty) {
    // Fallback: Check unstaged + staged + last commit files
    diffRes = Process.runSync('git', ['diff', '--name-only', 'HEAD~1', 'HEAD']);
  }

  if (diffRes.exitCode == 0 && (diffRes.stdout as String).trim().isNotEmpty) {
    changedFiles = (diffRes.stdout as String)
        .split(RegExp(r'[\r\n]+'))
        .map((f) => f.trim().replaceAll('\\', '/'))
        .where((f) => f.isNotEmpty)
        .toList();
  }

  if (changedFiles.isEmpty) {
    print('[INFO] No changed files detected against $baseRef. Skipping validation.');
    exit(0);
  }

  print('\nChanged files (${changedFiles.length}):');
  for (final file in changedFiles) {
    print(' - $file');
  }

  // 3. Define Ownership Rules
  final lowerBranch = branchName.toLowerCase();
  List<String> forbiddenPrefixes = [];
  String expectedScope = '';

  if (lowerBranch.startsWith('feature/meditwinui') || lowerBranch == 'user-ui') {
    expectedScope = 'MediTwinUI (Frontend User)';
    forbiddenPrefixes = ['AdminDoctorUI/', 'backend/'];
  } else if (lowerBranch.startsWith('feature/admindoctorui') || lowerBranch == 'admin-doctor-ui') {
    expectedScope = 'AdminDoctorUI (Frontend Admin & Doctor)';
    forbiddenPrefixes = ['MediTwinUI/', 'backend/'];
  } else if (lowerBranch.startsWith('feature/backend') || lowerBranch == 'backend') {
    expectedScope = 'backend (Backend & API Engine)';
    forbiddenPrefixes = ['MediTwinUI/', 'AdminDoctorUI/'];
  } else if (lowerBranch.startsWith('docs/') || lowerBranch.startsWith('doc/')) {
    expectedScope = 'docs (Documentation & Guidelines)';
    forbiddenPrefixes = ['MediTwinUI/', 'AdminDoctorUI/', 'backend/'];
  } else {
    print('\n[INFO] Branch "$branchName" does not match specific component prefix pattern.');
    print('Supported prefixes: feature/meditwinui/*, feature/admindoctorui/*, feature/backend/*, docs/*');
    exit(0);
  }

  // 4. Validate Changed Files against Forbidden Prefixes
  final violations = <String>[];
  for (final file in changedFiles) {
    for (final forbidden in forbiddenPrefixes) {
      if (file.startsWith(forbidden)) {
        violations.add('$file (Forbidden in $expectedScope scope)');
      }
    }
  }

  if (violations.isNotEmpty) {
    print('\n❌ [ERROR] BRANCH OWNERSHIP VIOLATION DETECTED!');
    print('Branch: "$branchName" is designated ONLY for: $expectedScope');
    print('\nThe following files violate the branch ownership boundary:');
    for (final v in violations) {
      print('  ⛔ $v');
    }
    print('\nPlease revert modifications to other components or split your PR into dedicated feature branches.');
    exit(1);
  }

  print('\n✅ [SUCCESS] Branch ownership verification passed for $expectedScope!');
  exit(0);
}
