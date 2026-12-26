# Dựng lại sơ đồ

Sơ đồ hoạt động và tuần tự lấy từ `../03_hoat_dong.puml`, `../04_tuan_tu.puml`; các sơ đồ còn lại đặt toạ độ trong `uc_layout.py`, `other_layout.py`. ERD Chen (`../05_du_lieu.puml`) dựng bằng PlantUML.

Chuẩn bị (một lần):

1. Chép `extension/` vào `%APPDATA%\StarUML\extensions\user\signbridge-diagrams\`.
2. Trong StarUML tạo dự án mới từ mẫu UMLMinimal, lưu thành `base.mdj` trong thư mục này.

Dựng (chạy trong thư mục này, mất hơn 10 phút):

```powershell
python gen_spec.py .. spec.json "$((Resolve-Path ..).Path)\MediTwin.mdj"
```

```powershell
powershell -ExecutionPolicy Bypass -File run.ps1 -Spec "$PWD\spec.json" -Mdj "$((Resolve-Path ..).Path)\MediTwin.mdj" -ImgDir "$PWD\img"
```

```powershell
python nen_trang.py img ..\..\hinh\brd
```

`route.py` (được `run.ps1` gọi) đi lại đường nối để né ô, nhãn và đường khác, rồi in chỗ còn chồng. Sau khi sửa tay trong StarUML, kiểm tra bằng:

```powershell
python -X utf8 route.py ..\MediTwin.mdj --check
```
