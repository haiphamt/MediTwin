# Test Strategy - MediTwin

> [!NOTE]
> This document defines the testing strategy, test layers, and verification scope for the MediTwin mobile applications and web dashboard.

---

## 1. Testing Strategy

To ensure code quality and prevent regressions, the project employs a four-tiered testing hierarchy:

```mermaid
graph TD
    UnitTest["🧪 1. Unit Tests (Dart/Business Logic)"]
    WidgetTest["🖼️ 2. Widget Tests (Component Layout)"]
    ResponsiveTest["📱 3. Responsive Tests (Resolution Scales)"]
    IntegrationTest["🔄 4. Integration Tests (End-to-End Flows)"]
    
    UnitTest --> WidgetTest
    WidgetTest --> ResponsiveTest
    ResponsiveTest --> IntegrationTest
```

### 1.1. Unit Tests
*   **Target**: Domain Entities, Models, and Repository interfaces.
*   **Rules**: 100% logic coverage for mapping utilities, validators, and database query conversions. Mock repositories are used to isolate network side-effects.

### 1.2. Widget Tests
*   **Target**: Reusable widgets (e.g., `MedicineCard`, `DoctorCard`, `QuantityStepper`).
*   **Rules**: Verify visual structures, state triggers, and interactive touch responses.

### 1.3. Responsive Tests (Breakpoint Audits)
*   **Target**: Screens and full dialog assemblies.
*   **Rules**: Force views to render under specific breakpoints to audit vertical/horizontal boundaries. Ensure text scales correctly up to `2.0x` without clipping.

### 1.4. Integration Tests (E2E)
*   **Target**: End-to-end user flows (e.g. signup -> verification submit -> admin review approval -> login).
*   **Rules**: Run on actual devices or emulator sessions.

---

## 2. Test Targets & Breakpoint Matrix

Responsive testing must run against the following core breakpoints:

| Viewport Class | Width Breakpoint | Typical Dimensions | Target Verification |
| :--- | :---: | :---: | :--- |
| **Mobile Small** | **320** | 320 x 568 | Render SE/wearable layout limits; check text wrap. |
| **Mobile Standard**| **375** | 375 x 812 | Main testing baseline for mobile layouts. |
| **Mobile Large** | **412** | 412 x 892 | Large screen stretch validation. |
| **Tablet Portrait**| **768** | 768 x 1024 | Split structures validation. |
| **Tablet Landscape**|**1024** | 1024 x 768 | Desktop/Web navigation layouts check. |
| **Desktop Full HD**| **1920** | 1920 x 1080 | Admin web dashboard grid stretch check. |

---

## 3. System Accessibility Testing

*   **Text Scale Factors**: Every widget must be validated against font scales of `1.0`, `1.4`, `1.8`, and `2.0`.
*   **Touch Targets Validation**: Automate tests to assert that clickable boundaries of all buttons are at least `48dp` in height and width.
*   **Console Cleanliness**: Running the test suite must produce **zero layout exceptions** or constraint warnings.

---

## 4. Test Target Execution Matrix (RTM Mapping)

| Test ID | Target Domain | Test Description | Success Criteria |
| :--- | :--- | :--- | :--- |
| `TS-MED-001` | Medication & Stock | Custom drug creation when 0 matches in catalog. | Creates SQLite row with `IsCustomDrug = TRUE`. |
| `TS-MED-002` | Stock Stepper | Direct stepper click and auto-deduction upon intake. | Quantity decrements instantly under 100ms. |
| `TS-MED-003` | Expiry Alerts | Render warning labels when `ExpiryDate` is expired. | Displays red badge "ĐÃ HẾT HẠN - CẤM UỐNG". |
| `TS-OCR-001` | OCR Review | OCR form manual corrections and saving. | Edits persist to SQLite/PostgreSQL after confirm. |
| `TS-SCH-001` | Schedule Engine | Exact Alarm registration for 7 upcoming days. | Exact alarms registered to OS Alarm Manager. |
| `TS-SCH-002` | Schedule Conflict| Warning prompt on 2 doses scheduled under 4h gap. | Yellow warning banner triggers before save. |
| `TS-REM-001` | Offline Reminders| Trigger notification when network is offline. | Full-screen alarm triggers at exact minute. |
| `TS-INT-001` | Intake Logging | Classify `Taken` vs `Taken Late` vs `Missed`. | Classification strictly matches confirmation window. |
| `TS-INT-002` | Compensation | Compensate missed dose within 48 hours. | Status updates to `Taken Late` & deducts stock. |
| `TS-ADH-001` | Adherence Rate | Mathematical validation of adherence formula. | Output matches $(\text{Taken}+\text{Late})/(\text{Scheduled}-\text{Skip}) \times 100\%$. |
| `TS-ADH-002` | Streak Tracking | Streak increment on full day, reset on missed dose. | Streak resets to 0 upon missed dose past 23:59. |
| `TS-FAM-001` | Shared Cabinet | Equal write access across family members. | Member updates reflect across all family devices. |
| `TS-ALT-001` | Caregiver Alert | FCM urgent push notification upon 2 missed doses. | Payload dispatches to linked Caregivers with 4h cooldown. |
| `TS-AI-001` | AI Privacy Gate | 24-hour expiration and Privacy-by-Default toggles. | Checkboxes default OFF; token expires after 24h. |
| `TS-DOC-001` | Doctor Chat | Doctor direct chat request starts as `pending`. | Doctor blocked from messaging until accepted. |
| `TS-ADM-001` | Admin Reject | Mandatory rejection reason constraint. | Validation error on empty reason submission. |

