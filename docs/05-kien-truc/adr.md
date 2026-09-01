# Architecture Decision Records (ADR) - MediTwin

> [!NOTE]
> This document records the architectural decisions made in the MediTwin project, detailing contexts, alternatives, and technical trade-offs.

---

## ADR-001: Offline-First Synchronization & Conflict Resolution
*   **Status**: `DEFINED / NOT YET IMPLEMENTED`
*   **Context**: MediTwin mobile clients operate in environments with varying network connectivity. Intake logging and cabinet audits must remain fully operational offline.
*   **Problem**: How do we sync offline changes to the central PostgreSQL database without causing write locks or data loss?
*   **Decision**:
    *   Implement client-side databases using SQLite (SQLCipher encrypted).
    *   Buffer client mutations inside a local `CHANGE_LOG` queue table.
    *   Perform synchronization using field-level resolution based on `updated_at` timestamps.
    *   For concurrent modifications to the same field, pause syncing for that record, mark the sync status as `conflict`, and prompt the user to resolve the conflict via UI.
*   **Alternatives Considered**:
    *   *Last-Write-Wins (LWW)*: Replaced because it causes data loss if an older device syncs delayed updates.
    *   *Operational Transformation (OT)*: Replaced because it is overly complex for relational structured records.
*   **Consequences**: High offline usability; increases client complexity due to the requirement for conflict resolution screens.
*   **Source**: `PROJECT_CONTEXT.md` Sections 10 & 11.

---

## ADR-002: Session-Bound AI Assistant Context Consent
*   **Status**: `DEFINED / NOT YET IMPLEMENTED`
*   **Context**: Medical record disclosures are strictly regulated. LLMs should not scan or retain patient clinical data permanently.
*   **Problem**: How do we feed relevant context (medicines, lab values) into Gemini API queries without compromising patient data privacy?
*   **Decision**:
    *   Enforce a Privacy Check bottom sheet before starting AI chat sessions.
    *   Store session-bound consent tokens in `AI_CONSENT` with a strict `24 hours` expiration time (`ExpiresAt`).
    *   Backend context generators query PostgreSQL only for records matching active, unexpired consent tokens.
*   **Alternatives Considered**:
    *   *Permanent AI Access*: Rejected because it violates "Privacy by Default" principles.
    *   *Local On-device LLM*: Rejected because mobile chips cannot compile RAG calculations for large catalogs efficiently.
*   **Consequences**: Enhances privacy compliance; introduces slight user friction on chat launch.
*   **Source**: `PROJECT_CONTEXT.md` Section 7.

---

## ADR-003: Removal of Drug Interaction Module
*   **Status**: `DEPRECATED`
*   **Context**: The initial concept included automated warning systems for drug-to-drug interactions.
*   **Problem**: Analyzing interactions requires a medical licensing database, posing legal and regulatory risks.
*   **Decision**:
    *   Remove the `DRUG_INTERACTION` verification module from the development scope.
    *   Repurpose the Drug catalog (`DRUG_DB`) purely for brand spelling corrections (fuzzy match during OCR scans).
*   **Alternatives Considered**:
    *   *Integrating external drug interaction API*: Rejected due to high licensing costs.
*   **Consequences**: Eliminates clinical warning liabilities; simplifies database lookups.
*   **Source**: `PROJECT_CONTEXT.md` Section 8.

---

## ADR-004: Decoupled Database Reference Architecture (Logical Reference over Physical Keys)
*   **Status**: `PLANNED`
*   **Context**: System DB stores sensitive patient clinical data. Drug DB stores static national catalog records.
*   **Problem**: Direct joins or physical foreign keys between these databases force them to be co-located, restricting scalability and violating isolation boundaries.
*   **Decision**:
    *   Implement logical referencing via text fields (`drug_id`).
    *   Enforce Backend API programmatic hydration to fetch and merge Drug DB details into the user JSON response payload.
*   **Alternatives Considered**:
    *   *Physical SQL Join*: Rejected because it tightly couples the System DB and static drug catalog.
*   **Consequences**: Increases database scalability; requires slightly more backend API processing logic.
*   **Source**: AISC'26 Proposal - Section 1: Database Isolation.

---

## ADR-005: Slowly Changing Dimensions (SCD Type 2) for Drug Catalog Versioning
*   **Status**: `PLANNED`
*   **Context**: National drug information updates dynamically but patient historical prescriptions must preserve version accuracy.
*   **Problem**: Direct updates overwrite previous properties, modifying historical prescription properties retroactively.
*   **Decision**:
    *   Implement Slowly Changing Dimensions (SCD Type 2) in the Drug DB.
    *   Add `ValidFrom`, `ValidTo`, and `IsCurrent` columns to keep historical validity version states.
*   **Alternatives Considered**:
    *   *Overwrite Database rows*: Rejected because it destroys historical diagnostic audit trails.
*   **Consequences**: Guarantees historical data consistency; increases static catalog row size over time.
*   **Source**: AISC'26 Proposal - Section 5: Giai đoạn 2.
