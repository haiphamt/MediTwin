# ĐỊNH NGHĨA VAI TRÒ, TÁC NHÂN & PHÂN QUYỀN (ACTORS, ROLES & PERMISSIONS)

Tài liệu này chuẩn hóa toàn bộ mô hình phân quyền đa tầng của hệ sinh thái **MediTwin**, phân định rõ ràng giữa **Vai trò Hệ thống Toàn cục**, **Vai trò Ngữ cảnh Gia đình** và **Trạng thái Thực thể** nhằm đảm bảo an toàn dữ liệu và bảo mật quyền riêng tư y tế.

---

## 1. MÔ HÌNH PHÂN CẤP TÁC NHÂN

Hệ thống phân tách quyền hạn theo 3 tầng độc lập:

1. **Vai trò Hệ thống Toàn cục (System Global Roles)**: Bệnh nhân (User), Bác sĩ (Doctor), Quản trị viên (System Admin).
2. **Vai trò Ngữ cảnh Gia đình (Contextual Family Roles)**: Quản lý gia đình (Family Manager), Thành viên gia đình (Family Member), Người phụ thuộc (Dependent), Người chăm sóc đại diện (Caregiver).
3. **Tác nhân Tự động hóa (System Automated Services)**: Bộ điều phối Thông báo & Báo thức (Notification Engine), Bộ điều phối Đồng bộ dữ liệu (Sync Engine).

---

## 2. ĐẶC TẢ CÁC TÁC NHÂN HỆ THỐNG TOÀN CỤC

### 2.1. Bệnh nhân (User / Patient)
**Bảng 2.1: Đặc tả tác nhân Bệnh nhân**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tác nhân** | ACT-USER |
| **Tên tác nhân** | Bệnh nhân / Người dùng cá nhân |
| **Mô tả** | Cá nhân đăng ký tài khoản trên ứng dụng di động để quản lý phác đồ điều trị và tủ thuốc cá nhân. |
| **Quyền hạn cốt lõi** | - Toàn quyền quản lý Tủ thuốc cá nhân (thêm, sửa, xóa, theo dõi số lượng tồn kho và hạn dùng).<br>- Quản lý Đơn thuốc cá nhân (chụp ảnh quét OCR, xác minh kết quả và lưu trữ).<br>- Thiết lập Lịch trình uống thuốc và tiếp nhận thông báo nhắc nhở đúng giờ.<br>- Xác nhận nhật ký uống thuốc (Đã uống, Uống trễ, Bỏ qua, Uống bù).<br>- Xem báo cáo tỷ lệ tuân thủ điều trị và theo dõi Chuỗi ngày tuân thủ liên tục (Streak).<br>- Chủ động cấp quyền riêng tư theo phiên 24 giờ cho Trợ lý AI và đính kèm thẻ đơn thuốc cho Bác sĩ. |

---

### 2.2. Bác sĩ Chuyên môn (Verified Doctor)
**Bảng 2.2: Đặc tả tác nhân Bác sĩ Chuyên môn**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tác nhân** | ACT-DOC |
| **Tên tác nhân** | Bác sĩ Chuyên khoa |
| **Mô tả** | Chuyên gia y tế có chứng chỉ hành nghề hợp pháp, đã được Quản trị viên đối soát và cấp trạng thái xác thực (`verified`). |
| **Quyền hạn cốt lõi** | - Trả lời bài viết trên Diễn đàn Hỏi đáp y tế (câu trả lời được tự động gắn Huy hiệu Bác sĩ Chuyên khoa).<br>- Tiếp nhận yêu cầu kết nối và nhắn tin tư vấn trực tiếp 1-1 với Bệnh nhân.<br>- Xem thẻ đơn thuốc hoặc kết quả xét nghiệm khi được Bệnh nhân chủ động đính kèm vào cuộc trò chuyện.<br>- Tuyệt đối không có quyền tự ý truy lục hồ sơ y tế của người dùng khi chưa được chia sẻ. |

---

### 2.3. Quản trị viên Hệ thống (System Admin)
**Bảng 2.3: Đặc tả tác nhân Quản trị viên Hệ thống**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tác nhân** | ACT-ADM |
| **Tên tác nhân** | Quản trị viên Hệ thống |
| **Mô tả** | Nhân sự vận hành hệ thống truy cập thông qua Trang Quản trị Web (Admin Web Portal). |
| **Quyền hạn cốt lõi** | - Xét duyệt hồ sơ chứng chỉ hành nghề của Bác sĩ (Phê duyệt cấp tích xanh hoặc Từ chối kèm lý do bắt buộc).<br>- Quản lý tài khoản người dùng: Khóa tài khoản vi phạm hoặc Mở khóa sau khi xử lý khiếu nại.<br>- Giám sát các chỉ số vận hành hệ thống và quản trị danh mục thuốc chuẩn. |

---

## 3. ĐẶC TẢ CÁC VAI TRÒ NGỮ CẢNH GIA ĐÌNH

### 3.1. Quản lý Gia đình (Family Manager)
**Bảng 3.1: Đặc tả vai trò Quản lý Gia đình**

| Mục | Nội dung |
| :--- | :--- |
| **Mã vai trò** | ROL-FM |
| **Tên vai trò** | Quản lý Gia đình |
| **Mô tả** | Thành viên đứng ra tạo lập nhóm gia đình hoặc được chuyển giao quyền làm chủ nhóm. |
| **Quyền hạn trong nhóm** | - Đổi tên nhóm gia đình, tạo mã mời hoặc gửi lời mời thành viên tham gia.<br>- Xóa thành viên ra khỏi nhóm hoặc chuyển giao quyền Quản lý cho thành viên khác.<br>- Quản lý toàn diện Tủ thuốc dùng chung của gia đình.<br>- Khởi tạo hồ sơ Người phụ thuộc (Dependent) và phân công Người chăm sóc (Caregiver). |

---

### 3.2. Thành viên Gia đình (Family Member)
**Bảng 3.2: Đặc tả vai trò Thành viên Gia đình**

| Mục | Nội dung |
| :--- | :--- |
| **Mã vai trò** | ROL-MB |
| **Tên vai trò** | Thành viên Gia đình |
| **Mô tả** | Người dùng chấp nhận lời mời tham gia vào nhóm gia đình. |
| **Quyền hạn trong nhóm** | - Xem, thêm thuốc, cập nhật tồn kho và xóa thuốc trong Tủ thuốc dùng chung của gia đình.<br>- Chủ động bật/tắt chia sẻ tủ thuốc cá nhân của mình cho các thành viên khác trong gia đình xem. |

---

### 3.3. Người phụ thuộc (Dependent) & Người chăm sóc (Caregiver)
**Bảng 3.3: Đặc tả vai trò Người phụ thuộc & Người chăm sóc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã vai trò** | ROL-DEP / ROL-CG |
| **Tên vai trò** | Người phụ thuộc & Người chăm sóc đại diện |
| **Mô tả** | - Người phụ thuộc: Trẻ nhỏ hoặc người cao tuổi không sử dụng điện thoại thông minh.<br>- Người chăm sóc: Thành viên trong nhóm được phân quyền quản lý trực tiếp cho Người phụ thuộc. |
| **Quyền hạn trong nhóm** | - Người chăm sóc có quyền tạo đơn thuốc, thiết lập lịch nhắc và xác nhận uống thuốc thay cho Người phụ thuộc.<br>- Người chăm sóc tự động nhận được thông báo Cảnh báo khẩn cấp khi Người phụ thuộc bỏ lỡ 2 cữ thuốc liên tiếp. |

---

## 4. MA TRẬN PHÂN QUYỀN NGHIỆP VỤ

**Bảng 4.1: Ma trận phân quyền chi tiết toàn hệ thống**

| Nhóm nghiệp vụ | Chức năng chi tiết | Bệnh nhân cá nhân | Thành viên gia đình | Quản lý gia đình | Người chăm sóc (Caregiver) | Bác sĩ xác thực | Quản trị viên |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Tủ thuốc Cá nhân** | Thêm / Sửa / Xóa / Tồn kho | Toàn quyền | Không | Không | Không | Không | Không |
| **Tủ thuốc Gia đình** | Quản lý thuốc dùng chung | Không | Toàn quyền | Toàn quyền | Không | Không | Không |
| **Quản lý Nhóm** | Mời / Xóa thành viên nhóm | Không | Không | Toàn quyền | Không | Không | Không |
| **Quản lý Nhóm** | Tạo & Phân quyền Dependent | Không | Không | Toàn quyền | Không | Không | Không |
| **Lịch trình Uống** | Tạo & Sửa lịch cá nhân | Toàn quyền | Không | Không | Không | Không | Không |
| **Lịch trình Uống** | Tạo & Sửa lịch cho Dependent | Không | Không | Nếu là Caregiver | Toàn quyền | Không | Không |
| **Nhật ký Uống thuốc** | Xác nhận cữ thuốc (Đã uống/Bỏ qua) | Toàn quyền | Không | Không | Cho Dependent | Không | Không |
| **Nhật ký Uống thuốc** | Xem báo cáo Tuân thủ điều trị | Của mình | Khi được chia sẻ | Khi được chia sẻ | Của Dependent | Không | Không |
| **Cảnh báo Khẩn cấp** | Nhận cảnh báo bỏ lỡ 2 cữ | Không | Nếu là Caregiver | Nếu là Caregiver | Mặc định nhận | Không | Không |
| **Đơn thuốc & OCR** | Quét OCR & Lưu đơn thuốc | Toàn quyền | Không | Không | Cho Dependent | Không | Không |
| **Tư vấn & Chat** | Trả lời Diễn đàn gắn Badge | Bình thường | Bình thường | Bình thường | Không | Gắn Huy hiệu | Kiểm duyệt |
| **Tư vấn & Chat** | Nhắn tin 1-1 & Xem thẻ đơn | Chia sẻ thẻ | Không | Không | Không | Xem khi được gửi | Không |
| **Quản trị Hệ thống** | Duyệt Bác sĩ / Khóa tài khoản | Không | Không | Không | Không | Không | Toàn quyền |

---

## 5. CÁC TRẠNG THÁI VẬN HÀNH THỰC THỂ

### 5.1. Trạng thái Tài khoản Người dùng
- **Hoạt động (`active`)**: Tài khoản đăng ký thành công, sử dụng đầy đủ các chức năng theo vai trò.
- **Bị khóa (`disabled`)**: Quản trị viên tạm khóa do vi phạm quy chuẩn; toàn bộ phiên làm việc bị thu hồi ngay lập tức.
- **Chờ xóa (`pending_deletion`)**: Người dùng yêu cầu xóa tài khoản, thời gian ân hạn 30 ngày trước khi dữ liệu bị xóa vĩnh viễn.

### 5.2. Trạng thái Xác thực Bác sĩ
- **Chờ duyệt (`pending`)**: Đã nộp ảnh chứng chỉ hành nghề và thông tin nơi công tác, chờ Quản trị viên đối soát.
- **Đã xác thực (`verified`)**: Quản trị viên duyệt hợp lệ, kích hoạt tính năng tư vấn và gắn Huy hiệu Bác sĩ Chuyên khoa.
- **Bị từ chối (`rejected`)**: Quản trị viên từ chối hồ sơ kèm lý do bắt buộc (ảnh mờ, sai số chứng chỉ).
- **Bị đình chỉ (`suspended`)**: Tạm đình chỉ quyền tư vấn khi có vi phạm chuyên môn hoặc chứng chỉ bị cơ quan quản lý thu hồi.

### 5.3. Trạng thái Cữ uống thuốc trong Nhật ký
- **Đúng giờ (`taken`)**: Xác nhận trong vòng 30 phút kể từ giờ hẹn.
- **Uống trễ (`taken_late`)**: Xác nhận sau 30 đến 120 phút kể từ giờ hẹn hoặc được xác nhận uống bù trong 48 giờ.
- **Bỏ lỡ (`missed`)**: Quá 120 phút không có thao tác xác nhận; 2 cữ bỏ lỡ liên tiếp sẽ kích hoạt cảnh báo khẩn cấp cho người thân.
- **Bỏ qua (`skipped`)**: Người dùng chủ động bấm bỏ qua và chọn lý do hợp lệ.
