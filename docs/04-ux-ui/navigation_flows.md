# Navigation & Routing Architecture - MediTwin

> [!NOTE]
> This document details the navigation structures, GoRouter configurations, state-preservation strategies, and transition guidelines for both Mobile apps and Web portals.

---

## 1. Mobile Navigation Map (GoRouter Shell)

The system utilizes **GoRouter** to control routes. The main shell is wrapped in a `StatefulShellRoute.indexedStack` to preserve tab state when swapping pages (avoiding redraws or network reload cycles).

```mermaid
graph TD
    Splash[Splash Screen] --> Onboarding[Onboarding Flow]
    Onboarding --> Login[Login / Role Selector]
    
    subgraph Bottom Navigation Shell (StatefulShellRoute)
        HomeTab[1. Trang chủ Dashboard]
        HealthTab[2. Sức khỏe Profile]
        FamilyTab[3. Gia đình Cabinets]
        CommunityTab[4. Diễn đàn Cộng đồng]
        AITab[5. Trợ lý ảo AI Assistant]
    end
    
    Login --> HomeTab
```

### Tab Configuration (Vietnamese Display Labels)
1.  **Trang chủ** (Home): Today's pill schedule reminders, summaries, and action FAB.
2.  **Sức khỏe** (Health): Medication lists, Prescriptions, Lab Results, and Vaccines.
3.  **Gia đình** (Family): Member listings, Shared Cabinets, and PROFILE_SHARE toggle grids.
4.  **Diễn đàn** (Community): Public Feed, Doctor Directory, Chat inbox.
5.  **Trợ lý AI** (AI): Instant access to the AI consultation gate.

---

## 2. Redirection and Guard Gates (Doctor Vetting Redirect)

To prevent unverified doctors from interacting with patients or reading community posts, the system router enforces a strict global redirect check:

```dart
// Location Reference: lib/app/routes/router.dart
String? redirect(BuildContext context, GoRouterState state) {
  final user = ref.read(authProvider);
  if (user.role == UserRole.doctor) {
    final status = user.doctorVerificationStatus;
    if (status != VerificationStatus.verified) {
      // If doctor is pending or rejected, force redirect to personal profile/verification page
      final isGoingToProfile = state.matchedLocation == '/profile' || 
                               state.matchedLocation == '/verification';
      if (!isGoingToProfile) {
        return '/verification';
      }
    }
  }
  return null;
}
```
*   **Awaiting Verification Screen**: Displays a locked layout explaining that the submitted practice credentials are currently under review.
*   **Rejected Status**: Displays the rejection reason entered by the System Admin (`DOCTOR_VERIFICATION.RejectReason`) and prompts the doctor to resubmit.

---

## 3. Admin Web Navigation Map (`admin_web`)

The Admin Web Dashboard operates on a responsive Sidebar Navigation shell:

```mermaid
graph LR
    AdminLogin["/admin/login"] --> AdminShell["Admin Sidebar Shell"]
    AdminShell --> RouteVerifications["/admin/verifications (Xét duyệt Bác sĩ)"]
    AdminShell --> RouteUsers["/admin/users (Quản lý Người dùng)"]
    AdminShell --> RouteTopics["/admin/topics (Quản lý Chủ đề Diễn đàn)"]
    AdminShell --> RouteReports["/admin/reports (Báo cáo Vi phạm Nội dung)"]
```

| Route Path | View / Component | Purpose | Access Role |
| :--- | :--- | :--- | :--- |
| `/admin/verifications` | `AdminDoctorVerificationScreen` | Review uploaded CCHN evidence, approve or reject with reasons. | `admin` |
| `/admin/users` | `AdminUserManagementScreen` | Search users, toggle active/disabled states, audit logins. | `admin` |
| `/admin/topics` | `AdminTopicManagementScreen` | CRUD medical categories for public community forum. | `admin` |
| `/admin/reports` | `AdminViolationReportsScreen` | Review flagged comments, offensive messages, audit transcripts. | `admin` |

---

## 4. Transition & Back Navigation Guidelines

*   **Tab Transitions**: Swapping tabs inside the `StatefulShellRoute` uses a quick, subtle fade transition (`180ms`) to provide a responsive application feel.
*   **Push Transitions**: Launching nested pages (e.g. detail screens, dialog forms) uses a unified slide-from-right and fade transition over `280ms`.
*   **Touch Targets & PopScope (Back Actions)**:
    *   Every nested page must contain a visible back button (`AppBar.leading`) to return to the parent.
    *   Form pages (such as `PersonalInfoScreen` or `AddPrescriptionScreen`) must be wrapped in a `PopScope` to intercept system back gestures.
    *   If there are unsaved edits, a confirmation dialog must slide up, preventing accidental data loss:
        > "Bạn có thay đổi chưa lưu. Bạn có chắc chắn muốn quay lại và hủy các thay đổi này?"
