# System Architecture & Technical Baseline - MediTwin

> [!NOTE]
> This document defines the technical architecture of the MediTwin platform. It serves as the baseline for implementation, describing responsibilities, boundaries, inputs, outputs, and failure handling of each major system component.

---

## 1. High-Level Architecture Overview

MediTwin is designed around a multi-tier client-server architecture with an **Offline-First local storage** model.

```mermaid
graph TD
    subgraph Clients (Mobile & Web)
        PatientApp["📱 Patient Mobile App (MediTwinUI - Flutter)"]
        DoctorApp["📱 Doctor Mobile App (AdminDoctorUI - Flutter)"]
        AdminWeb["🛡️ Admin Web Dashboard (admin_web - Flutter Web)"]
    end
    
    subgraph System Gateway & API Server (FastAPI)
        AuthService["🔐 Auth & RBAC Service"]
        SyncEngine["🔄 Synchronization Engine"]
        AudioGateway["🎙️ Audio Gateway (VOSK STT & TTS)"]
        ForumService["💬 Forum & Websocket Chat Engine"]
    end
    
    subgraph Background Processing Workers
        OCRWorker["👁️ OCR Processing Worker (OpenCV & Tesseract)"]
        SchedulerWorker["⏰ Celery Beat Notification Scheduler"]
    end
    
    subgraph Databases & Cloud
        PostgresSystem[("PostgreSQL 1: System DB")]
        PostgresDrug[("PostgreSQL 2: National Drug DB")]
        FirebaseFCM["Firebase Cloud Messaging (FCM)"]
        GeminiAPI["Google Gemini LLM (RAG Engine)"]
    end
    
    %% Connections
    PatientApp & DoctorApp & AdminWeb <--> AuthService
    PatientApp & DoctorApp <--> SyncEngine
    PatientApp & DoctorApp <--> AudioGateway
    PatientApp & DoctorApp <--> ForumService
    
    SyncEngine <--> PostgresSystem
    ForumService <--> PostgresSystem
    OCRWorker <--> PostgresDrug
    OCRWorker <--> PostgresSystem
    SchedulerWorker --> FirebaseFCM
    AudioGateway <--> GeminiAPI
```

---

## 2. Component Specifications (Technical Baseline)

### 2.1. Synchronization Engine (SyncEngine)
*   **Responsibility**: Synchronize offline logs from client SQLite tables to System PostgreSQL, resolving version conflicts at field level.
*   **System Boundary**: Interfaces with mobile client SQLite databases via HTTP endpoints and System PostgreSQL DB.
*   **Inputs**:
    *   `CHANGE_LOG` array payload containing record IDs, target tables, changed fields, old values, new values, and `ChangedAt` timestamps.
*   **Outputs**:
    *   Success confirmation (HTTP 200) with server timestamp OR conflict error (HTTP 409) listing the conflicting database fields.
*   **Data Flow**: Client posts queue -> SyncEngine queries matching record in PostgreSQL -> Compares `updated_at` -> Performs merge or triggers conflict response.
*   **Failure Handling**: If SQL update fails, SyncEngine rolls back transactions and flags queue item status as `failed` in the response payload.

### 2.2. OCR Document Processor (OCRWorker)
*   **Responsibility**: Receive document scans, perform visual deskewing/binarization, run character extraction, and query Drug DB to normalize drug strings.
*   **System Boundary**: Asynchronous Celery task processing files uploaded to secure S3 storage, updating System DB jobs.
*   **Inputs**:
    *   Multipart form file (JPEG/PNG image), Document Type (Prescription or Lab Result), User ID.
*   **Outputs**:
    *   JSON dictionary containing normalized doctor names, facility, diagnosis, and drug/indicator arrays matching Drug DB keys.
*   **Data Flow**: Client uploads photo -> OCRWorker saves file -> Executes binarization via OpenCV -> OCR extraction via Tesseract -> Queries PostgreSQL Drug DB using pg_trgm trigram similarity -> Returns candidate JSON.
*   **Failure Handling**: If confidence scores are low (average word confidence < 40%), returns candidate fields flagged with `low_confidence = true` to ensure the client verification form forces a manual review.

### 2.3. Voice & AI RAG Gateway (AudioGateway & AIRAGService)
*   **Responsibility**: Process user queries (text or voice), validate 24-hour unexpired session consent tokens in `AI_CONSENT`, retrieve authorized health profile context, construct prompt with clinical safety guardrails, query Google Gemini API, and return responses with mandatory medical disclaimers.
*   **System Boundary**: Interfaces with Gemini API, `ai_consents`, System PostgreSQL DB, and client apps.
*   **Inputs**:
    *   Query text (or WAV audio byte stream), Active Session ID, User ID.
*   **Outputs**:
    *   Structured AI response text with reference citations and safety disclaimer (plus synthesized audio for voice requests).
*   **Data Flow**: Client submits query $\rightarrow$ Backend checks `AI_CONSENT` expiration (24h) $\rightarrow$ Ingests allowed patient context JSON $\rightarrow$ Constructs grounded prompt $\rightarrow$ Calls Gemini API $\rightarrow$ Returns verified response.
*   **Failure Handling**: If Gemini API limit is exceeded or offline, falls back to a locally cached medical knowledge template: *"Hệ thống AI tạm thời gián đoạn. Vui lòng tham khảo ý kiến Bác sĩ hoặc Dược sĩ."*
*   **Security Implication**: Zero PII (Full Name, Phone, Email) sent to third-party LLMs. Context data is ephemeral in server memory and not retained for AI training.

---

## 3. Offline-First Two-Way Batch Synchronization Flow

```mermaid
sequenceDiagram
    autonumber
    actor User as User (Patient / Caregiver)
    participant ClientDB as Client SQLite (Offline Store)
    participant SyncEngine as Client Sync Manager
    participant Backend as FastAPI Sync API (/api/sync)
    participant ServerDB as Server PostgreSQL (System DB)

    Note over User, ClientDB: 1. Offline Mutations (Intake log, stock change)
    User->>ClientDB: Confirm Dose Taken (UC13) / Update Stock (UC03)
    ClientDB->>ClientDB: Write INTAKE_LOG & CABINET_ITEM
    ClientDB->>ClientDB: Append row to CHANGE_LOG (status='pending')

    Note over SyncEngine, ServerDB: 2. Network Restored -> Two-Way Batch Sync
    SyncEngine->>SyncEngine: Detect Online State
    SyncEngine->>ClientDB: Read all 'pending' CHANGE_LOG records
    SyncEngine->>Backend: POST /api/sync/push (Batch payload with DeviceID, Logs)
    
    Backend->>ServerDB: Begin DB Transaction
    loop For each change_log item
        Backend->>ServerDB: Query current record & check updated_at
        alt No Conflict (Server timestamp <= OldValue timestamp)
            Backend->>ServerDB: Apply Update / Insert & log audit
        else Conflict Detected (Field modified concurrently on server)
            Backend->>Backend: Flag item as 'conflict' with diff payload
        end
    end
    Backend->>ServerDB: Commit Transaction
    Backend-->>SyncEngine: Return 200 OK (Applied IDs, Conflicts list, ServerTime)
    
    SyncEngine->>ClientDB: Mark applied logs as 'synced' / prompt user if conflict
    
    SyncEngine->>Backend: GET /api/sync/pull?since={last_sync_timestamp}
    Backend->>ServerDB: Query records changed since timestamp
    ServerDB-->>Backend: Delta records dataset
    Backend-->>SyncEngine: Return delta JSON payload
    SyncEngine->>ClientDB: Apply server deltas to local SQLite tables
    SyncEngine->>ClientDB: Update sync_meta.last_synced_at = ServerTime
```

