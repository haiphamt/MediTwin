# 3. Yêu cầu chức năng

Trạng thái: **Đã có** = chạy được từ giao diện tới dữ liệu; **Một phần** = có nhưng thiếu hoặc còn lỗi (xem chương 6); **Thiết kế mục tiêu** = chưa có trong mã nguồn.

## 3.1. Danh sách yêu cầu

| Mã | Tên | Tác nhân | Trạng thái |
|---|---|---|---|
| FR-01 (UC01) | Quản lý tủ thuốc | Bệnh nhân | Đã có |
| FR-02 (UC02) | Thêm thuốc vào tủ | Bệnh nhân | Đã có |
| FR-03 (UC03) | Cập nhật tồn kho | Bệnh nhân | Đã có |
| FR-04 (UC04) | Xóa thuốc | Bệnh nhân | Đã có |
| FR-05 (UC05) | Xem đơn thuốc | Bệnh nhân | Đã có |
| FR-06 (UC06) | Quét đơn thuốc (OCR) | Bệnh nhân, Gemini API | Đã có |
| FR-07 (UC07) | Tạo đơn thuốc thủ công | Bệnh nhân | Đã có |
| FR-08 (UC08) | Điều chỉnh, xóa đơn thuốc | Bệnh nhân | Một phần |
| FR-09 (UC09) | Xem lịch uống hôm nay | Bệnh nhân | Đã có |
| FR-10 (UC10) | Tạo lịch uống thuốc | Bệnh nhân | Đã có |
| FR-11 (UC11) | Điều chỉnh, tạm ngưng lịch | Bệnh nhân | Một phần |
| FR-12 (UC12) | Nhận nhắc uống thuốc | Bệnh nhân | Đã có |
| FR-13 (UC13) | Xác nhận uống thuốc | Bệnh nhân | Đã có |
| FR-14 (UC14) | Trừ tồn khi quên xác nhận | Bệnh nhân | Đã có |
| FR-15 (UC15) | Theo dõi tuân thủ | Bệnh nhân | Đã có |
| FR-16 (UC16) | Quản lý gia đình | Người dùng | Đã có |
| FR-17 (UC17) | Kết nối chăm sóc | Người chăm sóc, Người được chăm sóc | Đã có |
| FR-18 (UC18) | Nhận cảnh báo người thân | Người chăm sóc, FCM | Một phần |
| FR-19 (UC19) | Hỏi trợ lý AI | Bệnh nhân, Gemini API | Một phần |
| FR-20 (UC20) | Tư vấn với bác sĩ | Bệnh nhân, Bác sĩ | Đã có |
| FR-21 (UC21) | Tham gia diễn đàn | Bệnh nhân, Bác sĩ | Đã có |
| FR-22 (UC22) | Xét duyệt bác sĩ | Quản trị viên | Đã có |
| FR-23 (UC23) | Khóa, mở khóa tài khoản | Quản trị viên | Thiết kế mục tiêu |
| FR-24 (UC24) | Đăng ký | Người dùng | Đã có |
| FR-25 (UC25) | Đăng nhập | Người dùng | Đã có |
| FR-26 (UC26) | Đăng xuất | Người dùng | Đã có |
| FR-27 (UC27) | Quản lý hồ sơ sức khỏe | Bệnh nhân | Đã có |
| FR-28 (UC28) | Đồng bộ ngoại tuyến | Ứng dụng, Máy chủ | Đã có |
| FR-29 (UC29) | Nộp hồ sơ xác minh bác sĩ | Bác sĩ | Đã có |
| FR-30 (UC30) | Kiểm duyệt báo cáo diễn đàn | Quản trị viên | Đã có |

## 3.2. User Story và tiêu chí chấp nhận

- **US-01.** Là bệnh nhân, tôi muốn xem thuốc đang có và số tồn để biết thuốc nào sắp hết.  
  *Chấp nhận:* Danh sách lấy từ SQLite, xem được khi mất mạng; chi tiết thuốc có lịch sử biến động; dưới 3 đơn vị có nhãn sắp hết.
- **US-02.** Là bệnh nhân, tôi muốn thêm thuốc không kê đơn kèm giờ nhắc để được nhắc uống và theo dõi tồn kho.  
  *Chấp nhận:* Tên không rỗng, số lượng không âm, liều > 0; thuốc trùng được hỏi cộng dồn.
- **US-03.** Là bệnh nhân, tôi muốn sửa số tồn nhanh trên thẻ thuốc để số trên ứng dụng khớp thực tế.  
  *Chấp nhận:* Mỗi lần sửa tạo một biến động kèm chênh lệch; không cho tồn âm.
- **US-04.** Là bệnh nhân, tôi muốn xóa thuốc không còn dùng để tủ thuốc và lịch nhắc gọn gàng.  
  *Chấp nhận:* Có hộp xác nhận; xóa mềm; lịch và cữ tương lai bị hủy, cữ quá khứ giữ nguyên.
- **US-05.** Là bệnh nhân, tôi muốn xem lại các đơn đã lưu để biết mỗi thuốc thuộc đợt điều trị nào.  
  *Chấp nhận:* Chỉ hiện đơn chưa xóa; chi tiết có bác sĩ, chẩn đoán, ngày kê và thuốc.
- **US-06.** Là bệnh nhân, tôi muốn chụp đơn để điền sẵn biểu mẫu để không phải gõ tay toàn bộ.  
  *Chấp nhận:* Kết quả đọc không tự lưu; người dùng phải xem, sửa và bấm lưu.
- **US-07.** Là bệnh nhân, tôi muốn nhập đơn thuốc và các thuốc trong đơn để lịch uống bám theo đơn.  
  *Chấp nhận:* Đơn, dòng thuốc, lô và lịch được ghi trong một giao dịch.
- **US-08.** Là bệnh nhân, tôi muốn đổi số lượng đơn hoặc xóa đơn để dữ liệu đúng với đợt điều trị hiện tại.  
  *Chấp nhận:* Xóa đơn làm ẩn đơn (archived) cùng thuốc và lịch của đơn; giảm số lượng không được làm tồn âm. Sửa nội dung đơn: chưa có.
- **US-09.** Là bệnh nhân, tôi muốn xem các cữ thuốc hôm nay để không sót cữ.  
  *Chấp nhận:* Cữ được sinh trước 7 ngày; cữ chưa uống quá 23:59 chuyển missed.
- **US-10.** Là bệnh nhân, tôi muốn đặt tần suất, giờ uống, bữa ăn để được nhắc đúng phác đồ.  
  *Chấp nhận:* Hỗ trợ hằng ngày, cách ngày, theo thứ; hai cữ cách dưới 4 giờ thì cảnh báo nhưng không chặn.
- **US-11.** Là bệnh nhân, tôi muốn đổi giờ, liều hoặc tạm ngưng để lịch theo đúng chỉ định mới.  
  *Chấp nhận:* Sửa lịch hủy các cữ tương lai không còn khớp; bỏ hết giờ nhắc thì lịch paused. Chưa có nút tạm ngưng riêng.
- **US-12.** Là bệnh nhân, tôi muốn được báo đúng giờ kể cả khi mất mạng để không quên thuốc.  
  *Chấp nhận:* Thông báo cục bộ lúc đến giờ và nhắc lại sau 20, 40, 60 phút (trước 23:59); nội dung không lộ tên thuốc; có nút ĐÃ UỐNG.
- **US-13.** Là bệnh nhân, tôi muốn bấm một lần để ghi đã uống để tồn kho và tỷ lệ tuân thủ tự cập nhật.  
  *Chấp nhận:* Không sớm hơn 30 phút, trước 23:59; trễ quá 30 phút ghi taken_late; thiếu tồn thì từ chối; bấm lại không ghi trùng.
- **US-14.** Là bệnh nhân, tôi muốn trừ tồn khi đã uống nhưng quên bấm để tồn kho đúng mà lịch sử không bị sửa.  
  *Chấp nhận:* Chỉ đổi tồn kho; cữ missed giữ nguyên, không uống bù.
- **US-15.** Là bệnh nhân, tôi muốn xem tỷ lệ tuân thủ và chuỗi ngày để có động lực duy trì.  
  *Chấp nhận:* Ngày đạt khi số cữ đã uống bằng số cữ lên lịch; ngày không có lịch không ngắt chuỗi; chưa có cữ thì không hiện 100%.
- **US-16.** Là người dùng, tôi muốn tạo nhóm, mời người thân, dùng tủ thuốc chung để cả nhà cùng theo dõi thuốc.  
  *Chấp nhận:* Mã mời 6 ký tự, hạn 7 ngày, đúng email mới nhận được; chỉ quản lý được mời/xóa; người tạo chỉ giải tán, người khác chỉ rời.
- **US-17.** Là người được chăm sóc, tôi muốn chọn người thân được theo dõi việc uống thuốc của mình để họ hỗ trợ tôi uống đúng giờ.  
  *Chấp nhận:* Chỉ chính tôi bật được quyền; thu hồi được bất kỳ lúc nào; rời nhóm thì quyền tự mất.
- **US-18.** Là người chăm sóc, tôi muốn được báo khi người thân bỏ lỡ thuốc để can thiệp kịp thời.  
  *Chấp nhận:* Bỏ lỡ 2 cữ liên tiếp thì cảnh báo, cách nhau tối thiểu 4 giờ; nội dung push không chứa dữ liệu y tế.
- **US-19.** Là bệnh nhân, tôi muốn hỏi cách dùng thuốc bằng chữ, giọng nói hoặc ảnh để hiểu đúng trước khi uống.  
  *Chấp nhận:* Chia sẻ dữ liệu mặc định tắt; câu cấp cứu hướng dẫn gọi 115; không chẩn đoán, không kê đơn. Hạn phiên 24 giờ mới có trên giao diện.
- **US-20.** Là bệnh nhân, tôi muốn nhắn tin với bác sĩ và gửi thẻ đơn thuốc để được tư vấn theo đúng đơn đang dùng.  
  *Chấp nhận:* Bệnh nhân mở thì active ngay; bác sĩ mở thì pending đến khi chấp nhận; bác sĩ chỉ thấy phần được đính kèm.
- **US-21.** Là bệnh nhân, tôi muốn đăng câu hỏi, bình luận, thích để học hỏi và nhận ý kiến chuyên môn.  
  *Chấp nhận:* Chặn từ cấm và quá 5 liên kết; bác sĩ phải được xác minh mới viết; chỉ chủ bài được sửa/xóa.
- **US-22.** Là quản trị viên, tôi muốn xem minh chứng và duyệt hồ sơ để chỉ bác sĩ thật có huy hiệu.  
  *Chấp nhận:* Duyệt cần minh chứng và đúng phiên bản hồ sơ; không trùng số giấy phép; lý do từ 3 ký tự.
- **US-23.** Là quản trị viên, tôi muốn khóa tài khoản vi phạm để bảo vệ cộng đồng.  
  *Chấp nhận:* Khóa thu hồi ngay mọi phiên; mở khóa cho đăng nhập lại.
- **US-24.** Là người dùng, tôi muốn tạo tài khoản bệnh nhân hoặc bác sĩ để lưu dữ liệu riêng.  
  *Chấp nhận:* Mật khẩu từ 8 ký tự, băm scrypt; email chuẩn hóa và duy nhất; vai trò chỉ patient hoặc doctor.
- **US-25.** Là người dùng, tôi muốn đăng nhập an toàn để truy cập đúng dữ liệu của mình.  
  *Chấp nhận:* Sai 5 lần khóa 15 phút; access token 15 phút, refresh 30 ngày và xoay vòng; dùng lại token cũ thì thu hồi phiên.
- **US-26.** Là người dùng, tôi muốn đăng xuất khỏi thiết bị để người khác không xem được dữ liệu.  
  *Chấp nhận:* Phiên cục bộ bị xóa ngay; máy chủ thu hồi phiên; thao tác từ thông báo của tài khoản cũ bị bỏ qua.
- **US-27.** Là bệnh nhân, tôi muốn lưu chỉ số, dị ứng, bệnh nền, tiêm chủng, xét nghiệm để có hồ sơ khi đi khám.  
  *Chấp nhận:* Chiều cao ≤ 300, cân nặng ≤ 700; tối đa 40 dị ứng/bệnh nền; xóa mềm.
- **US-28.** Là ứng dụng, tôi muốn dữ liệu tự đồng bộ khi có mạng để dùng được khi mất mạng mà không mất dữ liệu.  
  *Chấp nhận:* Mỗi thay đổi có mã duy nhất, gửi lại không ghi trùng; tối đa 100 mục/lô; lệch phiên bản thì ghi conflict, không đè.
- **US-29.** Là bác sĩ, tôi muốn gửi giấy phép hành nghề để được cấp huy hiệu.  
  *Chấp nhận:* Ảnh PNG/JPEG ≤ 5 MB, ≤ 20 MP; đã verified hoặc suspended thì không nộp lại.
- **US-30.** Là quản trị viên, tôi muốn xử lý bài bị báo cáo để diễn đàn an toàn.  
  *Chấp nhận:* Ẩn hoặc bỏ qua; nội dung bị sửa sau khi xem thì phải tải lại.

## 3.3. Đặc tả Use Case

### Tủ thuốc và đơn thuốc

#### UC01. Quản lý tủ thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Mở tủ thuốc → xem danh sách → chọn thuốc → xem chi tiết. |
| Ngoại lệ | Tủ trống: hiện nút thêm thuốc. |
| Hậu điều kiện | Không đổi dữ liệu. |

#### UC02. Thêm thuốc vào tủ

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Nhập thông tin → Lưu → ghi lô, biến động, lịch trong một giao dịch → đặt nhắc. |
| Ngoại lệ | Dữ liệu sai: báo lỗi, không ghi. Trùng tên: chọn cộng dồn. |
| Hậu điều kiện | Thuốc có trong tủ và hàng đợi đồng bộ. |

#### UC03. Cập nhật tồn kho

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Thuốc còn trong tủ. |
| Luồng chính | Nhập số mới hoặc bấm +/- → tính chênh lệch → ghi biến động. |
| Ngoại lệ | Tồn âm: từ chối. |
| Hậu điều kiện | Số tồn mới, lịch sử được giữ. |

#### UC04. Xóa thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đang xem thuốc. |
| Luồng chính | Chọn Xóa → xác nhận → xóa mềm lô, hủy lịch và cữ tương lai. |
| Ngoại lệ | Hủy xác nhận: không đổi. |
| Hậu điều kiện | Thuốc ẩn khỏi tủ. |

#### UC05. Xem đơn thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Mở mục đơn thuốc → chọn đơn → xem chi tiết. |
| Ngoại lệ | Chưa có đơn: danh sách trống. |
| Hậu điều kiện | Không đổi dữ liệu. |

#### UC06. Quét đơn thuốc (OCR)

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân, Gemini API |
| Trạng thái | Đã có |
| Tiền điều kiện | Có mạng, có ảnh đơn. |
| Luồng chính | Chụp/chọn ảnh → POST /api/v1/assistant/prescription-ocr → điền biểu mẫu → đối chiếu → lưu (UC07). |
| Ngoại lệ | Không đọc được hoặc dịch vụ lỗi: chụp lại hoặc nhập tay. |
| Hậu điều kiện | Đơn chỉ được tạo khi người dùng lưu. |

#### UC07. Tạo đơn thuốc thủ công

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Nhập thông tin đơn → thêm thuốc → Lưu. |
| Ngoại lệ | Thiếu dữ liệu bắt buộc: yêu cầu bổ sung. |
| Hậu điều kiện | Đơn trạng thái active. |

#### UC08. Điều chỉnh, xóa đơn thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Một phần |
| Tiền điều kiện | Đang xem chi tiết đơn. |
| Luồng chính | Chọn đổi số lượng hoặc xóa → xác nhận → cập nhật. |
| Ngoại lệ | Không đủ tồn để giảm: từ chối. |
| Hậu điều kiện | Danh sách đơn được cập nhật. |

### Lịch uống và tuân thủ

#### UC09. Xem lịch uống hôm nay

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Mở trang chủ → sinh/chốt cữ → hiển thị cữ trong ngày. |
| Ngoại lệ | Chưa có lịch: danh sách trống. |
| Hậu điều kiện | Trạng thái cữ được cập nhật. |

#### UC10. Tạo lịch uống thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã có thuốc trong tủ. |
| Luồng chính | Chọn thuốc → cấu hình → Lưu → sinh cữ → đặt thông báo cục bộ. |
| Ngoại lệ | Giờ hoặc liều không hợp lệ: báo lỗi. |
| Hậu điều kiện | Lịch active, có cữ 7 ngày. |

#### UC11. Điều chỉnh, tạm ngưng lịch

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Một phần |
| Tiền điều kiện | Đã có lịch. |
| Luồng chính | Sửa thông tin → Lưu → tính lại cữ → đặt lại thông báo. |
| Ngoại lệ | Dữ liệu sai: không lưu. |
| Hậu điều kiện | Lịch và nhắc được cập nhật. |

#### UC12. Nhận nhắc uống thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã cấp quyền thông báo và báo thức chính xác. |
| Luồng chính | Đến giờ → thông báo → bấm ĐÃ UỐNG (UC13) hoặc nhắc lại. |
| Ngoại lệ | Thiếu quyền: ứng dụng báo cần bật trong cài đặt. |
| Hậu điều kiện | Cữ được xác nhận hoặc chuyển missed. |

#### UC13. Xác nhận uống thuốc

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Cữ đang scheduled. |
| Luồng chính | Bấm Đã uống → kiểm tra → ghi sự kiện, trừ tồn, đổi trạng thái → đồng bộ. |
| Ngoại lệ | Cữ đã đóng, ngoài giờ hoặc thiếu thuốc: báo lý do. Máy chủ trả 409 nếu cữ đã được ghi từ thiết bị khác. |
| Hậu điều kiện | Cữ taken/taken_late. |

#### UC14. Trừ tồn khi quên xác nhận

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Cữ đã missed. |
| Luồng chính | Mở tủ thuốc → bấm [-] → ghi biến động. |
| Ngoại lệ | Tồn không đủ: từ chối. |
| Hậu điều kiện | Tồn đúng thực tế. |

#### UC15. Theo dõi tuân thủ

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Mở thống kê → tổng hợp cữ và sự kiện → hiển thị. |
| Ngoại lệ | Chưa có dữ liệu: hiển thị trạng thái trống. |
| Hậu điều kiện | Không đổi dữ liệu. |

### Gia đình và chăm sóc

#### UC16. Quản lý gia đình

| Mục | Nội dung |
|---|---|
| Tác nhân | Người dùng |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập, có mạng. |
| Luồng chính | Tạo nhóm / mời / nhập mã → dùng tủ chung. |
| Ngoại lệ | Mã sai, hết hạn hoặc sai email: từ chối. |
| Hậu điều kiện | Thành viên thấy tủ chung của nhóm. |

#### UC17. Kết nối chăm sóc

| Mục | Nội dung |
|---|---|
| Tác nhân | Người chăm sóc, Người được chăm sóc |
| Trạng thái | Đã có |
| Tiền điều kiện | Hai bên cùng một nhóm gia đình. |
| Luồng chính | Người được chăm sóc bật công tắc cho người thân → xác nhận → kích hoạt quyền. Tắt công tắc để thu hồi. |
| Ngoại lệ | Hủy ở bước xác nhận: không đổi gì. Người thân không còn trong nhóm: báo lỗi. |
| Hậu điều kiện | Có bản ghi quyền chăm sóc (chỉ xem). Quyền tự thu hồi khi hai người không còn chung nhóm nào. |

#### UC18. Nhận cảnh báo người thân

| Mục | Nội dung |
|---|---|
| Tác nhân | Người chăm sóc, FCM |
| Trạng thái | Một phần |
| Tiền điều kiện | Có quyền chăm sóc hợp lệ, worker đang chạy. |
| Luồng chính | Worker quét → tạo outbox → kiểm tra quyền → gửi FCM. |
| Ngoại lệ | Gửi lỗi: thử lại tối đa 5 lần. |
| Hậu điều kiện | Người chăm sóc nhận thông báo. Quyền được tạo ở UC17. Chưa kiểm chứng gửi FCM tới thiết bị thật. |

### Trợ lý AI, tư vấn và diễn đàn

#### UC19. Hỏi trợ lý AI

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân, Gemini API |
| Trạng thái | Một phần |
| Tiền điều kiện | Đã đăng nhập, có mạng. |
| Luồng chính | Chọn quyền → hỏi → phân loại → tra Drug DB và nguồn → trả lời. |
| Ngoại lệ | Ngoài phạm vi/không an toàn: từ chối. Thiếu nguồn: nói rõ. |
| Hậu điều kiện | Không thay đổi dữ liệu y tế. |

#### UC20. Tư vấn với bác sĩ

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân, Bác sĩ |
| Trạng thái | Đã có |
| Tiền điều kiện | Bác sĩ đã được xác minh. |
| Luồng chính | Chọn bác sĩ → tạo hội thoại → nhắn tin, đính kèm → bác sĩ trả lời (WebSocket). |
| Ngoại lệ | Bị từ chối/đóng: bệnh nhân có thể mở lại. |
| Hậu điều kiện | Tin nhắn và trạng thái đã đọc được lưu. |

#### UC21. Tham gia diễn đàn

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân, Bác sĩ |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập. |
| Luồng chính | Chọn chủ đề → viết → kiểm tra → đăng. |
| Ngoại lệ | Vi phạm: báo lỗi, không đăng. |
| Hậu điều kiện | Bài hiển thị, có huy hiệu với bác sĩ. |

### Quản trị

#### UC22. Xét duyệt bác sĩ

| Mục | Nội dung |
|---|---|
| Tác nhân | Quản trị viên |
| Trạng thái | Đã có |
| Tiền điều kiện | Đăng nhập quản trị; có hồ sơ. |
| Luồng chính | Mở danh sách → xem minh chứng → duyệt/từ chối/đình chỉ. |
| Ngoại lệ | Hồ sơ đã đổi: yêu cầu tải lại. |
| Hậu điều kiện | Trạng thái được cập nhật. Web admin gọi API thật. |

#### UC23. Khóa, mở khóa tài khoản

| Mục | Nội dung |
|---|---|
| Tác nhân | Quản trị viên |
| Trạng thái | Thiết kế mục tiêu |
| Tiền điều kiện | Đăng nhập quản trị. |
| Luồng chính | Tìm tài khoản → khóa/mở → xác nhận kèm lý do. |
| Ngoại lệ | Hủy: giữ nguyên. |
| Hậu điều kiện | users.status đổi. Chưa có API và màn hình. |

### Tài khoản, hồ sơ và đồng bộ

#### UC24. Đăng ký

| Mục | Nội dung |
|---|---|
| Tác nhân | Người dùng |
| Trạng thái | Đã có |
| Tiền điều kiện | Chưa có tài khoản. |
| Luồng chính | Nhập → đăng ký → cấp cặp token. |
| Ngoại lệ | Email đã dùng: 409. |
| Hậu điều kiện | Đã đăng nhập. |

#### UC25. Đăng nhập

| Mục | Nội dung |
|---|---|
| Tác nhân | Người dùng |
| Trạng thái | Đã có |
| Tiền điều kiện | Có tài khoản. |
| Luồng chính | Nhập → kiểm tra → cấp token. |
| Ngoại lệ | Sai mật khẩu: 401; bị khóa tạm: 429. Quên mật khẩu: chưa hỗ trợ. |
| Hậu điều kiện | Có phiên và thiết bị. |

#### UC26. Đăng xuất

| Mục | Nội dung |
|---|---|
| Tác nhân | Người dùng |
| Trạng thái | Đã có |
| Tiền điều kiện | Đang đăng nhập. |
| Luồng chính | Chọn đăng xuất → xóa phiên → gọi /auth/logout. |
| Ngoại lệ | Mất mạng: vẫn đăng xuất cục bộ. |
| Hậu điều kiện | Về màn hình đăng nhập. |

#### UC27. Quản lý hồ sơ sức khỏe

| Mục | Nội dung |
|---|---|
| Tác nhân | Bệnh nhân |
| Trạng thái | Đã có |
| Tiền điều kiện | Đã đăng nhập, có mạng. |
| Luồng chính | Mở hồ sơ → cập nhật → lưu. |
| Ngoại lệ | Vượt giới hạn: từ chối. |
| Hậu điều kiện | Hồ sơ mới được hiển thị. |

#### UC28. Đồng bộ ngoại tuyến

| Mục | Nội dung |
|---|---|
| Tác nhân | Ứng dụng, Máy chủ |
| Trạng thái | Đã có |
| Tiền điều kiện | Có phiên hợp lệ. |
| Luồng chính | Đẩy hàng đợi → máy chủ kiểm tra → kéo change feed theo con trỏ. |
| Ngoại lệ | conflict/rejected: giữ trạng thái; chưa có màn hình giải quyết. |
| Hậu điều kiện | Hai bên khớp dữ liệu. |

### Bác sĩ và kiểm duyệt

#### UC29. Nộp hồ sơ xác minh bác sĩ

| Mục | Nội dung |
|---|---|
| Tác nhân | Bác sĩ |
| Trạng thái | Đã có |
| Tiền điều kiện | Tài khoản bác sĩ. |
| Luồng chính | Tải ảnh → nộp thông tin → chờ duyệt. |
| Ngoại lệ | Ảnh sai định dạng: từ chối. |
| Hậu điều kiện | Hồ sơ pending. |

#### UC30. Kiểm duyệt báo cáo diễn đàn

| Mục | Nội dung |
|---|---|
| Tác nhân | Quản trị viên |
| Trạng thái | Đã có |
| Tiền điều kiện | Đăng nhập quản trị. |
| Luồng chính | Mở báo cáo → xem → ẩn/bỏ qua. |
| Ngoại lệ | Nội dung đã đổi: 409. |
| Hậu điều kiện | Báo cáo được đóng. |
