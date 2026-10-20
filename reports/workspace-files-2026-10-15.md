# Kiểm tra file trùng, file tạm và file chưa dùng — 15/10/2026

## Kết luận

Có cả file trùng và file có dấu hiệu chưa được dùng. Nguồn làm việc hiện tại là `latest/`; thư mục cha chứa một cây mã cũ hơn. Không thể xóa cây mã ngoài chỉ vì tên file giống nhau: có **120 đường dẫn đã khác nội dung**.

Đã so SHA-256 trên **1.592 file thuộc tập mã nguồn/tài liệu/cấu hình công khai và log**, bỏ qua nội dung SDK/Git/venv/build cache, secret/.env và database. Tập so hash là snapshot trước khi tạo các báo cáo kiểm tra này. Không so khớp gần đúng, không kết luận hai DOCX có cùng nội dung chỉ từ tên.

| Hạng mục | Kết quả |
|---|---|
| Cùng đường dẫn giữa cây ngoài và latest, giống byte | 651 file |
| Cùng đường dẫn nhưng khác nội dung | 120 file |
| Chỉ có ở cây ngoài trong tập quét | 12 file; có tài liệu gốc và metadata máy |
| Nhóm trùng SHA-256 trên toàn tập | 547 nhóm, 767 bản dư theo lý thuyết, 5,54 MiB |
| Trùng trong latest riêng | 81 nhóm, 112 bản dư theo lý thuyết, 0,87 MiB |
| Dart không reachable từ main/test qua import/export/part | Patient 15; doctor 60; admin web 10 |
| Import nội bộ trỏ tới file không tồn tại | Admin web 6 import tại 5 file |
| File rỗng thuộc tập hash | Hai log worker và backend/tests/__init__.py |
| File backup .bak/.old/.orig/.rej/.tmp | Không thấy ứng viên rõ ràng ngoài SDK/dependency/cache |
| Dọn trong đợt này | 8 log lỗi Kotlin cũ, 520 byte; không xóa mã nguồn |

**Bản dư theo hash không đồng nghĩa có thể xóa.** Các file cùng nội dung vẫn có thể bắt buộc tồn tại ở những đường dẫn build khác nhau. Số nhóm trùng chồng lấn số file cùng đường dẫn; không cộng hai số liệu thành số file cần xóa.

## Những nhóm trùng cần phân biệt

1. **Hai cây mã root/latest:** ưu tiên dồn hoạt động phát triển vào latest sau khi chủ sở hữu đối chiếu các khác biệt và file chỉ có ở cây ngoài. Không tự xóa bản ngoài trong môi trường chung.
2. **Năm migration SQLite:** database/sqlite/migrations và MediTwinUI/assets/migrations giống nhau có chủ đích. LocalDatabase nạp bản assets trên app; bản database là nguồn schema. Giữ cả hai, có thể thêm bước đồng bộ/kiểm tra hash trong CI.
3. **Bốn font Manrope:** các file Regular/Medium/SemiBold/Bold giống byte (165.420 byte/file). Đây là **variable font có trục wght 200–800**, không phải bằng chứng tải nhầm bốn font. Pubspec hiện tham chiếu cả bốn. Có thể tối ưu thành một asset dùng chung sau khi sửa khai báo và kiểm tra hiển thị; hiện giữ nguyên.
4. **Icon/runner/manifest iOS/Android/macOS/Windows/Web:** phần lớn 81 nhóm trùng trong checkout là boilerplate/assets cần cho từng target. Không xóa vì trùng byte.
5. **Hai Alembic env.py:** giống byte nhưng phục vụ System DB và Drug DB độc lập, được config gọi theo vị trí. Giữ nguyên.

## File có dấu hiệu không dùng

Đồ thị được dựng riêng cho mỗi Flutter project từ lib/main.dart, lib/main_*.dart và import từ test/integration_test. Bỏ qua comment khi đọc import. Không có tham chiếu qua đồ thị **chỉ là ứng viên**, chưa đủ quyết định xóa: có file chuẩn bị cho tích hợp, dùng bởi script ngoài, hoặc bị đứt import. Không chứng minh mọi Python entrypoint/dynamic import đã được bao phủ.

Các nhóm đáng rà soát: patient có widget cũ và utility; doctor có services/DAO/shared models cùng usecase/remote datasource chưa nối; admin web có controller/model/repository song song với nhánh provider đang dùng. File mock vẫn đang được provider hoặc test chọn thì phải giữ.

`backend/tests/run_tests.py` là runner unittest cũ gọi REST prototype, đã lệch với API mặc định. Không nằm trong pattern pytest test_*.py; nên ngừng dùng/retire sau khi cập nhật hướng dẫn gọi nó. Không coi các router legacy là file rác vì suite prototype còn import.

### MediTwinUI: 15 ứng viên

- `MediTwinUI/lib/features/medicine/presentation/widgets/add_stock_bottom_sheet.dart`
- `MediTwinUI/lib/features/medicine/presentation/widgets/medicine_type_section.dart`
- `MediTwinUI/lib/features/home/presentation/widgets/profile_bottom_sheet.dart`
- `MediTwinUI/lib/features/home/presentation/widgets/reminder_card.dart`
- `MediTwinUI/lib/features/home/presentation/widgets/statistic_card.dart`
- `MediTwinUI/lib/features/health_profile/presentation/widgets/health_module_card.dart`
- `MediTwinUI/lib/features/family/presentation/widgets/family_card.dart`
- `MediTwinUI/lib/core/network/change_log_model.dart`
- `MediTwinUI/lib/core/shared_widgets/app_action_chip.dart`
- `MediTwinUI/lib/core/shared_widgets/app_choice_chip.dart`
- `MediTwinUI/lib/core/shared_widgets/app_icon.dart`
- `MediTwinUI/lib/core/shared_widgets/app_picker_field.dart`
- `MediTwinUI/lib/core/shared_widgets/offline_banner.dart`
- `MediTwinUI/lib/core/shared_widgets/responsive_layout.dart`
- `MediTwinUI/lib/core/utils/responsive_util.dart`

### AdminDoctorUI: 60 ứng viên

- `AdminDoctorUI/lib/shared/enums/consent_status.dart`
- `AdminDoctorUI/lib/shared/enums/notification_type.dart`
- `AdminDoctorUI/lib/shared/models/chat_message.dart`
- `AdminDoctorUI/lib/shared/models/doctor.dart`
- `AdminDoctorUI/lib/shared/models/family_member.dart`
- `AdminDoctorUI/lib/shared/models/forum_post.dart`
- `AdminDoctorUI/lib/shared/models/forum_reply.dart`
- `AdminDoctorUI/lib/shared/models/lab_result.dart`
- `AdminDoctorUI/lib/shared/models/medication.dart`
- `AdminDoctorUI/lib/shared/models/notification.dart`
- `AdminDoctorUI/lib/shared/models/patient.dart`
- `AdminDoctorUI/lib/shared/models/prescription.dart`
- `AdminDoctorUI/lib/shared/models/user.dart`
- `AdminDoctorUI/lib/shared/models/vaccination.dart`
- `AdminDoctorUI/lib/services/ai/ai_service.dart`
- `AdminDoctorUI/lib/services/api/api_service.dart`
- `AdminDoctorUI/lib/services/api/endpoints.dart`
- `AdminDoctorUI/lib/services/auth/auth_service.dart`
- `AdminDoctorUI/lib/services/database/app_database.dart`
- `AdminDoctorUI/lib/services/notification/notification_service.dart`
- `AdminDoctorUI/lib/services/sync/conflict_resolver.dart`
- `AdminDoctorUI/lib/services/sync/sync_service.dart`
- `AdminDoctorUI/lib/services/database/dao/doctor_dao.dart`
- `AdminDoctorUI/lib/services/database/dao/patient_dao.dart`
- `AdminDoctorUI/lib/services/database/dao/user_dao.dart`
- `AdminDoctorUI/lib/features/verification/domain/usecases/check_verification_status_usecase.dart`
- `AdminDoctorUI/lib/features/verification/domain/usecases/upload_certificate_usecase.dart`
- `AdminDoctorUI/lib/features/verification/data/datasources/verification_remote_datasource.dart`
- `AdminDoctorUI/lib/features/profile/presentation/widgets/profile_header.dart`
- `AdminDoctorUI/lib/features/notification/presentation/widgets/notification_item.dart`
- `AdminDoctorUI/lib/features/home/presentation/widgets/quick_action_button.dart`
- `AdminDoctorUI/lib/features/doctor_patients/domain/usecases/get_doctor_patients_usecase.dart`
- `AdminDoctorUI/lib/features/doctor_patients/domain/usecases/get_doctor_patient_detail_usecase.dart`
- `AdminDoctorUI/lib/features/auth/domain/usecases/check_auth_usecase.dart`
- `AdminDoctorUI/lib/features/auth/domain/usecases/login_usecase.dart`
- `AdminDoctorUI/lib/features/auth/domain/usecases/logout_usecase.dart`
- `AdminDoctorUI/lib/features/auth/data/datasources/auth_local_datasource.dart`
- `AdminDoctorUI/lib/features/auth/data/datasources/auth_remote_datasource.dart`
- `AdminDoctorUI/lib/features/auth/data/models/login_request_model.dart`
- `AdminDoctorUI/lib/features/admin_user/presentation/widgets/admin_user_filter.dart`
- `AdminDoctorUI/lib/features/admin_user/presentation/widgets/admin_user_table.dart`
- `AdminDoctorUI/lib/features/admin_forum/presentation/widgets/admin_forum_post_card.dart`
- `AdminDoctorUI/lib/features/admin_forum/presentation/widgets/admin_forum_stats.dart`
- `AdminDoctorUI/lib/features/admin_doctor/presentation/widgets/admin_doctor_filter.dart`
- `AdminDoctorUI/lib/features/admin_doctor/presentation/widgets/admin_doctor_table.dart`
- `AdminDoctorUI/lib/features/admin_dashboard/presentation/widgets/admin_chart_widget.dart`
- `AdminDoctorUI/lib/features/admin_dashboard/presentation/widgets/admin_kpi_card.dart`
- `AdminDoctorUI/lib/core/constants/api_endpoints.dart`
- `AdminDoctorUI/lib/core/constants/storage_keys.dart`
- `AdminDoctorUI/lib/core/errors/exceptions.dart`
- `AdminDoctorUI/lib/core/errors/failures.dart`
- `AdminDoctorUI/lib/core/network/dio_client.dart`
- `AdminDoctorUI/lib/core/network/network_info.dart`
- `AdminDoctorUI/lib/core/storage/local_storage.dart`
- `AdminDoctorUI/lib/core/storage/secure_storage.dart`
- `AdminDoctorUI/lib/core/utils/date_utils.dart`
- `AdminDoctorUI/lib/core/utils/permission_utils.dart`
- `AdminDoctorUI/lib/core/utils/validation_utils.dart`
- `AdminDoctorUI/lib/core/widgets/app_header_capsule.dart`
- `AdminDoctorUI/lib/core/widgets/app_input.dart`

### AdminDoctorUI/admin_web: 10 ứng viên

- `AdminDoctorUI/admin_web/lib/features/user_management/application/user_management_controller.dart`
- `AdminDoctorUI/admin_web/lib/features/user_management/data/models/admin_user_model.dart`
- `AdminDoctorUI/admin_web/lib/features/user_management/data/repositories/user_management_repository.dart`
- `AdminDoctorUI/admin_web/lib/features/forum_moderation/application/forum_moderation_controller.dart`
- `AdminDoctorUI/admin_web/lib/features/forum_moderation/data/models/reported_post_model.dart`
- `AdminDoctorUI/admin_web/lib/features/forum_moderation/data/repositories/forum_moderation_repository.dart`
- `AdminDoctorUI/admin_web/lib/features/dashboard/application/admin_dashboard_controller.dart`
- `AdminDoctorUI/admin_web/lib/features/dashboard/data/models/admin_dashboard_model.dart`
- `AdminDoctorUI/admin_web/lib/features/dashboard/data/repositories/admin_dashboard_repository.dart`
- `AdminDoctorUI/admin_web/lib/core/constants/app_constants.dart`

## Sáu import sai đường dẫn cần xử lý trước khi xóa file

Các import sau đang resolve ra admin_web/core thay vì admin_web/lib/core. Vì vậy app_constants.dart trong lib/core vẫn được tham chiếu theo ý định; không được xóa nó dựa trên kết quả unreachable.

| File gọi | Import hiện tại | Đường dẫn nên đối chiếu |
|---|---|---|
| `AdminDoctorUI/admin_web/lib/features/user_management/data/admin_user_repository.dart` | `../../../../core/constants/app_constants.dart` | `../../../core/constants/app_constants.dart` |
| `AdminDoctorUI/admin_web/lib/features/settings/data/admin_settings_repository.dart` | `../../../../core/constants/app_constants.dart` | `../../../core/constants/app_constants.dart` |
| `AdminDoctorUI/admin_web/lib/features/doctor_verification/data/admin_doctor_repository.dart` | `../../../../core/constants/app_constants.dart` | `../../../core/constants/app_constants.dart` |
| `AdminDoctorUI/admin_web/lib/features/dashboard/data/admin_dashboard_repository.dart` | `../../../../core/constants/app_constants.dart` | `../../../core/constants/app_constants.dart` |
| `AdminDoctorUI/admin_web/lib/features/dashboard/presentation/widgets/kpi_card.dart` | `../../../../../core/theme/app_colors.dart` | `../../../../core/theme/app_colors.dart` |
| `AdminDoctorUI/admin_web/lib/features/dashboard/presentation/widgets/kpi_card.dart` | `../../../../../core/theme/app_spacing.dart` | `../../../../core/theme/app_spacing.dart` |

Đây là kiểm chứng trực tiếp sự tồn tại của đường dẫn. Báo cáo analyze pass trong bản sao tạm ở đợt trước **không đủ để kết luận admin web không có lỗi import**. Cần sửa/kiểm tra compile với lockfile và SDK thống nhất; đợt kiểm tra file này chưa thay đổi source để sửa import.

## File chỉ có ở cây ngoài

Các file dưới đây không có đường dẫn tương ứng trong latest ở thời điểm quét. Có tài liệu gốc phải giữ, không phải tất cả đều là rác.

- `.flutter-plugins-dependencies`
- `AISC26.docx`
- `AISC26_Mau_Thuyet_Minh_Du_An.docx`
- `Kien_truc_he_thong.pdf`
- `MediTwin_ThietKe_CSDL_TiengViet.docx`
- `AdminDoctorUI/.flutter-plugins-dependencies`
- `AdminDoctorUI/android/local.properties`
- `AdminDoctorUI/ios/Runner/GeneratedPluginRegistrant.h`
- `AdminDoctorUI/ios/Runner/GeneratedPluginRegistrant.m`
- `docs/MediTwin_mo_ta_du_an.md`
- `MediTwinUI/meditwin.iml`
- `MediTwinUI/android/meditwin_android.iml`

## File tạm/cache và dung lượng

| Nhóm | Dung lượng snapshot | Xử lý |
|---|---:|---|
| .tools/Flutter SDK | 1.36 GiB | Giữ, SDK đang dùng |
| Python venv | 127.18 MiB | Giữ, runtime/dependency |
| Build/.dart_tool/.gradle/ephemeral | 106.64 MiB | Có thể tái tạo; giữ cache nóng cho môi trường chung |
| 6 log API/emulator/worker ở latest | 17.564 byte | Giữ; chưa xác nhận được tiến trình đang sử dụng |
| 8 Kotlin errors log cũ | 520 byte | Đã xóa; là log bị Git ignore trong hai thư mục errors |
| backend/cabinet.db ở cây ngoài | 0 byte | Dữ liệu/local artifact, không tự xóa DB chỉ theo kích thước |
| latest/database/.local/meditwin.db | 266.240 byte | DB local, giữ |
| backend/tests/__init__.py | 0 byte | Package marker hợp lệ, giữ |

Không thấy cache Python/pytest cần dọn thêm ở thời điểm snapshot, sau đợt dọn 140,82 MiB trước đó. Không xóa .env, secrets, .git, DB, SDK, lockfiles, ảnh nghiệm thu hoặc các thay đổi chưa commit. Get-CimInstance bị hạn chế quyền truy cập nên không giả định log runtime đã ngừng được dùng.

## Bằng chứng và phạm vi

- [Danh mục hash/so sánh root/latest đầy đủ](workspace-files-2026-10-15.json). Tên đường dẫn và hash, không ghi nội dung secret.
- [Danh mục import và ứng viên Dart](workspace-imports-2026-10-15.json).
- Giữ ba file báo cáo này làm kết quả kiểm tra có chủ đích; không có bản sao source tạm để lại.
- Chưa di chuyển/xóa các ứng viên unused hay cây mã ngoài; cần đối chiếu chủ sở hữu, import và build trước khi retire.
