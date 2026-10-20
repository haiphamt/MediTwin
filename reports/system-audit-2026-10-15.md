# Rà soát toàn hệ thống MediTwin — 15/10/2026

## Kết luận

**Chưa tích hợp đầy đủ. Ước lượng hoàn thiện khoảng 50% toàn phạm vi sản phẩm**
(điểm mô hình 48,8/100; khoảng đánh giá 45–55%). Đây là ước lượng kỹ thuật theo
docs, không phải tỷ lệ test pass hay chứng nhận sẵn sàng phát hành.

Luồng nổi bật hiện tại là **thuốc cá nhân → SQLite → lịch/cữ → xác nhận uống và
trừ kho → hàng đợi đồng bộ → API xác thực**, cùng nhắc cục bộ và push Android.
Gia đình, hồ sơ sức khỏe, diễn đàn, bác sĩ và quản trị còn thiếu tích hợp chính.
Việc đã dựng màn hình không đồng nghĩa đã hoàn tất nghiệp vụ.

## Phạm vi và bằng chứng

- Checkout `D:/Projects/AISC26/latest`, `main`, HEAD
  `091b309077c9652aefa9c195f3336e701154b0a6`, **bao gồm thay đổi chưa commit**.
  Thư mục cha là bản sao cũ, không phải Git root. `git worktree list` chỉ có
  checkout này; không có managed worktree đính kèm. Chưa đối chiếu nhánh remote.
- Đọc [phạm vi gốc](../docs/00-tai-lieu-chuan-du-an.md),
  [UC01–UC23/FEAT](../docs/02-nghiep-vu/dac-ta-use-case.md),
  [BR](../docs/02-nghiep-vu/quy-tac-nghiep-vu.md),
  [FR/NFR](../docs/03-yeu-cau/dac-ta-yeu-cau.md),
  [RTM](../docs/03-yeu-cau/ma-tran-truy-vet.md),
  [API](../docs/05-kien-truc/dac-ta-api.md),
  [kiến trúc](../docs/05-kien-truc/kien-truc-tong-the.md),
  [kiến trúc DB](../database/ARCHITECTURE.md), workflow và QA/test strategy.
- Đối chiếu router được mount trong `backend/app/main.py`, OpenAPI thực tế,
  provider được chọn ở Flutter, repository, migration, worker và test.
  Endpoint tồn tại trong file nhưng không mount không được tính là API đang hoạt động.
- [Báo cáo push trước đó](notification-verification.md) là bằng chứng lịch sử
  cùng ngày. Các ca Android native/FCM/PostgreSQL ở đó **không được coi là đã
  chạy lại trong audit này**. Chưa gọi Gemini thật hay nghiệm thu thiết bị thật.
- Chưa đọc lại DOCX/PDF ở thư mục cha; cơ sở yêu cầu lần này là Markdown của checkout.

## Phương pháp chấm tiến độ

G = giao diện/cấu hình bề mặt (20%); N = nghiệp vụ/lưu trữ (30%);
T = tích hợp luồng thật (30%); K = kiểm chứng (20%). Chấm 0/25/50/75/100 tương ứng
chưa có / khung hoặc mock / một phần / phần lớn nhưng còn giới hạn / đầy đủ ở
tiêu chí đó theo bằng chứng hiện có. G cao không xác nhận backend hoặc QA.
Trọng số do audit đề xuất theo vai trò module, chưa phải kế hoạch công sức được nhóm duyệt.

`Điểm module = 0,2G + 0,3N + 0,3T + 0,2K`.
`Tổng = Σ(trọng số × điểm module)/100`; tổng trọng số = 100.

| Module | Trọng số | G | N | T | K | Điểm % |
|---|---:|---:|---:|---:|---:|---:|
| Xác thực bệnh nhân/phiên/thiết bị | 7 | 100 | 75 | 75 | 50 | 75 |
| Tủ cá nhân/tồn kho/đơn nhập tay | 11 | 100 | 75 | 75 | 75 | 80 |
| Danh mục/tra cứu thuốc | 5 | 75 | 50 | 25 | 25 | 42,5 |
| OCR | 7 | 75 | 0 | 0 | 0 | 15 |
| Lịch/nhắc/push/worker | 11 | 100 | 75 | 75 | 75 | 80 |
| Nhật ký/tuân thủ | 7 | 100 | 50 | 50 | 50 | 60 |
| SQLite/đồng bộ | 10 | 25 | 75 | 50 | 50 | 52,5 |
| Gia đình/người phụ thuộc | 8 | 100 | 25 | 0 | 25 | 32,5 |
| Hồ sơ/vaccine/xét nghiệm | 5 | 100 | 25 | 0 | 0 | 27,5 |
| AI/consent/giọng nói | 7 | 100 | 50 | 25 | 25 | 47,5 |
| Cộng đồng/chat bệnh nhân | 5 | 100 | 0 | 0 | 0 | 20 |
| Ứng dụng bác sĩ | 5 | 100 | 25 | 0 | 0 | 27,5 |
| Admin web | 5 | 100 | 25 | 0 | 0 | 27,5 |
| Vận hành/bảo mật triển khai/QA | 7 | 25 | 50 | 25 | 25 | 32,5 |
| **Tổng có trọng số** | **100** | | | | | **48,8** |

## Thiếu hụt theo module

| Module / yêu cầu | Đã có, bằng chứng | Còn thiếu |
|---|---|---|
| Xác thực | Firebase email/password, xác minh/reset, backend session, token revoked/user active; `firebase_session_service.dart`, `identity/firebase_auth.py` | Auth/điều hướng role bác sĩ/admin, kiểm thử vòng đời phiên/khóa đa thiết bị, cấu hình web/iOS. Preferences chứa metadata không thay mã hóa hồ sơ |
| Tủ cá nhân/đơn, UC01–05/07/08, FR-PAT-001/002 | Provider chọn `LocalMedicineRepository` cho user thật; SQLite, ledger, stepper chống âm, soft delete, đơn thủ công; test_cabinet/local_medicine_repository tests | Tủ gia đình, tra cứu thật, nghiệm thu đủ sửa đơn/phân lô/hạn dùng/duplicate/nhiều máy; chưa đo mục tiêu <100ms |
| Danh mục thuốc | Drug DB, ETL/provenance/SCD2, `core/drug_client.py`, hydration tests | API fuzzy cho mobile, provider tra cứu thật, cache/release version và xử lý không khớp; benchmark NFR-PERF-001 |
| OCR, UC06, FR-PAT-004 | Dialog nhập/review | `_scanPrescription` trong `add_prescription_screen.dart` dùng Future.delayed và dữ liệu mẫu. Thiếu upload/camera→OCR→staging→mapping→review→commit, chất lượng/provenance. Chat AI nhận ảnh không thay pipeline OCR |
| Lịch/nhắc, UC09–12, FR-PAT-007/008 | configureSchedule, sinh cữ 7 ngày, nhắc 0/20/40/60 phút, cancel, callback nền; `notification_service.dart`, `run_notifications.py`, outbox/FCM | Chưa nghiệm thu lại native, chưa điện thoại/iOS; reboot/Doze/timezone/DST, đổi/tạm ngưng lịch UI; local dùng timezone thiết bị cần đối chiếu timezone lịch. Cần API/worker được chạy đúng |
| Nhật ký/tuân thủ, UC13–15, FR-PAT-005/009 | takeOccurrence local atomic, intake command/idempotency, missed/khóa cuối ngày, regression tests | Biểu đồ `_weekData`/`_monthData` còn cố định; streak chưa có aggregation/test UC15 đầy đủ; thiếu báo cáo thật theo hồ sơ/thời gian |
| Sync, FR-PAT-012/NFR-SYNC | 5 migration, batch/pull JWT/owner/device, idempotency/OCC/server_seq, outbox mobile và test | Chỉ self profile/tủ cá nhân; API resolve conflict thật chưa mount/UI chưa nối; phục hồi conflict/rejected; chưa listener reconnect chuyên biệt trong MobileSyncService; multi-device/reinstall/bootstrap và PG E2E |
| Gia đình/dependent, UC16/17, FR-PAT-010/011 | Canonical model/migration/RLS; UI `MockFamilyRepositoryImpl` | API/UI nhóm, mời/accept/reject/hết hạn 7 ngày/rời/chuyển quản lý; dependent CRUD, consent/can_manage, chuyển hồ sơ, tủ chung, revoke và sync. own_profile chỉ nhận self của chính user |
| Caregiver, UC18, FR-PAT-006 | Worker 2 cữ missed, cooldown 4h, grant/share còn hiệu lực, opt-in mặc định tắt, encrypted token/outbox | UI tự cấp quyền chưa nối; cần E2E hai tài khoản kết nối qua UI→nhận alert. Worker với grant có sẵn không hoàn tất UC16/17 |
| Hồ sơ sức khỏe | Self profile qua auth, models/migration/screens | Provider chọn MockHealthProfileRepositoryImpl/MockHealthRecordsRepositoryImpl; thiếu CRUD thật dị ứng/bệnh nền/vitals/lab/vaccine/file storage/sync/nhắc lịch/quyền |
| AI, UC19, FR-PAT-003 | Flutter HTTP `/api/chat`, Gemini text/ảnh, ngữ cảnh đơn/cờ revoke, disclaimer; đã sửa URL ở audit | CabinetItem là alias của StockLot canonical; query chưa auth/owner scope và chưa consent server 24h; RAG Drug DB/evidence, VOSK/TTS, streaming và lưu phiên bền vững |
| Cộng đồng/chat, UC20/21 | UI bài viết/bình luận/danh bạ/chat dùng MockCommunityRepositoryImpl | REST forum, WebSocket auth, invitation/accept chat, messages/read receipts/storage, thẻ dữ liệu theo scope, push/kiểm duyệt; chưa mount router realtime |
| Bác sĩ, FR-DOC | Khung UI/verification guard/remote abstraction; `AdminDoctorUI/lib/core/constants/app_constants.dart`: useMockData=true | Auth/role, upload chứng chỉ/storage, trạng thái duyệt API, bệnh nhân/kết nối/chat/push/KPI thật; guard UI không thay quyền server |
| Admin, UC22/23, FR-ADM | Dashboard/list/form lý do từ chối/settings dùng mock | API/RBAC admin, duyệt/reject server enforce reason, khóa/mở+revoke sessions, moderation/KPI/settings/audit thật |
| Vận hành/NFR | Compose 2 DB, migration/runbook/worker và database CI | Full-stack API/worker/Redis/DB deploy; worker RLS còn SQL vận hành riêng; checkout CI chỉ database.yml, thiếu Flutter/backend CI; sqflite chưa SQLCipher theo NFR-SEC-001; load/security/restore/accessibility/availability QA |
| Inbox | notificationProvider lưu state RAM, mặc định rỗng | API/lưu lịch sử/read status và sync/deeplink; Android nhận push không đồng nghĩa inbox đã đồng bộ |

## Điểm tích hợp cần xử lý trước

1. **P1 — Chatbot chưa xác thực/phân quyền theo người gọi.**
   `chatbot/repository.py` dùng tên tương thích CabinetItem, nhưng đã đối chiếu
   alias: CabinetItem chính là StockLot canonical, drug_name là synonym của
   drug_name_snapshot. Vấn đề là `/api/chat` chưa authenticated_user và query chưa filter profile/user
   hay đặt RLS context theo JWT. Với DB app-role có RLS có thể không có vocabulary
   do thiếu context; với SQLite hoặc cấu hình DB đặc quyền, có thể match tên thuốc
   ngoài tài khoản. Test hiện cho gọi không token và seed dữ liệu không owner nên
   chưa chứng minh cách ly bệnh nhân. Cần auth/scope/consent 24h và test hai user.
2. **P1 — Conflict phát hiện nhưng chưa resolve trên app thật.** Endpoint resolve
   thuộc router cũ không mount. Mobile chỉ drain pending/sending; conflict/rejected
   có thể kẹt. `_pull` bỏ qua entity còn pending/conflict nhưng vẫn tăng cursor:
   cần resolve/re-fetch có kiểm soát và test không mất cập nhật nhiều thiết bị.
3. **P1 — Family/caregiver chưa có vòng cấp quyền từ UI.** Không bật legacy API
   để thay thế grant canonical; cần tự mời/chấp nhận/thu hồi bằng hai tài khoản thật.
4. **P2 — Đã sửa URL chatbot.** MEDITWIN_API_URL có `/api/v1` trước đây tạo
   `/api/v1/api/chat`; backend chỉ có `/api/chat`. Constructor ChatbotRepository
   nay chấp nhận origin hoặc URL có `/api/v1`, có/không slash, có 3 regression cases.
   Sửa URL không giải quyết vấn đề auth/scope ở mục 1.
5. **P2 — Docs đã nhầm UI với nghiệp vụ.** API login/doctors/admin/family/OCR
   trong đặc tả là mục tiêu; trạng thái IMPLEMENTED trong FR/RTM cần ghi rõ phạm vi.

## Kiểm chứng đợt này

| Kiểm tra | Kết quả / giới hạn |
|---|---|
| Backend pytest, ép SQLite tách `.env` | 67 passed, 1 module PG skipped, 915 warnings; 4,22s. Module PG có 2 ca cần DB QA/token riêng |
| Database unittest | 6 passed, 6 PostgreSQL skipped, tổng 12; Docker daemon không hoạt động |
| Patient full unit/widget trước sửa URL | 38 passed, gồm responsive 320dp/SQLite |
| Chatbot sau sửa URL | 5 passed: 3 mới + 2 cũ; tổng patient hiện 41, chưa gọi đây là một lần full 41 |
| Patient analyze/format | Pass sau sửa URL; 2 file Dart đổi đúng format |
| UTF-8 cuối và docs | 485 file, 0 vấn đề; local links trong báo cáo/PROJECT_STATUS và git diff --check pass |
| Bác sĩ/admin analyze | Cả hai pass trong bản sao tạm, cùng source, dependency được giải theo SDK hiện tại |
| Doctor smoke test | 1 passed trong bản sao tạm; chỉ kiểm onboarding, không chứng minh tích hợp nghiệp vụ |
| Admin tests | Chưa có thư mục test riêng |
| Doctor/admin lockfiles | enforce-lockfile fail: cần đổi matcher/meta/test_api/vector_math theo Flutter SDK hiện tại. Chỉ đổi trong bản sao tạm, giữ source/lockfile chung; chưa tuyên bố build reproducible với lock hiện tại |
| OpenAPI mặc định | 11 method/path: root, health, chat và 8 auth/device/notification/sync; REST cabinet/inventory/schedule prototype không mount |
| PG QA/native Android/FCM thật/Gemini thật | Không chạy lại; không sửa DB chung/tạo tài khoản QA trong audit |

Lần pytest đầu chịu ảnh hưởng `.env` PostgreSQL trong khi test tạo SQLite, gây
unknown database inventory. Khi ép SQLite và chạy ngoài sandbox, 67 test pass.
915 warnings chủ yếu deprecation datetime/Pydantic/SDK cần xử lý, không phải 915 test lỗi.

Lệnh từ gốc latest, PowerShell (terminal test riêng):

```powershell
$env:SYSTEM_DATABASE_URL='sqlite://'
$env:DATABASE_URL='sqlite://'
.\.venv\Scripts\python.exe -m pytest backend/tests -q --tb=short --disable-warnings -p no:cacheprovider
.\.venv\Scripts\python.exe -m unittest discover -s database/tests -v
Set-Location MediTwinUI
flutter analyze --no-pub
flutter test --no-pub
```

API/worker canonical dùng PostgreSQL theo [runbook team](../docs/08-trien-khai-push-team.md).
Không chạy PG tests trên DB chung: cần DB dùng một lần, migration và fixture/credential QA.

## Lộ trình tiếp theo

1. Auth/scope chatbot, conflict resolve, bootstrap và sync nhiều máy; tách cấu hình test.
2. Family/dependent/consent/tủ chung → E2E hai tài khoản → caregiver alert.
3. Drug search → OCR review → health/lab/vaccine → analytics thật.
4. Auth bác sĩ/admin → chứng chỉ/duyệt → chat/forum/kiểm duyệt/revoke sessions.
5. Consent AI 24h/RAG/audio, mã hóa, hiệu năng, accessibility, full-stack CI/deploy/restore.
6. Đồng bộ Flutter SDK và lockfile doctor/admin theo quy trình review; nghiệm thu PG/Redis/FCM, Android vật lý/reboot/offline, iOS/web trước phát hành.

## Môi trường chung

Dùng checkout hiện tại, không tạo worktree mới, không reset/stash/clean thay đổi
có sẵn. Không xóa bản sao thư mục cha, secret/.env/DB/SDK/cache dependency/ảnh
nghiệm thu hoặc log chưa rõ chủ sở hữu. Chỉ dọn cache Python/pytest và artifact
test tái tạo được sau khi các test đã kết thúc. Số lượng/dung lượng thực tế ghi
trong PROJECT_STATUS. Báo cáo và ảnh QA là bằng chứng cần giữ.

Kết quả dọn cuối: **22 thư mục artifact/cache, 351 file, 140,82 MiB**. Đã xóa
bản sao audit tạm; giữ nguyên lockfile doctor/admin và thay đổi code có sẵn.

## Bổ sung từ audit file cùng ngày

Phát hiện 6 import admin web resolve sai vị trí admin_web/core thay vì
admin_web/lib/core. Kết quả analyze pass bản sao tạm nêu trên chưa đủ để
chứng minh admin build sạch; cần xử lý và kiểm tra compile lại. Danh sách
và giới hạn tại [báo cáo file](workspace-files-2026-10-15.md).
