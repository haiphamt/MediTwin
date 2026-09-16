# MediTwin Database Documentation

Tài liệu này là điểm vào kỹ thuật cho hệ thống dữ liệu MediTwin v0.1. Nó mô tả
kiến trúc ba cơ sở dữ liệu, ranh giới sở hữu dữ liệu, schema thực thi, trigger,
đồng bộ offline, ETL thuốc, vận hành và kiểm thử.

> **Nguồn thực thi:** các migration trong `database/migrations/`, SQL nền trong
> `database/sql/` và migration SQLite trong `database/sqlite/migrations/`.
> Các SQL trong `docs/` của dự án là tài liệu thiết kế lịch sử, không chạy trực
> tiếp trong môi trường mới.

## 1. Phạm vi và nguyên tắc

MediTwin tách dữ liệu thành ba physical store:

| Store | Công nghệ | Quyền sở hữu dữ liệu | Vai trò |
| --- | --- | --- | --- |
| System DB | PostgreSQL 16 | Server | Tài khoản, hồ sơ sức khỏe, đơn thuốc, lịch uống, tồn kho, chia sẻ, sync và audit |
| Drug DB | PostgreSQL 16 + `pgvector` | Server/ETL | Danh mục thuốc có phiên bản, bằng chứng, tìm kiếm và release |
| Local DB | SQLite 3 | Thiết bị | Cache offline, hàng đợi mutation và cursor đồng bộ |

Các nguyên tắc bắt buộc:

- Không tạo foreign key hoặc `JOIN` trực tiếp giữa System DB và Drug DB.
- Dữ liệu thuốc trong System DB chỉ giữ logical ID, release ID và snapshot tên/hàm lượng tại thời điểm người dùng ghi nhận.
- Mọi record đồng bộ dùng UUID, `row_version`, `updated_at` và `deleted_at`.
- Intake và stock movement là append-only; sửa sai bằng event bù, không sửa lịch sử.
- Tồn kho kê đơn và tự mua tách ở cấp `stock_lot`; không cộng chỉ theo `drug_id`.
- Trigger bảo đảm invariant kỹ thuật, audit và change feed. Reminder, hết hạn lời mời và phân loại missed dose do worker xử lý.
- Clinical claim chỉ được publish khi có evidence span truy xuất được về tài liệu nguồn.

## 2. Luồng dữ liệu tổng thể

```text
DAV/Kthy/nguồn đã duyệt
          │
          ▼
ingest.sources → ingest.batches → ingest.raw_records
                                      │
                         quarantine hoặc drug_core
                                      │
                 evidence → clinical → search → release

Mobile SQLite ──push mutations──► System PostgreSQL
Mobile SQLite ◄─pull server_seq── System PostgreSQL

System API ──batched logical lookup──► Drug API
```

Một batch ingest thành công không đồng nghĩa với một release công khai. Release
phải được review riêng, bao gồm provenance, license và evidence coverage.

## 3. System DB (PostgreSQL)

### 3.1. Các schema

| Schema | Nội dung chính |
| --- | --- |
| `identity` | `users`, `devices`, refresh-token hash |
| `sharing` | family, thành viên, lời mời, caregiver grant và profile share |
| `health` | profile, allergy, bệnh nền, medical document, OCR và AI consent |
| `medication` | prescription, item, schedule, dose occurrence và intake event |
| `inventory` | cabinet, stock lot và stock movement |
| `notification` | transactional notification outbox |
| `sync` | idempotent client mutation, monotonic change feed và conflict |
| `audit` | immutable row-level audit trail |

### 3.2. Invariant và trigger

- `maintenance.touch_row()` cập nhật `updated_at` và tăng `row_version`.
- `audit.capture_row()` ghi audit event sau khi thay đổi record.
- `sync.capture_change()` tạo change feed cho client pull.
- Intake và stock movement bị khóa update/delete bằng trigger immutable.
- `inventory.stock_lots.source_type` nhận `prescription` hoặc `self_purchased`.
  Nguồn kê đơn bắt buộc có `prescription_item_id`; nguồn tự mua bắt buộc không có.
- `inventory.current_stock` trả số lượng theo từng `stock_lot_id` kèm nguồn và
  dòng đơn, vì vậy cùng một `drug_id` vẫn giữ hai lượng tồn độc lập.
- `medication.record_intake(...)` là entry point duy nhất cho thao tác đã uống,
  bỏ qua hoặc uống trễ. Hàm kiểm tra actor/device, idempotency, time window,
  occurrence và trừ kho trong cùng transaction.
- RLS sử dụng transaction context `app.user_id`, `app.device_id` và
  `app.request_id` làm lớp phòng vệ bổ sung.

### 3.3. Transaction context

API phải đặt context trước khi thao tác dữ liệu:

```sql
SET LOCAL app.user_id = '00000000-0000-0000-0000-000000000000';
SET LOCAL app.device_id = '00000000-0000-0000-0000-000000000000';
SET LOCAL app.request_id = 'request-or-trace-id';
```

API login, worker, ETL, publisher và migration dùng các role riêng; app không
được dùng role sở hữu schema.

## 4. Drug DB (PostgreSQL + pgvector)

### 4.1. Vòng đời dữ liệu

| Schema | Trách nhiệm |
| --- | --- |
| `ingest` | source registry, batch, raw payload, checksum và quarantine |
| `drug_core` | ingredient, product, product version (SCD2), relation và alias |
| `evidence` | document, document version và exact span |
| `clinical` | claim và liên kết claim-evidence |
| `search` | RAG chunks, full-text/trigram index và embedding |
| `release` | release metadata và immutable membership |

### 4.2. Provenance và SCD Type 2

Mỗi raw row giữ source, external ID, batch, payload và SHA-256. Product identity
ổn định; khi nội dung thay đổi, hệ thống tạo `product_version` mới với khoảng
hiệu lực không chồng lấn. Bản ghi cũ không bị ghi đè để có thể tái hiện thông tin
đã dùng khi kê đơn.

### 4.3. Evidence gate

Claim chỉ được promote khi liên kết tới `evidence.document_versions` và
`evidence.spans` (tài liệu, trang và đoạn trích chính xác). Constraint trigger
`clinical.assert_claim_has_evidence()` chặn claim thiếu evidence trước commit.
Các dòng clinical không có evidence hoặc có dấu hiệu fixture bị quarantine,
không được đưa vào release.

### 4.4. Chuẩn hóa và tìm kiếm

- `unaccent`, `pg_trgm`, `btree_gist` và `vector` được bật trong migration.
- Trigger chuẩn hóa ingredient, product, alias, claim và RAG chunk.
- `search.find_products(query, limit)` cung cấp fuzzy search trên tên tiếng Việt,
  alias và nội dung chuẩn hóa.
- RAG chunk lưu document version, content hash, model embedding, vector và
  optional exact span.
- Release và release items immutable sau publish.

## 5. Local DB (SQLite)

SQLite chỉ chứa phần cần cho medication workflow offline:

- `profiles`, `prescriptions`, `prescription_items`, `schedule_rules`,
  `schedule_times`, `dose_occurrences`.
- `intake_events`, `cabinets`, `stock_lots`, `stock_movements`.
- `drug_cache` cho dữ liệu tra cứu thuốc đã được cấp phép cache.
- `mutation_queue`, `sync_cursor`, `sync_conflicts` và `sync_runtime`.
- `medical_documents`, `ocr_jobs`, `ocr_candidates`, `upload_queue`.

Các migration được áp dụng theo thứ tự filename:

1. `001_initial.sql` tạo bảng lõi.
2. `002_core_outbox.sql` tạo outbox trigger cho mutable records.
3. `003_event_invariants.sql` khóa append-only event và chặn hard delete.
4. `004_ocr_projection.sql` tạo projection OCR và trigger outbox tương ứng.
5. `005_stock_source.sql` tách thuốc kê đơn/tự mua, thêm invariant và đồng bộ nguồn.

Khi apply remote pull, client phải tắt outbox trong cùng transaction:

```sql
UPDATE sync_runtime SET suppress_outbox = 1 WHERE singleton_id = 1;
-- apply remote rows, giữ nguyên server row_version
UPDATE sync_runtime SET suppress_outbox = 0 WHERE singleton_id = 1;
```

Refresh token không được lưu trong SQLite; ứng dụng dùng Android Keystore hoặc
iOS Keychain.

## 6. Hợp đồng đồng bộ

### 6.1. Push

Client gửi mutation với `(device_id, mutation_id)` để bảo đảm idempotency:

```json
{
  "device_id": "uuid",
  "mutations": [
    {
      "mutation_id": "uuid",
      "entity_type": "medication.schedule_rules",
      "entity_id": "uuid",
      "operation": "update",
      "base_version": 4,
      "payload": {},
      "occurred_at": "RFC3339"
    }
  ]
}
```

Mutable entity dùng optimistic concurrency. Nếu `base_version` không còn khớp,
server tạo `sync.conflicts`; không tự ghi đè dữ liệu y tế. Intake và stock dùng
append-only idempotency thay cho field merge.

### 6.2. Pull

Cursor là `sync.change_feed.server_seq`, không phải timestamp. Client chỉ tăng
cursor sau khi apply toàn bộ rows thành công và trong phạm vi RLS/profile access.

## 7. ETL và adapter từ kho Drug DB của Kthy

Adapter nằm trong repository `medi-drug-database`, tài liệu chi tiết tại
[`MEDITWIN_V01_ADAPTER.md`](https://github.com/NgKthy/medi-drug-database/blob/main/docs/integration/MEDITWIN_V01_ADAPTER.md).

Ranh giới an toàn:

- Đọc source trong read-only transaction; ghi target bằng ETL credential.
- Chỉ promote product, ingredient, strength và alias có provenance/checksum.
- Clinical text đi vào ingest và bị quarantine `MISSING_EVIDENCE` cho tới khi có
  document version + exact span.
- Fixture-looking rows bị quarantine `SYNTHETIC_PATTERN`.
- Manifest phải có source URL, license đã review, snapshot time, SHA-256 và người
  duyệt. `approved_for_release` mặc định là `false`.
- Import có dry-run; chỉ chạy ghi thật khi có `--execute`. Chạy lặp lại phải
  idempotent và không tạo version trùng.

## 8. Nguồn dữ liệu và cấp phép

| Nguồn | Cách dùng | Ghi chú |
| --- | --- | --- |
| DAV/MOH Việt Nam | Regulatory product catalogue và tài liệu đính kèm | Nguồn pháp lý chính; phải giữ snapshot/checksum |
| DrugBank | Bổ trợ mã và tương tác khi có thỏa thuận | Không mặc nhiên được phân phối lại dữ liệu thương mại |
| DailyMed | Tham chiếu cảnh báo, bảo quản và clinical text | Gắn evidence về tài liệu gốc |
| WHO ATC | Terminology/cross-check | Không dùng như nguồn INN độc quyền |
| RxNorm | Chuẩn hóa danh pháp/RxCUI | Public domain của NLM |

Đường dẫn raw mặc định của pipeline DAV là `raw_data/json_api/` và
`raw_data/attachments/`. Mỗi snapshot, payload và tài liệu phải có SHA-256.

## 9. Khởi động, migration và kiểm thử

Từ thư mục `database/`:

```powershell
Copy-Item .env.example .env
docker compose up -d system-db drug-db
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
.\.venv\Scripts\python manage.py upgrade all
.\.venv\Scripts\python manage.py seed all
.\.venv\Scripts\python -m unittest discover -s tests -v
```

Kiểm tra PostgreSQL integration:

```powershell
$env:RUN_POSTGRES_TESTS = "1"
.\.venv\Scripts\python -m unittest discover -s tests -v
```

Lệnh hữu ích:

```powershell
python manage.py current all
python manage.py downgrade system
python manage.py downgrade drug
```

## 10. Backup, restore và giám sát

- Backup System DB và Drug DB ở custom format, kèm SHA-256.
- Restore vào database drill mới, không restore đè production.
- Sau restore chạy migration version check, contract tests, row-count reconciliation,
  sample search và sample intake transaction.
- Theo dõi notification failures, unresolved sync conflicts, failed ingest batch,
  claim thiếu evidence, connection saturation, lock wait, backup freshness và
  autovacuum.
- Khi migration hoặc release lỗi: dừng rollout, giữ nguyên raw/audit/event, lập
  release sửa mới hoặc event bù; không xóa lịch sử bằng thao tác thủ công.

Runbook đầy đủ: [`OPERATIONS.md`](OPERATIONS.md).

## 11. Trạng thái v0.1

- Hai PostgreSQL database và SQLite migration đã có executable foundation.
- System DB có audit, RLS context, sync feed, idempotent intake và inventory invariant.
- Drug DB có provenance, SCD2, evidence gate, trigram/full-text/vector search và
  immutable release boundary.
- Adapter Kthy đã có preflight, dry-run, checksum gate và import idempotent.
- Tủ thuốc đã tách nguồn `prescription`/`self_purchased` ở PostgreSQL và SQLite.
- MediTwin PR #1 và Kthy PR #8 đã được merge vào `main`.

Các phạm vi chưa thuộc migration v0.1 gồm vaccination, laboratory history, forum
đầy đủ, doctor verification và full chat storage; thêm ở migration riêng sau khi
luồng medication/offline chạy end-to-end.

## 12. Tài liệu liên quan

- [Database README](README.md)
- [Architecture](ARCHITECTURE.md)
- [Operations runbook](OPERATIONS.md)
- [MediTwin project documentation index](../docs/00-tai-lieu-chuan-du-an.md)
- [Kthy adapter contract](https://github.com/NgKthy/medi-drug-database/blob/main/docs/integration/MEDITWIN_V01_ADAPTER.md)
