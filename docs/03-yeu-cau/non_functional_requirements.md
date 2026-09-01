# Non-Functional Requirements (Yêu cầu Phi chức năng) - MediTwin

> [!NOTE]
> This document defines the quality attributes, constraints, performance metrics, security baselines, and accessibility standards for the MediTwin platform.

---

## 1. Offline & Caching Constraints

### NFR-SYNC-001: Offline Capability
*   **Description**: The client applications must read and cache data in local SQLite database files to enable viewing medication lists and confirming intake schedules when offline.
*   **Preconditions**: Network connection is unavailable.
*   **Target Metric**: App launch and schedule rendering time must be under `300ms` when offline.
*   **Status**: `DEFINED / PLANNED`

---

### NFR-SYNC-002: Queue Integrity
*   **Description**: Offline mutations (CREATE, UPDATE, DELETE) must be buffered in a local `CHANGE_LOG` table. Upon connectivity restoration, the sync manager must process the log queue sequentially in the background.
*   **Target Metric**: Zero duplicate writes on backend database entries due to network retries.
*   **Status**: `DEFINED / PLANNED`

---

## 2. Security & Data Protection

### NFR-SEC-001: Encrypted Local Storage
*   **Description**: The local SQLite database containing patient clinical data (prescriptions, schedules, lab indicators) must be encrypted using SQLCipher with AES-256 encryption.
*   **Target Metric**: Decryption of SQLite database files is impossible without the dynamic hardware-secured key.
*   **Status**: `DEFINED / PLANNED`

---

### NFR-SEC-002: Secure Token Caching
*   **Description**: Authentication credentials, JWT tokens, and encryption keys must be stored in hardware-backed keychains using `flutter_secure_storage`.
*   **Target Metric**: Tokens are isolated from general application storage files.
*   **Status**: `IMPLEMENTED`

---

## 3. Accessibility & Usability (Accessibility)

### NFR-ACC-001: Text Scaling Range
*   **Description**: Visual elements must support system font scaling up to `2.0x` (Elderly mode) without text clipping, layout collisions, or overlaps.
*   **Target Metric**: Zero RenderFlex overflows under 2.0x scale on viewports down to 320dp.
*   **Status**: `IMPLEMENTED`

---

### NFR-ACC-002: Touch Target Sizing
*   **Description**: All interactive elements (FAB, steppers, buttons, checkboxes) must maintain a minimum bounding box area of **48dp x 48dp**.
*   **Target Metric**: Tapping target area is compliant with WCAG 2.1 AAA standards.
*   **Status**: `IMPLEMENTED`

---

## 4. Performance & Accuracy Metrics

### NFR-PERF-001: Fuzzy Drug Search Latency
*   **Description**: Database lookup queries matching drug brand names with fuzzy spelling must execute within a low response time window using trigrams (`pg_trgm`) and indices (`GIN`).
*   **Target Metric**: Query Response Time (QRT) under **3.5ms** at 95th percentile (P95 Latency).
*   **Status**: `DEFINED / PLANNED`

---

### NFR-PERF-002: Normalization Consistency Rate
*   **Description**: Data translation pipelines must accurately map varying dosage forms and drug name synonyms back to standard classifications (WHO ATC, RxNorm).
*   **Target Metric**: Normalization consistency rate > **95%**.
*   **Status**: `DEFINED / PLANNED`

---

### NFR-PERF-003: Document Extraction Reliability
*   **Description**: OCR OCR text parsing and entity linking must prevent clinical information hallucinations or omissions.
*   **Target Metric**: Absolute Precision **P > 98%**, Recall **R > 90%**.
*   **Status**: `DEFINED / PLANNED`
