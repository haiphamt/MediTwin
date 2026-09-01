# Định Nghĩa Vai Trò, Tác Nhân & Phân Quyền (Actors, Roles & Permissions)

> [!IMPORTANT]
> Tài liệu này chuẩn hóa mô hình phân quyền đa tầng của nền tảng **MediTwin**, phân định rõ ràng giữa **Vai trò Hệ thống (System Global Role)**, **Vai trò Ngữ cảnh Gia đình (Contextual Family Role)** và **Trạng thái Thực thể (Entity Statuses)** nhằm đảm bảo an toàn dữ liệu và quyền riêng tư y tế.

---

## 1. Mô hình Phân cấp Tác nhân (Actor & Role Model)

Hệ thống phân tách quyền hạn theo 3 tầng độc lập:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. SYSTEM GLOBAL ROLES (Vai trò Tài khoản Toàn cục)                         │
│    • User (Patient)        • Doctor                • System Admin           │
├─────────────────────────────────────────────────────────────────────────────┤
│ 2. CONTEXTUAL FAMILY ROLES (Vai trò Ngữ cảnh trong từng Nhóm Gia đình)      │
│    • Family Manager        • Family Member         • Dependent (Thụ động)   │
│    • Caregiver (Người chăm sóc đại diện với quyền CanManage)                │
├─────────────────────────────────────────────────────────────────────────────┤
│ 3. SYSTEM ACTORS (Tác nhân Tự động hóa)                                     │
│    • Notification Engine   • Sync Engine           • Rule Audit Service     │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Chi tiết các Tác nhân Hệ thống (System Actors)

### 2.1. User (Người dùng / Bệnh nhân)
* **Mô tả**: Mọi cá nhân đăng ký tài khoản trên ứng dụng di động `MediTwinUI` để quản lý việc uống thuốc của bản thân.
* **Trách nhiệm & Quyền hạn cốt lõi**:
  * Toàn quyền quản lý Tủ thuốc cá nhân (thêm, sửa, xóa, theo dõi tồn kho, hạn sử dụng).
  * Quản lý Đơn thuốc cá nhân (chụp ảnh quét OCR, xác minh kết quả, lưu đơn thuốc).
  * Thiết lập Lịch trình uống thuốc và nhận Thông báo nhắc nhở đúng giờ.
  * Xác nhận Nhật ký uống thuốc (`Taken`, `Taken Late`, `Skipped`).
  * Xem báo cáo Chỉ số tuân thủ (`Adherence Rate`) và Chuỗi ngày liên tục (`Adherence Streak`).
  * Chủ động cấp/thu hồi quyền truy cập tạm thời cho Trợ lý AI (24h) hoặc đính kèm thẻ đơn thuốc cho Bác sĩ.

### 2.2. Doctor (Bác sĩ Chuyên môn)
* **Mô tả**: Chuyên gia y tế có chứng chỉ hành nghề đăng ký tài khoản trên ứng dụng `AdminDoctorUI` và được Quản trị viên phê duyệt trạng thái `Verified`.
* **Trách nhiệm & Quyền hạn cốt lõi**:
  * Trả lời thắc mắc của người dùng trên Diễn đàn Hỏi đáp y tế (câu trả lời được gắn **Huy hiệu Bác sĩ Chuyên khoa**).
  * Nhận yêu cầu và nhắn tin tư vấn 1-1 với Bệnh nhân.
  * Chỉ được xem Đơn thuốc hoặc Lịch dùng thuốc của Bệnh nhân khi Bệnh nhân chủ động đính kèm **Thẻ dữ liệu chia sẻ (Shared Medical Card)** vào phòng chat. Tuyệt đối không có quyền tự ý truy lục hồ sơ của người dùng.
  * *Ràng buộc trạng thái*: Bác sĩ ở trạng thái `Pending` (chờ duyệt), `Rejected` (bị từ chối) hoặc `Suspended` (bị đình chỉ) sẽ bị khóa toàn bộ quyền tư vấn và gắn badge.

### 2.3. System Admin (Quản trị viên Hệ thống)
* **Mô tả**: Nhân sự vận hành hệ thống truy cập qua cổng Web Quản trị (`admin_web`).
* **Trách nhiệm & Quyền hạn cốt lõi**:
  * Xét duyệt hồ sơ chứng chỉ hành nghề của Bác sĩ (Phê duyệt / Từ chối kèm lý do).
  * Khóa (`disabled`) hoặc Mở khóa (`active`) tài khoản người dùng vi phạm quy chuẩn cộng đồng.
  * Quản trị Danh mục Dược tham chiếu (Import danh mục thuốc Bộ Y Tế, cập nhật SCD Type 2).
  * Giám sát hệ thống và tiếp nhận báo cáo vi phạm nội dung.

### 2.4. System Automated Services (Tác nhân Hệ thống Tự động)
* **Notification Engine**: Tự động kích hoạt thông báo nhắc nhở uống thuốc theo đúng lịch trình cài đặt trên thiết bị (hỗ trợ nhắc Offline) và gửi cảnh báo khẩn cấp **Caregiver Alert**.
* **Sync Engine**: Tự động phát hiện kết nối mạng để đẩy các bản ghi `CHANGE_LOG` cục bộ (SQLite) lên máy chủ (PostgreSQL) theo cơ chế hàng đợi hai chiều.

---

## 3. Chi tiết các Vai trò Ngữ cảnh Gia đình (Contextual Family Roles)

Một người dùng có thể đóng các vai trò khác nhau trong các nhóm gia đình khác nhau:

### 3.1. Family Manager (Người Quản lý Gia đình)
* **Mô tả**: Người dùng đứng ra tạo lập nhóm Gia đình hoặc được chuyển giao quyền làm chủ nhóm.
* **Quyền hạn trong nhóm**:
  * Đổi tên nhóm, tạo mã mời hoặc gửi email mời thành viên gia đình tham gia.
  * Xóa thành viên ra khỏi nhóm hoặc chỉ định chuyển giao quyền Manager cho thành viên khác.
  * Quản lý toàn diện **Tủ thuốc dùng chung của gia đình**.
  * Tạo lập hồ sơ **Người phụ thuộc (Dependent)** trong gia đình.

### 3.2. Family Member (Thành viên Gia đình)
* **Mô tả**: Người dùng chấp nhận lời mời tham gia vào nhóm gia đình.
* **Quyền hạn trong nhóm**:
  * Có quyền bình đẳng xem, thêm thuốc, cập nhật số lượng tồn kho và xóa thuốc trong **Tủ thuốc chung gia đình**.
  * Thiết lập chia sẻ lịch uống thuốc cá nhân của mình cho các thành viên khác trong gia đình xem (mặc định là TẮT).

### 3.3. Dependent (Người phụ thuộc) & Caregiver (Người chăm sóc đại diện)
* **Mô tả Dependent**: Thành viên đặc biệt không có tài khoản di động riêng (trẻ nhỏ, người già suy giảm trí nhớ). Hồ sơ thuốc của Dependent được lưu trữ trực thuộc nhóm gia đình.
* **Quyền hạn của Caregiver đối với Dependent**:
  * Người chăm sóc được gán quyền `CanManage` có toàn quyền thiết lập đơn thuốc, tạo lịch uống thuốc, nhận thông báo nhắc nhở và bấm xác nhận uống thuốc thay cho Dependent.
  * Caregiver sẽ là người trực tiếp nhận được thông báo **Caregiver Alert** khi Dependent bị bỏ lỡ 2 cữ thuốc liên tiếp.

---

## 4. Ma trận Phân quyền Nghiệp vụ (Permission Matrix)

| Nhóm Nghiệp vụ | Chức năng chi tiết | User (Cá nhân) | Family Member | Family Manager | Caregiver (với Dependent) | Verified Doctor | System Admin |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Tủ thuốc Cá nhân** | Thêm / Sửa / Xóa / Cập nhật tồn kho | **Toàn quyền** | Không | Không | Không | Không | Không |
| **Tủ thuốc Gia đình** | Thêm / Sửa / Xóa thuốc dùng chung | Không | **Toàn quyền** | **Toàn quyền** | Không | Không | Không |
| **Quản lý Nhóm** | Mời / Xóa thành viên nhóm | Không | Không | **Toàn quyền** | Không | Không | Không |
| **Quản lý Nhóm** | Tạo & Gán quyền cho Dependent | Không | Không | **Toàn quyền** | Không | Không | Không |
| **Lịch trình & Nhắc nhở** | Tạo & Sửa lịch uống thuốc cá nhân | **Toàn quyền** | Không | Không | Không | Không | Không |
| **Lịch trình & Nhắc nhở** | Tạo & Xác nhận lịch uống cho Dependent | Không | Không | **Có** (nếu là Caregiver) | **Toàn quyền** | Không | Không |
| **Nhật ký Intake** | Xác nhận cữ thuốc (`Taken`, `Skipped`) | **Toàn quyền** | Không | Không | **Toàn quyền** (cho Dependent) | Không | Không |
| **Nhật ký Intake** | Xem báo cáo Tuân thủ điều trị | **Xem của mình** | **Xem khi được Share** | **Xem khi được Share** | **Xem của Dependent** | Không | Không |
| **Cảnh báo Khẩn cấp** | Nhận Caregiver Alert (Bỏ lỡ 2 cữ) | Không | **Nhận nếu là Caregiver** | **Nhận nếu là Caregiver** | **Nhận mặc định** | Không | Không |
| **Đơn thuốc & OCR** | Quét OCR & Lưu đơn thuốc cá nhân | **Toàn quyền** | Không | Không | **Lưu cho Dependent** | Không | Không |
| **Tư vấn & Chat** | Đăng bài / Trả lời Diễn đàn gắn Badge | Trả lời thường | Trả lời thường | Trả lời thường | Không | **Gắn Badge Bác sĩ** | Kiểm duyệt bài |
| **Tư vấn & Chat** | Nhắn tin 1-1 và Xem thẻ đơn thuốc | **Chia sẻ thẻ** | Không | Không | Không | **Xem thẻ khi được gửi** | Không |
| **Quản trị Hệ thống** | Duyệt chứng chỉ Bác sĩ / Khóa tài khoản | Không | Không | Không | Không | Không | **Toàn quyền** |

---

## 5. Sơ đồ Chuyển đổi Trạng thái Thực thể (State Transition Diagrams)

### 5.1. Trạng thái Tài khoản Người dùng (`USER.Status`)

```mermaid
stateDiagram-v2
    [*] --> active : Đăng ký thành công (Xác thực SĐT/Email)
    active --> disabled : Admin khóa tài khoản (Vi phạm quy chuẩn)
    disabled --> active : Admin mở khóa (Khiếu nại thành công / Hết hạn phạt)
    active --> pending_deletion : Người dùng yêu cầu xóa tài khoản
    pending_deletion --> [*] : Hết 30 ngày (Dữ liệu cá nhân bị xóa/ẩn danh)
    pending_deletion --> active : Người dùng đăng nhập lại trước 30 ngày (Hủy yêu cầu xóa)
```

* **Quy tắc chuyển đổi**:
  - `active` $\rightarrow$ `disabled`: Kích hoạt bởi Admin khi phát hiện tài khoản spam hoặc đăng tải thông tin y khoa giả mạo. Mọi token phiên đăng nhập bị thu hồi lập tức.
  - `pending_deletion`: Cho phép người dùng thời gian ân hạn 30 ngày trước khi dữ liệu cá nhân bị xóa vĩnh viễn nhằm tuân thủ quy định bảo vệ dữ liệu.

---

### 5.2. Trạng thái Xác thực Bác sĩ (`DOCTOR_VERIFICATION.Status`)

```mermaid
stateDiagram-v2
    [*] --> registering : Bác sĩ tạo tài khoản chuyên môn
    registering --> pending : Tải lên CCCD & Chứng chỉ Hành nghề (CCHN)
    pending --> verified : Admin đối soát hồ sơ hợp lệ và Phê duyệt
    pending --> rejected : Admin từ chối (Ghi rõ lý do: ảnh mờ, số CCHN sai)
    rejected --> pending : Bác sĩ cập nhật lại hồ sơ mới
    verified --> suspended : Admin đình chỉ (Vi phạm chuyên môn / CCHN hết hạn)
    suspended --> verified : Admin khôi phục sau kiểm tra
```

* **Quy tắc chuyển đổi**:
  - `pending` $\rightarrow$ `verified`: Bác sĩ được kích hoạt tính năng trả lời diễn đàn có gắn Huy hiệu Bác sĩ Chuyên khoa và mở kênh tư vấn 1-1.
  - `verified` $\rightarrow$ `suspended`: Khi có báo cáo vi phạm đạo đức ngành y hoặc chứng chỉ hành nghề bị cơ quan quản lý thu hồi. Bác sĩ lập tức bị tước Huy hiệu và khóa kênh chat tư vấn.

---

### 5.3. Trạng thái Cữ uống thuốc trong Nhật ký (`INTAKE_LOG.Status`)

```mermaid
stateDiagram-v2
    [*] --> scheduled : Khởi tạo theo Lịch trình (Trước giờ hẹn)
    scheduled --> taken : Người dùng bấm "Đã uống" (Trong vòng 30 phút kể từ giờ nhắc)
    scheduled --> taken_late : Người dùng bấm "Đã uống" (Sau 30 - 120 phút)
    scheduled --> missed : Quá 120 phút không có thao tác xác nhận
    scheduled --> skipped : Người dùng bấm "Bỏ qua" kèm lý do (Trước hoặc trong giờ hẹn)
    missed --> taken_late : Người dùng xác nhận uống bù sau đó trong ngày
```

* **Quy tắc kích hoạt Cảnh báo**:
  - Khi một người bệnh ghi nhận **2 trạng thái `missed` liên tiếp** đối với cùng một loại thuốc hoặc trong 2 khung giờ liên tiếp trong ngày $\rightarrow$ Kích hoạt ngay sự kiện **Caregiver Alert** gửi thông báo đẩy đến Người chăm sóc.
