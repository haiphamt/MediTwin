import 'package:flutter_test/flutter_test.dart';
import 'package:meditwin/features/auth/presentation/providers/auth_provider.dart';
import 'package:meditwin/shared/enums/verification_status.dart';

void main() {
  test('server doctor statuses map to the app statuses (SL-01)', () {
    VerificationStatus parse(String status) => parseSessionUser({
      'id': 'd',
      'display_name': 'QA',
      'email': 'd@example.org',
      'role': 'doctor',
      'verification_status': status,
    }).status;
    expect(parse('verified'), VerificationStatus.approved);
    expect(parse('pending'), VerificationStatus.pending);
    expect(parse('rejected'), VerificationStatus.rejected);
    expect(parse('suspended'), VerificationStatus.rejected);
  });
}
