# MediTwin: Tài liệu đặc tả yêu cầu và phân tích thiết kế (BRD / SRS)

| Thuộc tính | Giá trị |
|---|---|
| Phiên bản tài liệu | 1.0 |
| Ngày | 27/12/2026 |
| Mã nguồn được phân tích | nhánh `user-ui`, commit `0ec8657` (cùng nội dung với `main` `07c7f0f`) |
| Môn học | AISC26 |
| Căn cứ | Mã nguồn `backend/`, `MediTwinUI/`, `AdminDoctorUI/`, `database/` và bộ tài liệu cũ trong `docs/` |

**Quy ước.** Tài liệu mô tả hệ thống **đúng như mã nguồn đang làm**. Phần nào mã chưa làm được ghi rõ là *Một phần* hoặc *Thiết kế mục tiêu*; các sơ đồ của phần mục tiêu mô tả cách hệ thống nên hoạt động, không phải hành vi hiện tại. Chỗ tài liệu cũ khác mã được liệt kê ở [chương 6](06_de_xuat_cai_thien.md). Việc phân tích dựa trên đọc mã, chưa chạy ứng dụng hay bộ kiểm thử.

## Mục lục

1. [Tổng quan](01_tong_quan.md): vấn đề, mục tiêu, phạm vi, tác nhân, kiến trúc, triển khai
2. [Quy tắc nghiệp vụ](02_quy_tac_nghiep_vu.md)
3. Yêu cầu chức năng và thiết kế
   - 3.1–3.3. [Danh sách yêu cầu, user story, đặc tả Use Case](03_yeu_cau_chuc_nang.md)
   - 3.4–3.5. [Sơ đồ Use Case, hoạt động, tuần tự](03_so_do_use_case_hoat_dong_tuan_tu.md)
   - 3.6–3.7. [Sơ đồ lớp và trạng thái](03_so_do_lop_trang_thai.md)
4. [Yêu cầu phi chức năng](04_yeu_cau_phi_chuc_nang.md)
5. [Mô hình dữ liệu](05_mo_hinh_du_lieu.md)
6. [Vấn đề còn tồn tại và đề xuất cải thiện](06_de_xuat_cai_thien.md)

Nguồn sơ đồ và cách dựng lại: [docs/so-do/staruml](../so-do/staruml/README.md). Ảnh sơ đồ: `docs/hinh/brd/`.
