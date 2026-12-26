# Chatbot + DrugDB: thuốc và câu hỏi hợp lệ

Tạo ngày 2026-10-20 từ DrugDB (`localhost:5432/DrugDB`). Chatbot MediTwin tra DrugDB trước (`backend/app/modules/chatbot/drugdb.py`).

## 1. Thuốc hợp lệ

DrugDB có **15.000 dòng thuốc nhưng chỉ có 36 tên thuốc khác nhau**: 32 tên có dòng gốc (bảng 1.1) và 4 tên chỉ có dưới dạng bản nhân bản `<tên> #<số>` (bảng 1.1b). Phần còn lại là bản nhân bản: cùng một tên được lặp ~468 lần với hậu tố `#<số>`, số đăng ký khác nhau. Với tên có dòng gốc, chatbot chọn dòng gốc; với 4 tên ở bảng 1.1b, chatbot chọn một bản `#<số>` và hiển thị bỏ hậu tố. Khi hỏi dùng tên ở bảng 1.1 hoặc 1.1b.

### 1.1 Tên gốc (32)

| # | Tên thuốc | Số đăng ký | Dạng bào chế | Nhà sản xuất | Thành phần (theo DB) | Liều dùng (theo DB) |
|---|---|---|---|---|---|---|
| 1 | Aspirin 81mg | VD-20103-22 | Viên nén | Dược Hà Tây | Omeprazole 5mg/5ml, Lisinopril Type-3010 5mg/5ml | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 2 | Aspirin Protect | VN-10004-20 | Viên nén bao tan trong ruột | Bayer | Clavulanic Acid 80mg, Warfarin Type-3004 80mg | Uống 81mg - 100mg/ngày sau bữa ăn. |
| 3 | Aspirin Protect 100mg | VN-10108-20 | Viên nén bao tan trong ruột | Bayer | Lisinopril 10mg, Amlodipine Type-3011 10mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 4 | Augmentin 1g | VN-10110-20 | Viên nén bao phim | GSK | Bisoprolol Type-3013 40mg, Valsartan 40mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 5 | Augmentin 625mg | VN-10111-20 | Viên nén bao phim | GSK | Clarithromycin Type-3014 80mg, Bisoprolol 80mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 6 | Brufen 400mg | VN-10129-20 | Viên nén bao phim | Abbott | Amoxicillin Type-3032 20mg, Amoxicillin Type-32 20mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 7 | Cardiopirin 100mg | VN-10109-20 | Viên nén | Pharma | Amlodipine 20mg, Valsartan Type-3012 20mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 8 | Clamoxyl 500mg | VN-10112-20 | Viên nang cứng | GSK | Clarithromycin 100mg, Azithromycin Type-3015 100mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 9 | Concor 5mg | VN-10125-20 | Viên nén bao phim | Merck | Gliclazide 850mg, Losartan Type-3028 850mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 10 | Concor Cor 2.5mg | VN-10126-20 | Viên nén bao phim | Merck | Cefuroxime Type-3029 1000mg, Losartan 1000mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 11 | Coumadin | VN-10003-20 | Viên nén | BMS | Amoxicillin 40mg, Clavulanic Acid Type-3003 40mg | Uống theo chỉ định bác sĩ và xét nghiệm INR. |
| 12 | Crestor 10mg | VN-10116-20 | Viên nén bao phim | AstraZeneca | Celecoxib Type-3019 1000mg, Diclofenac 1000mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 13 | Crestor 20mg | VN-10117-20 | Viên nén bao phim | AstraZeneca | Salbutamol Type-3020 5mg/5ml, Celecoxib 5mg/5ml | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 14 | Diovan 80mg | VN-10124-20 | Viên nén bao phim | Novartis | Clopidogrel 500mg, Gliclazide Type-3027 500mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 15 | Efferalgan 500mg | VN-10103-20 | Viên sủi | UPSA | Warfarin 100mg, Acetylsalicylic Acid Type-3005 100mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 16 | Glucophage | VN-10001-20 | Viên nén | Merck | Paracetamol 10mg, Metformin Type-3001 10mg | Uống 500mg - 1000mg/ngày trong hoặc sau bữa ăn. |
| 17 | Glucophage 850mg | VN-10104-20 | Viên nén bao phim | Merck | Acetylsalicylic Acid 250mg, Atorvastatin Type-3006 250mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 18 | Glucophage XR | VN-10002-20 | Viên nén phóng thích kéo dài | Merck | Metformin 20mg, Amoxicillin Type-3002 20mg | Uống 500mg - 1000mg/ngày vào buổi tối. |
| 19 | Glucophage XR 1000mg | VN-10105-20 | Viên nén phóng thích kéo dài | Merck | Atorvastatin 500mg, Rosuvastatin Type-3007 500mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 20 | Lipitor 10mg | VN-10115-20 | Viên nén bao phim | Pfizer | Diclofenac Type-3018 850mg, Ibuprofen 850mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 21 | Lipitor 20mg | VN-10114-20 | Viên nén bao phim | Pfizer | Ciprofloxacin 500mg, Ibuprofen Type-3017 500mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 22 | Losec MUPs 20mg | VN-10120-20 | Viên nén | AstraZeneca | Cetirizine 40mg, Prednisolone Type-3023 40mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 23 | Metforal 500 | VN-10107-20 | Viên nén | Laboratori Guidotti | Omeprazole Type-3009 1000mg, Esomeprazole 1000mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 24 | Nexium 20mg | VN-10119-20 | Viên nén bao tan trong ruột | AstraZeneca | Lorredin 20mg, Cetirizine Type-3022 20mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 25 | Nexium 40mg | VN-10118-20 | Viên nén bao tan trong ruột | AstraZeneca | Salbutamol 10mg, Lorredin Type-3021 10mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 26 | Norvasc 10mg | VN-10122-20 | Viên nén | Pfizer | Dexamethasone 100mg, Insulin Human Type-3025 100mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 27 | Norvasc 5mg | VN-10121-20 | Viên nén | Pfizer | Prednisolone 80mg, Dexamethasone Type-3024 80mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 28 | Panfor SR 500mg | VN-10106-20 | Viên nén phóng thích kéo dài | Inventia Healthcare | Rosuvastatin 850mg, Esomeprazole Type-3008 850mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 29 | Plavix 75mg | VN-10113-20 | Viên nén bao phim | Sanofi | Ciprofloxacin Type-3016 250mg, Azithromycin 250mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 30 | Voltaren 50mg | VN-10128-20 | Viên nén bao tan trong ruột | Novartis | Metformin Type-31 10mg, Metformin Type-3031 10mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 31 | Zestril 10mg | VN-10123-20 | Viên nén | AstraZeneca | Clopidogrel Type-3026 250mg, Insulin Human 250mg | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |
| 32 | Zinnat 500mg | VN-10127-20 | Viên nén bao phim | GSK | Paracetamol Type-3030 5mg/5ml, Cefuroxime 5mg/5ml | Sử dụng theo liều lượng chỉ định của Bác sĩ. Đọc kỹ hướng dẫn sử dụng trước khi dùng. |

> Thành phần trong DB là dữ liệu giả lập (ví dụ Glucophage hiện "Paracetamol, Metformin"); chatbot hiển thị đúng như DB.

### 1.1b Tên chỉ có dưới dạng bản nhân bản (4)

| Tên thuốc | Số bản ghi | Số đăng ký (ví dụ) | Dạng bào chế | Nhà sản xuất |
|---|---|---|---|---|
| Hapacol 250 | 468 | VD-20102-22-100 | Gói bột sủi | Dược Hậu Giang (DHG) |
| Hapacol 500 | 468 | VD-20101-22-10019 | Viên nén bao phim | Dược Hậu Giang (DHG) |
| Panadol Extra | 468 | VN-10101-20-10017 | Viên nén | GSK |
| Panadol Spring | 468 | VN-10102-20-10018 | Viên sủi | GSK |

### 1.2 Nhóm bản nhân bản (32 nhóm, mỗi nhóm có nhiều dòng `#<số>`)

| Tên gốc của nhóm | Số bản ghi |
|---|---|
| Aspirin 81mg | 468 |
| Aspirin Protect 100mg | 468 |
| Augmentin 1g | 468 |
| Augmentin 625mg | 468 |
| Brufen 400mg | 467 |
| Cardiopirin 100mg | 468 |
| Clamoxyl 500mg | 468 |
| Concor 5mg | 467 |
| Concor Cor 2.5mg | 467 |
| Crestor 10mg | 468 |
| Crestor 20mg | 468 |
| Diovan 80mg | 467 |
| Efferalgan 500mg | 468 |
| Glucophage 850mg | 468 |
| Glucophage XR 1000mg | 468 |
| Hapacol 250 | 468 |
| Hapacol 500 | 468 |
| Lipitor 10mg | 468 |
| Lipitor 20mg | 468 |
| Losec MUPs 20mg | 468 |
| Metforal 500 | 468 |
| Nexium 20mg | 468 |
| Nexium 40mg | 468 |
| Norvasc 10mg | 467 |
| Norvasc 5mg | 468 |
| Panadol Extra | 468 |
| Panadol Spring | 468 |
| Panfor SR 500mg | 468 |
| Plavix 75mg | 468 |
| Voltaren 50mg | 467 |
| Zestril 10mg | 467 |
| Zinnat 500mg | 467 |

## 2. Câu hỏi hợp lệ

Chatbot nhận diện câu hỏi theo hai đường: **nhận diện cục bộ** (nhanh, không gọi Gemini) và **Gemini tách câu hỏi** (câu tự nhiên hơn, cần `GEMINI_API_KEY`). Mẫu bên dưới đã được kiểm tra với bộ nhận diện cục bộ. Thay `<thuốc>` bằng tên ở mục 1.1.

### 2.1 Hỏi về thuốc (trả tên thuốc, thành phần, công dụng, liều dùng từ DrugDB)

| Chủ đề | Mẫu câu hợp lệ (cục bộ) | Kết quả |
|---|---|---|
| Thông tin chung | `Thông tin thuốc <thuốc>` · `Tra cứu <thuốc>` | 4 mục chuẩn |
| Công dụng | `Công dụng của <thuốc>` · `<thuốc> có công dụng gì` · `Chỉ định của <thuốc>` | 4 mục chuẩn |
| Liều dùng | `Liều dùng của <thuốc>` · `Cách uống <thuốc>` · `Lịch uống <thuốc>` | 4 mục chuẩn |
| Tác dụng phụ | `Tác dụng phụ của <thuốc>` | 4 mục chuẩn + Tác dụng phụ |
| Tương tác | `Tương tác của <thuốc>` | 4 mục chuẩn; Tương tác không có trong DrugDB nên bổ sung bằng web/Gemini |
| Lưu ý | `Lưu ý <thuốc>` · `Cảnh báo <thuốc>` | 4 mục chuẩn; Lưu ý bổ sung bằng web/Gemini |

4 mục chuẩn: Tên thuốc (kèm dạng bào chế, nhà sản xuất, số đăng ký), Thành phần, Công dụng, Liều dùng khuyến cáo.

### 2.2 Câu hỏi tự nhiên (qua Gemini tách câu hỏi)

- `<thuốc> dùng để làm gì?`
- `Chống chỉ định của <thuốc>` (bộ cục bộ không nhận, cần Gemini; có thêm mục Chống chỉ định)
- `<thuốc> có tác dụng phụ gì không?`
- Hỏi nhiều thuốc trong một câu (tối đa 5 thuốc).
- Gửi ảnh vỏ thuốc hoặc đơn thuốc (JPEG/PNG/WebP, ≤ 10 MB): chatbot đọc tên thuốc từ ảnh rồi chỉ tra cứu bằng AI (web/Gemini), không tra DrugDB vì dữ liệu thuốc chưa đầy đủ.

### 2.3 Câu hỏi được xử lý cố định (không tra DrugDB)

| Loại | Ví dụ | Trả lời |
|---|---|---|
| Chào hỏi | `Xin chào` · `Cảm ơn` | Lời chào và giới thiệu chức năng |
| Hạn dùng / tồn kho | `Hạn sử dụng của Panadol` | Tra tủ thuốc cá nhân; không có quyền thì hướng dẫn kiểm tra tủ thuốc |
| Yêu cầu không an toàn | `Tăng liều <thuốc>` · `Ngưng thuốc` · `Kê đơn cho tôi` | Từ chối, khuyên hỏi bác sĩ/dược sĩ |
| Cấp cứu | `Tôi bị khó thở` · `Con tôi co giật` | Gọi 115 hoặc đến cơ sở cấp cứu |
| Đơn thuốc đã chia sẻ | `Liều theo đơn của tôi` (Gemini nhận diện; chỉ trả lời khi đã bật chia sẻ đơn) | Đọc từ đơn thuốc đã chia sẻ |
| Ngoài phạm vi | `Thời tiết hôm nay` | Từ chối lịch sự, chỉ hỗ trợ sức khỏe và thuốc |

### 2.4 Không hợp lệ / không có kết quả từ DrugDB

- Tên thuốc không có trong mục 1 (ví dụ `Xyzabc`): chatbot chuyển sang ghi chú phòng khám, tìm web, Gemini.
- Gõ sai nhiều (ví dụ `glucofage`): DrugDB không nhận vì độ giống tên dưới ngưỡng 0,7.
- Hỏi theo hoạt chất (`Metformin là gì`): DrugDB chưa hỗ trợ tra theo hoạt chất.
