# MediTwin — Bối cảnh dự án cho AI (Cập nhật lần 2)

## 1. Tổng quan hệ thống

MediTwin là nền tảng quản lý sức khỏe cá nhân và gia đình theo hướng lấy dữ liệu 
làm trung tâm, thiết kế Offline-First (SQLite cục bộ, đồng bộ khi có mạng). Hệ 
thống số hóa, chuẩn hóa dữ liệu y tế phân tán, hỗ trợ quản lý theo cả cấp cá nhân 
và cấp gia đình (Family), kết nối người dùng với bác sĩ đã xác thực.

Tên chính thức: **MediTwin**.

## 2. Phạm vi công việc CỦA TÔI trong dự án này

Tôi chỉ phụ trách: **App mobile — vai trò Bác sĩ** + **Web Admin**.
Phần Bệnh nhân/User (Module 1-4, 6-7 phần lớn) do thành viên khác code. Không 
tạo/sửa file trong `lib/features/patient/`. Phần liên quan tới tôi trong các 
module chung: xác minh bác sĩ (Module 8), forum trả lời (Module 5), tư vấn bệnh 
nhân khi được cấp quyền (Module 5 mở rộng), toàn bộ Module 8 (Admin).

## 3. Actor & vai trò (cập nhật đầy đủ)

| Actor | Mô tả | Quyền chính |
|---|---|---|
| User | Người dùng đã đăng ký | Quản lý thuốc, tra cứu, lịch uống/tiêm, đơn thuốc, xét nghiệm, AI, cộng đồng, Family, đồng bộ dữ liệu |
| Family Manager | User tạo Family hoặc được chuyển quyền | Mời/xóa thành viên, quản lý Family, quản lý thuốc/lịch của người phụ thuộc (khi được cấp quyền) |
| Family Member | User tham gia Family | Quản lý dữ liệu bản thân, chia sẻ theo quyền được cấp, xem thông tin liên quan Family |
| Doctor | User đã xác minh là bác sĩ | Trả lời cộng đồng (có huy hiệu), đăng bài chuyên môn, **tư vấn/xem thông tin bệnh nhân khi được cấp quyền** |
| Admin | Quản trị viên | Quản lý tài khoản, duyệt/xác minh bác sĩ, khóa tài khoản, kiểm duyệt nội dung, xử lý báo cáo |

Một User có thể tham gia/tạo NHIỀU Family.

## 4. Xác minh bác sĩ — 2 luồng, LÀM CẢ HAI SONG SONG

**Trường hợp 1 — Bệnh viện xác thực (khuyến nghị, mô hình tốt nhất):**
Bệnh viện ký hợp tác với MediTwin
→ Bệnh viện cung cấp danh sách bác sĩ
→ Bệnh viện xác nhận bác sĩ đang công tác
→ MediTwin tạo tài khoản Verified Doctor
Bác sĩ KHÔNG cần upload chứng chỉ hành nghề — trách nhiệm xác minh thuộc bệnh viện.

**Trường hợp 2 — Bác sĩ đăng ký độc lập:**
Bắt buộc cung cấp: CCCD + Chứng chỉ/Giấy phép hành nghề + Giấy xác nhận công tác 
(hoặc 1 trong 2 loại giấy tờ hành nghề). Admin duyệt thủ công qua bảng 
`DOCTOR_VERIFICATION` (LicenseNumber, Specialty, Workplace, EvidenceFileURL, 
Status, ReviewedByAdminID).

**Trạng thái tài khoản bác sĩ (áp dụng chung cho cả 2 luồng):** Chờ duyệt / Đã xác 
thực / Bị từ chối. BẮT BUỘC chặn truy cập các route khác (trừ /profile) cho tới 
khi verified — logic redirect đã có sẵn trong router.dart.

## 5. Family — mô hình đầy đủ

- 1 User có thể tạo/tham gia NHIỀU Family.
- Family có **tủ thuốc chung** (`MEDICINE_CABINET` với `OwnerFamilyID`); mỗi User 
  có **tủ thuốc cá nhân** (`OwnerUserID`).
- Quyền trong tủ thuốc chung: MỌI thành viên đều bình đẳng — được thêm/sửa/xóa 
  thuốc, xác nhận đã uống.
- Family Manager có thêm quyền RIÊNG: tạo Family, đổi tên, mời/xóa thành viên, 
  chuyển quyền Manager. KHÔNG có đặc quyền gì hơn thành viên thường đối với tủ 
  thuốc chung.

## 6. Quyền dữ liệu — ĐÃ CẬP NHẬT (thay thế ràng buộc cũ)

**Nguyên tắc:** Dữ liệu luôn thuộc quyền sở hữu của người dùng. Family hoặc Doctor 
CHỈ được xem khi được cấp quyền qua bảng `PROFILE_SHARE`. Người dùng có thể thu 
hồi quyền chia sẻ bất cứ lúc nào.

**Đã đổi so với bản trước:** Trước đây quy định "gia đình chỉ biết trạng thái 
uống/chưa uống, không chia sẻ chi tiết thuốc" — ĐIỀU NÀY KHÔNG CÒN ĐÚNG. Bảng 
`PROFILE_SHARE` cho phép cấp quyền xem chi tiết theo từng mục: `ViewPrescriptions`, 
`ViewLabResults`, `ViewHealthBackground`, `ViewSchedules`, và `CanManage` (cho 
phép quản lý thay). Việc cấp quyền là CÓ CHỦ ĐÍCH (opt-in) và CÓ THỂ THU HỒI 
(`RevokedAt`), không phải mặc định bật.

## 7. AI Assistant — quyền truy cập theo phiên (giữ nguyên, đã xác nhận đúng)

- AI KHÔNG có quyền đọc hồ sơ mặc định.
- Khi dùng chức năng AI (phân tích đơn thuốc, giải thích xét nghiệm, tóm tắt hồ 
  sơ), hệ thống hỏi rõ từng mục dữ liệu được phép dùng (checkbox: Đơn thuốc / Kết 
  quả xét nghiệm / Bệnh nền / Dị ứng) — bảng `AI_CONSENT`.
- AI chỉ nhận đúng dữ liệu được tick, KHÔNG tự suy luận dựa trên dữ liệu chưa được 
  cấp quyền dù có sẵn trong hệ thống.
- Sau khi trả lời xong, quyền truy cập hết hiệu lực ngay (`ExpiresAt`), AI không 
  lưu lại dữ liệu.

## 8. Tương tác thuốc — ĐÃ XÁC NHẬN LOẠI BỎ

Bảng `DRUG_INTERACTION` đã được đánh dấu loại bỏ khỏi phạm vi dự án (không triển 
khai). Đúng theo quyết định đã chốt trước đó — KHÔNG khôi phục lại tính năng này 
trừ khi có yêu cầu mới rõ ràng.

## 9. Module liên quan đến phạm vi Bác sĩ + Admin của tôi

**Module 5 — Community (phần Bác sĩ):**
- Trả lời câu hỏi, đăng bài chuyên môn (có badge xác thực)
- Tư vấn/xem thông tin bệnh nhân khi được bệnh nhân cấp quyền qua `PROFILE_SHARE`
- Báo cáo vi phạm (phần Admin xử lý)

**Module 8 — Administration (toàn bộ thuộc phạm vi tôi):**
- Xác minh bác sĩ (cả 2 luồng ở mục 4)
- Kiểm duyệt nội dung (post/comment)
- Quản lý tài khoản (khóa/mở khóa)
- Quản lý báo cáo vi phạm (`VIOLATION_REPORT`)

## 10. Kiến trúc kỹ thuật (giữ nguyên từ bản trước)

**Client:** Flutter mobile (offline-first, SQLite) + Flutter Web (Admin)
**Backend:** FastAPI — Sync Engine (conflict resolution theo field, yêu cầu xác 
nhận nếu cùng field bị sửa 2 nơi), OpenCV Worker (OCR ảnh), Audio Gateway 
(VOSK STT/TTS), RBAC & Socket
**Data:** PostgreSQL (System DB + Drug DB riêng), Gemini API (RAG), Firebase (push)
**Code Flutter:** Clean Architecture 4 lớp (data/domain/presentation), Riverpod

## 11. Đồng bộ dữ liệu (Offline → Online)

- Conflict Resolution: merge theo từng field riêng lẻ.
- Nếu cùng một field bị sửa ở 2 nơi (offline + online) trước khi đồng bộ → yêu 
  cầu người dùng xác nhận chọn giá trị nào giữ lại, không tự động ghi đè.

## 12. Ràng buộc nghiệp vụ còn hiệu lực

- Tương tác thuốc: KHÔNG triển khai (đã loại bỏ).
- AI: chỉ dùng dữ liệu được cấp quyền theo phiên, không lưu lại sau khi trả lời.
- Diễn đàn/tư vấn: bác sĩ phải ở trạng thái "Đã xác thực" mới được trả lời có 
  badge hoặc nhận tư vấn từ bệnh nhân.
- Chia sẻ dữ liệu Family/Doctor: LUÔN cần cấp quyền rõ ràng qua `PROFILE_SHARE`, 
  có thể thu hồi, KHÔNG mặc định chia sẻ toàn bộ.

## 13. Quy tắc code (giữ nguyên)

- State management: Riverpod. Repository Pattern. Offline-first với SQLite.
- Tên file: snake_case. Tên class: PascalCase.
- User tách 2 lớp: UserModel (data) / User (domain).
- Chạy `flutter analyze` sau mỗi tính năng. Mở Chrome preview cho màn hình web.
- Mọi màu sắc/spacing lấy từ DESIGN.md, không tự chọn giá trị mới.

## 14. Cơ chế nhắn tin Bác sĩ ↔ Bệnh nhân (mới bổ sung)

Dùng 2 bảng mới: CONVERSATION, MESSAGE (theo pattern tương tự FAMILY_INVITATION).

2 kênh khởi tạo:
- Kênh 1 — Bệnh nhân chủ động: từ câu trả lời công khai của bác sĩ trên Forum, 
  bệnh nhân bấm "Nhắn tin riêng" → CONVERSATION tạo với SourceType='forum', 
  Status='active' NGAY (không cần chấp nhận).
- Kênh 2 — Bác sĩ chủ động: bác sĩ tìm bệnh nhân theo tên/SĐT trong tab Chat, 
  gửi tin nhắn đầu tiên → CONVERSATION tạo với SourceType='direct_request', 
  Status='pending'. Chỉ khi bệnh nhân chấp nhận (giống Message Request của 
  Messenger), Status chuyển 'active'; nếu từ chối, chuyển 'rejected' và bác sĩ 
  không nhắn thêm được.

Khi tìm kiếm bệnh nhân (Kênh 2), bác sĩ CHỈ thấy thông tin công khai tối thiểu 
(tên, avatar) — KHÔNG thấy dữ liệu y tế nào, vì chưa có PROFILE_SHARE.

## 15. Biểu đồ Dashboard Admin — giới hạn dữ liệu đã xác nhận

CSDL hiện KHÔNG có bảng log lịch sử đăng nhập/hoạt động (không có LOGIN_LOG hay 
tương đương). USER.CreatedAt chỉ ghi thời điểm tạo tài khoản; DEVICE.LastSyncAt 
chỉ lưu 1 giá trị snapshot (bị ghi đè mỗi lần sync), không dùng để vẽ biểu đồ 
lịch sử được.

QUYẾT ĐỊNH: Biểu đồ trên Dashboard Admin gọi là "Người dùng mới đăng ký theo 
ngày" (KHÔNG gọi là "Lưu lượng truy cập"/"Traffic"), dữ liệu lấy từ USER.CreatedAt, 
gộp theo Role (bác sĩ/bệnh nhân) nếu cần phân tách. Không tự ý đặt tên biểu đồ 
gợi ý đo lường lượt truy cập/hoạt động, vì dữ liệu không hỗ trợ điều đó.

## 16. Admin - Kiểm duyệt Forum — giới hạn đã xác nhận

Khối "Tài khoản cần chú ý" (đếm số cảnh cáo/vi phạm theo từng user) KHÔNG triển 
khai — CSDL không có field lưu số cảnh cáo, và VIOLATION_REPORT.ActionTaken là 
text tự do, không đếm được chính xác. Nếu cần tính năng này sau, phải bổ sung 
field WarningCount vào USER hoặc chuẩn hóa ActionTaken thành enum trước.

## 17. Admin - Quản lý người dùng — phạm vi đã xác nhận

Màn hình này quản lý TẤT CẢ USER (Role = patient VÀ doctor VÀ admin), có phần 
trùng lặp chức năng với admin_doctor (cả 2 đều có thể khóa/mở khóa tài khoản 
bác sĩ) — đây là quyết định có chủ đích, chấp nhận trùng lặp một phần:
- admin_doctor: tập trung vào xét duyệt HÀNH NGHỀ (DOCTOR_VERIFICATION.Status)
- admin_user: tập trung vào quản lý TÀI KHOẢN nói chung (USER.Status), áp dụng 
  cho mọi loại người dùng, bao gồm cả bác sĩ.
Khóa tài khoản (USER.Status = disabled) là hành động ĐỘC LẬP với trạng thái xác 
thực chuyên môn (DOCTOR_VERIFICATION.Status) — khóa ở đây chặn đăng nhập toàn 
hệ thống, kể cả khi hồ sơ hành nghề vẫn đang "verified".

KPI "Đang hoạt động" đổi ý nghĩa thành COUNT USER.Status = 'active' (đếm tài 
khoản đang kích hoạt tại thời điểm hiện tại, KHÔNG phải "hoạt động trong tháng" 
— vì không có dữ liệu log theo thời gian).