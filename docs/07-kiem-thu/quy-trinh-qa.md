# QUY TRÌNH QA VÀ TIÊU CHUẨN XUẤT XƯỞNG (QA WORKFLOW & RELEASE GATING - MEDITWIN)

> **Tiến độ 15/10/2026:** đây là kiến trúc/tiêu chí mục tiêu. Kết quả chạy thực tế và phần chưa tích hợp xem [audit toàn hệ thống](../../reports/system-audit-2026-10-15.md); không suy ra nghiệm thu chỉ từ checklist thiết kế.

> [!NOTE]
> Tài liệu này chi tiết hóa toàn bộ quy trình kiểm thử chất lượng phần mềm (QA), quy trình kiểm tra thích ứng giao diện (Responsive Layout Verification) và bộ tiêu chí xuất xưởng (Release Gating Criteria) nhằm đảm bảo tiêu chuẩn chất lượng hình ảnh và tính ổn định của hệ thống **MediTwin**.

---

## 1. Vòng Đời Kiểm Thử Chất Lượng (QA Lifecycle)

Quy trình QA được lồng ghép chặt chẽ vào quy trình phát triển mã nguồn của dự án:

```mermaid
graph LR
    DevWrite["💻 Lập trình Tính năng"] --> RunLinter["🔍 Chạy flutter analyze"]
    RunLinter --> RunTests["🧪 Chạy dart tests & check_encoding"]
    RunTests --> SubmitPR["📬 Mở Pull Request vào main hoặc nhánh phân hệ"]
    SubmitPR --> CIBuild["⚙️ Pipeline CI Tự động Thực thi (Database CI)"]
    CIBuild --> ManualAudit["👀 Peer Review & Kiểm thử QA Thủ công"]
    ManualAudit --> ApprovedMerge["✅ Phê duyệt & Hợp nhất Mã nguồn"]
```

---

## 2. Quy Trình Xác Minh Tính Năng (Feature Verification QA Workflow)

* **Vai trò chịu trách nhiệm**: QA Engineer, Trưởng nhóm Phát hành (Release Manager).
* **Điều kiện bắt đầu (Entry Criteria)**:
  - Lập trình viên đã mở Pull Request và tất cả các bài kiểm tra tự động trên CI đã vượt qua (báo xanh).
  - Bản dựng thử nghiệm đã được đóng gói và cài đặt thành công trên thiết bị kiểm thử.
* **Điều kiện hoàn thành (Exit Criteria)**:
  - Biên bản kiểm thử QA được ký duyệt (sign-off).
  - Trạng thái của vé công việc (issue/ticket) được chuyển sang `ready_for_release`.
* **Cổng chất lượng xuất xưởng (Release Gating)**:
  - 100% các ca kiểm thử trọng yếu (Critical Test Cases) đều đạt.
  - Không còn bất kỳ lỗi mức độ 1 (Severity-1) hoặc mức độ 2 (Severity-2) nào chưa được xử lý.
  - Giao diện đã được kiểm chứng trên toàn bộ 6 phân lớp điểm ngắt và 4 tỷ lệ phóng đại chữ với **không có lỗi tràn viền (Zero RenderFlex Overflow)**.
* **Quy trình xử lý khi không đạt (Failure Handling)**:
  - Nếu phát hiện lỗi tràn viền trên bất kỳ kích thước màn hình nào (kể cả màn hình nhỏ 320dp của iPhone SE), lỗi sẽ được ghi nhận vào hệ thống theo dõi, Pull Request bị chuyển về trạng thái `draft` và trả về lập trình viên khắc phục ngay lập tức.

---

## 3. Quy Trình Kiểm Tra Giao Diện Thích Ứng (Responsive Layout Verification Flow)

Khi tiến hành kiểm tra khả năng co giãn giao diện (đặc biệt đối với ứng dụng di động cho bệnh nhân và bác sĩ), chuyên viên QA bắt buộc phải tuân thủ công cụ hỗ trợ `ResponsiveTestHelper`:

1. **Khởi tạo Ma trận Điểm ngắt**:
   - Chạy bộ kiểm thử giao diện quét qua các điểm ngắt chiều rộng màn hình từ 320dp đến 1920dp kết hợp 4 mức tỷ lệ font chữ (1.0x, 1.4x, 1.8x, 2.0x).
2. **Kiểm tra Tràn viền (Zero Overflow Check)**:
   - Đảm bảo lượt chạy kiểm thử kết thúc với **không có bất kỳ ngoại lệ `RenderFlex` nào**.
   - Kiểm tra các đoạn văn bản dài: bắt buộc phải tự động xuống dòng hoặc hiển thị dấu ba chấm (`ellipsis`), tuyệt đối không để văn bản đè lấn hoặc đẩy các nút hành động ra ngoài khung nhìn.
3. **Kiểm tra Che khuất Bàn phím Ảo (Keyboard Occlusion Inspection)**:
   - Kích hoạt các ô nhập dữ liệu dạng biểu mẫu, bật bàn phím ảo và kiểm tra xem nội dung có tự cuộn mượt mà thông qua `SingleChildScrollView` hay không. Các nút bấm hành động (Lưu, Hủy) phải luôn truy cập được và không bị che khuất.

---

## 4. Tiêu Chuẩn Xuất Xưởng Bản Dựng (Release Gating Criteria - DoD Integration)

Một bản dựng (build) chỉ được phê duyệt phát hành lên môi trường thực tế (production) khi thỏa mãn trọn vẹn các điều kiện sau:

* **Không có lỗi nghiêm trọng (Zero Critical Errors)**: Ứng dụng không bị sập (crash), không xuất hiện màn hình trắng, và không xảy ra lỗi nghẽn hàng đợi đồng bộ cơ sở dữ liệu ngoại tuyến.
* **Không có lỗi tràn viền (Zero Overflow Violations)**: Không có ngoại lệ `RenderFlex overflow`, không có cảnh báo vi phạm ràng buộc (constraint warnings) trong nhật ký console trên mọi kích thước thiết bị được chứng nhận.
* **Tuân thủ khả năng tiếp cận (Accessibility Compliant)**: Mọi biểu tượng và nút tương tác đều có kích thước vùng chạm tối thiểu từ **48dp** trở lên; hỗ trợ phóng đại cỡ chữ lên tới **2.0x** mà không vỡ giao diện.
* **Trạng thái kiểm thử đạt chuẩn**: Tỷ lệ bao phủ kiểm thử đơn vị (unit test coverage) đạt trên **80%**, và 100% các bài kiểm thử giao diện thích ứng đều đạt kết quả tốt.
* **Không gian làm việc sạch (Clean Workspace)**: Toàn bộ tệp tin tạm, tệp rác bị loại bỏ; cây làm việc Git sạch sẽ và các commit tuân thủ quy chuẩn Conventional Commits.

---

## 5. Phân Loại Mức Độ Nghiêm Trọng Của Lỗi (Defect Severity Classification Matrix)

| Mức Độ Nghiêm Trọng | Tác Động & Rủi Ro Nghiệp Vụ | Thời Gian Xử Lý (SLA) | Hành Động & Ảnh Hưởng Phát Hành |
| :--- | :--- | :--- | :--- |
| **Mức độ 1 (Blocker)** | Sập ứng dụng, chuông báo ngoại tuyến không kêu, mất dữ liệu trong hàng đợi đồng bộ, rò rỉ dữ liệu bảo mật/quyền riêng tư. | < 4 giờ | **Chặn toàn diện**: Lập tức chặn merge Pull Request và dừng toàn bộ tiến trình xuất xưởng. |
| **Mức độ 2 (Critical)** | Hỏng luồng nghiệp vụ chính (không thể thêm thuốc, không thể xác nhận cữ uống, công thức tính streak bị sai). | < 24 giờ | **Chặn phát hành**: Chặn bản dựng xuất xưởng (release candidate) cho đến khi được sửa dứt điểm. |
| **Mức độ 3 (Major)** | Lỗi tràn viền `RenderFlex` trên màn hình nhỏ, nút bị co kéo kích thước, lỗi xác thực biểu mẫu không ảnh hưởng mất mát dữ liệu. | < 3 ngày | Cho phép trên môi trường thử nghiệm (staging), bắt buộc khắc phục trước khi đóng gói chính thức. |
| **Mức độ 4 (Minor)** | Lỗi chính tả nhỏ trong câu từ hiển thị, hiệu ứng chuyển động bị trễ nhẹ, khoảng đệm thị giác lệch nhẹ không vỡ layout. | Sprint tiếp theo | Không chặn tiến trình xuất xưởng. |

---

## 6. Biểu Mẫu Báo Cáo Lỗi Chuẩn (Bug Report Template)

```markdown
### [LỖI] Tóm tắt ngắn gọn lỗi phát hiện

* **Mức độ nghiêm trọng**: Mức 1 (Blocker) / Mức 2 (Critical) / Mức 3 (Major) / Mức 4 (Minor)
* **Môi trường**: Android 14 / iOS 17 / Flutter Web
* **Thiết bị / Kích thước khung nhìn**: Pixel 7 (412x892) / iPhone SE (320x568)
* **Tiền điều kiện**: Người dùng đã đăng nhập, đã thiết lập lịch uống thuốc hoạt động.

#### Các bước tái hiện:
1. Truy cập vào thẻ 'Trang chủ' (Home).
2. Chạm vào thẻ cữ thuốc lúc 08:00 sáng.
3. Quan sát số lượng tồn kho trên thẻ danh sách tủ thuốc.

#### Kết quả kỳ vọng:
Số lượng tồn kho trong tủ tự động giảm đi 1 đơn vị và trạng thái cữ chuyển sang 'Đã uống' (Taken).

#### Kết quả thực tế:
Số lượng tồn kho không thay đổi và console ghi nhận ngoại lệ không xử lý của SQLite.

#### Tệp đính kèm / Nhật ký lỗi:
[Ảnh chụp màn hình hoặc dấu vết ngăn xếp lỗi console]
```
