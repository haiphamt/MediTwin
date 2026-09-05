# 🏥 MediTwin — Hệ Thống Y Tế Thông Minh & Cổng Bác Sĩ / Quản Trị Viên

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/State_Management-Riverpod_2.6-blueviolet)](https://riverpod.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean_Architecture-green)](https://docs.flutter.dev)
[![Branch](https://img.shields.io/badge/Branch-admin--doctor--ui-1E88E5)](#)

**MediTwin** là nền tảng quản lý sức khỏe cá nhân và gia đình theo hướng lấy dữ liệu làm trung tâm (Data-centric) và Offline-First. Hệ thống chuẩn hóa hồ sơ y tế phân tán, hỗ trợ tủ thuốc gia đình, kết nối người bệnh với mạng lưới bác sĩ chuyên khoa đã qua xác thực và tích hợp trợ lý AI thông minh.

---

## 📌 Phạm Vi Triển Khai Trong Nhánh Này (`admin-doctor-ui`)

Nhánh này chịu trách nhiệm xây dựng toàn bộ giao diện, luồng nghiệp vụ và trạng thái cho 2 vai trò trọng tâm:
1. 👨‍⚕️ **Ứng dụng Mobile — Phân hệ Bác sĩ (Doctor Portal)**
2. 🛡️ **Ứng dụng Web — Cổng Quản trị viên (Admin Portal)**

> ⚠️ **Lưu ý cho thành viên nhóm**: Phân hệ Bệnh nhân (*Patient App*) do thành viên khác phụ trách. Vui lòng không sửa đổi các file nghiệp vụ của bệnh nhân khi merge nhánh.

---

## 🌟 Tính Năng Chính Đã Hoàn Thiện

### 1. 📱 Phân Hệ Bác Sĩ (Doctor Mobile App)

*   **🔐 Xác thực & Xác minh hành nghề (Doctor Verification)**:
    *   *Luồng 1 (Bệnh viện liên kết)*: Tự động kích hoạt trạng thái Verified khi thuộc danh sách đối tác.
    *   *Luồng 2 (Bác sĩ độc lập)*: Form tải lên CCCD, Chứng chỉ hành nghề, Giấy xác nhận công tác để Admin xét duyệt.
    *   *Điều hướng thông minh*: Tự động giới hạn truy cập và hiển thị thẻ trạng thái (*Chờ duyệt / Đã xác thực / Bị từ chối*) trước khi mở toàn bộ tính năng.
*   **📊 Bảng điều khiển Bác sĩ (Doctor Dashboard / Home)**:
    *   Thống kê KPI nhanh: Số ca tư vấn đang hoạt động, câu hỏi diễn đàn chờ phản hồi, điểm đánh giá.
    *   Danh sách hoạt động và lối tắt thao tác nhanh (Tạo trao đổi, Xem lịch trình, Kiểm tra thông báo).
*   **💬 Hệ thống Tư vấn & Nhắn tin (Doctor Chat)**:
    *   Khởi tạo lời mời trò chuyện trực tiếp đến bệnh nhân theo tên/SĐT.
    *   Xử lý 2 trạng thái hội thoại: *Đang chờ phản hồi (Pending)* và *Đang trò chuyện (Active)*.
    *   Giao diện chat chi tiết kèm chức năng báo cáo vi phạm (`VIOLATION_REPORT`) và bảo vệ quyền riêng tư.
*   **🩺 Diễn đàn Y khoa & Cộng đồng (Forum)**:
    *   Danh sách câu hỏi chuyên môn từ người bệnh kèm bộ lọc đa tầng (*Tất cả / Chưa trả lời / Đã trả lời*).
    *   Bác sĩ đã xác thực trả lời câu hỏi sẽ tự động gắn **Huy hiệu Bác sĩ Chuyên khoa**.
*   **👥 Danh sách Bệnh nhân Quản lý (Doctor Patients)**:
    *   Xem danh sách các bệnh nhân đã cấp quyền chia sẻ hồ sơ qua cơ chế `PROFILE_SHARE`.
    *   Xem tóm tắt thông tin sức khỏe, tiền sử bệnh án và đơn thuốc khi được bệnh nhân cho phép.
*   **⚙️ Quản lý Hồ sơ Bác sĩ (Doctor Profile)**:
    *   Cập nhật thông tin cá nhân, chuyên khoa, nơi công tác.
    *   Quản lý chứng chỉ hành nghề, cài đặt thông báo, hướng dẫn bác sĩ và đăng xuất.

---

### 2. 🛡️ Phân Hệ Quản Trị Viên (Admin Web Portal - `admin_web/`)

*   **📈 Dashboard Phân tích**: Biểu đồ trực quan theo dõi lượng người dùng mới đăng ký theo ngày phân theo Role (`fl_chart`), tỷ lệ bác sĩ đã xác minh.
*   **✅ Duyệt Chứng chỉ Bác sĩ**: Bảng danh sách hồ sơ hành nghề chờ phê duyệt, xem chi tiết ảnh chứng chỉ và thao tác Duyệt / Từ chối.
*   **👤 Quản lý Người dùng Toàn hệ thống**: Kích hoạt / Khóa tài khoản (`active`/`disabled`) độc lập với trạng thái hành nghề.
*   **🚨 Kiểm duyệt Diễn đàn & Xử lý Báo cáo**: Tiếp nhận báo cáo vi phạm tin nhắn/bài viết và thực hiện chế tài xử lý.

---

### 3. ✨ Trải Nghiệm UI/UX & Animation Nâng Cao

*   **Micro-Interactions**: Cảm ứng chạm phản hồi xúc giác nhẹ (`scale 0.975x` khi nhấn nút/card, `scale 1.015x` khi hover chuột trên desktop/web).
*   **Staggered Fade-Slide Entry**: Hiệu ứng chuyển động xuất hiện tuần tự mượt mà (`AppFadeSlide`) trên toàn bộ danh sách và màn hình chính.
*   **Floating Dock Navigation**: Thanh điều hướng dạng Island Dock viên nang bo tròn nổi, tích hợp huy hiệu số lượng thông báo (`badge count`).
*   **Design Tokens Chuẩn hóa**: Đồng bộ 100% màu sắc và khoảng cách theo `DESIGN.md` (3 cấp độ cảnh báo: `Major` = Đỏ, `Moderate` = Vàng, `Minor` = Xám).

---

## 📂 Cấu Trúc Thư Mục Dự Án (Clean Architecture)

```text
AISC26/
├── lib/
│   ├── app/
│   │   ├── routes/              # Cấu hình GoRouter điều hướng và kiểm soát quyền truy cập
│   │   └── theme/               # Design Tokens (AppColors, AppSpacing, Typography)
│   ├── core/
│   │   └── widgets/             # Reusable UI (AppHeader, AppCard, AppBottomNav, AppFadeSlide, EmptyState...)
│   └── features/
│       ├── auth/                # Đăng nhập, Đăng ký bác sĩ, Auth Provider
│       ├── home/                # Dashboard Bác sĩ, KPI Cards, Hoạt động gần đây
│       ├── chat/                # Danh sách tin nhắn, Cuộc trò chuyện mới, Chat Detail
│       ├── forum/               # Diễn đàn, Thảo luận, Bình luận có badge bác sĩ
│       ├── doctor_patients/     # Quản lý danh sách bệnh nhân được chia sẻ hồ sơ
│       ├── verification/        # Màn hình & Widget tải lên / xét duyệt chứng chỉ
│       ├── profile/             # Thông tin cá nhân, Chứng chỉ, Cài đặt bác sĩ
│       └── notification/        # Danh sách thông báo hệ thống
├── admin_web/                   # Cổng Web Quản trị riêng biệt (Flutter Web)
│   └── lib/
│       └── features/            # Dashboard, User Management, Doctor Approval, Moderation
├── assets/                      # Hình ảnh minh họa, icon và tài nguyên đồ họa
├── CSDL.md                      # Đặc tả thiết kế Cơ sở dữ liệu chuẩn
├── DESIGN.md                    # Quy chuẩn thiết kế UI/UX & Design Tokens
└── PROJECT_CONTEXT.md           # Tài liệu bối cảnh và quy tắc nghiệp vụ hệ thống
```

---

## 🚀 Hướng Dẫn Cài Đặt & Chạy Ứng Dụng

### 📋 Yêu cầu tiên quyết
*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (Khuyến nghị bản `>= 3.12.0`)
*   [Dart SDK](https://dart.dev/get-dart)
*   Trình duyệt Google Chrome (để chạy Web) hoặc Thiết bị Android/iOS/Giả lập.

---

### 1️⃣ Khởi chạy Ứng dụng Bác Sĩ (Doctor Mobile App)

```bash
# 1. Di chuyển vào thư mục gốc của dự án
cd AISC26

# 2. Cài đặt các thư viện cần thiết
flutter pub get

# 3. Chạy ứng dụng trên trình duyệt Chrome (Preview)
flutter run -d chrome

# Hoặc chạy trên thiết bị Android/iOS kết nối
flutter run
```

---

### 2️⃣ Khởi chạy Cổng Quản Trị (Admin Web Portal)

```bash
# 1. Di chuyển vào thư mục admin_web
cd admin_web

# 2. Cài đặt dependencies cho portal admin
flutter pub get

# 3. Khởi chạy trên Chrome
flutter run -d chrome
```

---

## 🔑 Dữ Liệu Tài Khoản Thử Nghiệm (Demo Credentials)

| Vai trò | Email / Tài khoản | Trạng thái mặc định | Mô tả trải nghiệm |
|---|---|---|---|
| **Bác sĩ đã duyệt** | `bs.minhtri@meditwin.vn` | `Verified` | Toàn quyền sử dụng Dashboard, Chat, Trả lời Forum có huy hiệu |
| **Bác sĩ chờ duyệt** | `bs.hoangnam@meditwin.vn` | `Pending` | Chặn truy cập tab chính, hiển thị trạng thái chờ xét duyệt chứng chỉ |
| **Quản trị viên** | `admin@meditwin.vn` | `Admin` | Đăng nhập Admin Web duyệt chứng chỉ, khóa/mở khóa tài khoản |

PASSWORD: 12345
---

## 🛠️ Quy Tắc Đóng Góp & Commit (Branch Rules)

1. **State Management**: Sử dụng `Flutter Riverpod` cho toàn bộ dự án.
2. **Kiến trúc phân lớp**: Mọi module phân chia rõ `presentation/`, `application/`, `data/` & `domain/`.
3. **Quy tắc màu cảnh báo**: Sử dụng đúng 3 mức màu: `MAJOR` = Đỏ (`#EF4444`), `MODERATE` = Vàng (`#F59E0B`), `MINOR` = Xám (`#94A3B8`).
4. **Kiểm tra cú pháp trước khi push**:
   ```bash
   flutter analyze
   ```

---
*Phát triển bởi Đội ngũ MediTwin — Sức Khỏe Cho Mọi Gia Đình.*
