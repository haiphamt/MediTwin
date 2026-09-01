# QA Workflow & Release Gating - MediTwin

> [!NOTE]
> This document details the QA process, responsive layout validation workflows, and release gating criteria to ensure visual and code quality.

---

## 1. QA Lifecycle & Workflows

To maintain system quality, the QA lifecycle is integrated into the development pipeline:

```mermaid
graph LR
    DevWrite["💻 Developer Codes Feature"] --> RunLinter["🔍 Run flutter analyze"]
    RunLinter --> RunTests["🧪 Run dart tests & check_encoding"]
    RunTests --> SubmitPR["📬 Submit PR to develop"]
    SubmitPR --> CIBuild["⚙️ CI Pipeline Runs"]
    CIBuild --> ManualAudit["👀 Peer Review & Manual QA Check"]
    ManualAudit --> ApprovedMerge["✅ Approved for Merge"]
```

---

## 2. Feature Verification QA Workflow

*   **Responsible Role**: QA Engineer, Release Manager.
*   **Entry Criteria**:
    *   Developer has opened a PR, and automated CI tests have passed.
    *   Build deployment is generated on testing devices.
*   **Exit Criteria**:
    *   QA sign-off is completed.
    *   Release ticket status updates to `ready_for_release`.
*   **Quality Gate (Release Gating)**:
    *   100% of critical test cases pass.
    *   No open severity-1 or severity-2 defects.
    *   Responsive layouts verified across 11 breakpoints under 4 font scales with **zero RenderFlex overflows**.
*   **Failure Handling**:
    *   If a layout overflow is discovered on any breakpoint (e.g. at 320dp SE screen), the issue is logged, the PR status changes to `draft`, and it is returned to the developer.

---

## 3. Responsive Layout Verification Flow

When verifying UI responsiveness (particularly for the patient/doctor apps), QA auditors must use the `ResponsiveTestHelper` tool:

1.  **Generate Breakpoint Matrix**:
    *   Execute responsive layout tests targeting 11 screen width breakpoints (from 320dp to 1920dp) and 4 text scales (from 1.0 to 2.0).
2.  **Overflow Check**:
    *   Assert that the test run finishes with **zero `RenderFlex` exceptions**.
    *   Check for horizontal text overlaps. Verify that long strings wrap into multiple lines or show ellipses.
3.  **Keyboard Occlusion Inspection**:
    *   Trigger form inputs, toggle soft keyboards, and verify that the layout adapts correctly via vertical scroll view components. Action buttons (Save, Cancel) must not be pushed off screen or cut off.

---

## 4. Release Gating Criteria (DoD Integration)

A build is approved for production release only when it meets the following criteria:

*   **Zero Critical Errors**: No application crashes, blank screen errors, or failed database synchronization queues.
*   **Zero Overflow Violations**: Zero RenderFlex overflows, console layout exceptions, or vertical text overlaps on any verified device width.
*   **Accessibility Compliant**: All interactive icons/buttons have touch target dimensions of `48dp` or higher, and text scaling (up to `2.0x`) works without UI breaking.
*   **Test Status**: Unit test coverage stands above `80%`, and 100% of responsive tests pass.
*   **Clean Workspace**: No temp files committed, Git tree is clean.

---

## 5. Defect Severity & Classification Matrix

| Severity Level | Impact & Business Risk | Resolution SLA | Action & Release Blocking |
| :--- | :--- | :--- | :--- |
| **Severity 1 (Blocker)** | App crashes, failed offline alarms, data loss in sync queue, security/privacy leaks. | < 4 hours | **Blocker**: Blocks PR merge and production release. |
| **Severity 2 (Critical)** | Core flow failure (cannot add medication, cannot confirm intake, streak calculation wrong). | < 24 hours | **Blocker**: Blocks release candidate until resolved. |
| **Severity 3 (Major)** | RenderFlex layout overflow on small screens, UI styling clipping, non-critical validation error. | < 3 days | Allowed in internal staging, fixed before release. |
| **Severity 4 (Minor)** | Minor typo in localized text, subtle animation delay, cosmetic spacing anomaly. | Next Sprint | Non-blocking. |

---

## 6. Bug Report Template

```markdown
### [BUG] Short summary of the defect

* **Severity**: Severity 1 (Blocker) / Severity 2 (Critical) / Severity 3 (Major) / Severity 4 (Minor)
* **Environment**: Android 14 / iOS 17 / Flutter Web
* **Device / Viewport**: Pixel 7 (412x892) / iPhone SE (320x568)
* **Preconditions**: User logged in, active medication schedule present.

#### Steps to Reproduce:
1. Navigate to 'Home' tab.
2. Tap on the dose card at 08:00 AM.
3. Observe the stock counter on 'Medicine List' tab.

#### Expected Result:
Stock decrements by 1 unit and intake status shows 'Taken'.

#### Actual Result:
Stock does not update and console logs an unhandled SQLite exception.

#### Attachments / Logs:
[Screenshot or console stack trace]
```
