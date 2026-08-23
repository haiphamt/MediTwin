# MediTwin UI/UX Specification

> [!NOTE]
> This document is the comprehensive, production-ready UI/UX specification for the MediTwin mobile application, intended for normal users and Family members (excluding Doctor App and Admin Dashboard). It strictly follows Material Design 3 guidelines for Flutter.

---

## 1. Design Principles & Aesthetics (Nguyên tắc thiết kế)

### 1.1 Nguyên tắc thiết kế cốt lõi
* **Offline First:** Đảm bảo các chức năng cốt lõi (tra cứu tủ thuốc, kiểm tra hồ sơ sức khỏe và nhận thông báo nhắc uống thuốc) luôn khả dụng trên thiết bị cục bộ mà không cần kết nối Internet.
* **User Owns Data (Người dùng sở hữu dữ liệu):** Người dùng là chủ sở hữu tuyệt đối của thông tin y khoa của mình. Hệ thống không sử dụng dữ liệu cho mục đích khác nếu không có sự đồng ý của họ.
* **Privacy by Default (Riêng tư mặc định):** Mọi hồ sơ sức khỏe đều được bảo vệ riêng tư theo mặc định. Việc chia sẻ thông tin luôn cần hành động cấp quyền rõ ràng từ người dùng.
* **Explicit Permission (Cấp quyền tường minh):** AI đọc đơn thuốc, chia sẻ dữ liệu cho Bác sĩ hay thành viên Gia đình đều phải qua bước người dùng bật quyền và có thể thu hồi quyền bất kỳ lúc nào.
* **AI is Assistant, Not Doctor (AI là Trợ lý, không phải Bác sĩ):** AI chỉ đóng vai trò giải thích thuật ngữ, tóm tắt kết quả xét nghiệm, không đưa ra chẩn đoán y khoa hay kê đơn. Sau khi hoàn thành phiên làm việc, quyền truy cập dữ liệu tạm thời của AI sẽ hết hiệu lực.
* **Family-based Healthcare (Chăm sóc sức khỏe gia đình):** Cho phép một người dùng tạo hoặc tham gia nhiều gia đình để quản lý tủ thuốc chung, nhưng dữ liệu sức khỏe cá nhân chỉ hiển thị khi có sự đồng ý.

### 1.2 Phong cách thiết kế giao diện
* **Minimal & Calm (Tối giản & Trầm tĩnh):** Tránh các yếu tố giao diện phức tạp, nhiều màu sắc gây căng thẳng cho người bệnh. Thiết kế nhiều khoảng trắng (spacing 24dp) đem lại sự an tâm.
* **Accessible & Elderly-Friendly (Thân thiện & Dễ tiếp cận):** Sử dụng phông chữ rõ ràng, độ tương phản màu sắc cao, touch target tối thiểu `48dp` và tối ưu hóa cho việc thao tác bằng một tay.
* **Professional & Clean (Chuyên nghiệp & Sạch sẽ):** Phong cách bố cục hiện đại tương tự Apple Health hoặc Google Fit.
* **Fast & Intuitive (Nhanh & Trực quan):** Hoàn thành các thao tác chính trong tối đa 3 bước. Ưu tiên sử dụng Bottom Sheet để thực hiện các thao tác phụ thay vì chuyển màn hình mới.

### 1.3 Vai trò người dùng trên hệ thống (User Roles)
* **User (Người dùng thường):** Quản lý tủ thuốc cá nhân, hồ sơ sức khỏe, hỏi đáp AI Assistant, tham gia Community & Family.
* **Family Manager (Quản lý gia đình):** Có toàn quyền của User, cộng thêm quyền tạo Family, mời/xóa thành viên, phân quyền truy cập tủ thuốc/xét nghiệm.
* **Family Member (Thành viên gia đình):** Quản lý hồ sơ cá nhân, tham gia Family và chia sẻ dữ liệu theo quyền được cấp.
* **Doctor (Bác sĩ đã xác minh):** Đăng bài chuyên môn trên Community, xem hồ sơ bệnh án khi được bệnh nhân chia sẻ tường minh.
* **Admin (Quản trị viên):** Quản lý người dùng, duyệt hồ sơ bác sĩ (cấp tích xanh), kiểm duyệt bài viết Community.

---

## 2. Color System

| Role | Color | Hex Code | Usage |
| :--- | :--- | :--- | :--- |
| **Primary** | Modern Blue | `#5B8DEF` | Main brand color, primary buttons, active states, FAB. |
| **Secondary** | Pastel Blue | `#99C2FF` | Selection highlights, secondary indicators. |
| **Accent** | Light Blue | `#E6F0FF` | Active states background, selected chip background. |
| **Background** | Slate 50 | `#F8FAFC` | App background with a slight cool tint. |
| **Surface (Cards)** | White | `#FFFFFF` | Card backgrounds, list item backgrounds, bottom sheets. |
| **Text Primary** | Slate 800 | `#1E293B` | Main headings, primary body text. |
| **Text Secondary**| Slate 500 | `#64748B` | Subtitles, helper text, empty state text. |
| **Success** | Soft Green | `#81C784` | Confirmed reminders, success messages. |
| **Warning** | Soft Orange | `#FFB74D` | Missing permissions, pending sync, missed pills. |
| **Danger/Error** | Soft Red | `#EF8B8B` | Destructive actions (delete), error states, allergies. |
| **Offline Indicator**| Slate 400 | `#94A3B8` | Offline mode banner, disabled states. |
| **Border** | Slate 200 | `#E2E8F0` | Thin lines separating sections/cards. |

> [!IMPORTANT]  
> Do not use gradients for Buttons or Cards. A very subtle gradient is ONLY permitted in Hero Sections or the main Header to add depth.

---

## 3. Design System & Typography

### Typography (Inter or Roboto)
- **H1 (Screen Title)**: 32sp, Bold, Slate 800 (displayLarge)
- **H2 (Section Header)**: 22sp, Semi-bold, Slate 800 (headlineSmall)
- **H3 (Card Title)**: 18sp, Bold, Slate 800 (titleLarge)
- **Body 1 (Main Text)**: 16sp, Regular, Slate 800 (bodyLarge)
- **Body 2 (Sub-text)**: 15sp, Medium, Slate 500 (bodyMedium)
- **Caption (Hints/Dates)**: 13sp, Medium, Slate 500 (labelSmall)
- **Button Text**: 16sp, Semi-bold, White (on Primary) or Slate 800 (on Surface) (labelLarge)

### Spacing & Metrics
- **Base padding/margin**: 24dp (AppConstants.padding)
- **Card padding**: 16dp
- **Spacing between sections**: 32dp (AppConstants.spacingSection)
- **Corner Radius**: 
  - Cards & Dialogs: 28dp (AppConstants.radiusCard)
  - Buttons: 100dp (AppConstants.radiusButton - Stadium border)
  - Chips: 24dp (AppConstants.radiusChip)
  - Bottom Sheet: 36dp (AppConstants.radiusBottomSheet - top left/right)
- **Elevation & Shadows**: 
  - Được phép sử dụng bóng đổ (shadow/elevation) khi phù hợp để biểu thị cấu trúc nổi và phân tầng giao diện (chẳng hạn như bottom sheets, hộp thoại dialog, menu dropdown, nút trạng thái hoặc card cần nổi bật), miễn là có chủ đích thiết kế rõ ràng và không lạm dụng để tránh làm rối mắt.
  - Các thẻ card mặc định: Có thể hiển thị phẳng với viền mỏng 1dp màu `#E2E8F0` hoặc sử dụng bóng đổ cực nhẹ (subtle shadow) để tạo chiều sâu tinh tế.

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
  - **Shared Medicine Cabinet**: Allows members to share their personal medicine cabinet (prescriptions & OTC list in `VIEW_ONLY` mode) with others. Viewers can check the shared cabinet and toggle medication reminders for the sharing member.

### 6.10 State Management & Offline Handling
- **Offline First**: Reads/Writes handled via local SQLite. Online sync happens in background.
- **Empty States**: Clear text with CTA (e.g., "You haven't added any medicines yet.").
- **Loading States**: Skeleton loaders. Prefer bottom sheets over new screens to keep context.
- **Error States**: Non-intrusive Snackbars.
