import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditwin/features/family/domain/models/family_member_model.dart';
import 'package:meditwin/features/family/presentation/widgets/family_member_card.dart';

void main() {
  testWidgets('caregiver switch reflects the grant and reports changes', (
    tester,
  ) async {
    bool? asked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FamilyMemberCard(
            member: FamilyMemberModel.fromJson(const {
              'id': 'm',
              'name': 'QA',
              'role': 'member',
              'isMe': false,
              'isCreator': false,
              'isMyCaregiver': true,
            }),
            onCaregiverChanged: (value) => asked = value,
          ),
        ),
      ),
    );
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.tap(find.byType(Switch));
    expect(asked, isFalse);
  });
}
