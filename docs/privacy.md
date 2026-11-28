# Chính sách quyền riêng tư của SayRemind (BẢN NHÁP)

> Bản nháp viết theo mã nguồn ngày 2026-11-28. Chưa được tư vấn pháp lý, chưa đăng công khai. Chủ ứng dụng phải điền mọi chỗ `[CẦN ĐIỀN]`, đối chiếu điều khoản của nhà cung cấp, rồi bỏ khung này trước khi đăng.

Đơn vị chịu trách nhiệm: `[CẦN ĐIỀN: tên chủ ứng dụng]` · Liên hệ: `[CẦN ĐIỀN: địa chỉ liên hệ]` · Ngày hiệu lực: `[CẦN ĐIỀN]`

SayRemind là ứng dụng Android nhắc hẹn bằng giọng nói và AI.

## 1. Dữ liệu lưu trên máy chủ

| Dữ liệu | Lấy từ đâu | Để làm gì |
|---|---|---|
| Mã tài khoản Google, email, tên, đường dẫn ảnh đại diện | Google, khi bạn đăng nhập (cập nhật lại mỗi lần đăng nhập) | Nhận ra tài khoản. App hiện ảnh (hoặc chữ cái đầu) ở màn danh sách; hiện ảnh, tên, email trong Cài đặt |
| Lịch nhắc: tiêu đề, ghi chú, giờ nhắc, kiểu lặp, đã xong hay chưa, thời điểm tạo và sửa | Bạn nhập, hoặc bạn xác nhận đề xuất của AI | Chức năng nhắc hẹn |
| Cài đặt: giờ tóm tắt, bật / tắt tóm tắt, múi giờ | Bạn chọn; múi giờ của máy do app tự gửi | Tính "hôm nay" và hiểu giờ bạn nói |
| Phiên đăng nhập: mã băm của mã làm mới phiên, thời hạn | Hệ thống | Giữ đăng nhập |
| Số lượt dùng AI mỗi ngày | Hệ thống | Giới hạn 50 lượt mỗi ngày |

Nhật ký máy chủ ghi địa chỉ IP, thời điểm, loại yêu cầu, đường dẫn (có thể chứa mã lịch hoặc khoảng thời gian cần xem), mã kết quả, thông tin trình khách (user agent) và trang giới thiệu nếu có. Code của chúng tôi không ghi nội dung yêu cầu vào nhật ký. Địa chỉ IP cũng được dùng để giới hạn tần suất.

## 2. Giọng nói

- Khi bạn mở màn nói, app dùng **dịch vụ nhận giọng nói có sẵn trên điện thoại** để chuyển lời nói thành chữ. Âm thanh **có thể được gửi tới nhà cung cấp dịch vụ đó** (ví dụ Google hoặc hãng máy), theo chính sách của họ.
- SayRemind không lưu file ghi âm và không gửi âm thanh lên máy chủ của mình.
- Phần chữ (tối đa 500 ký tự) được gửi tới máy chủ SayRemind để xử lý. Máy chủ không lưu nguyên câu này vào cơ sở dữ liệu. Nội dung do AI đề xuất chỉ được lưu thành lịch khi bạn xác nhận. Khi đường giọng nói không đi tiếp được, câu chữ được điền sẵn vào biểu mẫu để bạn sửa và tự lưu.
- Chữ cần đọc to (tiêu đề lịch, câu trả lời, bản tóm tắt) được đưa cho máy đọc văn bản trên điện thoại.

## 3. Dữ liệu gửi cho bên khác

| Bên | Nhận gì | Khi nào |
|---|---|---|
| Google (đăng nhập) | Thao tác đăng nhập qua dịch vụ Google trên máy. Máy chủ dùng thư viện của Google để kiểm tra mã đăng nhập | Khi đăng nhập |
| Google (máy chủ ảnh đại diện) | Yêu cầu tải ảnh theo đường dẫn Google đã cấp; như mọi yêu cầu mạng, máy chủ ảnh thấy địa chỉ IP và thông tin trình khách. App không gửi mã đăng nhập SayRemind kèm theo | Khi app hiện ảnh đại diện |
| Supabase (cơ sở dữ liệu) | Dữ liệu trong bảng ở mục 1 | Khi bạn dùng app |
| Railway (dự kiến dùng để chạy máy chủ) | Máy chủ chạy ở đây nên yêu cầu và nhật ký đi qua hạ tầng của họ | Khi bạn dùng app |
| Google Gemini (AI), khi bạn nói một câu | Câu chữ bạn nói; ngày giờ hiện tại và múi giờ; tối đa 100 lịch chưa xong gần hiện tại nhất, trong khoảng từ 7 ngày trước tới 31 ngày tới (mã lịch, tiêu đề, giờ, kiểu lặp, lần nhắc kế tiếp) | Mỗi lệnh giọng nói |
| Google Gemini, khi tóm tắt | Ngày hôm nay; tiêu đề và giờ của tối đa 100 việc trong ngày | Mỗi lần tải màn tóm tắt mà hôm đó có lịch |
| Nhà cung cấp dịch vụ nhận giọng nói / đọc văn bản trên máy | Âm thanh bạn nói; chữ cần đọc (tùy dịch vụ) | Khi dùng giọng nói hoặc đọc to |

SayRemind không đưa email, tên, ảnh hay ghi chú đã lưu vào dữ liệu gửi cho Gemini. Nếu bạn nói những thông tin đó trong câu lệnh, hoặc viết vào tiêu đề lịch, chúng sẽ đi cùng câu hoặc tiêu đề.

Google giữ và sử dụng dữ liệu gửi tới Gemini theo điều khoản của gói API đang dùng: `[CẦN ĐIỀN sau khi đọc điều khoản: gói miễn phí hay trả phí, dữ liệu có được dùng để cải thiện sản phẩm hay có người xem không, giữ bao lâu]`.

Nơi đặt máy chủ và cơ sở dữ liệu: `[CẦN ĐIỀN: vùng Supabase và Railway]`.

SayRemind không bán dữ liệu của bạn. App không có quảng cáo và không gắn thư viện phân tích hay theo dõi (các dịch vụ Google và thư viện hệ thống có chính sách riêng).

## 4. Dữ liệu trên điện thoại

- Mã đăng nhập, mã người dùng, cài đặt và một cờ trạng thái dọn dữ liệu, trong kho lưu bảo mật của app.
- Bản lưu tạm lịch và hàng chờ nút "Xong" bấm lúc mất mạng.
- Báo thức và thông báo đã hẹn, có chứa tiêu đề (báo thức chứa cả ghi chú).
- Email, tên và đường dẫn ảnh đại diện (chỉ nhận địa chỉ https), trong kho lưu bảo mật của app, để hiện lại cả khi mất mạng. Bị xóa khi đăng xuất, xóa tài khoản hoặc đổi người dùng; hết phiên thì vẫn còn. App không ghi file ảnh xuống máy, ảnh chỉ nằm tạm trong bộ nhớ khi app đang chạy.
- Hai cờ cho biết bạn đã xem hướng dẫn quyền và hướng dẫn cách dùng.

App được cấu hình để không đưa dữ liệu này vào sao lưu của Android.

**Tiêu đề lịch có thể hiện trên màn hình khóa.** Thông báo của báo thức đang kêu hiện tiêu đề và ghi chú. Thông báo lỡ hẹn và tóm tắt sáng chỉ được giấu khi bạn cài điện thoại ẩn nội dung nhạy cảm trên màn khóa. Khi kêu, báo thức đọc to tiêu đề. Thư viện báo thức có thể ghi tiêu đề, ghi chú vào nhật ký hệ thống trên máy.

## 5. Quyền Android và lý do

| Quyền | Lý do |
|---|---|
| Micro | Nghe câu bạn nói ở màn nói |
| Thông báo | Báo thức, lỡ hẹn, tóm tắt sáng |
| Báo thức chính xác, hiện toàn màn hình, rung, giữ máy thức, dịch vụ nền phát âm thanh, chạy lại sau khởi động | Để chuông kêu đúng giờ, kể cả khi khóa màn hình |
| Bỏ tối ưu pin | Để hệ điều hành ít tắt app |
| Internet | Đồng bộ lịch và gọi AI |
| Truy cập chính sách thông báo | Do thư viện báo thức khai kèm; mã của SayRemind không có bước xin bạn cấp quyền này |

## 6. Thời gian giữ và cách xóa

- Lịch bạn xóa được xóa khỏi cơ sở dữ liệu ngay.
- Lịch đã đánh dấu xong **vẫn được lưu** cho tới khi bạn xóa tài khoản (app không còn hiển thị chúng).
- Tài khoản, cài đặt và số lượt AI được giữ cho tới khi bạn xóa tài khoản.
- Phiên đăng nhập bị xóa khi đăng xuất (có mạng), khi được làm mới, hoặc khi xóa tài khoản. Phiên bỏ không đã hết hạn hiện chưa được tự động dọn.
- Nhật ký máy chủ và bản sao lưu của nhà cung cấp: `[CẦN ĐIỀN thời gian giữ theo gói Railway và Supabase]`.

**Xóa tài khoản:** trong app, vào Cài đặt, chọn xóa tài khoản và xác nhận hai bước. Máy chủ xóa tài khoản cùng phiên, lịch, cài đặt, số lượt AI; app xóa dữ liệu và báo thức trên máy đó. Việc này không xóa ngay dữ liệu trong nhật ký, bản sao lưu của nhà cung cấp, hay dữ liệu Google đã nhận theo điều khoản của họ. Nếu mạng đứt đúng lúc xóa, hãy mở lại app để kiểm tra. Máy khác đang đăng nhập cùng tài khoản không bị xóa dữ liệu từ xa ngay: hãy đăng xuất hoặc gỡ app trên máy đó.

Không còn dùng được app: yêu cầu xóa qua `[CẦN ĐIỀN: trang web hướng dẫn xóa tài khoản và địa chỉ liên hệ]`.

**Đăng xuất** xóa dữ liệu và báo thức trên máy; dữ liệu trên máy chủ vẫn còn. Đăng xuất lúc mất mạng thì phiên trên máy chủ còn tới khi hết hạn (tối đa 30 ngày). Khi phiên **hết hạn** (bạn không tự đăng xuất), dữ liệu và báo thức vẫn ở trên máy để chuông tiếp tục kêu.

## 7. Bảo vệ dữ liệu

Bản phát hành của app chỉ kết nối máy chủ qua HTTPS. Máy chủ chỉ lưu mã băm của mã làm mới phiên. Mỗi người chỉ truy cập được lịch của mình qua app. Không hệ thống nào an toàn tuyệt đối.

## 8. Trẻ em, thay đổi, liên hệ

- Độ tuổi áp dụng: `[CẦN ĐIỀN, khớp với khai báo trên Play Console]`.
- Khi chính sách đổi, bản mới được đăng tại `[CẦN ĐIỀN: địa chỉ trang]` kèm ngày hiệu lực.
- Liên hệ: `[CẦN ĐIỀN: địa chỉ liên hệ]`.
