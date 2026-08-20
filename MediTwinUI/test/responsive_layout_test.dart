import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:meditwin/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:meditwin/features/auth/presentation/screens/login_screen.dart';
import 'package:meditwin/features/auth/presentation/screens/register_screen.dart';
import 'package:meditwin/features/home/presentation/screens/home_dashboard_screen.dart';
import 'package:meditwin/features/health_profile/presentation/screens/health_screen.dart';
import 'package:meditwin/features/health_profile/presentation/screens/doctor_center_view.dart';
import 'package:meditwin/features/health_profile/presentation/screens/vaccines_screen.dart';
import 'package:meditwin/features/health_profile/presentation/screens/lab_results_screen.dart';
import 'package:meditwin/features/health_profile/presentation/screens/medicine_cabinet_view.dart';
import 'package:meditwin/features/medicine/presentation/screens/add_medicine_screen.dart';
import 'package:meditwin/features/medicine/presentation/screens/add_prescription_screen.dart';
import 'package:meditwin/features/medicine/presentation/screens/prescription_detail_screen.dart';
import 'package:meditwin/features/family/presentation/screens/family_list_screen.dart';
import 'package:meditwin/features/community/presentation/screens/community_screen.dart';
import 'package:meditwin/features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import 'package:meditwin/features/profile/presentation/screens/profile_screen.dart';

import 'helpers/responsive_test_helper.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi_VN', null);
  });

  group('Responsive Layout Testing - Full MediTwinUI Screen Sweep', () {
    testWidgets('OnboardingScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: OnboardingScreen()),
      );
    });

    testWidgets('LoginScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: LoginScreen()),
      );
    });

    testWidgets('RegisterScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: RegisterScreen()),
      );
    });

    testWidgets('HomeDashboardScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: HomeDashboardScreen()),
      );
    });

    testWidgets('HealthScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: HealthScreen()),
      );
    });

    testWidgets('DoctorCenterView - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: DoctorCenterView()),
      );
    });

    testWidgets('VaccinesScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => ProviderScope(child: VaccinesScreen(onSwitchView: (_) {})),
      );
    });

    testWidgets('LabResultsScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => ProviderScope(child: LabResultsScreen(onSwitchView: (_) {})),
      );
    });

    testWidgets('MedicineCabinetView - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => ProviderScope(child: MedicineCabinetView(onSwitchView: (_) {})),
      );
    });

    testWidgets('AddMedicineScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => ProviderScope(child: AddMedicineScreen()),
      );
    });

    testWidgets('AddPrescriptionScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: AddPrescriptionScreen()),
      );
    });

    testWidgets('PrescriptionDetailScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: PrescriptionDetailScreen(prescriptionId: 'Rx-12345')),
      );
    });


    testWidgets('FamilyListScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: FamilyListScreen()),
      );
    });

    testWidgets('CommunityScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: CommunityScreen()),
      );
    });

    testWidgets('AiAssistantScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: AiAssistantScreen()),
      );
    });

    testWidgets('ProfileScreen - responsive sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(child: ProfileScreen()),
      );
    });
  });
}
