# Báo cáo triển khai phân loại thuốc kê đơn và thuốc tự mua

**Ngày thực hiện:** 2026-09-16
**Phạm vi:** System PostgreSQL và Local SQLite của MediTwin
**Trạng thái:** Đã triển khai ở tầng cơ sở dữ liệu

## 1. Vấn đề

Tủ thuốc có hai nhóm nghiệp vụ:

1. Thuốc thuộc một dòng trong đơn thuốc.
2. Thuốc người dùng tự mua, không thuộc đơn thuốc.

Hai nhóm có thể cùng tham chiếu một `drug_id`. Nếu backend hoặc UI cộng tồn kho
chỉ theo `drug_id`, lượng thuốc tự mua có thể bị cộng vào lượng thuốc kê đơn.
Điều này làm sai màn hình tủ thuốc và có thể khiến thao tác ghi nhận uống thuốc
trừ nhầm nguồn tồn.

Schema v0.1 đã có `prescription_item_id` nullable trong `stock_lots`, nhưng đây
chỉ là tín hiệu ngầm và chưa có ràng buộc bắt buộc giữa nguồn thuốc với dòng đơn.

## 2. Quyết định thiết kế

Thêm `source_type` vào **lô tồn kho** (`stock_lots`), không thêm vào sản phẩm trong
Drug DB. Kê đơn hay tự mua là thuộc tính của lần nhập/lô thuốc trong tủ, không phải
thuộc tính cố định của một thuốc.

Giá trị hợp lệ:

| `source_type` | `prescription_item_id` | Ý nghĩa |
| --- | --- | --- |
| `prescription` | Bắt buộc có | Lô thuốc gắn với một dòng đơn cụ thể |
| `self_purchased` | Bắt buộc `NULL` | Lô thuốc người dùng tự mua |

Không dùng boolean `is_prescription` để tránh ý nghĩa mơ hồ và cho phép mở rộng
loại nguồn trong migration tương lai.

## 3. Thay đổi System PostgreSQL

Migration `system_0002` thực hiện:

- thêm `inventory.stock_lots.source_type`;
- backfill dữ liệu cũ từ `prescription_item_id`;
- đặt mặc định `self_purchased` cho lô không gắn đơn;
- thêm `CHECK` giới hạn hai giá trị nguồn;
- thêm `CHECK` buộc nguồn và `prescription_item_id` nhất quán;
- thêm index `(cabinet_id, source_type, prescription_item_id)` cho truy vấn tủ;
- mở rộng `inventory.current_stock` để trả về `source_type` và
  `prescription_item_id` cùng số lượng của từng `stock_lot_id`.

File liên quan:

- `migrations/system/versions/20260916_0002_stock_source.py`
- `sql/system/002_stock_source.sql`
- `sql/system/002_stock_source.down.sql`

## 4. Thay đổi Local SQLite

Migration `005_stock_source.sql` thực hiện:

- thêm `stock_lots.source_type` và backfill dữ liệu cũ;
- thêm trigger chặn insert/update có nguồn không khớp dòng đơn;
- thêm index truy vấn theo nguồn;
- mở rộng view `current_stock` với nguồn và dòng đơn;
- cập nhật trigger outbox để `source_type` luôn nằm trong payload đồng bộ;
- thay đổi `source_type` cũng làm tăng `row_version` và tạo mutation như các
  trường đồng bộ khác.

## 5. Quy tắc sử dụng cho backend và UI

- Không upsert hoặc cộng tồn chỉ bằng `(cabinet_id, drug_id)`.
- Hiển thị hai section dựa trên `source_type`.
- Thuốc kê đơn phải giữ `prescription_item_id`; hai đơn khác nhau không tự gộp.
- HSD/số lô khác nhau tiếp tục là các `stock_lot_id` riêng.
- Khi ghi nhận uống theo lịch kê đơn, mặc định chỉ chọn lô `prescription` có
  `prescription_item_id` khớp với schedule.
- Nếu sản phẩm cho phép dùng thuốc tự mua thay thế thuốc trong đơn, đó phải là
  thao tác người dùng xác nhận rõ ràng; không tự động trừ chéo hai nguồn.

## 6. Tương thích và chuyển đổi dữ liệu

Dữ liệu cũ được chuyển tự động:

```text
prescription_item_id IS NOT NULL -> source_type = prescription
prescription_item_id IS NULL     -> source_type = self_purchased
```

Không thay đổi `drug_id`, số lượng, HSD, số lô hoặc lịch sử
`stock_movements`. Vì số lượng vẫn được tính theo `stock_lot_id`, migration không
cộng hoặc tách lại bất kỳ movement lịch sử nào.

## 7. Kiểm thử

Các trường hợp được bổ sung:

- cùng `drug_id`, lô kê đơn có số lượng 5 và lô tự mua có số lượng 7;
- view trả về hai dòng độc lập thay vì tổng 12;
- outbox SQLite chứa `source_type`;
- từ chối `prescription` không có `prescription_item_id`;
- từ chối `self_purchased` có `prescription_item_id`;
- luồng intake hiện có vẫn trừ đúng lô được chỉ định và vẫn idempotent.

Kết quả thực tế ngày 2026-09-16:

```text
12 tests passed
- 6 PostgreSQL contract tests
- 6 SQLite schema/sync/migration tests
```

Migration PostgreSQL cũng đã được kiểm tra theo chu trình
`system_0002 -> system_0001 -> system_0002`; schema trở lại đúng
`system_0002 (head)` và test phân tách nguồn tiếp tục pass. `git diff --check`
không phát hiện lỗi whitespace.

## 8. Phần việc ngoài database

Database đã cung cấp contract và chặn dữ liệu sai. Backend/UI cần sử dụng contract
này khi nhóm triển khai màn hình hai phần:

- DTO/API nhận và trả `source_type`;
- truy vấn/grouping không gộp theo `drug_id` đơn thuần;
- form “Thêm từ đơn thuốc” gửi `prescription` cùng `prescription_item_id`;
- form “Thuốc tự mua” gửi `self_purchased` và `prescription_item_id = null`;
- màn hình intake lọc đúng lô theo nguồn và dòng đơn.
