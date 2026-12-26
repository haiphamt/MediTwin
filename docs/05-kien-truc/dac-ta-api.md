# ĐẶC TẢ GIAO DIỆN LẬP TRÌNH ỨNG DỤNG (API SPECIFICATION - MEDITWIN)

> **Cập nhật 03/11/2026:** hai endpoint authenticated luôn mount khi legacy tắt:
> `GET /api/v1/medications/adherence?profileID=...&timezone=Asia/Ho_Chi_Minh` và
> `GET /api/v1/medications/today?profileID=...&timezone=Asia/Ho_Chi_Minh`.
> Dùng JWT **MediTwin** và kiểm tra owner/self-profile. Phần Firebase Auth trong
> snapshot 15/10 bên dưới là lịch sử; phiên hiện hành dùng `/auth/login` và
> `/auth/mobile-profile`. [Contract adherence và giới hạn kiểm chứng](../../reports/completion-audit-2026-11-03.md).
>
> Adherence trả `success/data` với `profileID`, `timezone`, `asOf`, `currentStreak`,
> `longestStreak`, `hasMissedDoseToday`, `days` (30 ngày). Mỗi ngày gồm `date`,
> `scheduledCount`, `dueCount`, `takenCount`, `missedCount`, `completed`,
> `adherenceRate` (0–1 hoặc null nếu không có cữ đến giờ). Today trả occurrence
> `id`, `medicineId`, `medicineName`, `dosage`, `time` (ISO UTC), `isTaken`.
> Ghi uống bằng `/sync/batch`, `entityType=medication.record_intake`, UUID occurrence
> thật, `patch={profile_id, occurrence_id, action:"taken"}`. HTTP 200 của batch cần
> kiểm tra từng kết quả `status=applied`; rejected/conflict không phải ghi thành công.

> **Hiện trạng runtime 15/10/2026:** phần 1 trở đi giữ hợp đồng thiết kế mục tiêu;
> không được hiểu mọi endpoint dưới đây đã triển khai. Contract chạy thực tế lấy
> từ OpenAPI của `backend/app/main.py` với ENABLE_LEGACY_API=false.

## API đang được mount mặc định

| Method | Path đầy đủ | Hiện trạng |
|---|---|---|
| GET | `/` | Metadata dịch vụ |
| GET | `/health` | Liveness, chưa kiểm tra DB/Redis/FCM |
| POST | `/api/chat` | HTTP AI; chưa auth/consent server 24h, chưa scope user/RLS context |
| POST | `/api/v1/auth/firebase-session` | Firebase JWT, xác minh email/revocation, provision patient/self |
| POST | `/api/v1/devices/push-token` | JWT, thiết bị của user, encrypted token store |
| DELETE | `/api/v1/devices/{device_id}/push-token` | JWT, revoke thiết bị thuộc user |
| POST | `/api/v1/notifications/test` | JWT, chỉ gửi thử cho tài khoản hiện tại |
| GET | `/api/v1/notifications/caregiver-profiles` | JWT, chỉ profile có quyền caregiver |
| PATCH | `/api/v1/profiles/{profile_id}/notification-settings` | JWT/caregiver, opt-in nhắc định kỳ |
| POST | `/api/v1/sync/batch` | JWT/device/owner; chỉ self profile/tủ cá nhân và entity được phép |
| GET | `/api/v1/sync/pull?profileID=...&cursor=0&limit=100` | JWT/owner; cursor server_seq |

Đăng ký/đăng nhập/reset bệnh nhân đang gọi Firebase SDK, không gọi `/auth/register`
hoặc `/auth/login` trong thiết kế. REST cabinet/inventory/schedules và sync router
cũ chỉ mount khi bật ENABLE_LEGACY_API; các endpoint tin caller identity này không
được dùng cho deployment. `/sync/conflicts/{id}/resolve` chưa có trong router JWT.

Batch nhận `{deviceId, mutations:[{mutationId, entityType, entityId, operation,
baseVersion, patch}]}`; patch hiện dùng tên cột snake_case. Pull cần profileID.
Auth/notification/sync trả success/data/meta; chatbot trả reply/matched_drug/intent/
prescription_mode trực tiếp. HTTPException hiện dùng `{detail:...}`; error envelope
bên dưới là mục tiêu chưa áp dụng đồng nhất. OpenAPI ở `/api/v1/openapi.json`.

MEDITWIN_API_URL cho mobile dùng URL kết thúc `/api/v1`. ChatbotRepository đã chuẩn
hóa phần này để gọi `/api/chat` trên cùng host. Các host staging/production trong
phần thiết kế là ví dụ, chưa được audit xác nhận đã deploy.

Xem [báo cáo toàn hệ thống](../../reports/system-audit-2026-10-15.md).

> [!IMPORTANT]
> Phần thiết kế này là hợp đồng mục tiêu giữa các ứng dụng Client (`MediTwinUI`, `AdminDoctorUI`, `admin_web`) và Backend Gateway (FastAPI).
> Cần đối chiếu bảng runtime phía trên trước khi tích hợp; response/error envelope chưa đồng nhất toàn bộ.

---

## 1. Chuẩn mực Chung (General API Standards)

* **Base URL**: `https://api.meditwin.vn/api/v1` (Staging/Production) hoặc `http://10.0.2.2:8000/api/v1` (Android Emulator Local).
* **Authentication**: Chuẩn `Authorization: Bearer <JWT_ACCESS_TOKEN>` trên Header mọi request (ngoại trừ Auth public).
* **Định dạng Dữ liệu**: `Content-Type: application/json; charset=utf-8`.
* **Cấu trúc Phản hồi Chuẩn (Standard Response Envelope)**:
  ```json
  {
    "success": true,
    "data": { ... },
    "meta": { "timestamp": "2026-09-02T08:30:00Z" }
  }
  ```
* **Cấu trúc Báo lỗi Chuẩn (Standard Error Envelope)**:
  ```json
  {
    "success": false,
    "error": {
      "code": "INVALID_INPUT_DATA",
      "message": "Số lượng tồn kho không thể là số âm.",
      "details": []
    }
  }
  ```

---

## 2. Authentication & Profile Endpoints

### 2.1. Đăng ký Tài khoản (Register)
* **Method**: `POST` | **Path**: `/auth/register`
* **Request**:
  ```json
  {
    "phone": "0908123456",
    "email": "patient@meditwin.vn",
    "password": "SecurePassword123!",
    "fullName": "Nguyễn Văn A",
    "role": "patient" // "patient" hoặc "doctor"
  }
  ```
* **Response (201 Created)**:
  ```json
  {
    "success": true,
    "data": {
      "userID": "usr_90210",
      "fullName": "Nguyễn Văn A",
      "role": "patient",
      "token": "eyJhbGciOiJIUzI1Ni...",
      "refreshToken": "ref_88192..."
    }
  }
  ```

### 2.2. Đăng nhập (Login)
* **Method**: `POST` | **Path**: `/auth/login`
* **Request**:
  ```json
  {
    "email": "patient@meditwin.vn",
    "password": "SecurePassword123!"
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "userID": "usr_90210",
      "fullName": "Nguyễn Văn A",
      "role": "patient",
      "status": "active",
      "token": "eyJhbGciOiJIUzI1Ni...",
      "refreshToken": "ref_88192..."
    }
  }
  ```

---

## 3. Xác minh Bác sĩ Chuyên môn (Doctor Verification)

### 3.1. Gửi Hồ sơ Xác thực (Doctor Submit Credentials)
* **Method**: `POST` | **Path**: `/verification/submit`
* **Headers**: `Authorization: Bearer <token>`
* **Request**:
  ```json
  {
    "licenseNumber": "12345/BYT-CCHN",
    "specialty": "Nội tổng quát",
    "workplace": "Bệnh viện Chợ Rẫy",
    "evidenceFileID": "file_uuid_771"
  }
  ```
* **Response (201 Created)**:
  ```json
  {
    "success": true,
    "data": {
      "verificationID": "ver_331",
      "status": "pending",
      "submittedAt": "2026-09-02T08:00:00Z"
    }
  }
  ```

### 3.2. Kiểm tra Trạng thái Xác thực (Check Verification Status)
* **Method**: `GET` | **Path**: `/verification/status`
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "status": "pending", // "pending", "approved", "rejected"
      "rejectReason": null,
      "reviewedAt": null
    }
  }
  ```

---

## 4. Danh mục Dược & Số hóa Đơn thuốc (Drug Catalog & OCR)

### 4.1. Tìm kiếm Thuốc mờ (Fuzzy Drug Search Trigram)
* **Method**: `GET` | **Path**: `/drugs/search?query=paracetamol&limit=10`
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": [
      {
        "drugID": "drug_101",
        "brandName": "Panadol Extra",
        "activeIngredients": "Paracetamol 500mg, Caffeine 65mg",
        "dosageForm": "Viên nén bao phim",
        "manufacturer": "GSK",
        "registrationNumber": "VN-12345-20"
      }
    ]
  }
  ```

### 4.2. Tải ảnh & Bóc tách Đơn thuốc (OCR Upload & Parse)
* **Method**: `POST` | **Path**: `/ocr/upload`
* **Content-Type**: `multipart/form-data` (Payload: `file`, `documentType: "prescription"`)
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "jobID": "ocr_job_882",
      "doctorName": "BS. Lê Minh Trí",
      "facility": "Bệnh viện Đại học Y Dược",
      "diagnosis": "Viêm họng cấp",
      "extractedDrugs": [
        {
          "rawName": "Augmentin 1g",
          "matchedDrugID": "drug_202",
          "matchedBrandName": "Augmentin",
          "quantity": 14,
          "unit": "viên",
          "dosageGuide": "Uống 1 viên x 2 lần/ngày sau ăn",
          "confidence": 0.95
        }
      ]
    }
  }
  ```

---

## 5. Quản lý Tủ thuốc & Tồn kho (Cabinets & Inventory)

### 5.1. Lấy Danh sách Thuốc trong Tủ (Get Cabinet Items)
* **Method**: `GET` | **Path**: `/cabinets/{cabinetID}/items`
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": [
      {
        "itemID": "item_01",
        "cabinetID": "cab_personal_90210",
        "drugID": "drug_101",
        "customDrugName": null,
        "isCustomDrug": false,
        "brandName": "Panadol Extra",
        "quantity": 16,
        "unit": "viên",
        "lowStockThreshold": 5,
        "expiryDate": "2027-12-31",
        "storageLocation": "Ngăn kéo bàn làm việc",
        "isLowStock": false,
        "isExpired": false
      }
    ]
  }
  ```

### 5.2. Thêm Thuốc mới vào Tủ (Add Cabinet Item)
* **Method**: `POST` | **Path**: `/cabinets/{cabinetID}/items`
* **Request**:
  ```json
  {
    "drugID": "drug_101",
    "customDrugName": null,
    "isCustomDrug": false,
    "quantity": 20,
    "unit": "viên",
    "lowStockThreshold": 5,
    "expiryDate": "2027-12-31",
    "storageLocation": "Tủ thuốc phòng khách"
  }
  ```
* **Response (201 Created)**: Returns created `itemID`.

### 5.3. Cập nhật Tồn kho nhanh (Stock Stepper Mutation)
* **Method**: `PATCH` | **Path**: `/cabinets/{cabinetID}/items/{itemID}/stock`
* **Request**:
  ```json
  {
    "quantity": 18,
    "reason": "manual_adjustment" // hoặc "dose_intake"
  }
  ```
* **Response (200 OK)**: Returns updated quantity.

---

## 6. Lịch trình Uống thuốc & Báo thức (Medication Schedules)

### 6.1. Tạo Lịch trình Uống thuốc (Create Schedule)
* **Method**: `POST` | **Path**: `/schedules`
* **Request**:
  ```json
  {
    "profileID": "prof_90210",
    "cabinetItemID": "item_01",
    "dosageAmount": 1.0,
    "dosageUnit": "viên",
    "frequencyType": "daily", // "daily", "interval", "weekdays"
    "intervalDays": 1,
    "mealRelation": "after_meal", // "before_meal", "after_meal", "during_meal", "none"
    "startDate": "2026-09-02",
    "endDate": "2026-09-09",
    "timeSlots": [
      { "time": "08:00", "label": "Sáng" },
      { "time": "20:00", "label": "Tối" }
    ]
  }
  ```
* **Response (201 Created)**: Returns schedule ID and created `SCHEDULE_TIME` IDs.

### 6.2. Lấy Danh sách Lịch thuốc Hôm nay (Get Today View)
* **Method**: `GET` | **Path**: `/schedules/today?profileID=prof_90210&date=2026-09-02`
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": [
      {
        "scheduleTimeID": "st_501",
        "drugName": "Panadol Extra",
        "dosage": "1 viên",
        "scheduledTime": "08:00",
        "mealRelation": "after_meal",
        "status": "taken", // "scheduled", "taken", "missed"
        "intakeTime": "2026-09-02T08:15:00Z"
      }
    ]
  }
  ```

---

## 7. Nhật ký Uống thuốc & Đo lường Tuân thủ (Intake & Adherence)

### 7.1. Xác nhận Cữ thuốc (Confirm Intake)
* **Method**: `POST` | **Path**: `/intakes/confirm`
* **Request**:
  ```json
  {
    "scheduleTimeID": "st_501",
    "actualIntakeTime": "2026-09-02T08:15:00Z",
    "status": "taken" // "taken"
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "logID": "log_991",
      "status": "taken",
      "cabinetStockDeducted": 1,
      "remainingStock": 15,
      "currentStreak": 7
    }
  }
  ```

### 7.2. Báo cáo Thống kê Tuân thủ (Adherence Analytics)
* **Method**: `GET` | **Path**: `/analytics/adherence?profileID=prof_90210&days=30`
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "adherenceRate": 91.7,
      "currentStreak": 7,
      "longestStreak": 14,
      "totalScheduled": 60,
      "totalTaken": 55,
      "totalMissed": 5
    }
  }
  ```

---

## 8. Quản lý Gia đình & Người phụ thuộc (Family & Caregiver)

### 8.1. Khởi tạo Nhóm Gia đình (Create Family)
* **Method**: `POST` | **Path**: `/family`
* **Request**: `{ "familyName": "Gia đình Bác Hùng" }`
* **Response (201 Created)**: Returns `familyID`, `sharedCabinetID`.

### 8.2. Mời Thành viên (Invite Member)
* **Method**: `POST` | **Path**: `/family/{familyID}/invitations`
* **Request**: `{ "inviteeEmail": "son@meditwin.vn" }`
* **Response (201 Created)**: Returns `invitationCode` (hết hạn sau 7 ngày).

Mã mời gắn với email của người nhận. Quản lý sao chép mã từ app để chia sẻ.
Người nhận đã đăng nhập gọi `POST /family/invitations/accept` với `invitationCode`.
`GET /family` trả các nhóm đang tham gia. `GET /family/{familyID}/members`
trả danh sách thành viên. Quản lý dùng `DELETE /family/{familyID}/members/{memberID}`
để xóa thành viên. Chủ nhóm có thể giải tán nhóm qua `DELETE /family/{familyID}`.
Thành viên dùng `DELETE /family/{familyID}/membership` để rời nhóm.

Các tuyến `GET` và `POST /family/{familyID}/cabinet/items` dùng để đọc và thêm thuốc
vào tủ chung. `PATCH` và `DELETE` trên `.../items/{itemID}` sửa tên/đơn vị hoặc xóa thuốc.
`PATCH .../items/{itemID}/stock` nhận `delta` có dấu. `GET .../items/{itemID}/history`
trả người ghi nhận, thời điểm và số lượng thay đổi.

### 8.3. Yêu cầu Kết nối Chăm sóc (Caregiver Connection Request)
* **Method**: `POST` | **Path**: `/caregivers/requests`
* **Request**:
  ```json
  {
    "targetUserID": "usr_77123",
    "relationship": "parent"
  }
  ```
* **Response (201 Created)**: Returns `requestID`, `status: "pending"`. Khi Người dùng/Người đại diện chấp nhận (`PATCH /caregivers/requests/{requestID}/accept`), quyền chăm sóc (`can_manage = true`) mới được kích hoạt.

### 8.4. Cấu hình Nhận Thông báo Nhắc cữ Người phụ thuộc (Update Dependent Notification Settings)
* **Method**: `PATCH` | **Path**: `/caregivers/links/{linkID}/notification-settings`
* **Request**:
  ```json
  {
    "notifyScheduleReminders": true // Bật hoặc tắt riêng cho Người phụ thuộc này
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "linkID": "cg_link_01",
      "targetUserID": "usr_77123",
      "notifyScheduleReminders": true
    }
  }
  ```

---

## Hồ sơ sức khỏe cá nhân

`GET /health/profile` trả hồ sơ của tài khoản đã đăng nhập. `PATCH /health/profile`
nhận `heightCm`, `weightKg`, `bloodType`, `allergies` và `conditions`. Các trường
vắng trong yêu cầu được giữ nguyên. Số đo và nhóm máu hỗ trợ `null`.

`GET` và `POST /health/vaccinations` đọc và lưu mũi tiêm hoặc lịch tiêm.
`GET` và `POST /health/lab-results` đọc và lưu tóm tắt xét nghiệm nhập tay.
`DELETE /health/vaccinations/{id}` và `DELETE /health/lab-results/{id}` xóa mềm theo chủ sở hữu.
Các tuyến này dùng JWT, áp dụng migration `system_0007` và truy cập PostgreSQL qua API.

---

## 9. Đồng bộ Dữ liệu Ngoại tuyến (Offline-First Sync Engine)

### 9.1. Đẩy Bản ghi Thay đổi Cục bộ (Batch Push Sync)
* **Method**: `POST` | **Path**: `/sync/push`
* **Request**:
  ```json
  {
    "deviceID": "dev_pixel7_uuid",
    "changes": [
      {
        "changeID": "chg_01",
        "tableName": "intake_logs",
        "recordID": "log_local_01",
        "fieldName": "status",
        "oldValue": "scheduled",
        "newValue": "taken",
        "changedAt": "2026-09-02T08:15:00Z"
      }
    ]
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "appliedChangeIDs": ["chg_01"],
      "conflicts": [
        {
          "changeID": "chg_02",
          "tableName": "cabinet_items",
          "recordID": "item_01",
          "preferredResolution": "newer_timestamp",
          "clientData": { "quantity": 12, "updatedAt": "2026-09-02T08:14:00Z" },
          "serverData": { "quantity": 10, "updatedAt": "2026-09-02T08:15:30Z" },
          "requiresConfirmation": true
        }
      ],
      "serverTimestamp": "2026-09-02T08:16:00Z"
    }
  }
  ```

### 9.2. Kéo Dữ liệu Mới nhất (Delta Pull Sync)
* **Method**: `GET` | **Path**: `/sync/pull?since=2026-09-02T00:00:00Z`
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "serverTimestamp": "2026-09-02T08:16:00Z",
      "deltas": {
        "cabinet_items": [],
        "medication_schedules": [],
        "intake_logs": []
      }
    }
  }
  ```

### 9.3. Gửi Quyết định Phân giải Xung đột (Resolve Conflict Decision)
* **Method**: `POST` | **Path**: `/sync/conflicts/resolve`
* **Request**:
  ```json
  {
    "recordID": "item_01",
    "tableName": "cabinet_items",
    "chosenSource": "client", // "client" hoặc "server"
    "resolvedPayload": { "quantity": 12 }
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "recordID": "item_01",
      "status": "resolved"
    }
  }
  ```

---

## 10. Trợ lý AI có Kiểm soát Quyền riêng tư (AI Assistant & Consent)

### 10.1. Cấp quyền Phiên làm việc 24 Giờ (Submit AI Consent)
* **Method**: `POST` | **Path**: `/ai/consent`
* **Request**:
  ```json
  {
    "sessionID": "sess_ai_8892",
    "scopeMedicines": true,
    "scopePrescriptions": true,
    "scopeLabResults": false,
    "scopeConditions": true,
    "scopeAllergies": true
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "consentID": "cns_01",
      "expiresAt": "2026-09-03T08:00:00Z", // Đúng 24 giờ sau khi tạo
      "status": "active"
    }
  }
  ```

### 10.2. Gửi Câu hỏi tới Trợ lý AI (Query AI Assistant)
* **Method**: `POST` | **Path**: `/ai/query`
* **Request**:
  ```json
  {
    "sessionID": "sess_ai_8892",
    "prompt": "Thuốc Amlodipin trong tủ thuốc của tôi nên uống vào lúc nào?"
  }
  ```
* **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "messageID": "msg_ai_991",
      "replyText": "Theo đơn thuốc và hướng dẫn Dược chính thống, Amlodipin thường được chỉ định uống 1 lần/ngày vào buổi sáng...",
      "disclaimer": "Thông tin chỉ mang tính chất tham khảo, không thay thế chỉ định của Bác sĩ.",
      "sources": ["Dược thư Quốc gia Việt Nam", "Toa thuốc Bệnh viện ĐHYD"]
    }
  }
  ```

---

## 11. Diễn đàn & Tư vấn Bác sĩ (Forum & Consultation)

### 11.1. Danh sách Chủ đề Diễn đàn (Get Forum Topics)
* **Method**: `GET` | **Path**: `/forum/topics`
* **Response (200 OK)**: Returns list of topics (Huyết áp, Tim mạch, Đái tháo đường).

### 11.2. Tạo Bài viết Hỏi đáp (Create Post)
* **Method**: `POST` | **Path**: `/forum/posts`
* **Request**: `{ "topicID": "top_01", "title": "Cách uống thuốc tránh kích ứng dạ dày", "content": "..." }`
* **Response (201 Created)**: Returns post ID.

### 11.3. Trả lời Bài viết kèm Badge Bác sĩ (Create Comment)
* **Method**: `POST` | **Path**: `/forum/posts/{postID}/comments`
* **Request**: `{ "content": "Bạn nên uống thuốc sau bữa ăn no 30 phút..." }`
* **Response (201 Created)**: Trả về bình luận có gắn cờ `isVerifiedDoctor: true` nếu tác giả có chứng chỉ hợp lệ.

### 11.4. Real-time Chat Gateway (WebSocket)
* **Protocol**: `WSS` | **Path**: `/chat/ws?token=<jwt>`
* **Frame Trao đổi**:
  ```json
  {
    "conversationID": "conv_771",
    "messageText": "Gửi Bác sĩ đơn thuốc của tôi",
    "attachmentType": "prescription_card",
    "attachmentID": "rx_881"
  }
  ```

---

## 12. Quản trị Hệ thống (Admin Web Endpoints)

### 12.1. Danh sách Bác sĩ Chờ Duyệt (Admin Get Pending Doctors)
* **Method**: `GET` | **Path**: `/admin/verifications?status=pending`
* **Response (200 OK)**: List of pending verifications with evidence file URLs.

### 12.2. Phê duyệt / Từ chối Bác sĩ (Admin Review Doctor)
* **Method**: `POST` | **Path**: `/admin/verifications/{verificationID}/review`
* **Request**:
  ```json
  {
    "action": "reject", // "approve" hoặc "reject"
    "rejectReason": "Ảnh chụp chứng chỉ hành nghề bị mờ, không đọc được số quyết định."
  }
  ```
* **Response (200 OK)**: Returns updated status.

### 12.3. Khóa / Mở khóa Tài khoản Người dùng (Admin User Lock/Unlock)
* **Method**: `PATCH` | **Path**: `/admin/users/{userID}/status`
* **Request**: `{ "status": "disabled", "reason": "Spam nội dung quảng cáo" }`
* **Response (200 OK)**: Returns updated user status.
