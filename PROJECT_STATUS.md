# Hiện trạng từng phân hệ — 30/12/2026

Bảng này đối chiếu với mã nguồn ngày 30/12/2026 và thay cho bảng từng nằm trong README. Các mục "Cập nhật" bên dưới là nhật ký theo mốc thời gian.

| Phân hệ | Đã có trong mã nguồn | Còn thiếu |
|---|---|---|
| Tài khoản và phân quyền | Đăng ký, đăng nhập, JWT, làm mới và thu hồi phiên cho cả ba ứng dụng; cấp admin bằng công cụ server | Xác minh email, khôi phục mật khẩu, MFA cho admin |
| Tủ thuốc và tồn kho | Tủ cá nhân dùng SQLite trên thiết bị và đồng bộ với server; bản web đọc/ghi qua API; có lịch sử biến động và chống âm kho | Nghiệm thu trên nhiều thiết bị |
| Đơn thuốc và OCR | Nhập đơn thủ công; quét ảnh qua Gemini, người dùng kiểm tra rồi mới điền vào đơn | Nối kết quả quét với danh mục thuốc; nghiệm thu với dịch vụ thật |
| Lịch uống và nhắc thuốc | Tạo/sửa/xóa lịch, xác nhận uống và trừ kho, báo thức trên thiết bị, worker nhắc lại và quét cữ bỏ lỡ | Nghiệm thu trên máy thật khi app đóng, khởi động lại máy, FCM thật |
| Tuân thủ | Streak và biểu đồ 7/30 ngày tính từ lần uống thật | Nghiệm thu với lịch sử dài ngày |
| Gia đình | Tạo nhóm, mời bằng mã gắn với email, tham gia/rời, quản lý thành viên; tủ thuốc chung có lịch sử thay đổi | Quản lý người phụ thuộc, chia sẻ hồ sơ có đồng thuận, dùng khi mất mạng |
| Hồ sơ sức khỏe | Chiều cao, cân nặng, nhóm máu, dị ứng, bệnh nền, lịch tiêm, kết quả xét nghiệm nhập tay | Theo dõi chỉ số theo thời gian, OCR phiếu xét nghiệm, dùng khi mất mạng |
| Đồng bộ và ngoại tuyến | API đẩy/kéo theo `server_seq`, hàng đợi trên thiết bị cho dữ liệu thuốc cá nhân | Màn hình xử lý xung đột; gia đình, sức khỏe, forum và chat vẫn cần mạng |
| Dữ liệu thuốc | Drug DB riêng có phiên bản và bằng chứng; công cụ nhập dữ liệu DAV; chatbot tra cứu được | Bộ dữ liệu đã duyệt để phát hành; màn hình tra cứu thuốc trong ứng dụng |
| Trợ lý AI | Chat cần đăng nhập, trả lời kèm nguồn, đọc ảnh đơn thuốc, nhập bằng giọng nói | Kiểm soát đồng thuận 24 giờ ở server, đọc câu trả lời thành tiếng |
| Forum cộng đồng | Chuyên mục, tìm kiếm, bài viết, bình luận, thích, báo cáo | Thông báo đẩy |
| Tư vấn bác sĩ 1–1 | Danh bạ bác sĩ đã xác minh, yêu cầu kết nối, tin nhắn thời gian thực, thẻ đơn thuốc có kiểm tra quyền | Chia sẻ xét nghiệm, thông báo đẩy, chat ngoại tuyến |
| Quản trị | Tổng quan cộng đồng, chuyên mục, xử lý báo cáo, duyệt/từ chối/đình chỉ bác sĩ | Khóa/mở người dùng, thống kê toàn hệ thống |

Kiểm thử backend ngày 30/12/2026 trên checkout `user-ui` (gồm cả thay đổi chưa commit): 175 bài đạt, 5 bài bỏ qua. Các lỗi `test_cabinet.py` ghi nhận ngày 17/10 không còn. Chưa chạy lại kiểm thử Flutter và PostgreSQL trong lần này.

# Cập nhật 26/12/2026 — API gia đình và hồ sơ sức khỏe

- App bệnh nhân dùng phiên MediTwin JWT để tạo nhóm, mời qua mã gắn với email, tham gia, rời và quản lý thành viên. Tủ thuốc chung cho phép thành viên cập nhật danh mục và tồn kho. Lịch sử biến động hiển thị người thực hiện và số lượng thay đổi.
- Hồ sơ cá nhân lưu chiều cao, cân nặng, nhóm máu, dị ứng, bệnh nền, lịch tiêm và kết quả xét nghiệm nhập tay. Trang chủ lấy lịch tiêm sắp tới từ API. Màn hình xét nghiệm chỉ hiển thị dữ liệu đã lưu.
- Migration `system_0007` cung cấp dữ liệu và quyền truy cập cho hai luồng. QA dùng PostgreSQL riêng, JWT và tài khoản ứng dụng giới hạn quyền. Mã mời hết hạn, mã sai email và quyền đọc/xóa chéo tài khoản đã được kiểm tra.
- Hai bài Flutter qua HTTP thật đạt. Một bài chạy thao tác tạo nhóm, thêm thuốc và mở kết quả xét nghiệm ở 320dp. Bài còn lại kiểm tra vòng đời lời mời, quyền thành viên, tồn kho và hồ sơ cá nhân với hai tài khoản. Phân tích tĩnh ứng dụng bệnh nhân không báo lỗi.
- Các luồng mới truy cập API trực tuyến. Yêu cầu chăm sóc người phụ thuộc, chia sẻ hồ sơ có đồng thuận, đồng bộ offline và OCR phiếu xét nghiệm vẫn là các hạng mục riêng trong ma trận yêu cầu. [Cách chạy kiểm thử](database/OPERATIONS.md#family-and-personal-health-checks).

# Cập nhật 26/12/2026 — lịch thuốc, đồng bộ và worker thông báo

- Sửa luồng đổi và xóa giờ uống trên web và SQLite. Cữ còn hợp lệ giữ ID, cữ tương lai bị thay thế được hủy và lịch sử xác nhận được giữ lại. SQLite sinh cữ theo múi giờ lưu trên lịch.
- Với lịch 3 giờ mỗi ngày trong 7 ngày, phép đo cục bộ ghi nhận số truy vấn `SELECT` vào bảng cữ thuốc giảm từ 21 xuống 1. Kết quả vẫn có 21 cữ.
- Migration `system_0006` cấp quyền riêng cho worker thông báo. API dùng quyền ứng dụng để ghi biến động tồn kho cá nhân và xếp thông báo thử. Đã kiểm tra chạy worker một vòng, nâng cấp và hoàn tác migration trên PostgreSQL thử nghiệm. [Hướng dẫn vận hành](database/OPERATIONS.md).
- Kết quả kiểm tra gồm 167 bài backend đạt và 1 module PostgreSQL được chạy riêng với 3 bài đạt. Cơ sở dữ liệu đạt 16 bài. Flutter đạt 96 bài cho ứng dụng bệnh nhân, 15 cho bác sĩ và 13 cho quản trị. Phân tích tĩnh ứng dụng bệnh nhân không báo lỗi.

Tại mốc này còn phần gia đình, hồ sơ sức khỏe, xung đột trên nhiều thiết bị, FCM, báo thức trên thiết bị thật và diễn tập triển khai cùng khôi phục dữ liệu. Các kết quả PostgreSQL ở trên dùng dữ liệu tổng hợp trong môi trường thử nghiệm.

# Cập nhật 03/11/2026 — streak và kiểm tra hoàn thiện

Đã nối streak/current-longest và biểu đồ tuân thủ 7/30 ngày với intake events thật,
thêm API JWT/owner cho adherence/today, sửa web xác nhận uống qua backend và bỏ
fallback thuốc mẫu. Native dùng SQLite có nhãn chờ đồng bộ, retry dữ liệu độc lập
với Firebase push. Backend **196 passed, 1 skipped**; patient **94 passed**, analyze
sạch; doctor **15 passed**; admin **13 passed**; database **6 passed, 13 skipped**.

**Chưa hoàn thiện toàn ứng dụng/chưa đủ bằng chứng release:** family/health và lịch
tiêm trang chủ còn mock; PostgreSQL/role separation/FCM/thiết bị thật và các gate
bảo mật còn thiếu. [Audit, quy tắc streak, giới hạn và log hiện tại](reports/completion-audit-2026-11-03.md).
Các phần dưới là mốc lịch sử, không phải kết quả của lần kiểm tra này.

# Tích hợp 20/10/2026

Đã cập nhật main lên `94e2eca` và ghép thay đổi local: thuốc cá nhân/SQLite/sync, nhắc thuốc, cộng đồng/JWT, chatbot có nguồn, giọng nói và OCR. Firebase có thể đổi sang phiên MediTwin để dùng chung cộng đồng/OCR; JWT cũng dùng được sync/notification. Kiểm chứng sau tích hợp được ghi trong `reports/merge-validation-2026-10-20.md`.

Phần dưới là audit lịch sử ngày 15/10, không phải kết luận kiểm thử bản đã tích hợp.

# Tiến độ MediTwin — cập nhật 15/10/2026

**Toàn hệ thống khoảng 50% (ước lượng 45–55%), chưa tích hợp đầy đủ, chưa đủ bằng
chứng phát hành.** Mô hình chấm có trọng số đạt 48,8/100, không lấy số màn hình
hoặc tỷ lệ test pass làm mức hoàn thiện sản phẩm.

Nguồn kiểm tra: checkout `latest/`, `main` tại `091b309` cùng thay đổi chưa commit.
[Báo cáo tổng quan, cách chấm và thiếu hụt theo module](reports/system-audit-2026-10-15.md).

## Tổng quan module

| Module | Ước lượng % | Tình trạng / việc còn thiếu chính |
|---|---:|---|
| Xác thực bệnh nhân | 75 | Firebase/phiên backend có; còn role bác sĩ/admin và QA phiên |
| Tủ cá nhân/tồn kho/đơn nhập tay | 80 | SQLite/ledger/sync có; tủ gia đình chưa nối |
| Danh mục thuốc | 42,5 | Drug DB/hydration có; thiếu tìm kiếm thật cho mobile |
| OCR | 15 | Review mẫu; chưa pipeline trích xuất/mapping thật |
| Lịch/nhắc/push/worker | 80 | Luồng cá nhân có; còn family UI và ma trận thiết bị |
| Nhật ký/tuân thủ | 60 | Uống/trừ kho có; chart/streak còn dữ liệu mẫu |
| SQLite/sync | 52,5 | Sync self có; thiếu resolve conflict, bootstrap/multi-device |
| Gia đình/dependent | 32,5 | Model/policy và UI mock; thiếu API/consent/tủ chung |
| Hồ sơ/vaccine/lab | 27,5 | UI/repository mock; chưa CRUD/sync thật |
| AI/consent/giọng nói | 47,5 | HTTP/Gemini có; auth/scope/consent/RAG/audio thiếu |
| Cộng đồng/chat | 20 | UI mock; thiếu backend realtime/lưu trữ |
| Bác sĩ | 27,5 | useMockData=true; thiếu auth/chứng chỉ/patient/chat thật |
| Admin web | 27,5 | useMockData=true; thiếu RBAC/duyệt/khóa/KPI thật |
| Vận hành/bảo mật/QA | 32,5 | Database CI/runbook có; thiếu full-stack CI/deploy/NFR |

## Đã triển khai và kiểm tra

- [x] SQLite engine/5 migration và tests schema/invariant/local repository.
- [x] Thuốc cá nhân, stepper chống âm, ledger, đơn nhập tay, soft delete.
- [x] Local lịch 7 ngày, nhắc 0/20/40/60 phút, uống/trừ kho một lần.
- [x] Firebase bệnh nhân: đăng ký, xác minh email, đăng nhập/reset và backend session.
- [x] Batch/pull có JWT/owner/device/OCC cho self profile và tủ cá nhân.
- [x] Outbox/FCM retry theo thiết bị; caregiver policy/cooldown/opt-in.
- [x] Sửa URL chatbot khi MEDITWIN_API_URL có /api/v1; 3 regression cases mới.
- [x] Đối chiếu docs phạm vi/UC/BR/FR, OpenAPI và provider thực tế.
- [x] Cập nhật tiến độ, FR/RTM, API và workflow theo audit này.

## Còn thiếu để nghiệm thu đầy đủ

- [ ] Chatbot xác thực và giới hạn StockLot canonical theo chủ hồ sơ/RLS context.
- [ ] Consent AI 24h phía server, RAG/evidence, VOSK/TTS.
- [ ] API/UI resolve conflict, phục hồi rejected/conflict, bootstrap/sync nhiều máy.
- [ ] Family/invite/dependent/consent/can_manage/tủ chung qua API và UI thật.
- [ ] Mobile tra cứu Drug DB, OCR upload/staging/review/provenance thật.
- [ ] CRUD/sync thật bệnh nền/dị ứng/vitals/lab/vaccine.
- [ ] Chart/streak/báo cáo tuân thủ từ intake events thật, kiểm thử UC15.
- [ ] Forum/chat có auth/realtime/lưu trữ/thẻ dữ liệu/kiểm duyệt.
- [ ] Bác sĩ/admin auth/role thật, chứng chỉ/duyệt, khóa/mở/revoke sessions.
- [ ] Inbox thông báo lưu bền vững/read status/sync, thay state trong RAM.
- [ ] Mã hóa local theo NFR, performance/security/accessibility/restore tests.
- [ ] CI Flutter/backend, full-stack deploy API/worker/DB/Redis.
- [ ] E2E PG/FCM/Android vật lý/reboot/offline/nhiều thiết bị/iOS/web.

## Kiểm tra trong đợt này

| Kiểm tra | Kết quả |
|---|---|
| Backend, ép SQLite tách cấu hình DB thật | 67 passed, 1 module PostgreSQL skipped; 915 warnings |
| Database | 6 passed, 6 PostgreSQL skipped; Docker daemon chưa hoạt động |
| Patient full unit/widget trước sửa URL | 38 passed, gồm responsive 320dp |
| Chatbot sau sửa URL | 5 passed (3 mới + 2 cũ); hiện tổng patient 41, chưa gọi là full 41 |
| Patient analyze/format sau sửa URL | Analyze pass; 2 file đổi đúng dart format |
| UTF-8 cuối | 485 file, 0 vấn đề; report/status local links và git diff --check pass |
| Bác sĩ/admin | Analyze pass ở bản sao tạm dùng dependency tương thích SDK; doctor smoke 1 passed; admin chưa có test directory |
| Lockfile doctor/admin trong checkout | pub get --enforce-lockfile chưa pass: SDK yêu cầu đổi 4 transitive dependencies; giữ nguyên lockfile chung |
| Native Android/FCM/PostgreSQL QA/Gemini thật | Chưa chạy lại trong đợt audit |

Không coi skipped là pass. [Bằng chứng push trước đó](reports/notification-verification.md)
phải đọc cùng giới hạn của báo cáo. Không dùng các ca lịch sử như lần chạy hiện tại.

## Quy tắc duy trì và môi trường chung

1. Mỗi tính năng thay đổi phải cập nhật checklist và trạng thái FR/RTM tương ứng.
2. Xem thuốc/lịch và xác nhận uống phải đọc/ghi SQLite khi ngoại tuyến.
3. AI chỉ đọc dữ liệu được cấp quyền; hết hạn 24h còn phải enforce ở server.
4. Trước commit chạy format file đổi, analyze/tests phù hợp và check_encoding.dart.
   Chưa commit/push trong đợt audit này.
5. Dùng lại checkout/worktree phù hợp; kiểm tra Git status/tiến trình trước dọn.
   Không git clean -fdx/reset thay đổi chung; giữ SDK/secret/DB/evidence/log chưa rõ chủ.
6. Sau test chỉ dọn cache/artifact tái tạo được; giữ dependency cache cho lần sau.
   Đã dọn 22 thư mục artifact/cache, 351 file, 140,82 MiB; bản sao audit tạm đã xóa.

## Rà soát file 15/10/2026

Xem [file trùng/tạm/chưa dùng](reports/workspace-files-2026-10-15.md): 651 file
giống giữa root/latest, 120 file khác; 85 ứng viên Dart chưa reachable qua
main/test. Phát hiện 6 import admin web resolve sai vị trí, cần xử lý trước khi
coi compile/analyze đã nghiệm thu; kết quả pass bản sao tạm trước đó chưa đủ.
Đã dọn thêm 8 Kotlin error logs cũ (520 byte), không xóa mã nguồn hoặc DB.
