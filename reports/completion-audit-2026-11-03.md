# Kiểm tra mức độ hoàn thiện MediTwin — 03/11/2026

## Kết luận

Ứng dụng **chưa hoàn thiện toàn bộ và chưa đủ bằng chứng phát hành cho người dùng thật**.
Luồng thuốc cá nhân/lịch/xác nhận uống/streak đã có dữ liệu thực và kiểm thử;
gia đình, hồ sơ sức khỏe và một số thẻ trang chủ còn dữ liệu mẫu. Không suy tỷ lệ
hoàn thiện sản phẩm từ tỷ lệ test pass hoặc dùng lại điểm audit ngày 15/10.

Phạm vi: checkout `latest/`, trên trạng thái làm việc có sẵn của Git `39427a3`.
Giữ các thay đổi chưa commit trước đợt này. Không sửa schema/migration hay dữ liệu
thật; các kiểm thử backend dùng SQLite tạm, HTTP TestClient và provider giả lập.

## Rà soát theo luồng

| Luồng | Hiện trạng xác minh qua mã và kiểm thử | Phần còn thiếu |
|---|---|---|
| Tài khoản | MediTwin JWT/session, mobile-profile, kiểm tra owner; tests auth/session có | Recovery/email verification và gate MFA admin theo audit bảo mật |
| Tủ thuốc cá nhân | Native SQLite/outbox; web đọc pull nhiều trang, dữ liệu rỗng giữ rỗng, lỗi ghi được báo | Bootstrap khi change-feed bị cắt, xử lý conflict/rejected qua UI và E2E nhiều máy |
| Lịch và xác nhận uống | Web đọc occurrence thật và gửi `medication.record_intake`; sync sinh trước lịch 7 ngày; xác nhận lặp không cộng hai lần | Kiểm tra trên PostgreSQL với role hạn chế; E2E đổi lịch/múi giờ và thiết bị thật |
| Streak/tuân thủ | API có JWT/owner; tổng hợp từ intake events; UI dùng cùng số liệu; fallback SQLite có nhãn trạng thái | Chưa nghiệm thu PostgreSQL/thiết bị thật; dữ liệu lịch sử thiếu occurrence không được tự suy diễn |
| Push/offline | Có scheduler/outbox/FCM/local alarm; khởi động và retry dữ liệu không phụ thuộc Firebase push sẵn sàng | Ma trận Android/iOS, reboot, đổi tài khoản, offline dài ngày và FCM thật chưa chạy đợt này |
| Cộng đồng/tư vấn | Backend lưu forum/chat; patient/doctor/admin tests có | Fan-out nhiều API process và các gate chia sẻ/thu hồi trong audit bảo mật |
| Gia đình/dependent | `family_provider.dart` vẫn chọn `MockFamilyRepositoryImpl` | Invite/consent/quyền/tủ chung qua API và sync thật |
| Hồ sơ/vaccine/lab | Providers vẫn chọn mock repositories | CRUD/backend/sync thật; `UpcomingScheduleSection` còn lịch tiêm cố định |
| Tâm trạng | `MoodTrackerSection` chỉ giữ lựa chọn trong widget | Lưu bền vững và nguồn dữ liệu theo tài khoản |
| Bác sĩ/admin | Luồng cộng đồng có API; các provider cũ vẫn có nhánh `useMockData=true` | Loại hoặc nối các màn hình cũ; test mock không chứng minh tích hợp server |
| AI/OCR | Có endpoint xác thực và kiểm thử; provider ngoài bị khóa ở staging/production theo cấu hình bảo mật | Consent/thu hồi 24h, chính sách egress và nghiệm thu dịch vụ thật |
| Vận hành | Có cấu hình/runbook/CI và tests | PostgreSQL/Redis/TLS/backup-restore/deploy đầy đủ chưa được chạy xác minh |

## Thay đổi trong đợt này

1. Thêm `GET /api/v1/medications/adherence?profileID=...&timezone=Asia/Ho_Chi_Minh`
   và `GET /api/v1/medications/today?...`, luôn được mount khi legacy API tắt.
   Cả hai dùng JWT MediTwin, transaction context hiện hữu và kiểm tra self-profile thuộc owner.
2. Bỏ streak cố định 7 và chart mẫu; hiển thị current/longest streak, số liệu 7/30 ngày,
   loading/error/retry, nhãn dữ liệu trên máy/chờ đồng bộ. Không thay lỗi tải bằng số 0 giả.
3. Web xác nhận occurrence qua command backend; bỏ bộ nhớ `_takenOccurrences` và
   fallback thuốc/đơn mẫu. Đọc hết các trang pull, gom bản cuối theo entity; lỗi batch
   rejected/conflict được đưa về UI thay vì báo thành công.
4. Sinh occurrence sau khi đồng bộ rule/time để web không phải chờ worker cho lịch mới.
   Sửa lưu/query/hiển thị UTC trong schedule service, giữ giờ Việt Nam trên giao diện.
5. Native tổng hợp từ SQLite khi có thay đổi chưa đồng bộ hoặc mất mạng; đọc API khi
   local sạch. Retry qua luồng đồng bộ, kéo để làm mới, làm mới khi resume và mỗi phút
   khi widget đang được theo dõi. Giữ múi giờ notification khi khởi tạo bộ tổng hợp.
6. Bỏ các giá trị streak/tồn kho cố định trong response prototype; sửa fixture mobile
   sync import model outbox trước `create_all` để test không phụ thuộc thứ tự collection.

## Quy tắc tính và giới hạn

- Một ngày chỉ được cộng khi có ít nhất một occurrence và **mọi cữ không hủy đều có
  intake event cuối cùng là `taken`/`taken_late` đã xảy ra**. Trạng thái occurrence
  `taken` đơn lẻ không đủ để nhận điểm; void/skip mới nhất thay thế xác nhận cũ.
- Cùng một ngày chỉ cộng một lần. Cữ tương lai/ngày tương lai, cữ hủy/xóa không
  nhận điểm. Lịch sử vẫn được giữ khi schedule cũ được lưu trữ/xóa mềm.
- Ngày hôm nay chưa hoàn thành giữ chuỗi trước đó; cữ bị đóng `missed`/`skipped`
  làm đứt chuỗi. Sang ngày mới, cữ cũ chưa xác nhận được xem là thiếu dù worker
  chưa chuyển trạng thái. Ngày không có lịch không cộng và không ngắt chuỗi.
- Báo cáo dùng ngày Việt Nam, thống nhất API và SQLite. API cho phép timezone IANA
  hợp lệ khác; client hiện dùng `Asia/Ho_Chi_Minh`.
- Phần trăm là tổng số cữ đã xác nhận / tổng số cữ đã đến giờ trong kỳ, gồm cữ
  được xác nhận sớm hợp lệ. Không lấy trung bình phần trăm từng ngày, không lấy
  các cữ tương lai trong hôm nay làm mẫu số. Không có mẫu số hiển thị `—`.
- Tính từ occurrences/events **đã có**, không tự tạo lịch sử uống hoặc khẳng định
  các ngày bị thiếu dữ liệu là đã tuân thủ. Cần worker sinh lịch liên tục và audit
  khoảng trống lịch sử trước khi dùng cho báo cáo lâm sàng. Chưa đo tải lịch sử dài.
- Khi có outbox pending/conflict/rejected, số local được ghi nhãn trên máy; không
  coi đó là xác nhận server. Không fallback sang cache nếu API từ chối 401/403.
- Đồng bộ lịch vẫn theo từng mutation, chưa phải transaction toàn batch. Đổi giờ/
  recurrence cần nghiệm thu thêm việc hủy occurrence cũ; không coi test tạo lịch
  và uống thành công là chứng minh mọi trường hợp chỉnh lịch đã hoàn tất.

## Bằng chứng kiểm thử cuối

| Kiểm tra | Kết quả | Log |
|---|---|---|
| Backend toàn bộ | **196 passed, 1 skipped**, 1051 warnings | [backend](completion-backend-tests-2026-11-03.txt) |
| Patient unit/widget toàn bộ | **94 passed**, gồm responsive sweep và streak 320dp/text scale 2 | [patient](completion-patient-tests-2026-11-03.txt) |
| Patient analyze | **No issues found** | [analyze](completion-patient-analyze-2026-11-03.txt) |
| Patient web release build | **Built build/web**, Wasm dry run đạt | [web build](completion-web-build-2026-11-03.txt) |
| Doctor unit/widget | **15 passed** | [doctor](completion-doctor-tests-2026-11-03.txt) |
| Admin unit/widget | **13 passed** | [admin](completion-admin-tests-2026-11-03.txt) |
| Database contracts | **6 passed, 13 skipped** | [database](completion-database-tests-2026-11-03.txt) |
| Encoding checker | **681 file, 0 vấn đề** tại thời điểm chạy | [encoding](completion-encoding-2026-11-03.txt) |

Không coi skipped là pass: PostgreSQL notification runtime, database/RLS/role tests
chưa chạy. Test API dùng SQLite và HTTP in-process; không phải kết quả production
PostgreSQL/FCM. Warnings của backend vẫn tồn tại, không tuyên bố suite sạch cảnh báo.
Build web chỉ xác nhận biên dịch, chưa phải E2E browser kết nối backend thật hoặc publish.
Chi tiết các chốt bảo mật/hạ tầng chưa đóng xem [audit 27/10](security-audit-2026-10-27.md).

Các bài mới kiểm tra: empty state, đủ/thiếu nhiều cữ, reset/restart, rest day,
hủy/xóa/future, chống trạng thái taken giả, event trùng/void/skip, ranh giới UTC,
owner/401/403, timezone sai, tạo lịch → đọc occurrence → intake → reload → streak,
replay không cộng hai lần, SQLite account isolation và layout nhỏ/chữ lớn.

## Ưu tiên hoàn thiện tiếp

1. PostgreSQL HTTP integration với đúng app/worker roles; đóng các gate S10/S11/S12
   và kiểm tra đồng bộ nhiều thiết bị, bootstrap, xử lý conflict.
2. Nối backend thật cho gia đình và hồ sơ/vaccine/lab; thay thẻ lịch tiêm mẫu.
3. Nghiệm thu sửa/xóa lịch, lịch sử thiếu occurrence, timezone và offline dài ngày.
4. E2E thiết bị thật/push/reboot, TLS/Redis/backup-restore và full-stack deploy trước release.
