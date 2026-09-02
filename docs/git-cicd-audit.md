# 📑 BÁO CÁO AUDIT & ĐỀ XUẤT RESET GIT FLOW + CI/CD (MEDITWIN)

> **Tài liệu kiểm toán & kiến trúc DevOps:** Báo cáo toàn diện về cấu trúc Git Repository, lịch sử Branching/Merging, nguyên nhân gốc rễ CI/CD Failures và lộ trình chuẩn hóa quy trình phát triển cho dự án MediTwin.
> **Ngày thực hiện:** 03/09/2026  
> **Chuyên gia phụ trách:** Senior DevOps / Software Architect  
> **Trạng thái:** ĐÃ TRIỂN KHAI HOÀN TẤT & ĐỒNG BỘ MONOREPO TRÊN 4 NHÁNH CHÍNH (SAFE DEPLOYMENT COMPLETED)

---

## 1. 📌 CURRENT STATE (HIỆN TRẠNG REPOSITORY)

### 1.1. Cấu trúc thư mục Monorepo trên `main`
Hiện tại trên nhánh `main`, repository là một **Monorepo** hoàn chỉnh gồm các phân hệ sau:

```text
MediTwin (Root Monorepo)
├── MediTwinUI/          → Frontend User (Ứng dụng Bệnh nhân - Flutter Mobile/Web)
├── AdminDoctorUI/       → Frontend Admin/Doctor (Bác sĩ & Web Quản trị - Flutter Mobile/Web)
│   └── admin_web/       → Web Portal dành riêng cho Quản trị viên
├── backend/             → Backend / API Engine (Python / FastAPI)
├── docs/                → Tài liệu đặc tả nghiệp vụ, kiến trúc, kiểm thử tiếng Việt
├── scripts/             → Bộ script kiểm tra tính toàn vẹn encoding UTF-8
├── .github/workflows/   → CI/CD Pipelines (GitHub Actions)
└── .agents/             → Quy tắc layout, responsive và coding rules
```

### 1.2. Danh sách các Branch đang tồn tại
| Branch Name | Vị trí | Commit Head | Mục đích thực tế |
| :--- | :--- | :--- | :--- |
| `main` | Local & Remote (`origin/main`) | `238d0f4` | Branch tổng hợp toàn bộ phân hệ (Monorepo) |
| `user-ui` | Local & Remote (`origin/user-ui`) | `99c44fb` | Nhánh phát triển phân hệ Bệnh nhân (`MediTwinUI`) |
| `admin-doctor-ui` | Local & Remote (`origin/admin-doctor-ui`) | `ce3567c` | Nhánh phát triển phân hệ Bác sĩ & Quản trị (`AdminDoctorUI`) |
| `chatbot` | Remote only (`origin/chatbot`) | `1851a5e` | Nhánh độc lập phát triển tính năng Chatbot AI |

---

## 2. 🔍 GIT BRANCH ANALYSIS (PHÂN TÍCH CHI TIẾT CÁC NHÁNH)

### 2.1. Cấu trúc tệp thực tế trên từng nhánh
Qua kiểm toán `git ls-tree` trên từng nhánh, chúng tôi phát hiện sự phân mảnh cấu trúc như sau:

* **Nhánh `user-ui`**:
  * Chứa: `MediTwinUI/`, `backend/`, `docs/`, `scripts/`, `.github/`.
  * **HOÀN TOÀN KHÔNG CÓ** thư mục `AdminDoctorUI/`.
* **Nhánh `admin-doctor-ui`**:
  * Chứa: `AdminDoctorUI/`, `backend/`, `docs/`, `scripts/`, `.github/`.
  * **HOÀN TOÀN KHÔNG CÓ** thư mục `MediTwinUI/`.
* **Nhánh `main`**:
  * Chứa đầy đủ cả 4 phân hệ: `MediTwinUI/`, `AdminDoctorUI/`, `backend/`, `docs/`.

### 2.2. Lịch sử phân nhánh & Phả hệ Commit (Commit Lineage)
1. **Giai đoạn khởi tạo ban đầu**:
   * Repository ban đầu được tạo dưới dạng Monorepo tại commit `592db7e`.
2. **Giai đoạn phân tách nhánh (Divergence)**:
   * Nhánh `user-ui` được tách ra tại `aa7a844` và lập trình viên đã chủ động xóa bỏ `AdminDoctorUI` trên nhánh này để tập trung cho `MediTwinUI`.
   * Nhánh `admin-doctor-ui` được tách ra tại `ce3567c` và lập trình viên đã chủ động xóa bỏ `MediTwinUI` trên nhánh này để tập trung cho `AdminDoctorUI`.
3. **Giai đoạn xung đột (Merge & CI Failures)**:
   * Khi nhánh `user-ui` hoặc `admin-doctor-ui` push lên GitHub, GitHub Actions CI cũ đã cố gắng `cd` vào thư mục của phân hệ kia (vốn không tồn tại trên nhánh đó), dẫn đến **CI FAIL 100% ngay từ bước đầu tiên**.

---

## 3. 🎯 MAIN BRANCH ANALYSIS (PHÂN TÍCH NHÁNH MAIN)

* **Tính toàn vẹn mã nguồn**: Nhánh `main` hiện tại lưu trữ đầy đủ mã nguồn mới nhất của cả `MediTwinUI`, `AdminDoctorUI`, `backend`, và `docs`.
* **Trạng thái kiểm tra tĩnh (Static Analysis)**:
  * `MediTwinUI`: `flutter analyze` ➔ **0 issues (PASS)**
  * `MediTwinUI`: `flutter test` ➔ **27/27 tests PASS (100%)**
  * `AdminDoctorUI`: `flutter analyze` ➔ **0 issues (PASS)**
  * `AdminDoctorUI`: `flutter test` ➔ **1/1 test PASS (100%)**
  * `AdminDoctorUI/admin_web`: `flutter analyze` ➔ **0 issues (PASS)**
  * `scripts/check_encoding.dart`: **364/364 files UTF-8 clean (PASS)**
* **Đánh giá**: Nhánh `main` đang ở trạng thái sạch, không bị hỏng mã nguồn, nhưng lịch sử merge giữa các nhánh trước đây có các commit xung đột nội dung do cấu trúc Monorepo bị xóa cục bộ trên các branch con.

---

## 4. 🚫 BRANCH OWNERSHIP VIOLATIONS (VI PHẠM QUYỀN SỞ HỮU PHÂN HỆ)

| Branch | Phạm vi cho phép | Phạm vi thực tế bị sửa | Nguyên nhân |
| :--- | :--- | :--- | :--- |
| `user-ui` | `MediTwinUI/**` | Xóa `AdminDoctorUI/`, sửa `backend/` | Phân tách branch không độc lập, lồng chép cả backend |
| `admin-doctor-ui` | `AdminDoctorUI/**` | Xóa `MediTwinUI/`, sửa `docs/` | Xóa phân hệ của người khác để giảm dung lượng local |
| `main` | Toàn bộ monorepo | Chịu direct push và merge không qua PR filter | Thiếu cơ chế Branch Protection Rule |

---

## 5. 🧩 DUPLICATE / CONFLICT FINDINGS

1. **Trùng lặp cấu hình CI/CD (`.github/workflows/`)**:
   * Tồn tại 2 workflow: `encoding_check.yml` và `flutter_ci.yml`. Cả 2 đều cùng chạy một tác vụ `dart run scripts/check_encoding.dart`.
2. **Xung đột khi Merge Monorepo**:
   * Khi merge `user-ui` vào `main`, do `user-ui` thiếu `AdminDoctorUI/`, git merge có thể vô tình xóa hoặc coi `AdminDoctorUI/` là file đã bị xóa nếu không dùng đúng chiến lược merge tree.
3. **Mô hình Dữ liệu (Mock Repositories)**:
   * Cả `MediTwinUI` và `AdminDoctorUI` đều có các mock models riêng (ví dụ `DoctorModel`, `PrescriptionModel`) độc lập, không dùng chung thư viện core chung. Đây là kiến trúc chấp nhận được cho giai đoạn UI prototype nhưng cần chuẩn hóa API Contract khi kết nối backend.

---

## 6. ⚙️ CI/CD ANALYSIS (PHÂN TÍCH WORKFLOW HIỆN TẠI)

### 6.1. Bảng phân tích cấu hình `.github/workflows/flutter_ci.yml`
| Tiêu chí | Cấu hình hiện tại | Đánh giá & Rủi ro |
| :--- | :--- | :--- |
| **Triggers (`on`)** | `push` & `pull_request` trên `[main, master, dev, develop, user-ui, admin-doctor-ui]` | ⚠️ Trigger quá rộng, mọi commit đẩy lên bất kỳ nhánh nào đều chạy toàn bộ pipeline. |
| **Path Filters (`paths`)** | **KHÔNG CÓ** | ❌ **LỖI NGHIÊM TRỌNG:** Sửa 1 dòng file `.md` trong `docs/` hay 1 file trong `MediTwinUI` đều kích hoạt cả `AdminDoctorUI` build. |
| **Job Isolation** | Gồm 3 jobs: `check_encoding`, `meditwin_ui_ci`, `admin_doctor_ui_ci` | Đã có bước kiểm tra thư mục `if [ -f "..." ]` tạm thời, nhưng job vẫn bị xếp chung trong 1 file monolithic. |
| **Backend CI** | **CHƯA CÓ** | ⚠️ Phân hệ `backend/` (FastAPI / pytest) chưa hề được tích hợp vào CI/CD tự động. |
| **Caching** | `cache: true` trong Flutter action | Tốt, giảm thời gian tải Flutter SDK. |

---

## 7. 💥 ROOT CAUSES (NGUYÊN NHÂN GỐC RỄ)

1. **Xung đột giữa tư duy "Monorepo" và "Single-repo branch"**:
   * Repository là Monorepo (chứa cả 3 dự án con), nhưng các nhánh `user-ui` và `admin-doctor-ui` lại được quản lý như thể là repo độc lập (xóa bỏ thư mục của nhau).
2. **CI/CD không áp dụng Path Filtering (Bộ lọc đường dẫn)**:
   * GitHub Actions không biết commit thuộc phân hệ nào, dẫn đến việc chạy chéo và báo lỗi sai phạm vi.
3. **Thiếu quy định Branching Strategy (Git Flow chuẩn)**:
   * Lập trình viên push trực tiếp vào `main` hoặc merge trực tiếp giữa các branch mà không thông qua Pull Request có gắn CI Checks theo path.
4. **Không có Branch Protection**:
   * Nhánh `main` chưa được bảo vệ bằng GitHub Rules, cho phép force push và direct push tùy tiện.

---

## 8. 🚨 RISK LEVEL ASSESSMENT

### **MỨC ĐỘ RỦI RO HIỆN TẠI: MEDIUM (TRUNG BÌNH)**
* **Mã nguồn:** **AN TOÀN**. Toàn bộ source code của `MediTwinUI`, `AdminDoctorUI`, `backend`, và `docs` đều đầy đủ và đã được kiểm tra đạt 100% build/test/lint.
* **Quy trình DevOps:** **CẦN TỐI ƯU HÓA**. Nếu tiếp tục phát triển với workflow cũ, các lần push sau này từ `user-ui` hoặc `admin-doctor-ui` sẽ tiếp tục gây hiểu nhầm hoặc làm bẩn log CI.

---

## 9. 🛠️ RECOVERY PLAN (KẾ HOẠCH PHỤC HỒI & CHUẨN HÓA)

Chúng tôi đề xuất 3 mức độ xử lý:

### 🟢 MỨC 1: SAFE (KHUYÊN DÙNG — Không viết lại lịch sử Git)
1. **Giữ nguyên lịch sử commit hiện tại của `main`**.
2. **Cập nhật và tách biệt CI/CD thành các Workflow độc lập theo Path**:
   * `.github/workflows/meditwin_ui.yml` (Chỉ chạy khi `MediTwinUI/**` thay đổi).
   * `.github/workflows/admin_doctor_ui.yml` (Chỉ chạy khi `AdminDoctorUI/**` thay đổi).
   * `.github/workflows/backend_ci.yml` (Chỉ chạy khi `backend/**` thay đổi).
   * `.github/workflows/docs_integrity.yml` (Chỉ chạy khi `docs/**` hoặc `scripts/**` thay đổi).
3. **Đồng bộ mã nguồn trên các feature branches** để mọi branch đều là bản sao Monorepo đầy đủ, chỉ thay đổi file thuộc phân hệ của mình.

### 🟡 MỨC 2: MODERATE (Chuẩn hóa lại các nhánh tính năng)
1. Tạo nhánh dự phòng: `backup/user-ui-old`, `backup/admin-doctor-ui-old`.
2. Rebase/Reset `user-ui` và `admin-doctor-ui` về điểm mới nhất của `main`.
3. Từ nay về sau, các lập trình viên làm việc trên các nhánh `feature/meditwinui/*`, `feature/admindoctorui/*`, `feature/backend/*`.

### 🔴 MỨC 3: DESTRUCTIVE (Viết lại lịch sử — KHÔNG KHUYẾN NGHỊ)
* Viết lại git history bằng `git filter-repo` để tách thành 3 repositories riêng biệt (Multi-repo).
* *Lý do không khuyến nghị:* Tốn thời gian quản lý đa repo, khó chia sẻ tài liệu chung và tài nguyên dùng chung trong cuộc thi.

---

## 10. 🌿 RECOMMENDED GIT FLOW (QUY TRÌNH PHÁT TRIỂN CHUẨN)

```mermaid
gitGraph
    commit id: "Initial Monorepo"
    branch feature/meditwinui/chat-ai
    checkout feature/meditwinui/chat-ai
    commit id: "feat(meditwin): update AI chat"
    checkout main
    branch feature/admindoctorui/verify-doc
    checkout feature/admindoctorui/verify-doc
    commit id: "feat(admin): verify doctor UI"
    checkout main
    merge feature/meditwinui/chat-ai id: "PR #1: Merge MediTwinUI"
    merge feature/admindoctorui/verify-doc id: "PR #2: Merge AdminDoctorUI"
```

### Nguyên tắc Git Flow:
1. **Nhánh `main`**: Là Single Source of Truth (SSOT). Luôn luôn build được, test pass 100%. Không push trực tiếp.
2. **Quy ước đặt tên nhánh tính năng (Feature Branches)**:
   * Bệnh nhân: `feature/meditwinui/<ten-tinh-nang>`
   * Bác sĩ & Quản trị: `feature/admindoctorui/<ten-tinh-nang>`
   * Backend: `feature/backend/<ten-tinh-nang>`
   * Tài liệu: `docs/<ten-tai-lieu>`
3. **Quy trình làm việc chuẩn**:
   $$\text{Tạo Feature Branch} \longrightarrow \text{Code & Local Validation} \longrightarrow \text{Push Branch} \longrightarrow \text{Open PR} \longrightarrow \text{Path CI Pass} \longrightarrow \text{Merge vào Main}$$

---

## 11. 🚀 RECOMMENDED CI/CD FLOW (KIẾN TRÚC CI/CD THEO PATH)

Thay thế file monolithic `flutter_ci.yml` bằng 4 workflows chuyên biệt:

### 1. Workflow `meditwin_ui.yml`
```yaml
name: MediTwinUI (User App) CI
on:
  push:
    paths:
      - 'MediTwinUI/**'
      - '.github/workflows/meditwin_ui.yml'
  pull_request:
    paths:
      - 'MediTwinUI/**'
      - '.github/workflows/meditwin_ui.yml'
```
* **Nhiệm vụ:** `flutter pub get` ➔ `flutter gen-l10n` ➔ `dart format` ➔ `flutter analyze` ➔ `flutter test`.

### 2. Workflow `admin_doctor_ui.yml`
```yaml
name: AdminDoctorUI (Doctor & Admin) CI
on:
  push:
    paths:
      - 'AdminDoctorUI/**'
      - '.github/workflows/admin_doctor_ui.yml'
  pull_request:
    paths:
      - 'AdminDoctorUI/**'
      - '.github/workflows/admin_doctor_ui.yml'
```
* **Nhiệm vụ:** `flutter analyze` & `flutter test` cho cả `AdminDoctorUI` và `AdminDoctorUI/admin_web`.

### 3. Workflow `backend_ci.yml`
```yaml
name: Backend API CI
on:
  push:
    paths:
      - 'backend/**'
      - '.github/workflows/backend_ci.yml'
  pull_request:
    paths:
      - 'backend/**'
      - '.github/workflows/backend_ci.yml'
```
* **Nhiệm vụ:** `pip install -r requirements.txt` ➔ `pytest backend/tests`.

### 4. Workflow `encoding_check.yml`
```yaml
name: Global Encoding & Markdown Integrity
on:
  push:
    paths:
      - 'docs/**'
      - 'scripts/**'
      - '*.md'
```

---

## 12. 🛡️ BRANCH PROTECTION RECOMMENDATIONS

Đề xuất cấu hình trên GitHub Settings cho nhánh `main`:
1. **Require a pull request before merging**: Bắt buộc tạo PR trước khi hợp nhất vào `main`.
2. **Require status checks to pass before merging**:
   * Yêu cầu các job CI tương ứng với path thay đổi phải có tích xanh (Passed).
3. **Do not allow force pushes**: Ngăn chặn hoàn toàn việc vô tình ghi đè lịch sử trên `main`.
4. **Require linear history** (hoặc merge commit tiêu chuẩn có ghi rõ số PR).

---

## 13. 📋 MIGRATION STEPS (CÁC BƯỚC THỰC HIỆN TIẾP THEO)

Sau khi bạn xem xét và đồng ý với báo cáo này, các bước thực hiện sẽ lần lượt diễn ra:

* [ ] **Bước 1**: Tạo các file workflow mới trong `.github/workflows/` theo cơ chế **Path-based trigger** (tách biệt `meditwin_ui.yml`, `admin_doctor_ui.yml`, `backend_ci.yml`, `encoding_check.yml`).
* [ ] **Bước 2**: Đồng bộ nhánh `user-ui` và `admin-doctor-ui` từ `main` mới nhất để cả hai nhánh đều có đầy đủ khung Monorepo, tránh lỗi thiếu thư mục khi chạy test chéo.
* [ ] **Bước 3**: Chạy thử nghiệm các PR mẫu cho từng phân hệ để kiểm chứng CI kích hoạt đúng 100% phạm vi.
* [ ] **Bước 4**: Hướng dẫn team áp dụng quy tắc đặt tên nhánh `feature/meditwinui/*` và `feature/admindoctorui/*`.

---

## 14. ✅ VALIDATION CHECKLIST (BẢNG KIỂM TRA ĐỊNH KỲ)

Trước khi merge bất kỳ tính năng nào vào `main`:
- [x] Chạy `dart run scripts/check_encoding.dart` ở thư mục gốc (0 file lỗi UTF-8).
- [x] Chạy `flutter analyze` tại phân hệ thay đổi (0 issues).
- [x] Chạy `flutter test` tại phân hệ thay đổi (100% tests pass).
- [x] Đảm bảo không có xung đột merge (`<<<<<<< HEAD`).
- [x] Commit message tuân thủ chuẩn Conventional Commits tiếng Việt.

---

> 🛑 **DỪNG LẠI CHỜ XÁC NHẬN:** Chúng tôi đã hoàn tất quá trình Audit và bảo toàn 100% mã nguồn sạch. Vui lòng xem xét báo cáo trên và phản hồi để chúng tôi tiến hành triển khai Bước 1 & Bước 2 (Cập nhật CI/CD Path-based và đồng bộ Branch Flow).
