# ĐẶC TẢ YÊU CẦU HỆ THỐNG (SYSTEM REQUIREMENTS SPECIFICATION - MEDITWIN)

> **Đối soát code 15/10/2026:** các tiêu chí dưới đây vẫn là yêu cầu đích. Trạng thái đã cập nhật theo checkout hiện tại; PARTIAL/MOCK_UI không phải nghiệm thu hoàn tất. Xem [báo cáo toàn hệ thống](../../reports/system-audit-2026-10-15.md).

> [!IMPORTANT]
> Tài liệu này chuẩn hóa toàn bộ các **Yêu cầu Chức năng (Functional Requirements - FR)** và **Yêu cầu Phi chức năng (Non-Functional Requirements - NFR)** của hệ sinh thái **MediTwin**. 
> Mọi yêu cầu đều được thiết kế bảo đảm tính kiểm thử được ($100\%$ Testable) và liên kết chặt chẽ với các Quy tắc Nghiệp vụ ([quy-tac-nghiep-vu.md](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md)) làm căn cứ tối cao duy nhất (SSOT).

---

# PHẦN I: YÊU CẦU CHỨC NĂNG (FUNCTIONAL REQUIREMENTS)

## 1. Ứng dụng Di động Bệnh nhân (`MediTwinUI`)

### FR-PAT-001: Đăng ký Thuốc Tự nhập ngoài Danh mục (Register Custom Drug)
* **Mô tả**: Cho phép người dùng nhập thủ công thông tin một loại thuốc (tên, hàm lượng, ghi chú, đơn vị tính) khi không tìm thấy trong danh mục thuốc chuẩn.
* **Quy tắc liên quan**: [BR-MED-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-med-001-khoi-tao-thuoc-tu-danh-muc-vs-thuoc-tu-nhap), [BR-MED-005](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-med-005-phan-loai-thuoc-trong-don-vs-thuoc-khong-ke-don--rang-buoc-thuoc-tinh)
* **Tiền điều kiện**: Người dùng đang ở màn hình Thêm thuốc và tìm kiếm trả về 0 kết quả từ Danh mục Dược tham chiếu.
* **Tiêu chí kiểm thử (Testable Criteria)**: Nhập thông tin "Thuốc đau đầu thảo dược" và bấm Lưu $\rightarrow$ Bản ghi được tạo thành công trong SQLite cục bộ với `IsCustomDrug = TRUE` và `DrugID = NULL`.
* **Trạng thái**: PARTIAL — nhập thuốc cá nhân SQLite/sync đã có; tra cứu danh mục chuẩn chưa nối.

---

### FR-PAT-002: Bộ đếm Tồn kho & Tự động Trừ lùi (Stock Stepper & Auto-Deduction)
* **Mô tả**: Hiển thị nút bấm nhanh `[-] Số lượng [+]` trên thẻ thuốc để điều chỉnh tồn kho, đồng thời tự động trừ số lượng khi người dùng xác nhận đã uống thuốc.
* **Quy tắc liên quan**: [BR-MED-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-med-002-quan-ly-ton-kho--tu-dong-tru-lui-khi-uong-thuoc)
* **Tiền điều kiện**: Thẻ thuốc đang hiển thị trên danh sách tủ hoặc người dùng bấm xác nhận uống thuốc trên màn hình Today View.
* **Tiêu chí kiểm thử (Testable Criteria)**: Bấm nút `+` hoặc xác nhận cữ uống $\rightarrow$ Số lượng tồn kho được cập nhật tức thì trong cơ sở dữ liệu cục bộ dưới 100ms. Khi hủy xác nhận, số lượng liều được cộng hoàn trả lại chính xác.
* **Trạng thái**: PARTIAL — stepper/intake local và backend có test; chưa nghiệm thu mọi nhánh hoàn trả/đa thiết bị và độ trễ <100ms.

---

### FR-PAT-003: Cổng Cấp quyền Trợ lý AI theo Phiên 24 Giờ (AI Session Consent Gate)
* **Mô tả**: Trước khi gửi câu hỏi đầu tiên tới Trợ lý AI trong phiên mới, hiển thị hộp thoại yêu cầu cấp quyền dữ liệu tạm thời (Tủ thuốc, Đơn thuốc) với mặc định là TẮT, hiệu lực chính xác trong 24 giờ.
* **Quy tắc liên quan**: [BR-AI-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-001-cap-quyen-tam-thoi-theo-phien-24-gio), [BR-AI-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-002-rao-chan-an-toan-y-te--tuyen-bo-mien-tru)
* **Tiền điều kiện**: Người dùng mở phiên hỏi đáp AI mới.
* **Tiêu chí kiểm thử (Testable Criteria)**: Các nút tích chọn phạm vi dữ liệu mặc định ở trạng thái Tắt (Unchecked). Quyền truy cập hết hạn chính xác sau 24 giờ (`ExpiresAt = CreatedAt + 24h`). Mọi câu trả lời của AI đều kèm dòng tuyên bố miễn trừ y tế.
* **Trạng thái**: PARTIAL — UI opt-in, payload/revoke đã có; chưa enforce consent 24h phía server.

---

### FR-PAT-004: Màn hình Kiểm duyệt Đơn thuốc Quét OCR (Human-in-the-loop OCR Review)
* **Mô tả**: Khi thêm đơn thuốc qua chụp ảnh camera, hệ thống hiển thị màn hình biểu mẫu điền sẵn dữ liệu bóc tách, bắt buộc người dùng rà soát thực tế với đơn gốc trước khi lưu.
* **Quy tắc liên quan**: [BR-RX-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-rx-001-kiem-duyet-bat-buoc-ket-qua-quet-anh), [BR-RX-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-rx-002-xu-ly-thuoc-quet-ocr-khong-khop-danh-muc), [BR-RX-004](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-rx-004-gioi-han-pham-vi-quet--bao-toan-nguon-goc-du-lieu-data-provenance--ocr-scope)
* **Tiền điều kiện**: Camera quét ảnh và gửi về dịch vụ OCR bóc tách thành công.
* **Tiêu chí kiểm thử (Testable Criteria)**: Toàn bộ các trường dữ liệu trên biểu mẫu đều chỉnh sửa được (`Editable Form`); tuyệt đối không lưu dữ liệu thô vào CSDL; chỉ khi người dùng bấm Lưu mới ghi nhận chính thức.
* **Trạng thái**: PARTIAL — OCR thật (Gemini) đã nối, kết quả điền vào biểu mẫu và chỉ lưu khi người dùng bấm Lưu; chưa chụp bằng camera, chưa đối soát danh mục thuốc, chưa lưu ảnh và provenance.

---

### FR-PAT-005: Đo lường Tuân thủ & Chuỗi ngày Streak (Adherence Analytics & Streaks)
* **Mô tả**: Tính toán Tỷ lệ Tuân thủ điều trị (%) và Chuỗi ngày liên tục (`Adherence Streak`) từ nhật ký uống thuốc `intake_logs` và hiển thị trực quan trên Bảng điều khiển.
* **Quy tắc liên quan**: [BR-ADH-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-adh-001-cong-thuc-tinh-ty-le-tuan-thu), [BR-ADH-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-adh-002-thuat-toan-chuoi-ngay-tuan-thu-adherence-streak--reset-rule)
* **Tiền điều kiện**: Tồn tại dữ liệu trong nhật ký uống thuốc `intake_logs`.
* **Tiêu chí kiểm thử (Testable Criteria)**: Bấm xác nhận uống hết 100% các cữ trong ngày $\rightarrow$ Streak tăng thêm 1 ngày. Bỏ lỡ 1 cữ $\rightarrow$ Streak reset về 0.
* **Trạng thái 03/11/2026**: Đã nối API JWT/owner + SQLite với intake events thật; chart 7/30 ngày, current/longest streak, empty/error/offline states và tests UC15. PARTIAL nghiệm thu: PostgreSQL/thiết bị thật, khoảng trống lịch sử và chỉnh lịch còn cần kiểm chứng. Xem [audit hiện tại](../../reports/completion-audit-2026-11-03.md).

---

### FR-PAT-006: Cảnh báo Khẩn cấp & Nhắc lịch Người phụ thuộc cho Người chăm sóc (Caregiver Alert & Reminders)
* **Mô tả**: Gửi thông báo nhắc nhở cữ thuốc định kỳ của Người phụ thuộc đến điện thoại Người chăm sóc khi được BẬT quản lý riêng cho người phụ thuộc đó; tự động gửi thông báo đẩy khẩn cấp qua FCM đến Người chăm sóc khi phát hiện người bệnh bỏ lỡ 2 cữ thuốc liên tiếp.
* **Quy tắc liên quan**: [BR-ALT-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-001-dieu-kien-kich-hoat-canh-bao-2-lieu-lien-tiep), [BR-ALT-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-002-co-che-chong-spam--gioi-han-tan-suat-canh-bao), [BR-ALT-003](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-003-nhac-nho-lich-uong-cua-nguoi-phu-thuoc-cho-nguoi-cham-soc)
* **Tiền điều kiện**: Người chăm sóc đã kết nối chăm sóc với Người phụ thuộc.
* **Tiêu chí kiểm thử (Testable Criteria)**: Bật tùy chọn nhận lịch nhắc cho Người phụ thuộc A $\rightarrow$ Đến giờ hẹn, thiết bị Người chăm sóc nhận thông báo nhắc cữ của Người phụ thuộc A. Tắt tùy chọn $\rightarrow$ Không nhận thông báo cữ định kỳ. Giả lập phát sinh 2 cữ bỏ lỡ liên tiếp $\rightarrow$ Thông báo đẩy khẩn cấp kích hoạt gửi tới Người chăm sóc kèm thời gian chờ Cooldown 4 giờ chống spam.
* **Trạng thái**: PARTIAL — worker/policy/cooldown/FCM có; UI tự kết nối caregiver còn mock, cần E2E hai tài khoản.

---

### FR-PAT-007: Cấu hình Lịch trình Uống thuốc (Medication Scheduling)
* **Mô tả**: Thiết lập kế hoạch uống thuốc theo tần suất (hàng ngày, cách ngày, ngày trong tuần), gắn với bữa ăn và kiểm tra cảnh báo khoảng cách cữ dưới 4 giờ.
* **Quy tắc liên quan**: [BR-SCH-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-sch-001-quy-tac-cau-hinh-lich-trinh-dung-thuoc), [BR-SCH-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-sch-002-kiem-soat-xung-dot-gio-uong--khoang-cach-lieu)
* **Tiền điều kiện**: Người dùng chọn thuốc và mở biểu mẫu tạo lịch uống.
* **Tiêu chí kiểm thử (Testable Criteria)**: Đặt 2 cữ của cùng 1 loại thuốc cách nhau 2 giờ $\rightarrow$ Hệ thống hiển thị hộp thoại cảnh báo màu vàng khoảng cách liều quá gần.
* **Trạng thái**: PARTIAL — configureSchedule/SQLite/sinh cữ có; chưa nghiệm thu đủ tần suất/múi giờ/đổi lịch đa thiết bị.

---

### FR-PAT-008: Nhắc nhở Ngoại tuyến & Báo thức Cục bộ (Offline Alarms & Snooze)
* **Mô tả**: Đăng ký lịch báo thức chính xác (Exact Alarm) trên hệ điều hành thiết bị cho 7 ngày tiếp theo để phát thông báo kèm chuông ngay cả khi không có mạng Internet.
* **Quy tắc liên quan**: [BR-REM-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-rem-001-co-che-bao-thuc-cuc-bo-tren-thiet-bi), [BR-REM-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-rem-002-quy-tac-nhac-lai-snooze--leo-thang-canh-bao)
* **Tiền điều kiện**: Đến mốc giờ hẹn cữ thuốc.
* **Tiêu chí kiểm thử (Testable Criteria)**: Ngắt hoàn toàn kết nối Wi-Fi và 4G $\rightarrow$ Chuông báo thức vẫn kích hoạt chuẩn xác đến từng phút. Nếu người dùng chưa bấm "Đã uống", hệ thống gửi lại lịch nhắc sau mỗi 20 phút kể từ giờ hẹn, tối đa 3 lần nhắc lại.
* **Trạng thái**: PARTIAL — notification Android local/background callback có; runtime trước đó trên AVD, chưa chạy lại native/iOS/điện thoại trong audit.

---

### FR-PAT-009: Phân loại Trạng thái Cữ thuốc trong Ngày (Intake Status Logging)
* **Mô tả**: Ghi nhận trạng thái cữ uống thuốc gồm: Chờ uống (`scheduled`), Đã uống (`taken`) khi người dùng bấm xác nhận trong ngày, và Bỏ lỡ (`missed`) nếu hết ngày (sau 23:59) mà cữ thuốc vẫn chưa được xác nhận uống. Không hỗ trợ trạng thái uống trễ, không có tùy chọn bỏ qua cữ thuốc và không có tính năng uống bù. Nếu người dùng thực tế đã uống nhưng quên bấm xác nhận trong ngày dẫn đến cữ thuốc bị đánh dấu bỏ lỡ, người dùng có thể điều chỉnh trừ số lượng thuốc trong tủ qua bộ đếm nhanh Stepper `[-]` trên thẻ thuốc.
* **Quy tắc liên quan**: [BR-INT-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-int-001-dinh-nghia-trang-thai--cua-so-xac-nhan), [BR-INT-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-int-002-xu-ly-khi-quen-bam-xac-nhan-uong-thuoc)
* **Tiền điều kiện**: Cữ thuốc đến giờ nhắc nhở trong ngày.
* **Tiêu chí kiểm thử (Testable Criteria)**: Bấm xác nhận "Đã uống" trong ngày $\rightarrow$ Chuyển trạng thái `taken` và tự động trừ tồn kho. Chưa bấm xác nhận trong ngày $\rightarrow$ Giữ trạng thái `scheduled` và gửi lại nhắc nhở sau mỗi 20 phút (tối đa 3 lần). Sau 23:59 của ngày cữ thuốc $\rightarrow$ Cố định trạng thái `missed` (không thể chuyển lại thành `taken`). Thao tác trừ tồn kho bằng Stepper `[-]` trên thẻ thuốc không làm thay đổi trạng thái `missed`.
* **Trạng thái**: PARTIAL — local intake/trừ kho/missed có test; chưa nghiệm thu full stack mọi thiết bị trong audit.

---

### FR-PAT-010: Tủ thuốc Dùng chung Gia đình (Family Shared Cabinet)
* **Mô tả**: Cho phép tất cả các thành viên trong nhóm gia đình có quyền bình đẳng xem, thêm, sửa tồn kho và xóa thuốc trong tủ thuốc chung.
* **Quy tắc liên quan**: [BR-FAM-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-001-dong-nhat-quyen-tren-tu-thuoc-dung-chung), [BR-FAM-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-002-vong-doi-loi-moi-gia-dinh), [BR-FAM-004](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-004-kiem-soat-chia-se-ho-so-rieng-tu), [BR-FAM-005](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-005-tham-gia-nhieu-nhom-gia-dinh-multi-family-membership--tach-biet-tu-thuoc)
* **Tiền điều kiện**: Người dùng là thành viên hợp lệ của nhóm gia đình.
* **Tiêu chí kiểm thử (Testable Criteria)**: Thành viên sửa tồn kho thuốc gia đình $\rightarrow$ Bản ghi cập nhật tức thì và lưu vết người cập nhật rõ ràng. Lời mời hết hạn sau đúng 7 ngày.
* **Trạng thái**: INTEGRATED — API JWT phục vụ tạo nhóm, lời mời theo email, tham gia/rời nhóm và tủ thuốc chung. Thành viên cập nhật tồn kho qua ledger trên PostgreSQL. Lời mời được chia sẻ bằng mã trên app.

---

### FR-PAT-011: Kết nối Chăm sóc Người phụ thuộc (Caregiver - Dependent Consent)
* **Mô tả**: Cho phép Người chăm sóc sau khi gửi yêu cầu và được Người dùng/Người đại diện chấp thuận (`Consent Gate`) được cấp các quyền tương ứng để tạo đơn thuốc, thiết lập lịch uống và bấm xác nhận uống thuốc thay (`can_manage = true`). Quản lý gia đình không có quyền tự động gán quyền này.
* **Quy tắc liên quan**: [BR-FAM-003](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-003-co-che-ket-noi-nguoi-cham-soc--nguoi-phu-thuoc)
* **Tiền điều kiện**: Người chăm sóc đã gửi yêu cầu và được User (hoặc người đại diện) bấm "Chấp nhận".
* **Tiêu chí kiểm thử (Testable Criteria)**: Gửi yêu cầu chăm sóc $\rightarrow$ Bản ghi ở trạng thái `pending` và Người chăm sóc chưa có quyền truy cập. User bấm Chấp nhận $\rightarrow$ Liên kết kích hoạt, Người chăm sóc chuyển ngữ cảnh và thực hiện tạo đơn/xác nhận cữ thuốc thay thành công; người chưa được chấp thuận bị chặn hoàn toàn.
* **Trạng thái**: MOCK_UI + DB policy — consent/can_manage trên UI chưa nối canonical grant API.

---

### FR-PAT-012: Phân giải Xung đột Dữ liệu Đồng bộ (Sync Conflict Resolution)
* **Mô tả**: Khi phát sinh xung đột dữ liệu giữa SQLite trên máy và PostgreSQL trên máy chủ, hệ thống tự động ưu tiên bản ghi có mốc thời gian cập nhật mới hơn (`updated_at`), đồng thời hiển thị hộp thoại xác nhận cho phép người dùng trực tiếp đối chiếu và chủ động chọn giữ bản ghi trên máy hay bản ghi trên máy chủ.
* **Quy tắc liên quan**: [BR-SYNC-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-sync-001-nguyen-tac-phan-giai-xung-dot-du-lieu-ngoai-tuyen)
* **Tiền điều kiện**: Thiết bị khôi phục kết nối mạng và phát hiện xung đột dữ liệu với máy chủ.
* **Tiêu chí kiểm thử (Testable Criteria)**: Phát sinh xung đột dữ liệu $\rightarrow$ Bản ghi có mốc thời gian mới hơn được ưu tiên; hiển thị hộp thoại xác nhận xung đột để người dùng chọn phiên bản dữ liệu mong muốn $\rightarrow$ Bản ghi được chọn cập nhật chính xác trên cả 2 tầng CSDL.
* **Trạng thái**: PARTIAL — OCC/server_seq phát hiện conflict có; API resolve trong router cũ không mount, UI giải quyết chưa nối.

---

## 2. Ứng dụng Di động Bác sĩ (`AdminDoctorUI` Mobile)

### FR-DOC-001: Chuyển hướng Bảo vệ Bác sĩ Chưa Duyệt (Verification Guard Redirect)
* **Mô tả**: Điều hướng router chặn truy cập các tab tư vấn và chuyển hướng Bác sĩ về trang nộp/xem trạng thái hồ sơ nếu chưa được phê duyệt xác thực.
* **Quy tắc liên quan**: [BR-DOC-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-002-kiem-soat-huy-hieu-bac-si-chuyen-khoa)
* **Tiền điều kiện**: Tài khoản Bác sĩ có trạng thái hồ sơ là `pending`, `rejected` hoặc `suspended`.
* **Tiêu chí kiểm thử (Testable Criteria)**: Truy cập các tab tư vấn hoặc diễn đàn $\rightarrow$ Router tự động chặn và điều hướng về `/verification`.
* **Trạng thái**: MOCK_UI — có router guard, chưa xác thực trạng thái duyệt thật từ backend.

---

### FR-DOC-002: Tư vấn Bác sĩ & Chia sẻ Thẻ Đơn thuốc (Doctor Chat & Shared Card)
* **Mô tả**: Khi Bác sĩ bắt đầu cuộc trò chuyện với Bệnh nhân, trạng thái hội thoại là `pending` (chờ chấp nhận). Cho phép Bác sĩ xem nội dung đơn thuốc được Bệnh nhân chủ động đính kèm thành Thẻ dữ liệu trong chat.
* **Quy tắc liên quan**: [BR-DOC-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-001-kenh-bat-dau-tro-chuyen--chia-se-the-don-thuoc)
* **Tiền điều kiện**: Bệnh nhân và Bác sĩ đã kết nối hội thoại; Bệnh nhân gửi thẻ đơn thuốc vào cuộc trò chuyện.
* **Tiêu chí kiểm thử (Testable Criteria)**: Khung chat Bác sĩ bị khóa cho đến khi bệnh nhân chấp nhận yêu cầu. Bác sĩ chỉ xem được các đơn thuốc đính kèm trực tiếp trong phòng chat, không truy cập được hồ sơ bệnh án khác.
* **Trạng thái**: MOCK_UI — chưa có backend conversation/WebSocket/thẻ dữ liệu có phân quyền.

---

## 3. Trang Quản trị Web (`AdminDoctorUI/admin_web`)

### FR-ADM-001: Bắt buộc Nhập Lý do khi Từ chối Bác sĩ (Rejection Reason Constraint)
* **Mô tả**: Khi từ chối hồ sơ chứng chỉ hành nghề của Bác sĩ, hệ thống bắt buộc Quản trị viên phải nhập lý do từ chối cụ thể.
* **Quy tắc liên quan**: [BR-ADM-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-adm-001-bat-buoc-nhap-ly-do-khi-tu-choi-duyet-bac-si-doctor-rejection-reason-constraint)
* **Tiền điều kiện**: Quản trị viên nhấn nút "Từ chối" trên hồ sơ bác sĩ chờ duyệt.
* **Tiêu chí kiểm thử (Testable Criteria)**: Nhấn xác nhận từ chối khi để trống ô lý do $\rightarrow$ Báo lỗi bắt buộc nhập. Nhập lý do hợp lệ $\rightarrow$ Ghi nhận lý do và chuyển trạng thái sang `rejected`.
* **Trạng thái**: MOCK_UI — form bắt lý do có; chưa API/RBAC/validation phía server.

---

### FR-ADM-002: Khóa & Thu hồi Phiên Tài khoản Người dùng (User Account Moderation)
* **Mô tả**: Cho phép Quản trị viên chuyển trạng thái tài khoản vi phạm sang `disabled`, lập tức thu hồi mọi phiên đăng nhập của tài khoản đó.
* **Quy tắc liên quan**: [BR-ADM-002](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-adm-002-khoa-tai-khoan--thu-hoi-phien-tuc-thi-user-account-lock--instant-session-revocation)
* **Tiền điều kiện**: Quản trị viên mở danh sách người dùng trên trang quản trị web.
* **Tiêu chí kiểm thử (Testable Criteria)**: Bấm khóa tài khoản $\rightarrow$ Toàn bộ token bị thu hồi tức thì và người dùng bị đăng xuất ngay lập tức trên ứng dụng di động.
* **Trạng thái**: MOCK_UI — chưa luồng khóa tài khoản và revoke sessions từ admin thật.

---

# PHẦN II: YÊU CẦU PHI CHỨC NĂNG (NON-FUNCTIONAL REQUIREMENTS)

## 1. Khả năng Ngoại tuyến & Đồng bộ Dữ liệu (Offline & Caching)

### NFR-SYNC-001: Khả năng Hoạt động Ngoại tuyến (Offline-First Capability)
* **Mô tả**: Toàn bộ thao tác xem tủ thuốc, xem lịch nhắc và bấm xác nhận uống thuốc phải đọc và ghi trực tiếp vào cơ sở dữ liệu SQLite cục bộ trên thiết bị mà không phụ thuộc vào kết nối mạng Internet.
* **Chỉ số mục tiêu (Target Metric)**: Thời gian khởi động ứng dụng và hiển thị màn hình lịch thuốc hôm nay đạt dưới **300ms** khi thiết bị ở chế độ ngoại tuyến (Offline).
* **Trạng thái**: PARTIAL — thuốc/lịch/intake cá nhân local có; chưa đo startup <300ms và nghiệm thu toàn bộ scope.

---

### NFR-SYNC-002: Tính Toàn vẹn của Hàng đợi Đồng bộ (Sync Queue Integrity)
* **Mô tả**: Mọi thay đổi dữ liệu (Thêm, Sửa, Xóa) phát sinh trong lúc mất mạng phải được lưu vào bảng ghi nhật ký `sync_change_log`. Khi có mạng trở lại, tiến trình đồng bộ ngầm tự động đẩy dữ liệu lên máy chủ theo đúng thứ tự thời gian.
* **Chỉ số mục tiêu (Target Metric)**: **0% bản ghi bị trùng lặp** hoặc thất thoát dữ liệu sau khi đồng bộ lên PostgreSQL trung tâm.
* **Trạng thái**: PARTIAL — outbox/idempotency có; còn conflict/rejected/bootstrap/reconnect và nhiều thiết bị.

---

## 2. Bảo mật & Bảo vệ Quyền riêng tư Y tế (Security & Privacy)

### NFR-SEC-001: Lưu trữ Mã hóa Bảo mật Cục bộ (Encrypted Local Storage)
* **Mô tả**: Cơ sở dữ liệu SQLite cục bộ trên thiết bị di động chứa dữ liệu điều trị nhạy cảm của người bệnh phải được mã hóa bằng SQLCipher tiêu chuẩn AES-256-CBC.
* **Chỉ số mục tiêu (Target Metric)**: Khóa giải mã được tạo qua PBKDF2 với 64.000 vòng lặp HMAC-SHA256, lưu an toàn trong phần cứng thiết bị (`flutter_secure_storage` trên iOS Keychain / Android KeyStore); tuyệt đối không thể đọc trộm dữ liệu khi chưa giải mã.
* **Trạng thái**: NOT_IMPLEMENTED — SQLite dùng sqflite thường; chưa SQLCipher/mã hóa DB local.

---

### NFR-SEC-002: Bảo mật Token & Kiểm soát Phiên AI 24h (Secure Token Caching & AI Consent)
* **Mô tả**: Toàn bộ token xác thực (JWT Access Token, Refresh Token) phải lưu trong bộ nhớ phần cứng bảo mật. Dữ liệu hồ sơ y tế gửi vào Trợ lý AI phải tuân thủ nghiêm ngặt thời hạn phiên 24 giờ.
* **Chỉ số mục tiêu (Target Metric)**: 100% token bị cô lập khỏi tệp tin ứng dụng thông thường. Sau đúng 24 giờ kể từ thời điểm cấp quyền (`ExpiresAt = GrantedAt + 24h`), hệ thống tự động khóa và AI từ chối truy cập dữ liệu cá nhân cho đến khi được cấp quyền mới.
* **Trạng thái**: PARTIAL — Firebase SDK quản lý phiên; chưa chứng minh đầy đủ tiêu chí token và consent AI 24h.

---

## 3. Khả năng Tiếp cận & Trải nghiệm Người dùng (Accessibility)

### NFR-ACC-001: Co giãn Font chữ cho Người cao tuổi (Text Scaling Range)
* **Mô tả**: Giao diện ứng dụng phải hỗ trợ co giãn kích thước chữ hệ thống lên đến **2.0x** (chế độ người cao tuổi) mà không bị tràn màn hình (`RenderFlex overflow`), không bị đè chữ hoặc mất nút bấm.
* **Chỉ số mục tiêu (Target Metric)**: **0 lỗi layout overflow** trên mọi kích thước màn hình từ độ rộng tối thiểu **320dp** đến máy tính bảng (tuân thủ quy định dự án).
* **Trạng thái**: PARTIAL — có text scaling; chưa nghiệm thu toàn bộ màn hình và thiết bị ở mọi hệ số yêu cầu.

---

### NFR-ACC-002: Kích thước Vùng chạm Thao tác (Touch Target Sizing)
* **Mô tả**: Mọi nút bấm tương tác (bộ tăng giảm số lượng tồn kho, nút xác nhận uống thuốc, nút gửi tin nhắn) phải có diện tích vùng chạm tối thiểu **48dp x 48dp** để người lớn tuổi dễ thao tác chính xác.
* **Chỉ số mục tiêu (Target Metric)**: Tuân thủ tiêu chuẩn tiếp cận **WCAG 2.1 AAA**.
* **Trạng thái**: NOT_VERIFIED — cần audit kích thước vùng chạm trên toàn bộ flow.

---

### NFR-ACC-003: Ràng Buộc Cứng Thích Ứng Màn Hình & Co Giãn Linh Động Đa Thiết Bị (Hard Responsive Screen Adaptability & Zero-Overflow Constraint)
* **Mô tả**:
  - **Khả năng co giãn đa thiết bị (Multi-Device Adaptability)**: Toàn bộ các màn hình, widget, dialog, bottom sheet và danh sách trên ứng dụng di động bắt buộc phải có tính chất phản hồi co giãn (responsive), tự động thích nghi tối ưu với toàn dải kích thước màn hình vật lý phong phú của các dòng điện thoại thông minh: từ các dòng máy nhỏ có chiều rộng tối thiểu **320dp** (như iPhone SE 1st Gen, máy phổ thông giá rẻ), dải smartphone hiện đại phổ biến **360dp - 430dp** (iPhone 12/13/14/15/16 Pro Max, Samsung Galaxy S/A Series, Google Pixel, Xiaomi), các thiết bị màn hình gập (Foldables) mở rộng, cho tới máy tính bảng cỡ nhỏ và lớn **600dp - 1024dp+**.
  - **Tương thích đa dạng tỷ lệ khung hình**: Tự động cân đối bố cục hiển thị hoàn hảo trên mọi tỷ lệ màn hình thực tế: màn hình truyền thống `16:9`, chuẩn dài hiện đại `18:9`, `19.5:9`, `20:9`, siêu dài `21:9` (Sony Xperia) cũng như màn hình vuông/gần vuông `4:3`, `1:1` trên màn hình phụ của máy gập.
  - **Chính sách Tuyệt đối Không tràn Giao diện (Zero-Overflow Policy)**: Nghiêm cấm 100% mọi hiện tượng tràn điểm ảnh (`RenderFlex overflowed by ... pixels`) ở cả chiều ngang (Horizontal) lẫn chiều dọc (Vertical). Không được có bất kỳ cảnh báo lỗi bố cục nào trong Terminal/Console khi ứng dụng chạy ở chế độ Debug.
  - **Bọc văn bản động trong hàng ngang (Horizontal Flex Wrapping)**: Mọi widget hiển thị văn bản động, tên thuốc dài, liều lượng hoặc chuỗi nội dung người dùng nhập trong `Row` bắt buộc phải được bọc trong `Expanded` hoặc `Flexible`, có cấu hình `maxLines` và `overflow: TextOverflow.ellipsis` nhằm tuyệt đối ngăn chặn việc văn bản dài đẩy icon, nút bấm hoặc các widget khác ra khỏi khung nhìn (viewport).
  - **Cấm hardcode kích thước cố định (No Fixed Container Sizing)**: Nghiêm cấm gán cứng `width` hoặc `height` cố định trên các thẻ/container chứa nội dung có dung lượng biến thiên. Bắt buộc sử dụng các layout adapter linh hoạt (`Expanded`, `Flexible`, `LayoutBuilder`, `MediaQuery.sizeOf(context)` hoặc `Wrap`).
  - **Thích ứng bàn phím ảo & Hộp thoại cuộn (Keyboard Dynamic Insets & Scrollable Modals)**: Toàn bộ Dialog, Bottom Sheet và Form nhập liệu chứa `TextField` bắt buộc phải được bọc trong bộ chứa cuộn (`SingleChildScrollView` hoặc `ListView`) kết hợp bù lề động `MediaQuery.viewInsetsOf(context).bottom` để bàn phím ảo không che khuất trường nhập liệu và không gây tràn màn hình.
  - **Bảo toàn Vùng an toàn (SafeArea Compliance)**: 100% nội dung quan trọng và nút bấm tương tác phải nằm trọn trong `SafeArea`, không bị che khuất bởi tai thỏ (notch), Dynamic Island, camera đục lỗ (punch hole) hay thanh điều hướng cử chỉ cạnh đáy (gesture navigation bar).
* **Chỉ số mục tiêu (Target Metric)**:
  - **0 lỗi RenderFlex overflow** trên 100% thiết bị thử nghiệm (chiều rộng từ 320dp đến 1024dp+).
  - Hoạt động ổn định đồng thời cùng tính năng phóng to cỡ chữ hệ thống (**Text Scaling từ 1.0x đến 2.0x**).
  - **0 thành phần tương tác** bị che khuất khi mở bàn phím ảo hoặc thay đổi tỷ lệ hiển thị.
* **Trạng thái**: PARTIAL — patient responsive tests pass gồm 320dp; chưa nghiệm thu toàn bộ doctor/admin/runtime.

---

## 4. Hiệu năng & Độ chính xác (Performance & Accuracy)

### NFR-PERF-001: Tốc độ Tra cứu Danh mục Thuốc (Fuzzy Drug Search Latency)
* **Mô tả**: Tìm kiếm tên thuốc gần đúng (Fuzzy Search Trigram) trên CSDL Dược tham chiếu phải phản hồi nhanh chóng với độ trễ thấp ngay cả khi gõ không dấu hoặc sai chính tả.
* **Chỉ số mục tiêu (Target Metric)**: Độ trễ truy vấn **P95 Latency < 150ms** (mục tiêu thuật toán đạt `< 3.5ms` với chỉ mục GIN trên PostgreSQL).
* **Trạng thái**: NOT_VERIFIED — chưa API tra cứu thuốc nối mobile và benchmark theo yêu cầu.

---

### NFR-PERF-002: Độ chính xác Trích xuất Dữ liệu OCR (OCR Precision & Traceability)
* **Mô tả**: Độ chính xác bóc tách thông tin từ đơn thuốc in bằng công nghệ OCR kết hợp mô hình chuẩn hóa thực thể y tế.
* **Chỉ số mục tiêu (Target Metric)**: Độ chính xác tuyệt đối **Precision $P \ge 98\%$**, độ bao phủ **Recall $R \ge 90\%$**, tỷ lệ truy vết nguồn gốc đạt **100%**.
* **Trạng thái**: NOT_IMPLEMENTED — đã có OCR thật nhưng chưa đo precision/recall và chưa lưu provenance.
