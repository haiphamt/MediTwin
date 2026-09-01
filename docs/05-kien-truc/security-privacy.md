# Security & Privacy Design - MediTwin

> [!IMPORTANT]
> Because healthcare records are highly confidential, this document establishes the detailed security configurations, cryptographic parameters, API boundary access rules, and privacy compliance requirements for all MediTwin development tasks.

---

## 1. Relational Sharing Controls (PROFILE_SHARE Policy)

Access to yose-specific health tables (`PRESCRIPTION`, `LAB_RESULT`, `MEDICATION_SCHEDULE`, `INTAKE_LOG`) requires validating records in the `PROFILE_SHARE` table.

### 1.1. Query Validation Rules
Every read transaction targeting a patient profile must run the following check:
```sql
SELECT 1 
FROM PROFILE_SHARE 
WHERE ProfileID = :target_profile_id
  AND GranteeUserID = :requesting_user_id
  AND ViewPrescriptions = TRUE -- Depending on query type: ViewLabResults, ViewSchedules, ViewHealthBackground
  AND GrantedAt <= CURRENT_TIMESTAMP
  AND (RevokedAt IS NULL OR RevokedAt > CURRENT_TIMESTAMP);
```
*   **Boundary Enforcement**: If the database returns 0 rows, the API endpoint throws an HTTP 403 Forbidden exception.
*   **Revocation Effect**: Toggling a share permission to "OFF" immediately sets `RevokedAt = CURRENT_TIMESTAMP`. Ongoing WebSocket notifications or background fetches for that profile on the recipient client must terminate within `30 seconds` or on the next poll.

---

## 2. Consent-Gated AI Engine (Consent & AI Privacy)

*   **Default State**: System prompts or consent checkbox records (`AI_CONSENT`) must be initialized with default status `false` (Privacy-by-Default).
*   **Lifecycle of Consent**:
    *   Toggling permissions on session entry creates/updates a record in `AI_CONSENT`.
    *   `ExpiresAt` is calculated as `GrantedAt + 86400 seconds` (24 hours), strictly enforcing [BR-AI-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-001-cap-quyen-tam-thoi-theo-phien-24-gio-ai-session-consent-gate) and [ADR-002](file:///d:/AISC26/docs/05-kien-truc/adr.md#adr-002-session-bound-ai-assistant-context-consent).
*   **AI Access Boundary Validation**:
    When the backend RAG engine processes queries, it validates unexpired session consent tokens before querying user context:
    ```sql
    SELECT scope_medicines, scope_prescriptions, scope_lab_results, scope_conditions, scope_allergies 
    FROM ai_consents 
    WHERE user_id = :user_id 
      AND session_id = :session_id 
      AND expires_at > CURRENT_TIMESTAMP 
      AND status = 'active';
    ```
    If no active consent record matches, or if all scope toggles are `false`, zero personal health context is queried, and the AI processes only generic medical knowledge.

---

## 3. Cryptographic Storage Standards

### 3.1. Mobile Client Local DB Encryption (SQLCipher)
*   **Algorithm**: AES-256-CBC (Advanced Encryption Standard with a 256-bit key size in Cipher Block Chaining mode).
*   **Key Derivation**: The DB decryption key is derived using PBKDF2 (Password-Based Key Derivation Function 2) with HMAC-SHA256, running `64,000` iterations.
*   **Key Caching**: The derived key is stored exclusively in hardware-backed secure storage (`flutter_secure_storage`) and is cleared from application RAM upon app suspension or locking.

### 3.2. Secure Preferences
*   JWT Access Tokens and Refresh Tokens must be encrypted using Android's EncryptedSharedPreferences and iOS Keychain APIs, managed via `flutter_secure_storage`. Plain XML or plist preference caches are forbidden.

---

## 4. Communication & Chat Channel Safety

*   **WebSocket Secure (WSS)**: Real-time messaging exchanges must operate over TLS 1.3. Plain `ws://` connections are blocked.
*   **Chat Violation Handlers**:
    *   When a user files a violation report (`VIOLATION_REPORT`) inside a chat room, the system captures the preceding `20` message blocks from `CONSULTATION_MESSAGE` and uploads them to a secure moderation bucket.
    *   These message blocks are encrypted using the Admin public key. Only verified system administrators can decrypt and review the reported text transcripts during audit events.
