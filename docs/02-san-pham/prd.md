# Product Requirements Document (PRD) - MediTwin

> [!NOTE]
> This PRD defines the core system requirements for MediTwin, listing the key capabilities required to solve the target user problems.

---

## 1. Target Audience & Personas

1.  **Chị Mai (34 tuổi) - Family Manager**:
    *   *Needs*: Manage medication schedules for her 65-year-old mother (who has hypertension) and 4-year-old son.
    *   *Pain Points*: Forgets which drugs are currently in the house; struggles to verify if her mother has taken her pills.
2.  **Bác Hùng (65 tuổi) - Family Member (Dependent)**:
    *   *Needs*: Easy-to-read daily reminders; simplified interface; voice-assisted queries (AI helper) for symptoms and drug descriptions.
    *   *Pain Points*: Small fonts are hard to read; forgets schedules; does not know how to type complex queries.
3.  **Bác sĩ Trí (40 tuổi) - Verified Doctor**:
    *   *Needs*: Easily browse patient-submitted questions; answer questions publicly to build trust; provide private consults to patients with secure file sharing.
    *   *Pain Points*: Afraid of legal liability when giving medical advice without seeing patient charts; overwhelmed by public chat requests.

---

## 2. Core Functional Requirements & Statuses

We classify each feature scope by its technical status:
*   `DEFINED`: Specified but not fully written.
*   `IMPLEMENTED`: Code written and runs (using mock or real integration).
*   `PLANNED`: Slated for the next backend integration phase.
*   `DEPRECATED`: Abandoned from scope.

### 2.1. Authentication & Role Gateway
*   **PRD-AUTH-001**: Role Selection on Signup. User chooses between "Bệnh nhân" and "Bác sĩ". (Status: `IMPLEMENTED`)
*   **PRD-AUTH-002**: Doctor verification upload flow. Bác sĩ submits credentials (CCCD, medical license). (Status: `IMPLEMENTED`)
*   **PRD-AUTH-003**: Account locking. System Admins can block user accounts immediately. (Status: `IMPLEMENTED`)

### 2.2. Medication & Stock Management
*   **PRD-MED-001**: Custom Medicine Registration. Allows entering names not present in the Drug DB. (Status: `IMPLEMENTED` in UI)
*   **PRD-MED-002**: Direct Inventory Stepper on Cards. Quick `[-] 12 [+]` modification directly on the medication card. (Status: `IMPLEMENTED` in UI)
*   **PRD-MED-003**: Automatic deduction on intake. Confirming pill intake automatically subtracts dosage amount from cabinet quantity. (Status: `DEFINED / PLANNED`)
*   **PRD-MED-004**: Drug Interaction Alert. System automatically runs fuzzy match on catalog to find dangerous drug interactions. (Status: `DEPRECATED` - Removed from project scope)
*   **PRD-MED-005**: Camera Pill-box Scan. Scan box to input stock. (Status: `PROPOSED` - Future development)
*   **PRD-MED-006**: Adherence Streak & Statistics. System tracks continuous intake streak days and calculates adherence percentage rate. (Status: `DEFINED / PLANNED`)
*   **PRD-MED-007**: Caregiver Alert. System fires push notification alerts to caregivers when 2 consecutive doses are missed. (Status: `DEFINED / PLANNED`)

### 2.3. Health Record Digitization (OCR & Caching)
*   **PRD-OCR-001**: OCR scanning for Prescriptions and Lab Results. Pre-fills forms. (Status: `DEFINED / PLANNED` in Patient UI)
*   **PRD-OCR-002**: OCR Human-in-the-loop review. Pre-filled screen allows verification before saving. (Status: `DEFINED / PLANNED`)
*   **PRD-OCR-003**: Caching Drug DB locally. SQLite stores basic drug synonyms for offline searching. (Status: `DEFINED / PLANNED`)

### 2.4. Family Sharing & Permissions
*   **PRD-FAM-001**: Shared Medicine Cabinets. Multiple members have write access to shared stocks. (Status: `IMPLEMENTED` in UI)
*   **PRD-FAM-002**: Profile Share Permissions. Custom toggles for sharing schedules, prescriptions, lab results, and background health status. (Status: `IMPLEMENTED` in UI)
*   **PRD-FAM-003**: Revocation. Removing sharing immediately cuts off member/doctor access. (Status: `DEFINED / PLANNED`)

### 2.5. AI Assistant & Privacy Gate
*   **PRD-AI-001**: Privacy Consent Gate. Bottom sheet with checkboxes for sharing context. Default states must be OFF. (Status: `DEFINED / PLANNED` in Patient UI)
*   **PRD-AI-002**: Session-bound access. Selected health data is sent only with the current query context and is not persisted. (Status: `DEFINED / PLANNED`)

### 2.6. Clinical Consultation Chat
*   **PRD-MSG-001**: Patient Forum Message Request. Bệnh nhân clicks "Nhắn tin riêng" from Doctor's forum answer. Conversational channel starts as `active` immediately. (Status: `IMPLEMENTED` in UI)
*   **PRD-MSG-002**: Doctor Direct Search & Chat Request. Bác sĩ searches for Patient, sends message. Channel starts as `pending` until approved by Patient. (Status: `IMPLEMENTED` in UI)
*   **PRD-MSG-003**: Share Record in Chat. Patient clicks `+` in chat, selects records, and sends them as visual Cards in the chat bubble. (Status: `DEFINED / PLANNED` in Patient UI; `IMPLEMENTED` in Doctor UI)

---

## 3. Product Workflows Baseline

To keep implementation aligned, the user-facing app flows must strictly enforce:
1.  **Authentication Redirects**: Any doctor account that has not been approved (`VerificationStatus != verified`) must be redirected to the `/profile` or `/verification` page and cannot view dashboards.
2.  **Consent Checklists**: AI chats cannot proceed unless the user explicitly checks or acknowledges the privacy bottom sheet at least once per session.
3.  **Human Verification of OCR**: OCR scanning cannot bypass the review screen. A direct write to database without verification is blocked.
