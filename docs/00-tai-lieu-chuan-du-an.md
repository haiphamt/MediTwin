# TÀI LIỆU CHUẨN DỰ ÁN MEDITWIN (SOURCE DOCUMENT)

> [!IMPORTANT]
> Đây là văn bản thông tin chuẩn, chính thức và cốt lõi nhất của dự án MediTwin (Phần II: Thông tin dự án & Phần III: Nội dung chuyên sâu theo định hướng Data-Driven Business). 
> Mọi tài liệu thiết kế, yêu cầu nghiệp vụ, kiến trúc dữ liệu và phát triển ứng dụng cần phải tuân thủ và đối soát theo tài liệu nguồn này.

---

## PHẦN II: THÔNG TIN DỰ ÁN

### 1. Tên dự án (Tên đề tài)
* **Tên Tiếng Việt**: MediTwin - Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình
* **Tên Tiếng Anh**: Smart Medication Management Platform for Individuals and Families
* **Lĩnh vực**: Y tế (Chăm sóc sức khỏe số - Digital Health)

---

### 2. Bối cảnh và bài toán

#### 2.1. Bối cảnh
**a. Xu hướng thị trường:**
* Trong những năm gần đây, chuyển đổi số đang làm thay đổi mạnh mẽ lĩnh vực chăm sóc sức khỏe. Bên cạnh các hoạt động khám chữa bệnh tại cơ sở y tế, người dân ngày càng có xu hướng chủ động theo dõi và quản lý sức khỏe của bản thân ngay tại nhà thông qua các thiết bị và ứng dụng số. Đồng thời, các chủ trương của Chính phủ và Bộ Y tế về xây dựng hồ sơ sức khỏe điện tử, liên thông dữ liệu y tế và phát triển y tế số cũng cho thấy dữ liệu sức khỏe đang trở thành một thành phần quan trọng trong hệ sinh thái chăm sóc sức khỏe hiện đại.
* Tại Việt Nam, sự gia tăng nhanh chóng của tỷ lệ người cao tuổi và các bệnh không lây nhiễm đang tạo ra áp lực lớn lên hệ thống y tế toàn cầu làm cho nhu cầu quản lý sức khỏe dài hạn ngày càng trở nên cấp thiết. Theo Tổng cục Thống kê, năm 2024 Việt Nam có khoảng 14,2 triệu người từ 60 tuổi trở lên và dự báo sẽ đạt gần 18 triệu người vào năm 2030[1]. Đây là nhóm đối tượng thường mắc nhiều bệnh mạn tính, phải theo dõi điều trị trong thời gian dài và sử dụng nhiều loại thuốc, đòi hỏi việc quản lý thông tin sức khỏe một cách đầy đủ và liên tục.
* Song song, người trẻ và người trong độ tuổi lao động cũng đang phải đối mặt với các bệnh liên quan đến lối sống, làm gia tăng nhu cầu quản lý sức khỏe chủ động và tra cứu thông tin y khoa đáng tin cậy. Bối cảnh đó kéo theo sự phát triển mạnh mẽ của thị trường ứng dụng sức khỏe số. Theo báo cáo của Grand View Research, riêng thị trường khám chữa bệnh từ xa tại Đông Nam Á đã đạt 8,07 tỷ USD vào năm 2024 và dự kiến tăng trưởng với tốc độ kép hàng năm (CAGR) là 18,1% trong giai đoạn 2025–2030[2].

**b. Nhu cầu xã hội:**
* Trước hết, người dùng không còn chỉ mong muốn lưu trữ các giấy tờ y tế mà có nhu cầu xây dựng một hồ sơ sức khỏe thống nhất, phản ánh đầy đủ lịch sử dụng thuốc, tiêm chủng và các chỉ số sức khỏe theo thời gian. Một hệ thống quản lý tập trung sẽ giúp việc tra cứu, theo dõi và chia sẻ thông tin trở nên thuận tiện hơn.
* Bên cạnh đó, sự gia tăng của các bệnh mạn tính và nhu cầu chăm sóc tại nhà làm cho việc tuân thủ điều trị trở thành một yếu tố quan trọng quyết định hiệu quả điều trị lâu dài. Người bệnh và người thân không chỉ cần các công cụ hỗ trợ ghi nhớ lịch dùng thuốc hay lịch tái khám mà còn cần khả năng phối hợp chăm sóc giữa các thành viên trong gia đình nhằm giảm thiểu các rủi ro phát sinh trong quá trình điều trị.
* Ngoài ra, cùng với sự phổ biến của Internet và mạng xã hội, nhu cầu tiếp cận thông tin y tế chính xác cũng ngày càng lớn. Người dân mong muốn được tiếp cận các nguồn tri thức đáng tin cậy, có khả năng hỗ trợ giải thích thông tin y khoa và định hướng chăm sóc sức khỏe ban đầu thay vì phụ thuộc vào những nguồn thông tin chưa được kiểm chứng trên môi trường trực tuyến.

*Tóm lại, những nhu cầu này phản ánh xu hướng chung của xã hội: người dân không chỉ cần các công cụ hỗ trợ từng chức năng riêng lẻ mà cần một nền tảng có khả năng quản lý, kết nối và khai thác dữ liệu sức khỏe một cách toàn diện trong suốt quá trình chăm sóc.*

**c. Thực trạng hiện nay:**
* Mặc dù dữ liệu sức khỏe của mỗi cá nhân được tạo ra liên tục trong quá trình khám chữa bệnh, phần lớn vẫn được lưu trữ phân tán dưới dạng giấy tờ, hình ảnh hoặc trên nhiều nền tảng khác nhau. Việc thiếu sự chuẩn hóa và liên kết giữa các nguồn dữ liệu khiến người dùng gặp khó khăn trong việc tra cứu lịch sử điều trị, theo dõi quá trình sử dụng thuốc cũng như quản lý sức khỏe lâu dài.
* Bên cạnh đó, việc chăm sóc sức khỏe tại nhà vẫn còn phụ thuộc nhiều vào kinh nghiệm và trí nhớ của người bệnh hoặc người thân. Đối với người cao tuổi, bệnh nhân mắc bệnh mạn tính hoặc người phải sử dụng nhiều loại thuốc trong thời gian dài, việc quên lịch uống thuốc, nhầm lẫn giữa các loại thuốc hoặc không theo dõi đầy đủ lịch sử điều trị vẫn diễn ra khá phổ biến, ảnh hưởng trực tiếp đến hiệu quả điều trị và chất lượng cuộc sống.

#### 2.2. Vấn đề cần giải quyết
* Sự phát triển của y tế số giúp lượng dữ liệu sức khỏe của mỗi cá nhân ngày càng phong phú, tuy nhiên dữ liệu vẫn tồn tại dưới dạng các "mảnh thông tin" rời rạc theo từng lần khám chữa bệnh và từng cơ sở y tế. Những người chịu ảnh hưởng rõ rệt nhất là người cao tuổi, bệnh nhân mắc bệnh mạn tính, các gia đình có thành viên cần được chăm sóc thường xuyên và những người có nhu cầu quản lý sức khỏe dài hạn. Việc thiếu một hệ thống quản lý dữ liệu thống nhất khiến người dùng khó theo dõi diễn biến sức khỏe theo thời gian, khó quản lý việc sử dụng thuốc, đồng thời hạn chế khả năng phối hợp chăm sóc giữa người bệnh, người thân và nhân viên y tế.
* Ở góc độ rộng hơn, khi dữ liệu sức khỏe chưa được chuẩn hóa và liên kết, giá trị của dữ liệu gần như chỉ dừng lại ở việc lưu trữ mà chưa thể trở thành nền tảng cho các hoạt động phân tích, hỗ trợ ra quyết định hay ứng dụng trí tuệ nhân tạo. Vì vậy, bài toán cần giải quyết không chỉ là số hóa dữ liệu y tế, mà là xây dựng một mô hình quản lý dữ liệu sức khỏe có khả năng chuẩn hóa, liên kết và khai thác dữ liệu xuyên suốt vòng đời của mỗi cá nhân, tạo nền tảng cho việc chăm sóc sức khỏe chủ động trong bối cảnh chuyển đổi số.

#### 2.3. Đối tượng hướng đến
* Dự án hướng đến người dùng cá nhân và hộ gia đình là nhóm đối tượng trung tâm, đặc biệt là người cao tuổi, bệnh nhân mắc bệnh mạn tính, người cần theo dõi sức khỏe dài hạn và các gia đình có trẻ nhỏ hoặc thành viên cần được chăm sóc thường xuyên. Đây là nhóm có nhu cầu quản lý dữ liệu sức khỏe liên tục và phối hợp chăm sóc giữa nhiều thành viên.
* Bên cạnh đó, dự án hướng đến người chăm sóc như con cháu hoặc người thân, giúp theo dõi và hỗ trợ điều trị từ xa cho các thành viên trong gia đình. Trong dài hạn, hệ thống tạo nền tảng để bác sĩ, dược sĩ và các cơ sở y tế có thể khai thác thông tin sức khỏe được người dùng cho phép chia sẻ nhằm nâng cao hiệu quả tư vấn và chăm sóc, đồng thời cung cấp nguồn dữ liệu đã được chuẩn hóa và ẩn danh phục vụ nghiên cứu, thống kê và hoạch định chính sách y tế.

---

### 3. Mục tiêu của đề tài
* Xuất phát từ thực trạng trên, nhóm đề xuất phát triển MediTwin với mục tiêu xây dựng một nền tảng chăm sóc sức khỏe cá nhân và gia đình theo định hướng Data Driven Business, trong đó dữ liệu được xem là nền tảng để hỗ trợ quản lý sức khỏe.
* Dự án hướng đến các mục tiêu cụ thể sau:
  + Chuẩn hóa và tập trung hóa dữ liệu sức khỏe của người dùng trên một nền tảng thống nhất, giúp việc quản lý, tra cứu và theo dõi thông tin y tế trở nên thuận tiện hơn.
  + Hỗ trợ người dùng chủ động trong quá trình chăm sóc sức khỏe thông qua việc theo dõi sử dụng thuốc, quản lý lịch tiêm chủng và giảm thiểu các rủi ro trong quá trình điều trị.
  + Tăng cường khả năng chăm sóc sức khỏe giữa các thành viên trong gia đình thông qua cơ chế kết nối, hỗ trợ theo dõi và nhắc nhở từ xa.
  + Xây dựng môi trường chia sẻ kiến thức và trao đổi thông tin y tế đáng tin cậy giữa người dùng và đội ngũ chuyên môn.
  + Hình thành nguồn dữ liệu sức khỏe có cấu trúc, tạo nền tảng cho việc phát triển các chức năng phân tích dữ liệu và hỗ trợ ra quyết định trong các giai đoạn tiếp theo.

*MediTwin hướng tới việc biến dữ liệu phát sinh trong quá trình chăm sóc sức khỏe hằng ngày thành nguồn thông tin có giá trị, góp phần giúp mỗi cá nhân và mỗi gia đình quản lý sức khỏe chủ động, hiệu quả và bền vững hơn.*

---

### 4. Tính cấp thiết, tính mới, ý tưởng khoa học của dự án

#### 4.1. Tính cấp thiết
* Quá trình chuyển đổi số đang đưa ngành y tế bước sang một giai đoạn phát triển mới, trong đó dữ liệu sức khỏe không còn chỉ phục vụ việc lưu trữ thông tin khám chữa bệnh mà trở thành nền tảng cho các dịch vụ chăm sóc sức khỏe thông minh. Tuy nhiên, giá trị của dữ liệu không được tạo ra từ việc số hóa đơn thuần, mà phụ thuộc vào khả năng tổ chức, liên kết và khai thác dữ liệu một cách hiệu quả. Nếu dữ liệu vẫn tồn tại rời rạc giữa nhiều nguồn lưu trữ, quá trình chuyển đổi số chỉ dừng lại ở việc thay đổi hình thức lưu trữ mà chưa tạo ra giá trị thực cho người sử dụng.
* Trong khi đó, mỗi cá nhân liên tục tạo ra dữ liệu trong suốt quá trình chăm sóc sức khỏe như đơn thuốc, kết quả xét nghiệm, lịch tiêm chủng hay lịch sử điều trị. Mỗi dữ liệu riêng lẻ chỉ phản ánh một thời điểm, nhưng khi được quản lý thống nhất và tích lũy theo thời gian, chúng có thể hình thành một hồ sơ sức khỏe toàn diện, hỗ trợ theo dõi diễn biến bệnh, nâng cao hiệu quả điều trị và tạo cơ sở cho các dịch vụ chăm sóc sức khỏe chủ động. Nếu không được quản lý ngay từ khi hình thành, giá trị tích lũy này sẽ dần bị mất đi và rất khó khôi phục.
* Bên cạnh đó, Việt Nam đang thúc đẩy xây dựng hồ sơ sức khỏe điện tử, liên thông dữ liệu và phát triển hệ sinh thái y tế số. Đây là thời điểm các điều kiện về chính sách, công nghệ và nhu cầu xã hội cùng hội tụ, tạo cơ hội để phát triển các nền tảng quản lý dữ liệu sức khỏe có khả năng ứng dụng rộng rãi. Việc xây dựng một giải pháp giúp dữ liệu sức khỏe được quản lý tập trung, khai thác hiệu quả và phục vụ trực tiếp cho quá trình chăm sóc sức khỏe không chỉ đáp ứng nhu cầu hiện tại của người dân mà còn góp phần thúc đẩy quá trình chuyển đổi số y tế theo hướng lấy dữ liệu làm nền tảng.
* Vì vậy, tính cấp thiết của dự án không chỉ nằm ở việc phát triển thêm một ứng dụng chăm sóc sức khỏe, mà ở việc giải quyết khoảng trống giữa dữ liệu được tạo ra và giá trị thực tế mà dữ liệu mang lại. Đây là tiền đề quan trọng để hình thành các dịch vụ chăm sóc sức khỏe số hiệu quả, an toàn và bền vững trong tương lai.

#### 4.2. Tính mới
Trong nghiên cứu này, nhóm đề xuất hệ thống quản lý dữ liệu sức khỏe nhằm hỗ trợ lưu trữ, theo dõi và khai thác thông tin điều trị một cách thống nhất. Hệ thống được xây dựng theo hướng liên kết dữ liệu sức khỏe trên ba phương diện chính:
* **Thứ nhất**, dự án tổ chức dữ liệu sức khỏe theo từng người dùng thay vì lưu trữ các tài liệu y tế dưới dạng riêng lẻ. Sau khi được số hóa, dữ liệu từ đơn thuốc, kết quả xét nghiệm, lịch tiêm chủng và các thông tin liên quan được liên kết trong cùng một hồ sơ sức khỏe thống nhất.
* **Thứ hai**, dự án mở rộng mô hình dữ liệu từ cấp độ cá nhân sang cấp độ gia đình thông qua việc thiết lập các mối liên kết giữa hồ sơ sức khỏe của các thành viên. Thay vì xây dựng các hồ sơ sức khỏe độc lập, hệ thống cho phép chia sẻ những thông tin cần thiết phục vụ chăm sóc và quản lý thuốc trong phạm vi gia đình.
* **Thứ ba**, dự án đề xuất mô hình hỗ trợ tri thức y tế kết hợp giữa AI Chatbot và diễn đàn kết nối bác sĩ - người dùng. Dự án tiếp cận việc ứng dụng trí tuệ nhân tạo theo hướng khai thác dữ liệu có kiểm soát, thay vì sử dụng AI như một công cụ độc lập. AI chỉ được phép truy cập những thông tin nằm trong phạm vi người dùng cho phép đối với từng phiên làm việc, bảo đảm nguyên tắc tối thiểu hóa dữ liệu và quyền riêng tư. Trên cơ sở đó, AI hỗ trợ giải thích các thông tin y tế phổ biến và định hướng tra cứu ban đầu, trong khi diễn đàn tạo môi trường để người dùng trao đổi với bác sĩ và cộng đồng trên các nội dung đã được kiểm chứng. Cách tiếp cận này kết hợp ưu điểm của trí tuệ nhân tạo và tri thức chuyên môn, góp phần nâng cao khả năng tiếp cận thông tin y tế tin cậy trong quá trình chăm sóc sức khỏe.

*Các đổi mới trên hình thành một mô hình quản lý dữ liệu sức khỏe thống nhất, trong đó dữ liệu được tổ chức và khai thác làm nền tảng cho các chức năng quản lý, hỗ trợ và kết nối trong quá trình chăm sóc sức khỏe. Đây cũng là điểm khác biệt của dự án so với các giải pháp hiện nay, khi dữ liệu được xem là nền tảng tạo ra giá trị cho hệ thống, thay vì chỉ phục vụ các chức năng quản lý riêng.*

#### 4.3. Ý tưởng khoa học
MediTwin là nền tảng quản lý sức khỏe cá nhân và gia đình được xây dựng theo định hướng quản lý dữ liệu lấy dữ liệu làm trung tâm. Hệ thống tập trung nghiên cứu mô hình chuẩn hóa và khai thác dữ liệu y tế cá nhân nhằm hình thành một nguồn dữ liệu thống nhất có khả năng phục vụ lưu trữ, quản lý và khai thác thông tin sức khỏe trong suốt quá trình chăm sóc.
* **Thứ nhất**, hệ thống giải quyết bài toán chuẩn hóa dữ liệu y tế tiếng Việt. Trong thực tế, cùng một loại thuốc hoặc thuật ngữ y khoa có thể được ghi nhận dưới nhiều tên biệt dược, tên hoạt chất, cách viết tắt hoặc cách trình bày khác nhau giữa các cơ sở khám chữa bệnh, gây khó khăn cho việc tổng hợp và liên kết dữ liệu. Hệ thống sử dụng công nghệ nhận dạng ký tự quang học (Optical Character Recognition - OCR) để số hóa thông tin từ đơn thuốc, kết quả xét nghiệm và các tài liệu y tế; sau đó áp dụng các kỹ thuật xử lý ngôn ngữ tự nhiên (Natural Language Processing - NLP), chuẩn hóa thực thể (Entity Normalization) và liên kết thực thể (Entity Linking) nhằm ánh xạ các cách biểu diễn khác nhau của cùng một thực thể y khoa về một dạng thống nhất. Quá trình này giúp giảm sự không đồng nhất của dữ liệu, nâng cao chất lượng dữ liệu đầu vào và tạo cơ sở để dữ liệu từ nhiều nguồn có thể được quản lý trên cùng một hệ thống.
* **Thứ hai**, hệ thống đề xuất mô hình quản lý dữ liệu theo hai cơ sở dữ liệu chuyên biệt tương ứng với hai nhóm dữ liệu có đặc tính khác nhau gồm dữ liệu sức khỏe cá nhân và dữ liệu tham chiếu về thuốc. Trong đó, dữ liệu sức khỏe cá nhân mang tính động, được cập nhật liên tục và yêu cầu cơ chế bảo mật nghiêm ngặt; ngược lại, dữ liệu thuốc là nguồn dữ liệu dùng chung, có tính ổn định cao và được cập nhật theo các danh mục dược phẩm. Việc tách biệt hai nguồn dữ liệu giúp hệ thống áp dụng cơ chế lưu trữ, cập nhật và kiểm soát truy cập phù hợp với từng loại dữ liệu, đồng thời cho phép liên kết linh hoạt giữa hồ sơ sức khỏe của người dùng và cơ sở dữ liệu thuốc trong quá trình phân tích, tra cứu và hỗ trợ ra quyết định.
* **Thứ ba**, hệ thống nghiên cứu cơ chế khai thác dữ liệu đã được chuẩn hóa thông qua kiến trúc Retrieval-Augmented Generation (RAG). Thay vì cho phép mô hình ngôn ngữ truy cập trực tiếp toàn bộ hồ sơ sức khỏe của người dùng, hệ thống chỉ truy xuất đúng phạm vi dữ liệu đã được người dùng cấp quyền trong từng phiên làm việc để xây dựng ngữ cảnh cho quá trình xử lý. Quyền truy cập được tự động thu hồi khi phiên làm việc kết thúc, bảo đảm dữ liệu không bị khai thác ngoài phạm vi được cho phép. Việc giới hạn phạm vi truy xuất dữ liệu ngay tại tầng xử lý giúp bảo đảm dữ liệu sức khỏe chỉ được sử dụng đúng mục đích và trong phạm vi người dùng cho phép.

*Trên cơ sở ba thành phần trên, MediTwin hình thành một mô hình quản lý dữ liệu sức khỏe trong đó dữ liệu được chuẩn hóa ngay từ khâu thu thập và được khai thác theo cơ chế kiểm soát quyền truy cập. Mô hình này tạo nền tảng dữ liệu thống nhất cho các ứng dụng chăm sóc sức khỏe, đồng thời bảo đảm khả năng khai thác thông tin y tế một cách an toàn, đúng phạm vi và có khả năng mở rộng cho các dịch vụ chăm sóc sức khỏe trong tương lai.*

---

### 5. Các giải pháp hiện nay để xử lý vấn đề tương tự? Ưu điểm và hạn chế

#### 5.1. Quản lý dược phẩm và nhắc nhở sử dụng thuốc
Nhóm giải pháp này vận hành theo cơ chế "cài đặt - nhắc nhở" tuyến tính, tập trung vào việc thiết lập lịch trình và hỗ trợ người dùng ghi nhớ liều lượng nhưng phần lớn vẫn phụ thuộc vào việc nhập liệu thủ công.

##### a. Medisafe (Ứng dụng quốc tế)
Ứng dụng chuyên biệt quản lý lịch trình dùng thuốc, có cảnh báo tương tác thuốc cơ bản và tính năng chia sẻ thông tin với người thân.
* **Ưu điểm**:
  - Giao diện trực quan, dễ dàng theo dõi lịch uống thuốc hàng ngày.
  - Có cơ chế "Medfriend" giúp người thân giám sát quá trình dùng thuốc từ xa.
* **Nhược điểm**:
  - Bắt buộc người dùng phải gõ nhập thủ công từng tên thuốc và liều lượng, gây khó khăn cho người cao tuổi.
  - Dữ liệu chỉ dùng để nhắc giờ, hoàn toàn không được liên kết với hồ sơ bệnh án hay tiến trình điều trị tổng thể.

##### b. Ứng dụng Long Châu (Ứng dụng nội địa)
Hệ sinh thái của chuỗi nhà thuốc lớn, hỗ trợ quét mã vạch tra cứu thông tin thuốc và quản lý lịch sử mua hàng.
* **Ưu điểm**:
  - Sở hữu cơ sở dữ liệu thuốc tại Việt Nam phong phú, tra cứu thông tin nhanh chóng.
  - Hỗ trợ quản lý tài khoản gia đình, tiện lợi cho việc theo dõi lịch sử mua sắm chung.
* **Nhược điểm**:
  - Chưa có công nghệ nhận diện đơn thuốc viết tay hoặc bóc tách dữ liệu từ ảnh chụp đơn thuốc.
  - Dữ liệu khai thác chủ yếu phục vụ mục đích bán hàng và tích điểm thay vì chăm sóc sức khỏe chuyên sâu.

#### 5.2. Hồ sơ sức khỏe và lưu trữ số hóa
Các giải pháp đóng vai trò như một "kho dữ liệu" tĩnh, gom thông tin y tế (đơn thuốc, xét nghiệm, bệnh án) từ nhiều nguồn nhưng thụ động và thiếu cơ chế chuẩn hóa sâu.

##### a. Sổ sức khỏe điện tử - VNeID
Nền tảng định danh quốc gia kết nối với bảo hiểm y tế, lưu trữ tóm tắt bệnh án từ các bệnh viện công lập có liên thông.
* **Ưu điểm**:
  - Độ bảo mật và tính xác thực danh tính cao nhất hiện nay.
  - Giúp người dân có một hồ sơ thống nhất khi đi khám tại các tuyến bệnh viện công.
* **Nhược điểm**:
  - Dữ liệu cập nhật thụ động, chưa có AI hỗ trợ người dùng tự số hóa tài liệu giấy tại nhà.
  - Chưa có các công cụ phân tích để đưa ra cảnh báo sớm từ các chỉ số đã lưu trữ.

##### b. HealthLy
Ứng dụng lưu trữ đa dạng tệp tin y tế (ảnh chụp, file đính kèm kết quả xét nghiệm) dành cho nhiều thành viên trong gia đình.
* **Ưu điểm**:
  - Hỗ trợ quản lý đa thành viên tốt, giao diện thân thiện với mô hình hộ gia đình.
  - Cho phép lưu trữ đa dạng định dạng tài liệu, không bị giới hạn loại file.
* **Nhược điểm**:
  - Thông tin trên ảnh chụp không được bóc tách bằng AI, người dùng vẫn phải tự đọc và gõ lại chỉ số.
  - Không hỗ trợ xuất dữ liệu theo chuẩn y tế quốc tế (như HL7 FHIR), gây gián đoạn khi cần liên thông hệ thống.

#### 5.3. Dự báo và cảnh báo bằng AI
Nhóm giải pháp khai thác mô hình AI để chẩn đoán sơ bộ hoặc dự đoán nguy cơ bệnh lý, nhưng thường tách biệt với dữ liệu lịch sử dài hạn của cá nhân.

##### a. Ada Health
Trợ lý ảo cho phép người dùng nhập triệu chứng thời gian thực để nhận về các gợi ý bệnh lý và hướng xử trí sơ bộ.
* **Ưu điểm**:
  - Tốc độ phản hồi tức thì, giúp người dùng bớt hoang mang trước khi đi khám.
  - Giao diện hội thoại rất dễ tiếp cận và thân thiện với đại chúng.
* **Nhược điểm**:
  - Dự báo chỉ dựa trên triệu chứng bề mặt ngay tại thời điểm hỏi, độ chính xác y khoa không cao.
  - Không có cơ sở từ lịch sử bệnh án, đơn thuốc cũ hay xu hướng chỉ số sinh tồn của người dùng.

##### b. WARIFA (Mô hình Châu Âu)
Hệ thống AI kết hợp dữ liệu từ thiết bị đeo thông minh để dự báo nguy cơ mắc các bệnh không lây nhiễm (tim mạch, tiểu đường).
* **Ưu điểm**:
  - Có khả năng xử lý dữ liệu thời gian thực và đưa ra dự báo dài hạn.
  - Đưa ra được các khuyến nghị phòng ngừa có tính cá nhân hóa cao.
* **Nhược điểm**:
  - Yêu cầu hạ tầng thiết bị đeo phức tạp, tạo rào cản quá lớn đối với người cao tuổi tại Việt Nam.
  - Không tích hợp hệ thống quản lý thuốc thực tế, dẫn đến bức tranh sức khỏe bị khuyết thiếu.

#### 5.4. Cộng đồng, kết nối và chia sẻ kiến thức
Nơi tương tác cho bệnh nhân hoặc bác sĩ, mạnh về kết nối nhưng thiếu cơ chế kiểm chứng triệt để và không gắn liền với dữ liệu sức khỏe thực tế.

##### a. Inspire (Cộng đồng bệnh nhân)
Mạng xã hội kết nối những người mắc cùng một loại bệnh lý để chia sẻ hành trình điều trị và động viên tinh thần.
* **Ưu điểm**: Tạo ra không gian đồng cảm lớn, giải quyết tốt bài toán tâm lý cho người bệnh. Nội dung thảo luận bám sát trải nghiệm thực tế trong đời sống hàng ngày.
* **Nhược điểm**: Lời khuyên chủ yếu từ bệnh nhân, thiếu sự xác thực của bác sĩ nên tiềm ẩn nguy cơ lan truyền kiến thức sai lệch. Các câu hỏi tư vấn mang tính chung chung.

##### b. Docquity (Cộng đồng bác sĩ)
Nền tảng chuyên nghiệp dành riêng cho đội ngũ y bác sĩ để hội chẩn, chia sẻ ca lâm sàng và cập nhật kiến thức.
* **Ưu điểm**: Nội dung mang tính chuyên môn sâu, độ tin cậy y khoa cao. Tạo ra mạng lưới kết nối mạnh mẽ giữa các chuyên gia y tế trong khu vực.
* **Nhược điểm**: Tách biệt hoàn toàn với bệnh nhân, người dùng phổ thông không thể tham gia đặt câu hỏi. Các cuộc thảo luận mang nặng tính học thuật thay vì trực tiếp hỗ trợ giải quyết vấn đề cho một bệnh nhân cụ thể ngoài đời.

---

### 6. Giải pháp đề xuất của nhóm

#### 6.1. Giải pháp đề xuất
Để hiện thực hóa các mục tiêu trên, nhóm đề xuất xây dựng MediTwin – nền tảng chăm sóc sức khỏe cá nhân và gia đình, trong đó dữ liệu được xem là tài sản cốt lõi của hệ thống. Khác với các ứng dụng chỉ cung cấp các chức năng đơn lẻ như nhắc uống thuốc hoặc tra cứu thông tin thuốc, MediTwin hướng đến việc thu thập, chuẩn hóa, liên kết và khai thác dữ liệu phát sinh trong toàn bộ quá trình chăm sóc sức khỏe nhằm hỗ trợ người dùng chăm sóc sức khỏe thuận tiện nhất.

Giải pháp được xây dựng dựa trên bốn nhóm chức năng chính:
1. **Thu thập và số hóa dữ liệu thông qua công nghệ AI**: Người dùng có thể quét đơn thuốc để hệ thống tự động trích xuất thông tin, đồng thời lưu trữ kết quả xét nghiệm, lịch tiêm chủng và lịch sử sử dụng thuốc trên cùng một nền tảng. Việc chuẩn hóa dữ liệu giúp giảm thao tác nhập liệu, hạn chế sai sót và hình thành nguồn dữ liệu có cấu trúc phục vụ cho các chức năng tiếp theo.
2. **Hỗ trợ chăm sóc sức khỏe chủ động**: Quản lý thuốc, nhắc uống thuốc, nhắc lịch tiêm chủng, tra cứu thông tin thuốc và trợ lý AI hỗ trợ tư vấn thông tin sức khỏe. Dựa trên dữ liệu đã được thu thập và chuẩn hóa, trợ lý AI có thể giải đáp các câu hỏi thường gặp về thuốc, hướng dẫn sử dụng, giải thích kết quả xét nghiệm ở mức cơ bản, cung cấp kiến thức sức khỏe từ các nguồn đáng tin cậy. AI đóng vai trò là công cụ hỗ trợ cung cấp thông tin, không thay thế chẩn đoán hay chỉ định điều trị của bác sĩ.
3. **Chăm sóc sức khỏe gia đình**: Quản lý tủ thuốc gia đình và cơ chế liên kết giữa các thành viên. Hệ thống cho phép theo dõi thuốc dùng chung, kiểm soát hạn sử dụng, đồng thời gửi thông báo đến người thân khi người cao tuổi hoặc bệnh nhân điều trị dài ngày chưa xác nhận uống thuốc đúng thời gian, góp phần nâng cao hiệu quả chăm sóc từ xa.
4. **Nền tảng cộng đồng**: Kết nối người dùng với bác sĩ và những người có cùng mối quan tâm về sức khỏe, tạo môi trường trao đổi kiến thức và chia sẻ kinh nghiệm từ các nguồn thông tin đáng tin cậy.

*Điểm cốt lõi của MediTwin nằm ở việc kết nối các nguồn dữ liệu vốn rời rạc thành một hệ thống thống nhất, từ đó chuyển đổi dữ liệu thành các giá trị thiết thực.*

#### 6.2. Hạn chế của giải pháp
* **Phụ thuộc vào chất lượng dữ liệu đầu vào**: Nếu hình ảnh không rõ nét, thông tin không đầy đủ hoặc người dùng nhập sai, kết quả nhận diện và phân tích có thể bị ảnh hưởng.
* **Khả năng nhận diện đơn thuốc viết tay**: Mặc dù OCR kết hợp AI xử lý tốt các biểu mẫu in, vẫn gặp nhiều khó khăn với đơn thuốc viết tay, chữ khó đọc hoặc sử dụng nhiều ký hiệu chuyên môn.
* **Phụ thuộc vào mức độ tương tác của người dùng**: Nếu người dùng không thường xuyên cập nhật đơn thuốc, xác nhận lịch uống thuốc thì dữ liệu sẽ không đầy đủ.
* **Yêu cầu cao về bảo mật và quyền riêng tư**: Dữ liệu sức khỏe là dữ liệu nhạy cảm, đòi hỏi mã hóa, phân quyền và tuân thủ nghiêm ngặt quy định bảo vệ dữ liệu cá nhân.
* **Giới hạn trong khả năng tích hợp dữ liệu y tế**: Phiên bản hiện tại chủ yếu quản lý dữ liệu do người dùng cung cấp, chưa kết nối trực tiếp tự động với hệ thống bệnh viện/EHR quốc gia.

#### 6.3. Khả năng mở rộng
* **Mở rộng quản lý dữ liệu y tế**: Bổ sung chức năng lưu trữ hồ sơ khám bệnh, lịch sử điều trị, chẩn đoán bác sĩ, chẩn đoán hình ảnh.
* **Phân tích và dự báo nâng cao**: Phát hiện nguy cơ quên thuốc, đánh giá mức độ tuân thủ điều trị, đưa ra khuyến nghị cá nhân hóa.
* **Xây dựng hệ sinh thái y tế số**: Kết nối với bệnh viện, phòng khám, nhà thuốc (tìm kiếm bác sĩ, đặt lịch khám, nhắc tái khám trên cùng nền tảng).

---

### 7. Kết quả dự kiến
* **Sản phẩm dự kiến bao gồm**: Prototype, Mobile App, AI Model, Admin Dashboard.
* Nền tảng hoạt động trên thiết bị di động, phát triển theo định hướng Data-Driven Health Platform, tích hợp OCR số hóa tài liệu y tế, AI giải thích thông tin sức khỏe và kết nối gia đình.
* Nền tảng quản trị (Admin Dashboard) giúp quản lý dữ liệu, nội dung và hoạt động hệ thống.

---

### 8. Định hướng phát triển
* Hoàn thiện các chức năng còn thiếu và tối ưu các chức năng hiện có.
* Cải thiện giao diện và trải nghiệm người dùng (UX/UI), đảm bảo thân thiện với người cao tuổi.
* Nâng cao độ chính xác AI & OCR, tối ưu xử lý và chuẩn hóa dữ liệu sức khỏe.
* Tiếp tục mở rộng tính năng quản lý sức khỏe cá nhân và gia đình dựa trên phản hồi thực tế.

---

## PHẦN III: NỘI DUNG CHUYÊN SÂU THEO ĐỊNH HƯỚNG DATA-DRIVEN BUSINESS

### 1. Nguồn dữ liệu dự kiến sử dụng
MediTwin xây dựng **Drug Database** từ nhiều nguồn dữ liệu dược có tính bổ trợ chéo:

| Nhóm dữ liệu | Nguồn dữ liệu | Thông tin khai thác chính |
| :--- | :--- | :--- |
| **Dữ liệu quản lý thuốc** | Cục Quản lý Dược - Bộ Y Tế Việt Nam | Tên thuốc, số đăng ký, nhà sản xuất và thông tin quản lý thuốc |
| **Dữ liệu chuyên môn dược** | Tài liệu hướng dẫn sử dụng thuốc và tài liệu dược học | Chỉ định, chống chỉ định, liều dùng, cách dùng, bảo quản và các thông tin chuyên môn |
| **Dữ liệu dược quốc tế** | DrugBank, DailyMed | Đối chiếu tên thuốc, hoạt chất và bổ sung thông tin dược học phù hợp |
| **Dữ liệu chuẩn hóa** | RxNorm, WHO ATC | Chuẩn hóa tên, mã định danh và phân loại thuốc |

> [!NOTE]
> **Nguyên tắc**: Nguồn dữ liệu được phân quyền theo phạm vi thẩm quyền; dữ liệu chưa có bằng chứng ingest thực tế không được xem là dữ liệu đã hoàn thiện.

---

### 2. Kiến trúc dữ liệu và cơ chế trao đổi giữa các cơ sở dữ liệu

#### Mô hình phân tách cơ sở dữ liệu
Kiến trúc dữ liệu phân tầng gồm 2 CSDL PostgreSQL máy chủ và 1 CSDL SQLite cục bộ trên mobile client:
1. **System Database (PostgreSQL - Server)**:
   - Lưu trữ toàn bộ hồ sơ người dùng, thông tin tài khoản, đơn thuốc, lịch trình uống thuốc, nhật ký xác nhận tuân thủ, thiết lập phân quyền gia đình và lịch sử thay đổi.
   - Nhóm dữ liệu động, chứa thông tin định danh cá nhân (PII) và dữ liệu y tế nhạy cảm. Áp dụng bảo mật đa tầng, mã hóa data-at-rest và kiểm soát truy cập nghiêm ngặt.
2. **Drug Database (PostgreSQL - Server)**:
   - Lưu trữ dữ liệu tham chiếu về dược phẩm: tên thuốc chuẩn, tên biệt dược thương mại, hoạt chất, hàm lượng, dạng bào chế, số đăng ký, chỉ định, chống chỉ định, tên đồng nghĩa.
   - Độc lập hoàn toàn, cập nhật theo chu kỳ từ nguồn dược chính thống mà không ảnh hưởng đến dữ liệu người dùng.
3. **Local Cache Database (SQLite - Mobile Client)**:
   - Lưu trữ cục bộ trên thiết bị di động (Offline-First).
   - Bộ nhớ đệm các loại thuốc người dùng đang sử dụng, lịch trình nhắc nhở sắp tới và bảng ghi thay đổi (change log) chờ đồng bộ.

#### Cơ chế trao đổi dữ liệu logic
* `System Database` không tạo khóa ngoại cứng (foreign key) hay `JOIN` trực tiếp sang `Drug Database`.
* `System Database` chỉ lưu trường `drug_id` như một tham chiếu logic.
* **Backend API** đóng vai trò trung gian: đọc dữ liệu đơn thuốc từ System DB, truy vấn chi tiết `drug_id` từ Drug DB, sau đó tổng hợp kết quả trước khi trả về cho Client.
* Thiết kế này giúp 2 CSDL độc lập vật lý, dễ dàng phân tán và mở rộng.

---

### 3. Cơ chế Online - Offline và đồng bộ dữ liệu
* **Hoạt động khi mất mạng**: Ứng dụng vẫn hoạt động bình thường nhờ SQLite. Nhận thông báo nhắc thuốc đúng giờ, xác nhận đã uống thuốc. Mọi thao tác ghi vào bảng ghi thay đổi cục bộ kèm Timestamp và UUID.
* **Đồng bộ hai chiều theo lô (Batch Sync)**: Khi có mạng, Sync Engine kích hoạt:
  1. Đẩy các bản ghi từ change log cục bộ lên server.
  2. Nhận các thay đổi mới nhất từ server kể từ mốc thời gian đồng bộ trước.
* **Giải quyết xung đột (Conflict Resolution)**: Áp dụng bộ quy tắc nghiệp vụ an toàn tại máy chủ kết hợp lưu vết lịch sử. Xung đột nhạy cảm y tế được đánh dấu để người dùng xác nhận lại, không tự ghi đè thông tin quan trọng.

---

### 4. Phương pháp thu thập và xử lý dữ liệu
Chuỗi xử lý: `Dữ liệu thô` → `Dữ liệu có cấu trúc` → `Dữ liệu chuẩn hóa` → `Dữ liệu được kiểm chứng`.

* **Giai đoạn 1: Thu thập dữ liệu thô và lưu trữ ban đầu** (JSON từ nguồn quản lý dược, PDF HDSD thuốc, CSV/Excel nội bộ; bảo toàn nguyên trạng, kiểm tra tính toàn vẹn bằng SHA-256).
* **Giai đoạn 2: Định danh và kiểm soát dữ liệu trùng lặp** (Tạo băm nội dung kiểm tra tính lũy đẳng idempotency; đối soát theo Số đăng ký).
* **Giai đoạn 3: Trích xuất thông tin từ tài liệu thuốc** (Dùng mẫu nhận diện & NLP bóc tách Chỉ định, Chống chỉ định, Liều dùng, Cách dùng, Tương tác, Bảo quản; giữ link tới tài liệu nguồn).
* **Giai đoạn 4: Chuẩn hóa dữ liệu và ánh xạ danh mục** (Quy đổi hàm lượng về đơn vị chuẩn, ánh xạ dạng bào chế, chuẩn hóa nhà sản xuất & số đăng ký theo quy tắc deterministic có thể kiểm toán).
* **Giai đoạn 5: Lưu trữ dữ liệu chuẩn và quản lý nguồn gốc** (Lưu trữ quan hệ rõ ràng, duy trì lineage truy xuất ngược nguồn; tách riêng các bản ghi bất thường để kiểm tra thủ công).

---

### 5. Thuật toán và mô hình phân tích
1. **Bộ quy tắc xác định (Deterministic Rule Engine)**: Nhận diện & chuẩn hóa thông tin thuốc, tránh tự suy diễn sai lệch y khoa.
2. **Cơ chế băm SHA-256**: Phát hiện trùng lặp dữ liệu và quản lý idempotency.
3. **Tìm kiếm tương đồng Trigram + GIN Index**: Hỗ trợ tra cứu tên thuốc mờ (fuzzy search), gõ không dấu hoặc sai chính tả. P95 Latency đạt `< 3.5 ms`.
4. **Quản lý phiên bản SCD Type 2 (Slowly Changing Dimension Type 2)**: Lưu trữ lịch sử thay đổi thông tin dược phẩm theo thời gian hiệu lực, phục vụ kiểm toán và truy xuất nguồn gốc.
5. **Đánh giá toàn bộ tập dữ liệu**: Đo lường định lượng độ đầy đủ, tính nhất quán, tính toàn vẹn và khả năng truy xuất trên toàn bộ CSDL.

---

### 6. Chỉ số đánh giá hiệu quả

#### 6.1. Độ tin cậy và chống suy diễn
* **Độ chính xác tuyệt đối (Precision - P)**: Mục tiêu `> 98%` (Đảm bảo an toàn y khoa).
* **Độ bao phủ thông tin (Recall - R)**: Mục tiêu `> 90%`.
* **Điểm F1-Score**: Trung bình điều hòa giữa Precision và Recall.

#### 6.2. Toàn vẹn và truy xuất nguồn gốc
* **Tỷ lệ truy vết thành công**: Mục tiêu `100%` (Zero Tolerance cho lỗi mất dấu nguồn gốc).
* **Tỷ lệ nhất quán chuẩn hóa**: Mục tiêu `> 95%`.

#### 6.3. Hiệu năng thuật toán thực tế
* **Độ trễ truy vấn (Trigram + GIN)**: `P95 Latency < 3.5 ms`.
* **Tốc độ xử lý đường ống dữ liệu (ETL Throughput)**: Đo lường khả năng mở rộng.

---

### 7. Kết quả phân tích và Dashboard dự kiến

#### 7.1. Dashboard quản trị dữ liệu dược và vận hành
* **Chất lượng ETL Pipeline**: Thống kê khối lượng nạp, số bản ghi chuẩn hóa, tỷ lệ đối soát, danh sách bản ghi chờ duyệt.
* **Hiệu năng hệ thống**: Latency tìm kiếm, tải OCR, số phiên RAG Chatbot.
* **Xu hướng tra cứu**: Top thuốc tìm kiếm nhiều nhất, từ khóa sai chính tả phổ biến để bổ sung từ điển đồng nghĩa.

#### 7.2. Dashboard theo dõi tuân thủ điều trị (Cá nhân & Gia đình)
* **Chỉ số tuân thủ cá nhân**: Biểu đồ tròn (% uống đúng giờ, uống trễ, bỏ lỡ), điểm số tuân thủ.
* **Biểu đồ chuỗi tuân thủ (Adherence Streak)**: Số ngày liên tục tuân thủ 100%.
* **Chế độ giám sát gia đình**: Màn hình tổng quan real-time theo dõi việc dùng thuốc của các thành viên gia đình với mã màu trực quan.
