# Product Overview - MediTwin Platform

> [!NOTE]
> This document describes the product overview of the MediTwin ecosystem. It details the product concept, main modules, value propositions, and future product roadmap.

---

## 1. Product Vision & Value Proposition

MediTwin is a unified, data-driven personal and family health management platform. It transforms scattered healthcare data (paper prescriptions, lab results, vaccine schedules, and medication plans) into structured, actionable digital records.

### Core Value Propositions:
1.  **AI-assisted Medical Digitization**: Uses optical character recognition (OCR) and LLMs to digitize physical health records without tedious manual typing.
2.  **Offline-first Adherence**: Ensures that core tracking and reminder systems remain fully functional in poor connectivity settings.
3.  **Controlled Family Sharing**: Encourages family care by providing shared cabinets and shared progress tracking, while preserving strict privacy limits.
4.  **Verified Medical Knowledge**: Connects patients with certified medical professionals to eliminate internet disinformation.

---

## 2. Product Ecosystem

The MediTwin platform consists of three main applications:

```mermaid
graph TD
    PatientApp["📱 Patient Mobile App (MediTwinUI)"] <--> Backend["⚙️ Backend System (FastAPI)"]
    DoctorApp["📱 Doctor Mobile App (AdminDoctorUI)"] <--> Backend
    AdminWeb["🛡️ Admin Web Dashboard (AdminDoctorUI/admin_web)"] <--> Backend
    
    Backend <--> PostgresSystem[("PostgreSQL System DB")]
    Backend <--> PostgresDrug[("PostgreSQL Drug DB")]
    Backend <--> GeminiAPI["Google Gemini AI API"]
```

1.  **Patient Mobile App (`MediTwinUI`)**: High-performance Flutter application designed for daily family health tracking, AI assistance, offline medication schedule confirmation, and community interactions.
2.  **Doctor Mobile App (`AdminDoctorUI`)**: Specialized Flutter mobile layout allowing verified doctors to answer community questions, message patients, and request access to shared patient files.
3.  **Admin Web Dashboard (`AdminDoctorUI/admin_web`)**: Flutter Web application for system admins to manage user states, verify doctor credentials (approving licenses), edit topics, and moderate forum violation reports.

---

## 3. Product Modules

| Module Name | Main Purpose | Key Features |
| :--- | :--- | :--- |
| **Auth & Onboarding** | Secure registration and onboarding. | Role selection (Patient vs Doctor), login, license upload for doctors. |
| **Medication & Inventory** | Track personal/family cabinet stocks and intakes. | Medicine catalog, quantity adjustment, intake logs. |
| **Schedules & Reminders** | Remind and log drug intake schedules. | Daily schedule visualizer, offline local alerts, family notifications. |
| **Health Profile Digitization** | Digital storage for prescriptions, labs, and vaccines. | OCR upload, verified indicators database, clinical summaries. |
| **Family Care** | Remote management of dependents. | Shared medicine cabinets, profile sharing permissions. |
| **Community Forum** | General medical discussion Q&A. | Verified doctor badges, topic-based questions, nested comments. |
| **Consultation Chat** | Real-time patient-doctor messaging. | Record attachment in chat bubbles, chat requests. |
| **AI Assistant** | RAG-based explanation of yose-specific documents. | Consent checkbox gate, Gemini chat, query parsing. |
| **Admin Panel** | Overall system moderation. | Doctor verification, user account actions, violation review, topic CRUD. |

---

## 4. Product Roadmap & Future Enhancements

### Phase 1: UI/UX & Mock Data (Current State)
*   **Status**: `IMPLEMENTED`
*   Features: Fully built patient UI layouts and complete modernized doctor/admin layouts running with state providers and local mock repositories.

### Phase 2: Backend Integration & System DB Setup (Next Phase)
*   **Status**: `PLANNED`
*   Features: Implement FastAPI endpoints, migrate docker PostgreSQL databases, integrate SQLite caching and basic sync queue mechanism.

### Phase 3: AI Engine & Advanced Sync Engine
*   **Status**: `PLANNED`
*   Features: Integrate OpenCV/Tesseract OCR parsing pipeline, Gemini RAG gateway with session consents, and implement field-level conflict resolution.

### Future Expansion (Proposed Roadmap)
*   **Status**: `PROPOSED`
*   Features:
    1.  **AI Direct Pill/Box Scanner**: Allow users to scan physical pill packets to register stocks (as suggested by the user, moved to future enhancements).
    2.  **Wearable Data Integration**: Synchronize blood pressure, heart rate, and steps data directly from Apple Health / Google Fit.
    3.  **Pharmacy Refill Orders**: Partnerships with local certified pharmacies to order drug refills directly from the medication cabinet.
