<p align="center">
  <a href="https://www.uit.edu.vn/" title="Trường Đại học Công nghệ Thông tin">
    <img src="https://i.imgur.com/WmMnSRt.png" alt="Trường Đại học Công nghệ Thông tin | University of Information Technology">
  </a>
</p>

<h1 align="center"><b>AISC'26 - ADVANCED INFORMATION SYSTEMS CONTEST</b></h1>
<h2 align="center">MediTwin - Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình</h2>

## BẢNG MỤC LỤC
* [Giới thiệu cuộc thi AISC](#giới-thiệu-cuộc-thi-aisc)
* [Giới thiệu đồ án](#giới-thiệu-đồ-án)
* [Thành viên nhóm](#thành-viên-nhóm)
* [Công nghệ sử dụng](#công-nghệ-sử-dụng)
* [Cơ sở dữ liệu](#cơ-sở-dữ-liệu)

## GIỚI THIỆU CUỘC THI AISC
* **Tên cuộc thi:** Advanced Information Systems Contest 2026 (AISC'26)
* **Đơn vị tổ chức:** Khoa Hệ thống Thông tin, Trường Đại học Công nghệ Thông tin - ĐHQG TP.HCM
* **Website:** https://httt.uit.edu.vn/aisc/

AISC là cuộc thi học thuật dành cho sinh viên ngành Hệ thống Thông tin và Thương mại điện tử các trường đại học tại TP.HCM, nơi các đội thi đưa ra ý tưởng và giải pháp giải quyết bài toán thực tế theo định hướng **Data Driven Business** và **Digital Business Ideas**.

---

## GIỚI THIỆU ĐỒ ÁN
* **Tên đề tài (Tiếng Việt):** MediTwin - Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình
* **Tên đề tài (Tiếng Anh):** Smart Medication Management Platform for Individuals and Families
* **Nhóm thực hiện:** MediXinh
* **Repository:** https://github.com/haiphamt/MediTwin

MediTwin là nền tảng chăm sóc sức khỏe cá nhân và gia đình theo định hướng Data Driven Business: dữ liệu phát sinh trong quá trình điều trị (đơn thuốc, kết quả xét nghiệm, lịch tiêm chủng, lịch sử dùng thuốc) được thu thập, chuẩn hóa và liên kết trên một nền tảng thống nhất thay vì lưu trữ rời rạc trên giấy tờ.

Các chức năng chính:

* **Số hóa dữ liệu y tế bằng AI:** quét đơn thuốc/vỏ thuốc bằng OCR, tự động bóc tách và khớp với từ điển thuốc; lưu trữ kết quả xét nghiệm, lịch tiêm chủng trên cùng một hồ sơ.
* **Chăm sóc sức khỏe chủ động:** quản lý thuốc đang dùng, nhắc uống thuốc (hoạt động cả khi offline), nhắc lịch tiêm và tái khám, tra cứu thông tin thuốc.
* **Trợ lý giọng nói cho người cao tuổi:** hỏi đáp bằng giọng nói (VOSK STT), AI trả lời dựa trên hồ sơ bệnh án khi được cho phép (Gemini RAG) và phát âm thanh câu trả lời (TTS).
* **Chăm sóc gia đình từ xa:** hồ sơ người phụ thuộc (trẻ em, người cao tuổi không dùng smartphone), tủ thuốc chung, thông báo cho người thân khi người bệnh chưa xác nhận uống thuốc.
* **Cộng đồng tin cậy:** diễn đàn hỏi đáp với bác sĩ được xác minh (nhãn xanh), nhắn tin riêng bệnh nhân - bác sĩ theo thời gian thực.

---

## THÀNH VIÊN NHÓM

| STT | MSSV | Họ và tên | Vai trò |
|:---:|:---:|---|---|
| 1 | 24521769 | Lê Thị Thanh Tiền | Trưởng nhóm |
| 2 | 24520442 | Phạm Tuấn Hải | Thành viên |
| 3 | 24521776 | Nguyễn Trần Thủy Tiên | Thành viên |
| 4 | 24521817 | Đoàn Thị Thùy Trang | Thành viên |
| 5 | 24522039 | Nguyễn Tuấn Vũ | Thành viên |

**GitHub:** [@haiphamt](https://github.com/haiphamt) · [@tienlelttt](https://github.com/tienlelttt) · [@ThorBietBay001](https://github.com/ThorBietBay001) · [@NgKthy](https://github.com/NgKthy) · [@Yuu2006](https://github.com/Yuu2006)

---

## CÔNG NGHỆ SỬ DỤNG

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI">
  <img src="https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL">
  <img src="https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite">
  <img src="https://img.shields.io/badge/Firebase-DD2C00?style=for-the-badge&logo=firebase&logoColor=white" alt="Firebase">
  <img src="https://img.shields.io/badge/Google%20Gemini-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white" alt="Gemini">
  <img src="https://img.shields.io/badge/OpenCV-5C3EE8?style=for-the-badge&logo=opencv&logoColor=white" alt="OpenCV">
  <img src="https://img.shields.io/badge/Celery-37814A?style=for-the-badge&logo=celery&logoColor=white" alt="Celery">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker">
</p>

* **Client (đa nền tảng):** Flutter — App Bệnh nhân, App Bác sĩ & Admin Web; hoạt động **Offline First** với SQLite cục bộ, đồng bộ khi có mạng.
* **Backend (xử lý lõi):** FastAPI (Python) — Sync Engine (giải quyết xung đột dữ liệu offline), OCR Worker (OpenCV/Tesseract), Audio Gateway (VOSK Speech-to-Text + Gemini RAG + Text-to-Speech), Forum/Chat realtime (WebSockets), RBAC/JWT, Celery Beat quét lịch nhắc.
* **Data & Cloud:** 2 database PostgreSQL tách biệt (System DB + Drug DB), Firebase Cloud Messaging cho Push Notification.

---

## KHỞI CHẠY MEDITWIN

Chatbot đã được tích hợp trực tiếp vào backend MediTwin. Từ thư mục gốc của
repository, cài dependency Python rồi khởi chạy backend và Flutter UI bằng một lệnh:

```powershell
# Nếu backend/.venv đã có sẵn nhưng chưa có pip:
.\backend\.venv\Scripts\python.exe -m ensurepip --upgrade
.\backend\.venv\Scripts\python.exe -m pip install -r backend/requirements.txt
Copy-Item backend/.env.example backend/.env
# Cập nhật GEMINI_API_KEY trong backend/.env
python run_meditwin.py
```

Chọn thiết bị Flutter cụ thể bằng cách truyền tiếp tham số, ví dụ:

```powershell
python run_meditwin.py -d chrome
```

Chỉ chạy backend từ thư mục gốc:

```powershell
python -m uvicorn app.main:app --app-dir backend --reload --port 8000
```

API chatbot được phục vụ tại `POST /api/chat`; không cần khởi chạy dịch vụ hoặc
database chatbot riêng.

---

## CƠ SỞ DỮ LIỆU

Hệ thống dùng **3 tầng dữ liệu**: 2 database PostgreSQL phía server và SQLite trên thiết bị.

| Nguồn | Nội dung |
|---|---|
| [`database/`](database/) | **Nguồn thực thi chính thức**: Alembic cho System/Drug PostgreSQL, migration SQLite, Docker Compose và database tests |
| [`database/DATABASE_DOCUMENTATION.md`](database/DATABASE_DOCUMENTATION.md) | **Tài liệu database đầy đủ**: 3 DB, schema, trigger, RLS, sync, ETL, provenance, vận hành và kiểm thử |
| [`database/ARCHITECTURE.md`](database/ARCHITECTURE.md) | Quyền sở hữu dữ liệu, invariant, trigger, RLS và hợp đồng đồng bộ |
| [`database/OPERATIONS.md`](database/OPERATIONS.md) | Runbook triển khai, backup/restore, role và giám sát |
| [`database/reports/2026-09-16-stock-source-separation.md`](database/reports/2026-09-16-stock-source-separation.md) | Báo cáo tách tồn kho thuốc kê đơn và thuốc tự mua |
| [`docs/system-db.sql`](docs/system-db.sql) | Bản thiết kế lịch sử, chỉ dùng để tham khảo; không chạy trực tiếp |
| [`docs/drug-db.sql`](docs/drug-db.sql) | Bản thiết kế lịch sử, chỉ dùng để tham khảo; không chạy trực tiếp |
| [`docs/local-sqlite.sql`](docs/local-sqlite.sql) | Bản thiết kế lịch sử, chỉ dùng để tham khảo; không chạy trực tiếp |

Khởi tạo database môi trường dev:

```powershell
cd database
docker compose up -d system-db drug-db
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
.\.venv\Scripts\python manage.py upgrade all
.\.venv\Scripts\python -m unittest discover -s tests -v
```

Adapter nhập dữ liệu thuốc từ repository của Kthy được mô tả trong
[`MEDITWIN_V01_ADAPTER.md`](https://github.com/NgKthy/medi-drug-database/blob/main/docs/integration/MEDITWIN_V01_ADAPTER.md).

---

## 🌿 QUY TRÌNH PHÁT TRIỂN & GIT FLOW

Dự án áp dụng mô hình **Monorepo** với 4 nhánh chính và cơ chế **Path Filtering CI/CD**:

* [`main`](https://github.com/haiphamt/MediTwin/tree/main): Nhánh tổng hợp, Single Source of Truth (SSOT).
* [`user-ui`](https://github.com/haiphamt/MediTwin/tree/user-ui): Nhánh phát triển phân hệ Bệnh nhân (`MediTwinUI/**`).
* [`admin-doctor-ui`](https://github.com/haiphamt/MediTwin/tree/admin-doctor-ui): Nhánh phát triển Bác sĩ & Admin (`AdminDoctorUI/**`).
* [`backend`](https://github.com/haiphamt/MediTwin/tree/backend): Nhánh phát triển Backend API (`backend/**`).

> Chi tiết quy trình phân quyền, bộ lệnh kiểm tra và hướng dẫn tạo Pull Request: xem tại [**`docs/06-phat-trien/git_workflow.md`**](docs/06-phat-trien/git_workflow.md).
