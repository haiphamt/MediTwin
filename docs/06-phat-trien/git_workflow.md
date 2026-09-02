# 🌿 HƯỚNG DẪN QUY TRÌNH GIT FLOW, PHÂN QUYỀN & CÁCH LÀM VIỆC (MEDITWIN)

> **Tài liệu quy chuẩn kỹ thuật:** Đặc tả chi tiết về mô hình Monorepo, chiến lược phân nhánh (Branching Strategy), cơ chế kiểm soát phân quyền (Branch Ownership Enforcement), hệ thống CI/CD tự động và quy trình làm việc hàng ngày dành cho toàn bộ nhóm phát triển MediTwin.
> **Cập nhật lần cuối:** 03/09/2026

---

## 1. 🏗️ MÔ HÌNH MONOREPO & HỆ THỐNG 4 NHÁNH CHÍNH

Dự án MediTwin được quản lý theo mô hình **Monorepo hoàn chỉnh**. Tất cả các nhánh **bắt buộc phải giữ đầy đủ toàn bộ cấu trúc thư mục**, không được xóa thư mục của phân hệ khác.

```text
MediTwin (Root Monorepo)
├── MediTwinUI/          → Frontend User (Ứng dụng Bệnh nhân - Flutter)
├── AdminDoctorUI/       → Frontend Admin & Doctor (Bác sĩ & Web Quản trị - Flutter)
│   └── admin_web/       → Web Portal riêng cho Quản trị viên
├── backend/             → Backend API Engine (Python / FastAPI)
├── docs/                → Toàn bộ tài liệu đặc tả nghiệp vụ & kiến trúc tiếng Việt
└── scripts/             → Bộ công cụ kiểm tra UTF-8 và Phân quyền nhánh
```

### Danh mục 4 nhánh làm việc lâu dài:

| Tên Nhánh | Phạm vi Phụ trách | Phạm vi ĐƯỢC PHÉP thay đổi | Nguyên tắc Vận hành |
| :--- | :--- | :--- | :--- |
| **`main`** | **Single Source of Truth** | Toàn bộ Monorepo | Nhánh tổng hợp ổn định nhất, luôn luôn build/test PASS 100%. **Không push trực tiếp.** |
| **`user-ui`** | **Frontend Bệnh nhân** | `MediTwinUI/**` (và docs/scripts) | Nhánh tích hợp tính năng người dùng, nhận PR từ `feature/meditwinui/*`. |
| **`admin-doctor-ui`** | **Frontend Bác sĩ & Admin** | `AdminDoctorUI/**` (và docs/scripts) | Nhánh tích hợp phân hệ bác sĩ/quản trị, nhận PR từ `feature/admindoctorui/*`. |
| **`backend`** | **Backend API Engine** | `backend/**` (và docs/scripts) | Nhánh tích hợp API server, nhận PR từ `feature/backend/*`. |

---

## 2. 🚫 QUY TẮC PHÂN QUYỀN NHÁNH (BRANCH OWNERSHIP RULES)

Để ngăn chặn tình trạng sửa nhầm code hoặc ghi đè phân hệ của nhau, hệ thống tích hợp công cụ kiểm soát tự động: [`scripts/check_branch_ownership.dart`](file:///d:/AISC26/scripts/check_branch_ownership.dart).

```mermaid
flowchart TD
    A[Push / PR Commit] --> B[CI chạy check_branch_ownership.dart]
    B --> C{Nhánh đang làm việc?}
    
    C -->|user-ui hoặc feature/meditwinui/*| D{Có sửa AdminDoctorUI hoặc backend?}
    D -->|Có| FAIL1[❌ CI FAIL: Vi phạm phạm vi User UI]
    D -->|Không| PASS[✅ CI PASS -> Chạy Test/Lint của MediTwinUI]

    C -->|admin-doctor-ui hoặc feature/admindoctorui/*| E{Có sửa MediTwinUI hoặc backend?}
    E -->|Có| FAIL2[❌ CI FAIL: Vi phạm phạm vi Admin/Doctor UI]
    E -->|Không| PASS2[✅ CI PASS -> Chạy Test/Lint của AdminDoctorUI]

    C -->|backend hoặc feature/backend/*| F{Có sửa MediTwinUI hoặc AdminDoctorUI?}
    F -->|Có| FAIL3[❌ CI FAIL: Vi phạm phạm vi Backend]
    F -->|Không| PASS3[✅ CI PASS -> Chạy Pytest Backend]
```

### Chi tiết ràng buộc phạm vi:
* ⛔ **Nhánh User (`user-ui`, `feature/meditwinui/*`)**: Tuyệt đối **KHÔNG** sửa đổi file trong `AdminDoctorUI/**` hoặc `backend/**`.
* ⛔ **Nhánh Doctor/Admin (`admin-doctor-ui`, `feature/admindoctorui/*`)**: Tuyệt đối **KHÔNG** sửa đổi file trong `MediTwinUI/**` hoặc `backend/**`.
* ⛔ **Nhánh Backend (`backend`, `feature/backend/*`)**: Tuyệt đối **KHÔNG** sửa đổi file trong `MediTwinUI/**` hoặc `AdminDoctorUI/**`.
* ⛔ **Nhánh Tài liệu (`docs/*`)**: Tuyệt đối **KHÔNG** sửa đổi mã nguồn phần mềm.

> [!WARNING]
> Nếu bạn sửa nhầm tệp ngoài phạm vi phân hệ của mình, bước đầu tiên của GitHub Actions CI sẽ **báo lỗi đỏ ngay lập tức** và hiển thị danh sách các tệp vi phạm kèm hướng dẫn khắc phục.

---

## 3. ⚙️ HỆ THỐNG CI/CD THEO ĐƯỜNG DẪN (PATH FILTERING)

Hệ thống CI/CD chia thành 5 pipeline độc lập trong `.github/workflows/`:

1. **`meditwin_ui_ci.yml`**: Kích hoạt khi có thay đổi trong `MediTwinUI/**`.
   - Các bước: Kiểm tra Ownership ➔ Cài thư viện ➔ `flutter gen-l10n` ➔ `dart format` ➔ `flutter analyze` ➔ `flutter test`.
2. **`admin_doctor_ui_ci.yml`**: Kích hoạt khi có thay đổi trong `AdminDoctorUI/**`.
   - Các bước: Kiểm tra Ownership ➔ `flutter pub get` ➔ `dart format` ➔ `flutter analyze` ➔ `flutter test` (cả app lẫn `admin_web`).
3. **`backend_ci.yml`**: Kích hoạt khi có thay đổi trong `backend/**`.
   - Các bước: Kiểm tra Ownership ➔ Cài Python requirements ➔ `pytest tests/ -v`.
4. **`encoding_docs_ci.yml`**: Kích hoạt khi có thay đổi trong `docs/**`, `scripts/**`, `*.md`.
   - Các bước: Quét toàn bộ tệp tin đảm bảo 100% chuẩn **UTF-8 sạch, không Mojibake**.
5. **`integration_ci.yml`**: Kích hoạt khi mở Pull Request vào `main`.
   - Các bước: Chạy kiểm tra toàn diện cả 4 phân hệ cùng lúc để đảm bảo an toàn tuyệt đối cho Monorepo.

---

## 4. 🚀 QUY TRÌNH PHÁT TRIỂN HÀNG NGÀY (DAILY DEVELOPER WORKFLOW)

Mỗi khi phát triển tính năng hoặc sửa lỗi, thành viên trong nhóm thực hiện tuần tự theo 6 bước sau:

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Lập trình viên
    participant Local as Máy tính cục bộ
    participant Remote as GitHub Feature Branch
    participant CI as GitHub Actions CI
    participant Main as Nhánh Main / Module Branch

    Dev->>Local: git pull origin main (Cập nhật code mới nhất)
    Dev->>Local: git checkout -b feature/<module>/<ten-tinh-nang>
    Dev->>Local: Lập trình tính năng theo đúng thư mục phân hệ
    Dev->>Local: Chạy kiểm tra cục bộ (analyze, format, test)
    Dev->>Local: git commit -m "feat/fix: mô tả chuẩn Conventional Commits"
    Dev->>Remote: git push origin feature/<module>/<ten-tinh-nang>
    Remote->>CI: Tự động kích hoạt CI theo Path Filtering
    CI-->>Dev: Báo kết quả kiểm tra (Tích xanh ✅)
    Dev->>Main: Mở Pull Request (PR) & Yêu cầu Review
    Main-->>Dev: Review chấp thuận ➔ Merge vào nhánh chính
```

### Bước 1: Luôn cập nhật mã nguồn mới nhất từ `main`
```bash
git checkout main
git pull origin main
```

### Bước 2: Tạo nhánh tính năng đúng quy ước
- **Frontend Bệnh nhân**:
  ```bash
  git checkout -b feature/meditwinui/ten-tinh-nang
  # hoặc: fix/meditwinui/ten-loi
  ```
- **Frontend Bác sĩ & Admin**:
  ```bash
  git checkout -b feature/admindoctorui/ten-tinh-nang
  # hoặc: fix/admindoctorui/ten-loi
  ```
- **Backend API**:
  ```bash
  git checkout -b feature/backend/ten-tinh-nang
  # hoặc: fix/backend/ten-loi
  ```
- **Tài liệu**:
  ```bash
  git checkout -b docs/ten-tai-lieu
  ```

### Bước 3: Lập trình & Tự kiểm tra cục bộ (Local Validation)
Trước khi commit, **bắt buộc chạy bộ lệnh kiểm tra tương ứng**:

* **Nếu sửa `MediTwinUI`**:
  ```bash
  dart run scripts/check_encoding.dart
  cd MediTwinUI
  flutter gen-l10n
  dart format lib test
  flutter analyze
  flutter test
  ```
* **Nếu sửa `AdminDoctorUI`**:
  ```bash
  dart run scripts/check_encoding.dart
  cd AdminDoctorUI
  dart format lib test
  flutter analyze
  flutter test
  ```
* **Nếu sửa `backend`**:
  ```bash
  pytest backend/tests/
  ```

### Bước 4: Tạo commit theo chuẩn Conventional Commits (Tiếng Việt)
Cú pháp commit ngắn gọn, rõ nghĩa:
* `feat(module): thêm tính năng mới` (ví dụ: `feat(medicine): tích hợp chia sẻ tủ thuốc gia đình`)
* `fix(module): sửa lỗi chức năng hoặc giao diện` (ví dụ: `fix(ai): tối ưu khung chat AI và căn chỉnh input`)
* `docs(module): cập nhật tài liệu nghiệp vụ` (ví dụ: `docs(api): đặc tả các endpoint quản lý đơn thuốc`)
* `refactor(module): tái cấu trúc code nhưng không đổi logic` (ví dụ: `refactor(auth): tách biệt AuthProvider`)

### Bước 5: Đẩy nhánh lên GitHub và tạo Pull Request (PR)
```bash
git push -u origin feature/meditwinui/ten-tinh-nang
```
Truy cập GitHub, mở Pull Request vào nhánh tương ứng (`user-ui`, `admin-doctor-ui`, `backend` hoặc `main`).

### Bước 6: Kiểm tra kết quả CI & Hợp nhất (Merge)
- Quan sát GitHub Actions: Chỉ có CI của phân hệ bạn sửa đổi mới được kích hoạt.
- Khi toàn bộ checks báo xanh ✅ và được duyệt (Reviewed) ➔ Thực hiện **Squash & Merge** hoặc **Merge Commit**.

---

## 5. 📋 BẢNG TIÊU CHUẨN HOÀN THÀNH (DEFINITION OF DONE - DoD)

Một Pull Request chỉ được coi là hoàn tất và đủ điều kiện merge khi đáp ứng đủ các tiêu chí:

- [ ] Đúng phạm vi phân hệ được giao (không sửa chéo file của phân hệ khác).
- [ ] 100% tệp tin được lưu chuẩn UTF-8 không BOM (`dart run scripts/check_encoding.dart` đạt 100%).
- [ ] Đã chạy `dart format` định dạng mã nguồn sạch sẽ.
- [ ] `flutter analyze` hoặc linter báo **0 lỗi, 0 cảnh báo**.
- [ ] Toàn bộ unit/widget tests chạy qua 100% (`flutter test` / `pytest`).
- [ ] Giao diện đáp ứng (Responsive) tốt từ màn hình nhỏ **320dp** đến tablet, không bị tràn viền (`RenderFlex Overflow`).
- [ ] Toàn bộ chuỗi hiển thị đều được khai báo qua gói đa ngôn ngữ (`app_vi.arb` & `app_en.arb`).
- [ ] Pipeline CI/CD trên GitHub Actions có tích xanh ✅.

---

## 6. 🛠️ CHEAT SHEET CÁC LỆNH GIT THƯỜNG DÙNG

| Tác vụ | Câu lệnh Git |
| :--- | :--- |
| **Kiểm tra trạng thái tệp** | `git status` |
| **Cập nhật nhánh hiện tại** | `git pull origin <ten-nhanh>` |
| **Chuyển nhánh** | `git checkout <ten-nhanh>` |
| **Tạo nhánh mới và chuyển sang** | `git checkout -b <ten-nhanh-moi>` |
| **Thêm tệp đã sửa vào stage** | `git add <duong-dan-thu-muc>/` |
| **Tạo commit chuẩn** | `git commit -m "feat(scope): mô tả ngắn gọn"` |
| **Đẩy nhánh lên remote** | `git push -u origin <ten-nhanh>` |
| **Kiểm tra lịch sử ngắn gọn** | `git log --oneline -n 10` |
| **Xem biểu đồ nhánh** | `git log --oneline --graph --decorate --all -n 15` |
| **Hủy thay đổi chưa commit** | `git restore <file>` |
| **Đồng bộ nhánh main vào feature** | `git checkout feature/... && git merge main` |
