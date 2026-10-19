# ĐỊNH NGHĨA VAI TRÒ, TÁC NHÂN & PHÂN QUYỀN (ACTORS, ROLES & PERMISSIONS)

> [!IMPORTANT]
> Tài liệu này chuẩn hóa toàn bộ mô hình phân quyền đa tầng của hệ sinh thái **MediTwin**, phân định rõ ràng giữa **Vai trò Hệ thống Toàn cục (System Global Role)**, **Vai trò Ngữ cảnh Gia đình (Contextual Family Role)** và **Trạng thái Thực thể (Entity Statuses)** nhằm đảm bảo an toàn dữ liệu và bảo vệ quyền riêng tư y tế.

---

## 1. Mô hình Phân cấp Tác nhân (Actor & Role Model)

Hệ thống phân tách quyền hạn theo 3 tầng độc lập:

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. SYSTEM GLOBAL ROLES (Vai trò Tài khoản Toàn cục)                         │
│    • ACT-USER: Bệnh nhân (User/Patient)                                     │
│    • ACT-DOC:  Bác sĩ Chuyên môn (Verified Doctor)                          │
│    • ACT-ADM:  Quản trị viên Hệ thống (System Admin)                        │
├─────────────────────────────────────────────────────────────────────────────┤
│ 2. CONTEXTUAL FAMILY ROLES (Vai trò Ngữ cảnh trong từng Nhóm Gia đình)      │
│    • ROL-FM:   Quản lý Gia đình (Family Manager)                            │
│    • ROL-MB:   Thành viên Gia đình (Family Member)                          │
│    • ROL-DEP:  Người phụ thuộc (Dependent - Thụ động)                      │
│    • ROL-CG:   Người chăm sóc đại diện (Caregiver với quyền can_manage)     │
├─────────────────────────────────────────────────────────────────────────────┤
│ 3. SYSTEM AUTOMATED SERVICES (Tác nhân Tự động hóa)                         │
│    • Notification Engine (Điều phối Báo thức & Cảnh báo Khẩn cấp)           │
│    • Sync Engine         (Đồng bộ Ngoại tuyến Hai chiều SQLite - PostgreSQL)│
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Đặc tả các Tác nhân Hệ thống Toàn cục (System Global Roles)

### 2.1. Bệnh nhân / Người dùng Cá nhân (`ACT-USER`)
**Bảng 2.1: Đặc tả tác nhân Bệnh nhân**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tác nhân** | `ACT-USER` |
| **Tên tác nhân** | Bệnh nhân / Người dùng cá nhân (User / Patient) |
| **Ứng dụng truy cập** | `MediTwinUI` (Flutter Mobile) |
| **Mô tả** | Cá nhân đăng ký tài khoản trên ứng dụng di động để quản lý phác đồ điều trị và tủ thuốc cá nhân. |
| **Quyền hạn cốt lõi** | • Toàn quyền quản lý Tủ thuốc cá nhân (thêm, sửa, xóa, theo dõi tồn kho và hạn dùng).<br>• Quản lý Đơn thuốc cá nhân (chụp ảnh quét OCR, xác minh kết quả và lưu trữ).<br>• Thiết lập Lịch trình uống thuốc và tiếp nhận thông báo nhắc nhở đúng giờ (kể cả khi ngoại tuyến).<br>• Xác nhận cữ thuốc (`Taken`) và điều chỉnh tồn kho thuốc qua Stepper khi quên bấm app.<br>• Xem báo cáo tỷ lệ tuân thủ điều trị và theo dõi Chuỗi ngày tuân thủ liên tục (*Adherence Streak*).<br>• Chủ động cấp/thu hồi quyền riêng tư theo phiên 24 giờ cho Trợ lý AI và đính kèm Thẻ Đơn thuốc cho Bác sĩ. |

---

### 2.2. Bác sĩ Chuyên môn (`ACT-DOC`)
**Bảng 2.2: Đặc tả tác nhân Bác sĩ Chuyên môn**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tác nhân** | `ACT-DOC` |
| **Tên tác nhân** | Bác sĩ Chuyên môn (Verified Doctor) |
| **Ứng dụng truy cập** | `AdminDoctorUI` (Flutter Mobile) |
| **Mô tả** | Chuyên gia y tế có chứng chỉ hành nghề hợp pháp, đã nộp hồ sơ và được Quản trị viên đối soát, cấp trạng thái xác thực (`verified`). |
| **Quyền hạn cốt lõi** | • Trả lời bài viết trên Diễn đàn Hỏi đáp y tế (câu trả lời được tự động gắn **Huy hiệu Bác sĩ Chuyên môn**).<br>• Tiếp nhận yêu cầu kết nối và nhắn tin tư vấn trực tiếp 1-1 với Bệnh nhân.<br>• Xem Thẻ Đơn thuốc hoặc kết quả điều trị khi được Bệnh nhân chủ động đính kèm vào cuộc trò chuyện.<br>• Quản lý danh sách "Bệnh nhân của tôi" (`DoctorPatients`): Theo dõi danh sách các bệnh nhân đã từng kết nối tư vấn hoặc đang trong phác đồ theo dõi sức khỏe.<br>• *Ràng buộc bảo mật*: Tuyệt đối không có quyền tự ý truy lục hồ sơ y tế của người dùng khi chưa được chia sẻ.<br>• *Ràng buộc trạng thái*: Bác sĩ ở trạng thái `pending`, `rejected` hoặc `suspended` sẽ bị khóa toàn bộ quyền tư vấn và gắn huy hiệu. |

---

### 2.3. Quản trị viên Hệ thống (`ACT-ADM`)
**Bảng 2.3: Đặc tả tác nhân Quản trị viên Hệ thống**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tác nhân** | `ACT-ADM` |
| **Tên tác nhân** | Quản trị viên Hệ thống (System Admin) |
| **Ứng dụng truy cập** | `AdminDoctorUI/admin_web` (Flutter Web Portal) |
| **Mô tả** | Nhân sự vận hành hệ thống truy cập thông qua Trang Quản trị Web. |
| **Quyền hạn cốt lõi** | • Xét duyệt hồ sơ chứng chỉ hành nghề của Bác sĩ (Phê duyệt cấp tích xanh hoặc Từ chối kèm lý do bắt buộc).<br>• Quản lý tài khoản người dùng: Khóa tài khoản (`disabled`) vi phạm quy chuẩn cộng đồng hoặc Mở khóa (`active`) sau xử lý khiếu nại.<br>• Quản trị Danh mục Dược tham chiếu (Import danh mục thuốc Bộ Y Tế, cập nhật SCD Type 2).<br>• Giám sát các chỉ số vận hành hệ thống và tiếp nhận báo cáo vi phạm nội dung diễn đàn. |

---

### 2.4. Tác nhân Tự động hóa Hệ thống (Automated Services)
* **Notification Engine**: Bộ điều phối kích hoạt thông báo nhắc nhở uống thuốc theo đúng lịch trình cài đặt trên thiết bị (hỗ trợ báo thức ngoại tuyến qua Exact Alarm) và tự động phát cảnh báo khẩn cấp **Caregiver Alert** qua FCM khi phát hiện 2 cữ bỏ lỡ liên tiếp.
* **Sync Engine**: Bộ điều phối tự động phát hiện kết nối mạng để đẩy các bản ghi nhật ký thay đổi (`sync_change_log`) từ SQLite cục bộ lên PostgreSQL trung tâm theo cơ chế hàng đợi hai chiều.

---

## 3. Đặc tả các Vai trò Ngữ cảnh Gia đình (Contextual Family Roles)

Một tài khoản người dùng có thể đóng các vai trò khác nhau trong các nhóm gia đình khác nhau:

### 3.1. Quản lý Gia đình (`ROL-FM`)
**Bảng 3.1: Đặc tả vai trò Quản lý Gia đình**

| Mục | Nội dung |
| :--- | :--- |
| **Mã vai trò** | `ROL-FM` |
| **Tên vai trò** | Quản lý Gia đình (Family Manager) |
| **Mô tả** | Thành viên đứng ra tạo lập nhóm gia đình hoặc được chuyển giao quyền làm chủ nhóm. |
| **Quyền hạn trong nhóm** | • Đổi tên nhóm gia đình, tạo mã mời hoặc gửi lời mời thành viên tham gia qua email/liên kết.<br>• Xóa thành viên ra khỏi nhóm hoặc chuyển giao quyền Quản lý cho thành viên khác.<br>• Toàn quyền quản lý Tủ thuốc dùng chung của gia đình.<br>*(Lưu ý nghiệp vụ: Quản lý gia đình KHÔNG có quyền khởi tạo hồ sơ Người phụ thuộc và KHÔNG có quyền phân công Người chăm sóc can_manage)*. |

---

### 3.2. Thành viên Gia đình (`ROL-MB`)
**Bảng 3.2: Đặc tả vai trò Thành viên Gia đình**

| Mục | Nội dung |
| :--- | :--- |
| **Mã vai trò** | `ROL-MB` |
| **Tên vai trò** | Thành viên Gia đình (Family Member) |
| **Mô tả** | Người dùng chấp nhận lời mời tham gia vào một nhóm gia đình. |
| **Quyền hạn trong nhóm** | • Quyền bình đẳng xem, thêm thuốc, cập nhật tồn kho và xóa thuốc trong Tủ thuốc dùng chung của gia đình.<br>• Chủ động bật/tắt quyền chia sẻ lịch uống thuốc cá nhân của mình cho các thành viên khác trong gia đình xem (mặc định là TẮT). |

---

### 3.3. Người phụ thuộc (`ROL-DEP`) & Người chăm sóc (`ROL-CG`)
**Bảng 3.3: Đặc tả vai trò Người phụ thuộc & Người chăm sóc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã vai trò** | `ROL-DEP` / `ROL-CG` |
| **Tên vai trò** | Người phụ thuộc (Dependent) & Người chăm sóc (Caregiver) |
| **Mô tả** | • **Người phụ thuộc (`ROL-DEP`)**: Trẻ em, người cao tuổi hoặc người bệnh cần người thân đồng hành hỗ trợ theo dõi dùng thuốc.<br>• **Người chăm sóc (`ROL-CG`)**: Người dùng gửi yêu cầu kết nối chăm sóc tới một người dùng/người phụ thuộc và được người đó (hoặc người đại diện hợp pháp) chấp thuận. |
| **Cơ chế xác lập & Quyền hạn** | • **Cơ chế xác lập (Consent Gate)**: Người chăm sóc chủ động gửi yêu cầu kết nối chăm sóc; chỉ khi User mục tiêu (hoặc người đại diện) bấm **Chấp nhận (Accept)**, mối quan hệ chăm sóc mới chính thức kích hoạt.<br>• **Quyền hạn sau khi được chấp nhận**: Người chăm sóc có quyền theo dõi lịch uống thuốc, nhận Cảnh báo khẩn cấp (**Caregiver Alert**) khi người thân bỏ lỡ 2 cữ liên tiếp, hỗ trợ tạo đơn thuốc, thiết lập lịch nhắc và bấm xác nhận uống thuốc thay (`can_manage = true`). |

---

## 4. Ma trận Phân quyền Nghiệp vụ Chi tiết (Permission Matrix)

**Bảng 4.1: Ma trận phân quyền chi tiết toàn hệ thống**

| Nhóm Nghiệp vụ | Chức năng chi tiết | Bệnh nhân cá nhân (`ACT-USER`) | Thành viên gia đình (`ROL-MB`) | Quản lý gia đình (`ROL-FM`) | Người chăm sóc (`ROL-CG`) | Bác sĩ xác thực (`ACT-DOC`) | Quản trị viên (`ACT-ADM`) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Tủ thuốc Cá nhân** | Thêm / Sửa / Xóa / Tồn kho | **Toàn quyền** | Không | Không | Không | Không | Không |
| **Tủ thuốc Gia đình** | Quản lý thuốc dùng chung | Không | **Toàn quyền** | **Toàn quyền** | Không | Không | Không |
| **Quản lý Nhóm** | Mời / Xóa thành viên nhóm | Không | Không | **Toàn quyền** | Không | Không | Không |
| **Kết nối Chăm sóc** | Gửi yêu cầu chăm sóc & Được User chấp nhận | Gửi yêu cầu | Gửi yêu cầu | Gửi yêu cầu | **Được cấp quyền khi User duyệt** | Không | Không |
| **Lịch trình Uống** | Tạo & Sửa lịch cá nhân | **Toàn quyền** | Không | Không | Không | Không | Không |
| **Lịch trình Uống** | Tạo & Sửa lịch cho Người được chăm sóc | Không | Không | Nếu là Caregiver được duyệt | **Toàn quyền khi được chấp nhận** | Không | Không |
| **Nhật ký Intake** | Xác nhận cữ thuốc (`Taken`) | **Toàn quyền** | Không | Không | Cho người nhận chăm sóc | Không | Không |
| **Nhật ký Intake** | Xem báo cáo Tuân thủ điều trị | Của mình | Khi được chia sẻ | Khi được chia sẻ | Của người nhận chăm sóc | Không | Không |
| **Cảnh báo Khẩn cấp** | Nhận Caregiver Alert (Bỏ lỡ 2 cữ) | Không | Nếu là Caregiver | Nếu là Caregiver | **Mặc định nhận** | Không | Không |
| **Đơn thuốc & OCR** | Quét OCR & Lưu đơn thuốc | **Toàn quyền** | Không | Không | Cho người nhận chăm sóc | Không | Không |
| **Tư vấn & Chat** | Đăng bài / Trả lời Diễn đàn | Bình thường | Bình thường | Bình thường | Không | **Gắn Huy hiệu** | Kiểm duyệt bài |
| **Tư vấn & Chat** | Nhắn tin 1-1 & Chia sẻ Thẻ Đơn | **Chia sẻ thẻ** | Không | Không | Không | Xem khi được gửi | Không |
| **Quản lý Bệnh nhân** | Xem danh sách Bệnh nhân kết nối | Không | Không | Không | Không | **Xem danh sách kết nối** | Không |
| **Quản trị Hệ thống** | Duyệt Bác sĩ / Khóa tài khoản | Không | Không | Không | Không | Không | **Toàn quyền** |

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
  - `active` $\rightarrow$ `disabled`: Kích hoạt bởi Admin khi phát hiện tài khoản vi phạm hoặc phát tán thông tin y tế giả mạo. Mọi token phiên đăng nhập bị thu hồi lập tức.
  - `pending_deletion`: Cho phép người dùng thời gian ân hạn 30 ngày trước khi dữ liệu cá nhân bị xóa vĩnh viễn theo nguyên tắc bảo vệ quyền riêng tư.

---

### 5.2. Trạng thái Xác thực Bác sĩ (`DOCTOR_VERIFICATION.Status`)

```mermaid
stateDiagram-v2
    [*] --> registering : Bác sĩ tạo tài khoản chuyên môn
    registering --> pending : Tải lên ảnh CCHN, số CCHN, chuyên khoa, nơi công tác
    pending --> verified : Admin đối soát hồ sơ hợp lệ và Phê duyệt
    pending --> rejected : Admin từ chối (Bắt buộc nhập lý do: ảnh mờ, sai số CCHN)
    rejected --> pending : Bác sĩ cập nhật lại hồ sơ mới
    verified --> suspended : Admin đình chỉ (Vi phạm chuyên môn / CCHN hết hạn)
    suspended --> verified : Admin khôi phục sau kiểm tra
```

* **Quy tắc chuyển đổi**:
  - `pending` $\rightarrow$ `verified`: Bác sĩ được kích hoạt tính năng trả lời diễn đàn có gắn Huy hiệu Bác sĩ Chuyên môn và mở kênh tư vấn trực tiếp 1-1.
  - `verified` $\rightarrow$ `suspended`: Khi có báo cáo vi phạm đạo đức y tế hoặc giấy phép bị cơ quan quản lý thu hồi. Bác sĩ lập tức bị tước Huy hiệu và khóa kênh chat tư vấn.

---

### 5.3. Trạng thái Cữ uống thuốc trong Nhật ký (`INTAKE_LOG.Status`)

```mermaid
stateDiagram-v2
    [*] --> scheduled : Khởi tạo theo Lịch trình
    scheduled --> scheduled : Chưa uống sau 20 phút (Nhắc lại, tối đa 3 lần)
    scheduled --> taken : Người dùng bấm "Đã uống"
    scheduled --> missed : Hết ngày (sau 23:59) mà cữ thuốc chưa được uống
```

* **Quy tắc chu kỳ nhắc nhở & xác định Bỏ lỡ**:
  - Đến giờ hẹn, hệ thống phát thông báo/chuông báo thức cữ thuốc.
  - Nếu trong vòng **20 phút** kể từ giờ hẹn mà người dùng chưa bấm "Đã uống", hệ thống sẽ tự động phát lại lịch nhắc. Tối đa **không quá 3 lần** nhắc lại.
  - Sau ngày hôm đó (sau 23:59), nếu cữ thuốc chưa được uống thì được xem là **Bỏ lỡ / Uống thiếu (`missed`)**.
  - Hệ thống không sử dụng trạng thái Uống trễ (`taken_late`), không có tính năng Bỏ qua cữ thuốc (`skipped`), và không có cơ chế uống bù (`late compensation`).
* **Quy tắc kích hoạt Cảnh báo khẩn cấp**:
  - Khi người bệnh hoặc người phụ thuộc ghi nhận **2 cữ liên tiếp rơi vào trạng thái `missed`** $\rightarrow$ Hệ thống kích hoạt sự kiện **Caregiver Alert** gửi thông báo đẩy đến Người chăm sóc (áp dụng thời gian chờ Cooldown 4 giờ để chống spam).
