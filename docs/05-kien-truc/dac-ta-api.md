# ĐẶC TẢ GIAO DIỆN LẬP TRÌNH ỨNG DỤNG (API SPECIFICATION - MEDITWIN)

Tài liệu này mô tả các API backend đang chạy với cấu hình mặc định, đối chiếu với mã nguồn ngày 30/12/2026. API mới có trong thiết kế nằm ở [mục 12](#12-api-trong-thiết-kế-chưa-triển-khai). Kiểu dữ liệu và giới hạn từng trường xem trong Swagger (`/docs`) hoặc `/api/v1/openapi.json`.

## 1. Quy ước chung

- **Địa chỉ:** mọi đường dẫn dưới đây có tiền tố `/api/v1`, trừ `/`, `/health` và `/api/chat`.
- **Xác thực:** gửi `Authorization: Bearer <access_token>` với token do `/auth/login` cấp. Chỉ `/`, `/health`, `/auth/register`, `/auth/login`, `/auth/refresh` và `/auth/logout` không cần token này. Firebase chỉ dùng để gửi thông báo đẩy.
- **Tên trường:** nhóm tài khoản, cộng đồng, quản trị và trợ lý AI dùng `snake_case`; các nhóm còn lại dùng `camelCase`.

Phản hồi thành công có dạng dưới đây, trừ `/`, `/health` và trợ lý AI trả dữ liệu trực tiếp:

```json
{ "success": true, "data": {}, "meta": { "timestamp": "2026-12-30T08:30:00+00:00" } }
```

Phản hồi lỗi hiện có hai dạng:

- Nhóm `/auth`, `/forum`, `/community`, `/chat`, `/admin`:

  ```json
  { "success": false, "error": { "code": "401", "message": "Vui lòng đăng nhập.", "details": [] } }
  ```

- Các nhóm còn lại: `{ "detail": "..." }`.

## 2. Tài khoản

| Method | Đường dẫn | Dữ liệu gửi | Ghi chú |
|---|---|---|---|
| POST | `/auth/register` | `email`, `password`, `display_name`, `role?`, `platform?` | `role` là `patient` (mặc định) hoặc `doctor`; mật khẩu từ 8 ký tự |
| POST | `/auth/login` | `email`, `password`, `platform?` | Khóa 15 phút sau 5 lần sai |
| POST | `/auth/refresh` | `refresh_token` | Mỗi refresh token chỉ dùng một lần |
| POST | `/auth/logout` | `refresh_token` | Thu hồi phiên của thiết bị |
| GET | `/auth/me` | | Tài khoản hiện tại |
| POST | `/auth/mobile-profile` | | Mở hồ sơ cá nhân, trả `userID`, `profileID`, `fullName`, `email`, `role`, `status` |

Đăng ký, đăng nhập và làm mới phiên trả `access_token`, `refresh_token`, `token_type`, `expires_in` (giây) và `user`. Không thể đăng ký vai trò admin qua API. Xem thêm [auth README](../../backend/app/modules/auth/README.md).

## 3. Đồng bộ dữ liệu thuốc cá nhân

| Method | Đường dẫn | Dữ liệu gửi |
|---|---|---|
| POST | `/sync/batch` | `deviceId`, `mutations` (tối đa 100) |
| GET | `/sync/pull` | `profileID`, `cursor?` (mặc định 0), `limit?` (mặc định 100, tối đa 500) |

Mỗi mutation gồm `mutationId`, `entityType`, `entityId`, `operation`, `baseVersion` và `patch`; tên trường trong `patch` là tên cột `snake_case`. Chỉ đồng bộ được hồ sơ của chính mình, tủ thuốc cá nhân, đơn thuốc, lịch uống và cữ thuốc.

`/sync/batch` trả HTTP 200 kể cả khi có mutation không ghi được, nên client phải kiểm tra `status` của từng kết quả: `applied`, `conflict` hoặc `rejected`. Gửi lại cùng `mutationId` không tạo bản ghi trùng.

`/sync/pull` trả các thay đổi theo `serverSeq` tăng dần. Lần kéo sau dùng `meta.cursor`, và kéo tiếp khi `meta.hasMore` là `true`.

**Xác nhận uống thuốc** cũng đi qua `/sync/batch`:

```json
{
  "deviceId": "<uuid>",
  "mutations": [{
    "mutationId": "<uuid>",
    "entityType": "medication.record_intake",
    "entityId": "<uuid>",
    "patch": { "profile_id": "<uuid>", "occurrence_id": "<uuid>", "action": "taken" }
  }]
}
```

`action` là `taken` hoặc `skipped` (bắt buộc kèm `reason`). Có thể thêm `actual_at` và `stock_lot_id`. Chỉ xác nhận được từ 30 phút trước giờ uống đến 48 giờ sau đó.

## 4. Cữ thuốc và tuân thủ

| Method | Đường dẫn | Tham số |
|---|---|---|
| GET | `/medications/today` | `profileID`, `timezone?` (mặc định `Asia/Ho_Chi_Minh`) |
| GET | `/medications/adherence` | `profileID`, `timezone?` |

- `today` trả danh sách cữ gồm `id`, `medicineId`, `medicineName`, `dosage`, `time` (ISO, UTC) và `isTaken`.
- `adherence` trả `profileID`, `timezone`, `asOf`, `currentStreak`, `longestStreak`, `hasMissedDoseToday` và `days` (30 ngày). Mỗi ngày gồm `date`, `scheduledCount`, `dueCount`, `takenCount`, `missedCount`, `completed` và `adherenceRate` (0–1, hoặc `null` nếu chưa có cữ đến giờ).

Quy tắc tính streak nằm trong [báo cáo ngày 03/11/2026](../../reports/completion-audit-2026-11-03.md).

## 5. Hồ sơ sức khỏe

| Method | Đường dẫn | Dữ liệu gửi |
|---|---|---|
| GET | `/health/profile` | |
| PATCH | `/health/profile` | `heightCm?`, `weightKg?`, `bloodType?`, `allergies?`, `conditions?` |
| GET, POST | `/health/vaccinations` | `name`, `date`, `dose`, `isScheduled`, `location?`, `batch?`, `doctor?`, `reactions?` |
| DELETE | `/health/vaccinations/{id}` | |
| GET, POST | `/health/lab-results` | `title`, `date`, `summary?`, `status?`, `doctorName?`, `labCenter?` |
| DELETE | `/health/lab-results/{id}` | |

- Chỉ đọc và sửa được hồ sơ của chính tài khoản đang đăng nhập.
- `PATCH` giữ nguyên các trường không gửi; gửi `null` để xóa số đo hoặc nhóm máu.
- `allergies` và `conditions` thay toàn bộ danh sách cũ.
- `status` của xét nghiệm là `normal`, `abnormal` hoặc `unspecified`.
- Khi tạo mới có thể gửi kèm `id` (UUID) để gửi lại an toàn; trùng `id` nhưng khác nội dung trả 409. Xóa là xóa mềm.

## 6. Gia đình và tủ thuốc chung

| Method | Đường dẫn | Dữ liệu gửi | Ghi chú |
|---|---|---|---|
| GET, POST | `/family` | `familyName` | Tạo nhóm trả thêm `familyID`, `sharedCabinetID` |
| DELETE | `/family/{familyId}` | | Người tạo nhóm giải tán nhóm |
| DELETE | `/family/{familyId}/membership` | | Thành viên tự rời nhóm |
| GET | `/family/{familyId}/members` | | |
| DELETE | `/family/{familyId}/members/{memberId}` | | Chỉ quản lý nhóm |
| POST | `/family/{familyId}/invitations` | `inviteeEmail` | Chỉ quản lý nhóm; trả `invitationCode`, `expiresAt` (7 ngày) |
| POST | `/family/invitations/accept` | `invitationCode` | Mã chỉ dùng được với đúng email được mời |
| GET, POST | `/family/{familyId}/cabinet/items` | `name`, `unit`, `quantity?` | |
| PATCH, DELETE | `/family/{familyId}/cabinet/items/{itemId}` | `name`, `unit` | |
| PATCH | `/family/{familyId}/cabinet/items/{itemId}/stock` | `delta` | Số dương để thêm, số âm để bớt; tồn kho không được âm |
| GET | `/family/{familyId}/cabinet/items/{itemId}/history` | | Người thay đổi, số lượng, thời điểm và lý do |

Mọi thành viên đều đọc và sửa được tủ thuốc chung.

## 7. Thông báo

| Method | Đường dẫn | Dữ liệu gửi | Ghi chú |
|---|---|---|---|
| POST | `/devices/push-token` | `deviceId`, `token`, `platform` | `deviceId` phải là thiết bị của phiên hiện tại; `platform` là `android` hoặc `ios` |
| DELETE | `/devices/{deviceId}/push-token` | | Tắt push trên thiết bị |
| POST | `/notifications/test` | `delaySeconds?` (0–30) | Gửi thử cho chính mình |
| GET | `/notifications/caregiver-profiles` | | Các hồ sơ tài khoản này đang chăm sóc |
| PATCH | `/profiles/{profileId}/notification-settings` | `enabled` | Người chăm sóc bật/tắt nhắc cho hồ sơ đó |

## 8. Trợ lý AI

| Method | Đường dẫn | Dữ liệu gửi |
|---|---|---|
| POST | `/api/chat` | `message?`, `image_data?`, `image_mime_type?`, `language?`, `prescription_context?`, `revoke_prescription_access?` |
| POST | `/assistant/prescription-ocr` | `image_data`, `image_mime_type` |

- Ảnh gửi dạng base64, định dạng JPEG, PNG hoặc WebP, tối đa 10 MB.
- `/api/chat` trả `reply`, `intent`, `sources`, `retrieval_status`, `database_status`, `matched_drug`, `drug_choices`, `image_reading`, `search_suggestions_html` và `prescription_mode`.
- `retrieval_status` là `answered`, `partial`, `insufficient_evidence`, `needs_confirmation` hoặc `unavailable`.
- `prescription-ocr` trả `prescription_name`, `doctor_name`, `diagnosis`, `prescribed_on`, `medications` và `warnings`. API này không lưu đơn; người dùng phải kiểm tra rồi mới lưu.
- Tài khoản lấy từ token; trường `user_id` trong yêu cầu không có tác dụng cấp quyền.

Thứ tự nguồn tra cứu nằm trong [backend README](../../backend/README.md#trợ-lý-ai).

## 9. Diễn đàn

| Method | Đường dẫn | Dữ liệu gửi |
|---|---|---|
| GET | `/forum/topics` | |
| GET | `/forum/posts` | `q?`, `topic_id?`, `filter?`, `limit?`, `offset?` |
| POST | `/forum/posts` | `topic_id`, `title`, `content` |
| GET | `/forum/posts/{post_id}` | |
| PATCH, DELETE | `/forum/posts/{post_id}` | `title?`, `content?`, `topic_id?` |
| GET, POST | `/forum/posts/{post_id}/comments` | `content`, `parent_comment_id?` |
| PATCH, DELETE | `/forum/comments/{comment_id}` | `content` |
| POST | `/forum/posts/{post_id}/like` | |
| POST | `/forum/posts/{post_id}/report` | `reason` |
| POST | `/forum/comments/{comment_id}/report` | `reason` |

`filter` là `all`, `mine`, `answered` hoặc `unanswered`. Chỉ tác giả sửa hoặc xóa được bài và bình luận của mình.

## 10. Bác sĩ và tư vấn 1–1

| Method | Đường dẫn | Dữ liệu gửi | Ghi chú |
|---|---|---|---|
| GET | `/community/doctors` | | Chỉ bác sĩ đã xác minh |
| GET | `/community/doctor-verification` | | Trạng thái hồ sơ của mình |
| POST | `/community/doctor-verification/evidence` | Nội dung ảnh PNG/JPEG | Gửi thẳng nội dung ảnh trong body, tối đa 5 MB |
| POST | `/community/doctor-verification` | `license_number`, `hospital_name`, `specialty`, `evidence_id` | Nộp hồ sơ sau khi tải ảnh |
| GET | `/chat/patients` | `q?` | |
| GET | `/chat/attachments` | `limit?`, `offset?` | Đơn thuốc có thể đính kèm |
| GET, POST | `/chat/conversations` | `recipient_user_id`, `initial_message?` | |
| GET | `/chat/conversations/{conversation_id}` | | |
| POST | `/chat/conversations/{conversation_id}/respond` | `accept` | Chấp nhận hoặc từ chối kết nối |
| GET, POST | `/chat/conversations/{conversation_id}/messages` | `content?`, `attachment_type?`, `attachment_id?` | `GET` nhận `limit?`, `before?` |
| POST | `/chat/conversations/{conversation_id}/read` | | Đánh dấu đã đọc |

**WebSocket `/chat/ws`:** trình duyệt gửi token qua subprotocol `meditwin, bearer.<access_token>`; không đưa token vào URL.

- Gửi tin: `{ "conversation_id", "content", "attachment_type?", "attachment_id?" }`. Loại đính kèm hiện chỉ có `prescription_card`.
- Giữ kết nối: gửi `{ "type": "ping" }`, nhận `{ "type": "pong" }`.
- Sự kiện nhận về: `message.created`, `conversation.updated`, `conversation.read` và `error`.

## 11. Quản trị

Chỉ tài khoản có vai trò admin gọi được.

| Method | Đường dẫn | Dữ liệu gửi |
|---|---|---|
| GET | `/admin/forum/overview` | |
| GET, POST | `/admin/forum/topics` | `name`, `description?`, `icon?`, `sort_order?` |
| PATCH | `/admin/forum/topics/{topic_id}` | Các trường trên và `is_active?` |
| DELETE | `/admin/forum/topics/{topic_id}` | Lưu trữ chuyên mục |
| GET | `/admin/forum/reports` | `status?`, `type?`, `limit?`, `offset?` |
| POST | `/admin/forum/reports/{report_id}/resolve` | `action` (`hide`, `dismiss`), `note`, `expected_target_updated_at` |
| GET | `/admin/doctor-verifications` | `status?`, `limit?`, `offset?` |
| GET | `/admin/doctor-verifications/{verification_id}/evidence` | Trả ảnh chứng chỉ |
| POST | `/admin/doctor-verifications/{verification_id}/review` | `action` (`approve`, `reject`, `suspend`), `reason?`, `expected_evidence_id?`, `expected_updated_at?` |

Các trường `expected_*` giúp chặn quyết định dựa trên nội dung đã bị sửa trong lúc admin đang xem.

## 12. API trong thiết kế, chưa triển khai

Các mục dưới đây là mục tiêu, **chưa gọi được**. Tên đường dẫn có thể thay đổi khi làm thật.

| Chức năng | Đường dẫn dự kiến | Yêu cầu chính |
|---|---|---|
| Tìm thuốc | `GET /drugs/search` | Tìm gần đúng theo tên trong Drug DB |
| Quét đơn có đối chiếu danh mục | `POST /ocr/upload` | Mỗi thuốc kèm mã trong Drug DB và độ tin cậy |
| Kết nối chăm sóc | `POST /caregivers/requests`, `PATCH /caregivers/requests/{id}/accept` | Chỉ có quyền chăm sóc sau khi được chấp nhận |
| Xử lý xung đột đồng bộ | `POST /sync/conflicts/{id}/resolve` | Người dùng chọn bản trên máy hoặc trên server |
| Đồng thuận cho AI đọc hồ sơ | `POST /ai/consent` | Chọn từng loại dữ liệu, hết hạn sau 24 giờ, kiểm tra ở server |
| Khóa/mở tài khoản | `PATCH /admin/users/{id}/status` | Bắt buộc kèm lý do |

## 13. API thử nghiệm cũ

Các đường dẫn `/cabinets`, `/schedules`, `/intakes` và `/stock-lots` chỉ bật khi `ENABLE_LEGACY_API=true`. Chúng tin ID người dùng do client gửi lên nên không được dùng khi triển khai thật.
