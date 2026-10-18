# QUY TRÌNH GIT FLOW, PHÂN NHÁNH VÀ CI/CD (GIT & CI/CD WORKFLOW - MEDITWIN)

> **Tài liệu quy chuẩn kỹ thuật:** Đặc tả chi tiết về cấu trúc Monorepo, chiến lược phân nhánh (Branching Strategy), quy chuẩn kiểm tra cục bộ (Local Validation), hệ thống CI/CD tự động trên GitHub Actions và quy trình làm việc hàng ngày của toàn bộ đội ngũ phát triển MediTwin.

---

## 1. CẤU TRÚC MONOREPO & HỆ THỐNG PHÂN NHÁNH THỰC TẾ

Dự án MediTwin được quản lý theo mô hình **Monorepo thống nhất**. Tất cả các nhánh bắt buộc phải duy trì đầy đủ cấu trúc thư mục của dự án, không tự ý xóa bỏ thư mục của phân hệ khác.

```text
MediTwin (Root Monorepo)
├── MediTwinUI/          → Frontend Bệnh nhân (Ứng dụng di động Flutter)
├── AdminDoctorUI/       → Frontend Bác sĩ (Mobile) & Web Quản trị viên (admin_web)
├── backend/             → Backend API Engine (Python / FastAPI & Dịch vụ AI)
├── database/            → Hạ tầng 3 CSDL (PostgreSQL System, Drug DB pgvector & SQLite)
├── docs/                → Toàn bộ tài liệu nghiệp vụ, kiến trúc, quy trình tiếng Việt
├── scripts/             → Bộ script kiểm tra mã hóa UTF-8 và ràng buộc giao diện Responsive
└── .github/workflows/   → Pipeline CI/CD tự động (GitHub Actions)
```

### 1.1. Danh mục các Nhánh Dài hạn (Long-lived / Trunk Branches)

| Tên Nhánh | Phạm vi Phụ trách | Thư mục Trọng tâm | Nguyên tắc Vận hành |
| :--- | :--- | :--- | :--- |
| **`main`** | **Single Source of Truth** | Toàn bộ Monorepo | Nhánh tổng hợp ổn định nhất của dự án. **Tuyệt đối không push trực tiếp lên `main`**; mọi thay đổi phải thông qua Pull Request (PR) và được review. |
| **`user-ui`** | **Phân hệ Bệnh nhân** | `MediTwinUI/**` | Nhánh tích hợp các tính năng giao diện và logic của ứng dụng Bệnh nhân. |
| **`admin-doctor-ui`** | **Phân hệ Bác sĩ & Admin** | `AdminDoctorUI/**` | Nhánh tích hợp giao diện ứng dụng Bác sĩ và cổng Web Quản trị viên (`admin_web`). |
| **`backend`** | **Phân hệ Backend API** | `backend/**` | Nhánh tích hợp các dịch vụ API FastAPI, mô hình xử lý OCR và nghiệp vụ máy chủ. |
| **`chatbot`** | **Phân hệ Trợ lý Ảo AI** | `backend/ai/**` | Nhánh nghiên cứu và tích hợp mô hình AI, RAG và tư vấn sức khỏe. |

---

### 1.2. Quy ước Đặt tên Nhánh Tính năng (Feature & Fix Branches)

Mọi thành viên khi phát triển tính năng hoặc sửa lỗi bắt buộc phải tạo nhánh ngắn hạn theo đúng tiền tố chuẩn:

* **Thêm tính năng mới**: `feature/<tên-tính-năng>`  
  *(Ví dụ: `feature/inventory-source-separation`, `feature/prescription-ocr-review`, `feature/family-cabinet`)*
* **Sửa lỗi chức năng / giao diện**: `fix/<tên-lỗi>`  
  *(Ví dụ: `fix/overflow-profile-card`, `fix/alarm-offline-sync`, `fix/doctor-badge`)*
* **Cập nhật tài liệu**: `docs/<nội-dung-cập-nhật>`  
  *(Ví dụ: `docs/update-git-process`, `docs/business-rules-merge`)*
* **Tái cấu trúc mã nguồn**: `refactor/<tên-phân-hệ>`  
  *(Ví dụ: `refactor/medicine-provider`, `refactor/auth-guard`)*

---

## 2. QUY CHUẨN PHÂN QUYỀN TRÁCH NHIỆM (DOMAIN OWNERSHIP)

Để đảm bảo tính độc lập và tránh xung đột mã nguồn trong Monorepo:
1. **Trách nhiệm theo phân hệ (Code Ownership)**:
   - Thành viên phụ trách phân hệ nào chỉ thực hiện thay đổi trong thư mục phân hệ đó (`MediTwinUI`, `AdminDoctorUI`, `backend`, hoặc `database`).
   - Hạn chế tối đa việc chỉnh sửa chéo mã nguồn của phân hệ khác trong cùng một commit.
2. **Kiểm soát qua Pull Request (Peer Review)**:
   - Mọi Pull Request muốn merge vào `main` hoặc các nhánh phân hệ chính bắt buộc phải có ít nhất 1 phê duyệt (Approval) từ thành viên phụ trách phân hệ liên quan.
   - Khi có thay đổi liên quan đến cấu trúc CSDL hoặc API dùng chung, người tạo PR phải tag đầy đủ các bên liên quan để đối soát tính tương thích.

---

## 3. HỆ THỐNG CI/CD VÀ KIỂM THỬ TỰ ĐỘNG (GITHUB ACTIONS)

### 3.1. Pipeline CI Cơ sở Dữ liệu (`database.yml`)
Hệ thống CI tự động hiện tại được thiết lập tại [`.github/workflows/database.yml`](file:///d:/AISC26/.github/workflows/database.yml) nhằm kiểm soát chất lượng hợp đồng dữ liệu (**Database Contract**):

* **Điều kiện kích hoạt (Triggers)**:
  - Khi có Pull Request hoặc Push vào nhánh `main` có thay đổi trong `database/**` hoặc `.github/workflows/database.yml`.
* **Môi trường thực thi**:
  - Máy ảo `ubuntu-latest` chạy Python 3.13.
  - Khởi tạo đồng thời 2 dịch vụ cơ sở dữ liệu container:
    1. **`system-db`**: `postgres:16-alpine` (Port 55432, CSDL `meditwin_system`).
    2. **`drug-db`**: `pgvector/pgvector:pg16` (Port 55433, CSDL `meditwin_drug` hỗ trợ vector search).
* **Các bước kiểm tra tự động**:
  1. Cài đặt thư viện: `pip install -r database/requirements.txt`.
  2. Nâng cấp cấu trúc bảng tự động: `python database/manage.py upgrade all` (chạy toàn bộ migration của cả 2 CSDL).
  3. Thực thi bộ kiểm thử tự động: `python -m unittest discover -s database/tests -v` với cờ `RUN_POSTGRES_TESTS=1`.

---

### 3.2. Quy trình Kiểm tra Cục bộ Bắt buộc (Local Pre-push Validation)
Để giữ cho pipeline gọn nhẹ và đảm bảo tính sẵn sàng trước khi đẩy mã nguồn lên GitHub, **lập trình viên bắt buộc phải tự chạy kiểm tra cục bộ theo phân hệ tương ứng**:

#### A. Đối với Frontend Flutter (`MediTwinUI` & `AdminDoctorUI`)
Trước khi commit, bắt buộc chạy chuỗi lệnh:
```bash
# 1. Kiểm tra 100% mã hóa UTF-8 sạch (tại thư mục gốc monorepo)
dart run scripts/check_encoding.dart

# 2. Kiểm tra ràng buộc Responsive & Layout (chống tràn viền RenderFlex theo AGENTS.md)
dart run scripts/check_constraints.dart

# 3. Định dạng mã nguồn & Phân tích tĩnh
cd MediTwinUI  # hoặc cd AdminDoctorUI
dart format lib test
flutter analyze

# 4. Chạy toàn bộ bài kiểm thử tự động
flutter test
```
> [!IMPORTANT]
> Lệnh `flutter analyze` bắt buộc phải báo **0 issues found** và `flutter test` phải vượt qua **100% test cases**. Không được phép commit khi còn lỗi cú pháp hoặc cảnh báo linter nghiêm trọng.

#### B. Đối với Backend Python (`backend/`)
```bash
cd backend
pytest tests/ -v
```

#### C. Đối với Cơ sở dữ liệu (`database/`)
```bash
python database/manage.py upgrade all
python -m unittest discover -s database/tests -v
```

---

## 4. QUY TRÌNH PHÁT TRIỂN HÀNG NGÀY (DAILY WORKFLOW)

Quy trình chuẩn 6 bước từ khi bắt đầu làm việc đến khi mã nguồn được tích hợp vào hệ thống:

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Lập trình viên
    participant Local as Máy tính cục bộ
    participant Remote as GitHub Remote
    participant CI as GitHub Actions CI
    participant Target as Nhánh Đích (main / user-ui / backend)

    Dev->>Local: git checkout main && git pull origin main
    Dev->>Local: git checkout -b feature/<ten-tinh-nang>
    Dev->>Local: Lập trình tính năng & Chạy Local Validation (analyze, test, encoding)
    Dev->>Local: git commit -m "feat(scope): mô tả theo Conventional Commits"
    Dev->>Remote: git push -u origin feature/<ten-tinh-nang>
    Remote->>CI: Tự động kích hoạt Database CI (nếu sửa database/)
    CI-->>Dev: Báo trạng thái kiểm thử (Tích xanh ✅)
    Dev->>Target: Mở Pull Request (PR) & Gắn Reviewer
    Target-->>Dev: Code Review hoàn tất ➔ Squash & Merge vào nhánh chính
```

### Bước 1: Luôn cập nhật mã nguồn mới nhất
```bash
git checkout main
git pull origin main
```

### Bước 2: Tạo nhánh tính năng đúng quy ước
```bash
git checkout -b feature/<ten-tinh-nang>
# Hoặc sửa lỗi:
git checkout -b fix/<ten-loi>
```

### Bước 3: Lập trình & Tự kiểm tra cục bộ (Local Validation)
Thực hiện lập trình theo đúng phạm vi phân hệ, sau đó chạy bộ kiểm tra cục bộ tương ứng như quy định tại Mục 3.2.

### Bước 4: Tạo commit theo chuẩn Conventional Commits (Tiếng Việt)
Cú pháp commit bắt buộc gồm loại thay đổi (type), phạm vi (scope) và mô tả ngắn gọn:
* `feat(scope): mô tả tính năng mới` (ví dụ: `feat(medicine): phân tách thuốc kê đơn và thuốc OTC trong tủ`)
* `fix(scope): mô tả sửa lỗi` (ví dụ: `fix(layout): xử lý tràn viền card hồ sơ sức khỏe trên màn hình 320dp`)
* `docs(scope): cập nhật tài liệu` (ví dụ: `docs(git): chuẩn hóa quy trình phân nhánh và CI/CD`)
* `refactor(scope): tái cấu trúc không đổi logic` (ví dụ: `refactor(sync): tối ưu cơ chế phân giải xung đột`)
* `test(scope): bổ sung kiểm thử` (ví dụ: `test(auth): viết thêm widget test cho màn hình đăng nhập`)

### Bước 5: Đẩy nhánh lên GitHub và Tạo Pull Request (PR)
```bash
git push -u origin feature/<ten-tinh-nang>
```
1. Truy cập GitHub repository: [https://github.com/haiphamt/MediTwin](https://github.com/haiphamt/MediTwin).
2. Tạo Pull Request vào nhánh đích tương ứng (`main` hoặc nhánh phân hệ `user-ui`, `admin-doctor-ui`, `backend`).
3. Điền mô tả PR rõ ràng: Những thay đổi đã thực hiện, kết quả kiểm tra cục bộ và bằng chứng kiểm thử (ảnh chụp/video nếu có thay đổi UI).

### Bước 6: Review & Hợp nhất (Merge)
* Kiểm tra trạng thái các check CI trên GitHub Actions đảm bảo đạt tích xanh ✅.
* Nhận ít nhất 1 Approval từ thành viên trong nhóm.
* Thực hiện **Squash and Merge** để giữ lịch sử commit trên nhánh chính gọn gàng và liền mạch.

---

## 5. TIÊU CHUẨN HOÀN THÀNH CÔNG VIỆC (DEFINITION OF DONE - DoD)

Một Pull Request chỉ được coi là hoàn tất và đủ điều kiện merge khi đáp ứng toàn bộ các tiêu chí:

- [ ] **Phạm vi chuẩn xác**: Chỉ chỉnh sửa đúng các tệp tin trong phân hệ được giao.
- [ ] **Mã hóa UTF-8 sạch**: 100% tệp tin lưu chuẩn UTF-8 không lỗi font (`dart run scripts/check_encoding.dart` đạt 100%).
- [ ] **Không tràn viền (Zero Overflow)**: Đã chạy `dart run scripts/check_constraints.dart` đạt kết quả sạch; giao diện co giãn tốt từ màn hình tối thiểu **320dp** đến tablet.
- [ ] **Định dạng code sạch sẽ**: Đã chạy `dart format` (Flutter) hoặc `black/flake8` (Python).
- [ ] **Không còn cảnh báo linter**: `flutter analyze` báo 0 lỗi, 0 cảnh báo.
- [ ] **Kiểm thử tự động thành công**: Toàn bộ unit/widget tests vượt qua 100% (`flutter test`, `pytest`).
- [ ] **Đa ngôn ngữ**: Toàn bộ văn bản hiển thị trên UI đều được khai báo qua file ARB (`app_vi.arb` & `app_en.arb`), không hardcode chuỗi hiển thị.
- [ ] **CI báo xanh ✅**: Nếu PR có liên quan đến `database/`, workflow `Database contract` trên GitHub Actions phải vượt qua 100%.

---

## 6. BẢNG TRA CỨU CÁC LỆNH GIT THÔNG DỤNG (CHEAT SHEET)

| Thao tác | Câu lệnh Git |
| :--- | :--- |
| **Kiểm tra trạng thái tệp** | `git status` |
| **Cập nhật nhánh hiện tại** | `git pull origin <tên-nhánh>` |
| **Chuyển sang nhánh khác** | `git checkout <tên-nhánh>` |
| **Tạo nhánh mới và chuyển sang** | `git checkout -b <tên-nhánh-mới>` |
| **Thêm tệp vào Staging** | `git add <đường-dẫn-tệp-hoặc-thư-mục>` |
| **Tạo commit chuẩn** | `git commit -m "feat(scope): mô tả ngắn gọn"` |
| **Đẩy nhánh lên GitHub** | `git push -u origin <tên-nhánh>` |
| **Xem lịch sử commit ngắn gọn** | `git log --oneline -n 10` |
| **Xem biểu đồ nhánh** | `git log --all --graph --oneline -n 15` |
| **Hủy thay đổi chưa commit** | `git restore <đường-dẫn-tệp>` |
| **Đồng bộ mã nguồn mới từ main** | `git checkout <nhánh-của-bạn> && git merge main` |
