# MA TRẬN TRUY VẾT YÊU CẦU (REQUIREMENT TRACEABILITY MATRIX - RTM)

Tài liệu này đối soát xuyên suốt toàn bộ hệ thống MediTwin từ **Quy tắc Nghiệp vụ (BR)** $\rightarrow$ **Yêu cầu Chức năng (FR)** $\rightarrow$ **Use Case (UC)** $\rightarrow$ **Tính năng (FEAT)** $\rightarrow$ **Màn hình Giao diện** $\rightarrow$ **Cơ sở Dữ liệu & Backend**.

---

## BẢNG MA TRẬN ĐỐI SOÁT HỆ THỐNG

| Quy tắc Nghiệp vụ (BR) | Yêu cầu Chức năng (FR) | Use Case | Mã Tính năng | Màn hình Giao diện liên quan | Thành phần Backend / CSDL | Trạng thái Thực tế |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| **BR-MED-001** (Danh mục vs Tự nhập) | **FR-PAT-001** (Đăng ký thuốc tự nhập) | `UC02` | `FEAT-001` | Màn hình Thêm thuốc (`add_medicine_screen.dart`) | SQLite `cabinet_items` | Giao diện đã xong |
| **BR-MED-002** (Tự động trừ tồn kho) | **FR-PAT-002** (Nút tồn kho & trừ lùi) | `UC03`, `UC13` | `FEAT-002` | Thẻ thuốc (`medicine_card.dart`) | SQLite Stock Handler | Giao diện đã xong |
| **BR-MED-003** (Cảnh báo tồn & hạn) | **FR-PAT-001** (Quản lý thuốc) | `UC01` | `FEAT-001` | Danh sách Tủ thuốc (`medicine_list_screen.dart`) | SQLite Expiry Query | Giao diện đã xong |
| **BR-MED-004** (Trùng lặp thuốc) | **FR-PAT-001** (Đăng ký thuốc) | `UC02` | `FEAT-001` | Hộp thoại cộng dồn tồn kho | SQLite Duplicate Checker | Giao diện đã xong |
| **BR-RX-001** (Kiểm duyệt OCR bắt buộc)| **FR-PAT-004** (Màn hình kiểm duyệt) | `UC06` | `FEAT-008` | Màn hình Xác minh đơn (`ocr_review_screen.dart`) | FastAPI OCR Service | Giao diện đã xong |
| **BR-RX-002** (Xử lý không khớp danh mục)| **FR-PAT-004** (Kiểm duyệt OCR) | `UC06` | `FEAT-008` | Thẻ thuốc tự nhập từ OCR | Trigram Fuzzy Matcher | Giao diện đã xong |
| **BR-SCH-001** (Cấu hình lịch trình) | **FR-PAT-007** (Cấu hình lịch uống) | `UC10` | `FEAT-003` | Màn hình Tạo lịch (`schedule_create_screen.dart`) | Local Alarm & SQLite | Giao diện đã xong |
| **BR-SCH-002** (Cảnh báo khoảng cách) | **FR-PAT-007** (Cấu hình lịch uống) | `UC10` | `FEAT-003` | Hộp thoại cảnh báo khoảng cách cữ | Form Validation Guard | Giao diện đã xong |
| **BR-REM-001** (Báo thức ngoại tuyến) | **FR-PAT-008** (Báo thức cục bộ) | `UC12` | `FEAT-004` | Hộp thoại Nhắc nhở (`reminder_dialog.dart`) | Local Notification Engine | Đã có mã nguồn |
| **BR-REM-002** (Nhắc lại Snooze) | **FR-PAT-008** (Báo thức cục bộ) | `UC12` | `FEAT-004` | Nút Nhắc lại sau 10 phút | Local Alarm Scheduler | Đã có mã nguồn |
| **BR-INT-001** (Phân loại trạng thái) | **FR-PAT-009** (Nhật ký uống thuốc) | `UC13` | `FEAT-005` | Trang chủ Today View (`home_today_view.dart`) | SQLite `intake_logs` | Giao diện đã xong |
| **BR-INT-002** (Uống bù trong 48h) | **FR-PAT-009** (Nhật ký uống thuốc) | `UC14` | `FEAT-005` | Hộp thoại Uống bù (`late_intake_dialog.dart`) | SQLite `intake_logs` | Giao diện đã xong |
| **BR-ADH-001** (Tỷ lệ tuân thủ) | **FR-PAT-005** (Đo lường tuân thủ) | `UC15` | `FEAT-006` | Màn hình Báo cáo (`adherence_report_screen.dart`)| Analytics Engine | Giao diện đã xong |
| **BR-ADH-002** (Chuỗi ngày Streak) | **FR-PAT-005** (Đo lường tuân thủ) | `UC15` | `FEAT-006` | Thẻ Streak trên Trang chủ | Streak Calculator | Giao diện đã xong |
| **BR-FAM-001** (Tủ thuốc chung) | **FR-PAT-010** (Tủ thuốc gia đình) | `UC01`, `UC16`| `FEAT-007` | Màn hình Tủ thuốc gia đình | PostgreSQL & SQLite Sync | Giao diện đã xong |
| **BR-FAM-002** (Hạn mã mời 7 ngày) | **FR-PAT-010** (Tủ thuốc gia đình) | `UC16` | `FEAT-007` | Hộp thoại Mời thành viên | FastAPI `family_invitations` | Giao diện đã xong |
| **BR-FAM-003** (Quản lý Dependent) | **FR-PAT-011** (Hồ sơ Dependent) | `UC17` | `FEAT-007` | Màn hình Hồ sơ người phụ thuộc | RBAC Permission Guard | Giao diện đã xong |
| **BR-FAM-004** (Quyền riêng tư chia sẻ)| **FR-PAT-010** (Tủ thuốc gia đình) | `UC16` | `FEAT-007` | Màn hình Cài đặt chia sẻ hồ sơ | Policy Engine | Giao diện đã xong |
| **BR-ALT-001** (Cảnh báo quên 2 cữ) | **FR-PAT-006** (Cảnh báo khẩn cấp) | `UC18` | `FEAT-009` | Màn hình Giám sát người thân | Background FCM Worker | Giao diện đã xong |
| **BR-ALT-002** (Thời gian chờ 4h) | **FR-PAT-006** (Cảnh báo khẩn cấp) | `UC18` | `FEAT-009` | Cơ chế chống spam cảnh báo | Cooldown Validator | Giao diện đã xong |
| **BR-AI-001** (Cấp quyền phiên 24h) | **FR-PAT-003** (Cổng cấp quyền AI) | `UC19` | `FEAT-010` | Hộp thoại Cấp quyền AI | `ai_consents` Session | Giao diện đã xong |
| **BR-AI-002** (Rào chắn an toàn y tế) | **FR-PAT-003** (Cổng cấp quyền AI) | `UC19` | `FEAT-010` | Màn hình Trợ lý AI (`ai_chat_screen.dart`) | Gemini Guardrail Prompt | Giao diện đã xong |
| **BR-DOC-001** (Kênh chat & thẻ đơn) | **FR-DOC-002** (Tư vấn Bác sĩ) | `UC20` | `FEAT-011` | Màn hình Chat 1-1 (`chat_screen.dart`) | WebSocket & Chat Backend | Giao diện đã xong |
| **BR-DOC-002** (Huy hiệu Bác sĩ) | **FR-DOC-001** (Chuyển hướng bảo vệ) | `UC20`, `UC21`| `FEAT-012` | Màn hình Hồ sơ xác thực bác sĩ | App Router Auth Guard | Giao diện đã xong |
| **BR-ADM-001** (Lý do từ chối) | **FR-ADM-001** (Quản trị xét duyệt) | `UC22` | `FEAT-013` | Hộp thoại Từ chối Bác sĩ trên Web Admin | FastAPI `doctor_verifications` | Giao diện đã xong |
| **BR-ADM-002** (Khóa tài khoản) | **FR-ADM-002** (Quản lý người dùng) | `UC23` | `FEAT-013` | Bảng Quản lý tài khoản trên Web Admin | Token Revocation Service | Giao diện đã xong |
