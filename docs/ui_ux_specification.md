# MediAdmin UI/UX Specification

> [!NOTE]
> This document is the comprehensive, production-ready UI/UX specification for the MediAdmin mobile application, intended for normal users and Family members (excluding Doctor App and Admin Dashboard). It strictly follows Material Design 3 guidelines for Flutter.

---

## 1. Design Principles & Aesthetics

- **Minimal & Calm**: Healthcare can be stressful; the app should provide a calm, reassuring environment. Minimal clutter, generous white space.
- **Accessible & Elderly-Friendly**: High contrast, large touch targets (min 48x48dp), readable fonts, one-hand operation friendly.
- **Professional & Clean**: Similar to Apple Health or Google Fit.
- **Offline First & Privacy Centric**: Clear visual indicators for offline states and explicit permission dialogs before data sharing.
- **Fast & Intuitive**: Maximum 3 steps for common actions. Prefer Bottom Sheets, Swipes, Chips, Segmented Buttons, and FAB over navigating to new screens.

---

## 2. Color System

| Role | Color | Hex Code | Usage |
| :--- | :--- | :--- | :--- |
| **Primary** | Blue | `#1E88E5` | Main brand color, primary buttons, active states, FAB. |
| **Secondary** | White | `#FFFFFF` | Text on primary, secondary buttons. |
| **Accent** | Light Blue | `#E3F2FD` | Highlights, selected states, chip backgrounds. |
| **Background** | White | `#FFFFFF` | App background, bottom sheet background. |
| **Surface (Cards)** | Very Light Gray | `#F8F9FA` | Card backgrounds, list item backgrounds. |
| **Text Primary** | Dark Gray | `#212121` | Main headings, primary body text. |
| **Text Secondary** | Gray | `#757575` | Subtitles, helper text, empty state text. |
| **Success** | Green | `#43A047` | Confirmed reminders, success messages. |
| **Warning** | Orange | `#FB8C00` | Missing permissions, pending sync, missed pills. |
| **Danger/Error** | Red | `#E53935` | Destructive actions (delete), error states, allergies. |
| **Offline Indicator** | Gray | `#9E9E9E` | Offline mode banner, disabled states. |

> [!IMPORTANT]  
> Do not use gradients for Buttons or Cards. A very subtle gradient is ONLY permitted in Hero Sections or the main Header to add depth.

---

## 3. Design System & Typography

### Typography (Inter or Roboto)
- **H1 (Screen Title)**: 24sp, Semi-bold, Dark Gray
- **H2 (Section Header)**: 20sp, Medium, Dark Gray
- **H3 (Card Title)**: 18sp, Medium, Dark Gray
- **Body 1 (Main Text)**: 16sp, Regular, Dark Gray
- **Body 2 (Sub-text)**: 14sp, Regular, Gray
- **Caption (Hints/Dates)**: 12sp, Regular, Gray
- **Button Text**: 16sp, Medium, White (on Primary) or Primary (on Surface)

### Spacing & Metrics
- **Base padding/margin**: 16dp
- **Card padding**: 16dp
- **Spacing between sections**: 24dp
- **Corner Radius**: 
  - Cards & Dialogs: 16dp
  - Buttons: 12dp
  - Chips: 24dp (Fully rounded)
  - Bottom Sheet: 24dp (Top left/right)
- **Elevation**: 
  - Cards: 0dp (use subtle 1dp border `#EEEEEE` or flat on `#F8F9FA`)
  - FAB / Bottom Nav: 2dp (Material 3 standard)
  - Dialogs: 3dp

---

## 4. Component Library

- **Medicine Card**: Shows medicine name, type (Prescription/OTC/Custom), remaining quantity, and next reminder.
- **Inventory Stepper**: Minimal UI `[-] 12 [+]` directly on the card for quick quantity adjustment.
- **Prescription Card**: Shows doctor name, date, diagnosis, and list of medicines.
- **Lab Result Card**: Shows test name, date, summary, and status.
- **Family Card**: Shows member avatar, name, role (Manager/Member), and shared status.
- **Reminder Card**: Shows time, medicine name, dosage, and a button to mark as taken.
- **Doctor Card / Profile Header**: Shows avatar, verified badge, specialty, followers, and interaction buttons.
- **Chat Bubble**: Standard messaging bubble. Special embedded cards for sharing Health Records (Prescription, Lab Result, etc.).
- **Permission Card**: A toggle card explaining what data is being shared and with whom.
- **Offline Banner**: A subtle banner indicating "Offline mode. Data will sync when online."

---

## 5. Navigation Flow

```mermaid
graph TD
    Splash --> Onboarding
    Onboarding --> Login
    Login --> Home
    
    Home --> Medicine
    Home --> Reminders
    Home --> Family
    Home --> Community
    
    Medicine --> AddMedicineBottomSheet[Add Medicine]
    Medicine --> MedicineDetail
    
    Community --> Feed
    Community --> DoctorCenter
    Community --> Chats
    Community --> MyPosts
    
    DoctorCenter --> DoctorProfile
    DoctorProfile --> RequestChat
    RequestChat --> PrivateChat[Private Chat]
    
    DoctorProfile --> DoctorGroup[Doctor Group Chat]
    
    Home --> HealthProfile
    HealthProfile --> LabResults
    HealthProfile --> Vaccines
    
    Home --> AIAssistant[AI Assistant]
```

### Bottom Navigation (Main App)
1. **Home**: Dashboard, Summary, Reminders for today.
2. **Health**: Medicines, Prescriptions, Lab Results, Vaccines, Health Profile.
3. **Family**: Family members, shared cabinets, permissions.
4. **Community**: Feed, Doctor Center, Chats, My Posts.
5. **AI**: Quick access to AI Assistant.

---

## 6. Detailed Screen Specifications

### 6.1 Home Dashboard
- **Purpose**: Quick overview of today's health tasks and summaries.
- **Components**:
  - **AppBar**: Welcome message, Avatar (links to Settings), Notification bell.
  - **Body**: 
    - "Today's Reminders": Horizontal scroll of Reminder Cards.
    - "Health Summary": Grid of Statistic Cards.
  - **FAB**: "Add New" (Opens Bottom Sheet: Medicine, Prescription, Lab Result, Vaccine).

### 6.2 Medicine List & Inventory
- **Purpose**: View all medicines, monitor stock levels easily.
- **Components**:
  - **Body**: List of Medicine Cards.
  - **Inventory UX**: Each card has a direct quantity modifier: `[-] 12 [+]` stepper. No need to open a separate form to update stock.
  - **Add Stock Bottom Sheet**: Quick chips `+5`, `+10`, `+20` and `Custom Input`.
- **Interactions**: When confirming a reminder (marking pill as taken), the system automatically prompts or silently deducts the corresponding amount from the inventory.

### 6.3 Add Medicine (Bottom Sheet / Quick Flow)
- **Purpose**: Input new medicine data using maximum 3 steps. NO OCR for direct medicine entry.
- **Flow**:
  1. **Select Type** (Segmented Button): 
     - **Prescription Medicine**: Linked to a prescription. Needs doctor info, dose, strict schedule.
     - **OTC Medicine**: Self-purchased (e.g., Panadol). Needs name, quantity, optional schedule.
     - **Custom Medicine**: For unknown names (e.g., "Thuốc đau đầu").
  2. **Custom Medicine Specifics**:
     - Form: Custom Name, Shape (Pill/Capsule/Liquid), Color Picker, Notes, Photo attachment. (Bypasses Database search).
  3. **Input Method**: Search Database or Manual Entry.

### 6.4 OCR Input Flow
- **Note**: OCR is strictly an **input method** for **Prescriptions** and **Lab Results** only.
- **Flow**: FAB -> Add Prescription -> Option: "Scan Document (OCR)" -> Camera -> Extracts data -> Pre-fills form -> User verifies/edits -> Saves.

### 6.5 Community (Tabs)
- **Purpose**: Expand healthcare ecosystem by connecting users with doctors.
- **Tabs**:
  1. **Feed**: General Q&A, user posts, and highlighted doctor answers.
  2. **Doctor Center**: List of verified doctors, search by specialty. Tap to view Doctor Profile.
  3. **Chats**: List of active Private Chats and joined Doctor Groups.
  4. **My Posts**: User's own history of questions and posts.

### 6.6 Doctor Profile & Chat Request
- **Purpose**: View professional info and initiate contact.
- **Components**:
  - **Header**: Avatar, Verified Badge (Blue Shield), Specialty.
  - **Buttons**: `Follow`, `Join Group`, `Request Private Chat`.
  - **Body**: Doctor's articles, pinned posts.
- **Request Chat Flow**: User taps "Request Private Chat" -> Bottom Sheet asks for reason -> Send Request. The user **cannot** message freely until the doctor Accepts.

### 6.7 Chat Screens (Private & Doctor Group)
- **Doctor Group**: Public/Broadcast group. Doctor can pin messages and send announcements. Users can ask questions.
- **Private Chat**: 1-on-1 messaging (Messenger style).
  - **Features**: Text, Emoji, Send Image/File, Read Receipts.
  - **Share Health Record (+ Icon)**: 
    - Tap `+` -> Opens Bottom Sheet "Share Data".
    - Options: Prescription, Medicine, Lab Result, Health Profile, Vaccination, Photo, File.
    - Selected data renders as a neat embedded Card in the chat bubble.
    - **Strict Privacy**: The doctor can *only* see the data explicitly shared in this chat. They cannot access the user's full profile automatically.

### 6.8 AI Assistant Privacy Selection & Chat
- **Purpose**: Ask AI health questions with strict privacy control.
- **Components**:
  - **Privacy Selection Bottom Sheet**: Checkboxes `[ ] Current Medicines`, `[ ] Lab Results`. Data is only used for the session.
  - **Chat Screen**: Standard chat bubbles.

### 6.9 Family Management
- **Purpose**: Manage family members and shared data.
- **Components**:
  - **Permissions**: Toggles for "Share Medicine Cabinet", "Share Lab Results". Family members only see what is shared.

### 6.10 State Management & Offline Handling
- **Offline First**: Reads/Writes handled via local SQLite. Online sync happens in background.
- **Empty States**: Clear text with CTA (e.g., "You haven't added any medicines yet.").
- **Loading States**: Skeleton loaders. Prefer bottom sheets over new screens to keep context.
- **Error States**: Non-intrusive Snackbars.
