# Lịch sử ôn tập CSDL

## Mốc hiện tại

Cập nhật ngày **25/11/2026** theo xác nhận của người học. Đang luyện **đề 101** trong nhóm đề 1xx. **Đã học tới câu 2.2. Câu 2.3 (trigger) đã thử viết và chạy, còn cần ôn thêm.** Chưa gửi bài làm các câu 3.x.

| Câu đề 101 | Tiến độ và điểm cần nhớ |
|---|---|
| 1 | Đã gửi và được rà soát phần tạo 6 bảng, 6 khóa chính và 5 khóa ngoại. Khóa chính ghép của `CHITIETTTDV` đúng. Bản đã rà thiếu `CUDAN.DiaChi NVARCHAR(100)`. Đề yêu cầu database tên `QLPT`, còn môi trường luyện hiện dùng schema `QLPT` trong `master`. |
| 2.1 | Đã gửi `CHECK (DienTich BETWEEN 10 AND 50)` và được xác nhận đúng. `BETWEEN` lấy cả hai cận. |
| 2.2 | Đã gửi `CHECK (TinhTrangTT IN (...))`. Logic đúng. Đã ôn tiền tố `N` cho chuỗi Unicode và cách thêm `IS NOT NULL` nếu cột phải có giá trị. Chưa xác nhận đã áp dụng hai `CHECK` trên SQL Server. |
| 2.3 | Đã xem ví dụ, gửi trigger và chạy script. Đã đọc lại định nghĩa trên SQL Server. Trigger đang bật với sự kiện `AFTER INSERT`, dùng `inserted`, nối `DICHVU`, kiểm tra thành tiền và `THROW 50001, N'...', 1`. Câu này vẫn cần ôn. |
| 3.1–3.5 | Có tài liệu và dữ liệu mẫu để luyện. Chưa có bài làm gửi chấm. |

## Lịch sử và tài liệu

1. Tổng hợp SQL Server từ các slide Lab02, Lab03, Lab03-PhepChia và Lab04. Lập [bảng tra 6 đề](<Phan tich 6 de CSDL.pdf>) cho các mã 101, 102, 201, 202, 301 và 302.
2. Tạo 9 bài theo từng câu từ 1 đến 3.5. Bản học hiện hành là [thư mục Markdown](<CSDL - Luyen de 101-102 - Markdown/>). Mỗi bài có ví dụ riêng, câu hỏi nguyên văn của đề 101 và 102 cùng khối SQL để làm bài. Các ví dụ phù hợp có tối đa 3 cách trên cùng dữ liệu mẫu. [Bài trigger](<CSDL - Luyen de 101-102 - Markdown/04_Trigger_INSERT_UPDATE.md>) là điểm tiếp tục.
3. Đã hỏi về `ALL`. Với tập so sánh có dòng và không chứa `NULL`, `<= ALL` tương ứng `<= MIN`. Dấu `=` giúp giữ các nhóm đồng hạng nhỏ nhất. Nội dung này nằm ở [bài 3.5](<CSDL - Luyen de 101-102 - Markdown/09_Cuc_Tri_va_Tong_Tien.md>).
4. Khi làm câu 2.3, đã hỏi về căn `OR` dưới `WHERE`, toán tử `<>` và `!=`, ý nghĩa ba tham số của `THROW`, cách sửa trigger bằng `ALTER TRIGGER` và phạm vi của trigger. Trigger DML thuộc schema của bảng. `ON ... AFTER INSERT` xác định bảng và sự kiện kích hoạt.

Nguồn đề và slide gốc nằm trong `C:/Users/phuoc/Downloads`. PDF đề là `2024_2025_HK1_DE THI THUC HANH.pdf`. Đề 101 ở trang PDF 1–2 và đề 102 ở trang PDF 3–4. Các slide gồm `Lab02-CSDL.pptx`, `Lab03-CSDL.pptx`, `Lab03-PhepChia.pptx` và `Lab04-CSDL.pptx`.

- **02/12/2026, cập nhật tài liệu câu 2.3 đề 101 và 102.** Đã thêm nguồn Lab 05 và chuyển ví dụ chính sang `RAISERROR`, `ROLLBACK TRANSACTION`, `RETURN`. Khi ôn tiếp, so sánh `AFTER` với `FOR` và thử câu lệnh làm sai một dòng trong nhiều dòng. Mốc người học xác nhận vẫn là câu 2.2.
- **Câu 1 đề 101/102, rà ví dụ thư viện.** Người học gửi script `ThuVienDemo` để hỏi mẫu đã đủ chưa. Đọc và đối chiếu với bài Markdown cho thấy ví dụ đủ 4 bảng, 4 khóa chính, 3 khóa ngoại và thứ tự tạo bảng hợp lệ. Khi chuyển sang bài thi, áp dụng cấu trúc này cho `QLPT` với đủ 6 bảng, 6 khóa chính và 5 khóa ngoại theo đề, chú ý `CUDAN.DiaChi NVARCHAR(100)` và khóa ghép `CHITIETTTDV(MaPTT, MaDV)`. Chưa có script `QLPT` mới gửi chấm và chưa chạy SQL Server trong lần rà này.
- **Câu 2.3 đề 101/102, cập nhật theo slide _Các cách xử lý Trigger_ của cô Trương Minh Châu.** Đã thêm [lý thuyết Lab 05](<Lab/Lab05/LyThuyet_Trigger.md>) và cập nhật [hướng dẫn Markdown](<CSDL - Luyen de 101-102 - Markdown/04_Trigger_INSERT_UPDATE.md>). Theo tiêu chí ở slide 6–7 và mẫu cột tính toán ở slide 20, `ThanhTien` áp dụng Cách 2. Phát hiện sai qua `INSERTED`, `PRINT` cảnh báo rồi `UPDATE` theo cặp `(MaPTT, MaDV)`. Đề 101 dùng `AFTER INSERT`, đề 102 dùng `AFTER UPDATE`. Đã đối chiếu nguyên văn câu hỏi với đề gốc và kiểm tra sáu ca logic bằng SQLite sau khi chuyển cú pháp. Kết nối SQL Server local bị hết thời gian nên chưa chạy trigger trên server. Người học chưa gửi bài 2.3 mới hoặc xác nhận đã nắm.

## Đề 1 về cho thuê thiết bị trong ảnh

- **25/11/2026, câu f.** Đã soạn lời giải bằng đại số quan hệ mở rộng và SQL theo yêu cầu. Đếm báo cáo sự cố theo `MaTB` qua mọi chi tiết thuê trong lịch sử. Sau đó lọc `NgayNhan` trong năm 2026 và đếm đúng 3 `MaTB` khác nhau đủ điều kiện cho mỗi `MaKHNhan`. Đã kiểm tra logic bằng dữ liệu giả lập trên SQLite. Lần thử kết nối SQL Server local bị hết thời gian nên chưa xác minh trên SQL Server.
- Theo yêu cầu của người học, đã viết lại SQL câu f bằng truy vấn con `IN` thay cho CTE. Đã thử bản viết lại với dữ liệu giả lập trên SQLite.
- Chưa có bài tự làm hoặc xác nhận đã nắm. Khi ôn lại câu f, tự phân biệt phạm vi đếm và giải thích vì sao nhận lặp cùng một thiết bị chỉ tính một lần.

## Bài truy vấn quyết toán thuế

- **02/12/2026, chưa xác định mã đề và số câu.** Người học gửi truy vấn lọc hồ sơ quyết toán năm 2025 có trạng thái chưa hoàn thành và hỏi về cú pháp. Đã rà bằng cách đọc SQL. Cấu trúc hai `NOT EXISTS` và các điều kiện nối qua `MaQT`, `MaLTN` phù hợp với yêu cầu có đủ mọi loại thu nhập chịu thuế. Cần sửa `NOT EXITST`, `NO EXISTS` và viết chuỗi Unicode thành `N'Chưa hoàn thành'` với dấu nháy thẳng. Chưa có đề gốc để đối chiếu và chưa chạy trên SQL Server.
- Khi ôn lại, thử diễn giải `NOT EXISTS` tầng trong là tìm một loại thu nhập còn thiếu, rồi dùng tầng ngoài để giữ hồ sơ không thiếu loại nào. Người học chưa xác nhận đã nắm.
- Cùng ngày, theo yêu cầu của người học đã viết lại bằng `COUNT`. So sánh `COUNT(DISTINCT TN.MaLTN)` của các loại chịu thuế trong từng `MaQT` với `COUNT(*)` của danh mục loại chịu thuế, giả sử `MaLTN` là khóa của danh mục. Đã thử logic trên SQLite với dữ liệu giả lập, gồm thu nhập trùng loại, loại không chịu thuế, hồ sơ thiếu loại, bộ lọc năm và trạng thái, cùng danh mục chịu thuế rỗng. Chưa xác minh trên SQL Server. Khi ôn tiếp, tự giải thích vì sao cần `DISTINCT` ở vế đếm theo hồ sơ.

- Cùng ngày, người học hỏi về `SELECT 1` và `SELECT *` trong `NOT EXISTS`. Đã giải thích cả hai dạng cho cùng kết quả ở hai truy vấn con của bài này vì `NOT EXISTS` chỉ kiểm tra sự tồn tại của dòng thỏa điều kiện. Khi chạy riêng, `SELECT 1` trả hằng số `1` cho mỗi dòng, còn `SELECT *` trả các cột. Chưa có xác nhận của người học.

## Đối chiếu truy vấn thực hành và cuối kỳ

- **15/12/2026.** Đã đọc Đề 1 và Đề 2 trong ba PDF cuối kỳ HK1 năm 2023–2024, 2024–2025 và 2025–2026. Phần SQL đều có a–f, tổng 6 điểm. Câu a–b tương ứng dạng nối bảng và lọc ở câu 3.1 đề thực hành 101/102, có thêm `ORDER BY` ở câu a. Câu c–e lần lượt gần với câu 3.2, 3.4 và 3.3. Câu f kết hợp điều kiện theo lược đồ, có dạng cực trị như câu 3.5 hoặc tính số vé đã đặt và so với sức chứa.
- Bài quyết toán thuế đã hỏi ngày 02/12 khớp **Đề 2 HK1 2025–2026, mục 1.2(e)**. Đề yêu cầu trả `MSTCN`, `HoTen` cho người nộp thuế chưa hoàn thành quyết toán năm 2025 và có thu nhập thuộc tất cả loại chịu thuế. Khi ôn tiếp, thử câu a–b theo mẫu 3.1 rồi làm lại câu e, chú ý cột đầu ra và phạm vi theo `MaQT`. Đây là đối chiếu đề bằng cách đọc. Chưa có bài làm mới, chưa chạy SQL trong phiên này và người học chưa xác nhận mốc mới.
- Cùng ngày, theo câu hỏi tiếp theo, đã gom thành bảy dạng để ôn phần SQL cuối kỳ: truy vấn cơ bản (a–b), phép trừ và phép giao (c), thống kê theo nhóm (d), phép chia (e), cực trị và so sánh kết quả thống kê với ngưỡng (f). Khi luyện câu f, phân biệt tìm cực trị theo từng nhóm, so lượng đặt với sức chứa và kết hợp cực trị với điều kiện về lần đóng tiền đầu tiên. Đây là danh sách ôn đã giải thích, chưa có bài tự làm mới hoặc xác nhận đã nắm.

## Bài thống kê đặt phòng

- **26/12/2026, chưa xác định mã đề và số câu.** Người học gửi truy vấn đếm số lượt đặt đã xác nhận trong năm 2024 hoặc 2025 theo từng phòng. Đọc SQL thấy chọn đúng `LEFT JOIN`, đặt bộ lọc ở `ON`, dùng `COUNT(dp.MaDatPhong)` để giữ số 0 và nhóm theo mã, loại phòng. Cần thêm khóa nối `dp.MaPH = p.MaPH` (giả sử `DATPHONG.MaPH` là khóa ngoại), vì truy vấn hiện gán toàn bộ lượt đủ điều kiện cho mỗi phòng. Chưa tìm được câu gốc trong các đề đã lưu. Đã thử logic trên SQLite với dữ liệu giả lập gồm hai phòng có lượt hợp lệ, một phòng chỉ có lượt bị lọc và một phòng chưa có lượt đặt. Chưa xác minh lược đồ hoặc chạy trên SQL Server. Tiếp theo, viết điều kiện nối khóa trước khi thêm các bộ lọc trong `ON`. Người học chưa gửi bản sửa hoặc xác nhận đã nắm.

## Rà soát Lab 4

- **02/12/2026, kiểm tra độc lập trước khi nộp.** Đã rà phần III câu 1–18 của Quản lý giáo vụ và sáu đề 101, 102, 201, 202, 301, 302 trong `lab4`. Đã đối chiếu cách trình bày và cú pháp với đề gốc và slide Lab 01–04. Hai `NOT EXISTS` cho phép chia, `ALL`, `COUNT(DISTINCT ...)` và `TOP 1 WITH TIES` đều có trong tài liệu đã kiểm tra.
- Đã kiểm tra 48 truy vấn trên SQLite sau khi chuyển cú pháp và thử 10 ca có dữ liệu. Đã kiểm tra thứ tự lọc và tìm cực tiểu ở câu 3.5 đề 201 và 202, cùng trường hợp số đếm bằng 0 ở câu 3.4 đề 301 và 302. SQL Server local chưa kết nối được. Đây là kết quả rà soát bài. Người học chưa xác nhận đã học các câu này.
- **02/12/2026, chỉnh Lab 4 theo yêu cầu.** Đã thay `ISNULL` ở câu 3.4 đề 301 và 302 bằng điều kiện kiểm tra `NULL` và chuỗi rỗng. Đã thêm `CREATE DATABASE QLPT` cho đề 101, 102, 201, 202 và `CREATE DATABASE QLKB` cho đề 301, 302. Sáu đề bỏ câu 2.3. Khi chạy, thực thi lệnh tạo database riêng rồi chọn database tương ứng trước khi chạy phần tạo bảng. File Giáo vụ chỉ chứa 18 truy vấn Phần III, đánh số từ 1 đến 18, và chạy trên database đã có bảng Giáo vụ.
- Đã thử lại hai câu 3.4 với số BHYT `NULL`, chuỗi rỗng và số đếm bằng 0 trên SQLite. Đã thử 18 truy vấn Giáo vụ trên SQLite với lược đồ mẫu, sau đó đối chiếu nội dung các lệnh truy vấn khi gỡ phần tạo bảng và đổi cách đánh số. Chưa chạy trực tiếp trên SQL Server. Mốc học do người học xác nhận vẫn là câu 2.2 đề 101.

- **02/12/2026, kiểm tra lần cuối trước khi nộp Lab 4.** Đã đổi tên sáu file đề theo MSSV được cung cấp và kiểm tra đủ bảy file. Đối chiếu trực tiếp trong file cho thấy Giáo vụ đủ câu 1–18, sáu đề đủ câu 1, 2.1, 2.2 và 3.1–3.5, với đúng tên database. Mốc học do người học xác nhận được theo dõi riêng ở đầu file.

## Lab 5 · Trigger

- **16/12/2026.** Người học xác nhận đã biết cách làm dạng UPDATE. Đã hướng dẫn dạng ROLLBACK qua Bán hàng I.12, xác định bảng bị sửa, viết điều kiện vi phạm và xử lý bằng RAISERROR, ROLLBACK, RETURN. Tiếp theo tự viết hai trigger câu 11. Chưa có bài tự làm dạng ROLLBACK gửi chấm.

- **16/12/2026, ví dụ chọn UPDATE và ROLLBACK.** Đã minh họa qua Bán hàng 12–14, Giáo vụ 16–17, 20 và câu 2.3 đề 101, 202. Khi ôn tiếp, so sánh xóa chi tiết cuối của hóa đơn với xóa chi tiết dịch vụ cuối của phiếu. Chưa có bài tự làm mới.

- **16/12/2026, câu 2.3 sáu đề.** Đã đối chiếu slide 10 Lab05 (ba cách viết ROLLBACK) với slide 6–7, 20 của Các cách xử lý Trigger. Cô hướng dẫn chọn cách xử lý theo ràng buộc. Khi ôn tiếp, phân biệt viết tắt lệnh hoàn tác với yêu cầu tự tính cột. Chưa có mốc tự làm mới.

- **16/12/2026, so sánh câu 2.3 cả sáu đề.** Đã giải thích 101/102 có thể chặn thành tiền nhập sai, còn 201/202/301/302 cần cập nhật tổng ở bảng cha để giữ thao tác thêm hoặc xóa hợp lệ. Khi ôn tiếp, thử xóa chi tiết cuối và tính tổng còn lại bằng 0. Chưa có bài tự làm mới hoặc xác nhận đã nắm.

- **16/12/2026, đề 101 câu 2.3.** Đã phân biệt chặn chi tiết sai bằng `ROLLBACK` với tự tính `ThanhTien` bằng `UPDATE` theo mẫu cột tính toán của cô. Đề yêu cầu tạo ràng buộc khi thêm, không chỉ định cách xử lý sai. Khi ôn tiếp, xét cả trường hợp bỏ trống thành tiền và thêm nhiều dòng. Chưa có bài mới chạy thử hoặc xác nhận đã nắm.

- **16/12/2026, câu 2.3 đề 201.** Người học hỏi về `ROLLBACK <tên bảng>`. Đã giải thích cú pháp `ROLLBACK TRANSACTION` và đối chiếu hai cách trong slide 6–7. Khi ôn tiếp, thử tự giải thích vì sao thêm chi tiết hợp lệ làm thay đổi tổng tiền nên cần cập nhật phiếu. Chưa thực hành mới hoặc xác nhận đã nắm.

- **16/12/2026, kiểm tra đủ bài.** Đã đối chiếu hai PDF đuôi `-3` và bản sáu đề thực hành lưu trong máy. Thư mục `lab5` đủ ba tên file và 23 mục gồm Bán hàng 11–15, Giáo vụ 9, 10, 15–24 và câu 2.3 đề 101, 102, 201, 202, 301, 302. Đã kiểm tra lại cú pháp bằng ScriptDom. Chưa chạy trực tiếp trên SQL Server. Khi thử từng đề, chú ý tách 101 và 201. Người học chưa xác nhận mốc mới.

- **15/12/2026.** Đã soạn ba file theo mẫu `CREATE TRIGGER`, `IF EXISTS`, `PRINT` rồi `UPDATE` cho giá trị tính được, và `RAISERROR`, `ROLLBACK TRANSACTION`, `RETURN` cho ràng buộc cần chặn. [Bán hàng](lab5/qlybanhang_trigger.sql) có Phần I câu 11–15. [Giáo vụ](lab5/qlygiaovu_trigger.sql) có Phần I câu 9, 10 và 15–24. Câu 15 và 22 của Giáo vụ dùng chung bộ trigger kiểm tra lớp đã học xong trước ngày thi. Câu 13 của Bán hàng cảnh báo khi thêm hóa đơn chưa có chi tiết và chặn xóa hoặc chuyển đi chi tiết cuối.
- [Sáu đề ôn tập](lab5/de_on_trigger.sql) có câu 2.3 của các đề 101, 102, 201, 202, 301, 302. Đề 101 và 102 tính `ThanhTien` khi thêm và sửa chi tiết dịch vụ. Đề 201 và 202 tính `SoTienDichVu` khi thêm và xóa chi tiết. Đề 301 và 302 tính `TriGiaDT` khi thêm và xóa chi tiết đơn thuốc. File dùng `QLPT.dbo` và `QLKB.dbo` như lược đồ nộp bài. Khi cài chung, trigger 101 chạy trước trigger 201 để cộng `ThanhTien` đã sửa.
- Đã đối chiếu đề gốc và kiểm tra cú pháp của 36 trigger bằng ScriptDom. Đã thử 50 ca logic bằng SQLite sau khi chuyển cú pháp và mô phỏng `INSERTED`/`DELETED`, gồm lệnh nhiều dòng và xóa chi tiết cuối. SQL Server local hết thời gian kết nối nên chưa chạy trực tiếp các trigger trong ba file. Người học chưa xác nhận thêm mốc học. Khi ôn tiếp, tự xác định ảnh hưởng trên cả bảng cha và bảng con, rồi thử thêm chi tiết sai `ThanhTien` với đề 101/201 và xóa chi tiết cuối với đề 202/302.

- **15/12/2026, rà lại Lab 5 theo phạm vi đã học.** Bản mới thay hướng dẫn chạy chung ở trên. Chạy riêng từng đề 2.3 trên lược đồ tương ứng vì đã bỏ `sp_settriggerorder` ngoài slide, đề 101 và 201 cùng xử lý thêm chi tiết. Đã rút gọn Bán hàng 11–15 và Giáo vụ 9, 10, 15–24. Đã kiểm tra lại cú pháp 36 trigger bằng ScriptDom và thử 8 ca mô phỏng SQLite cho Giáo vụ 18, 20. Chưa chạy bản này trên SQL Server. Khi ôn tiếp, giải thích vì sao sửa điểm lần trước hoặc xóa lần trước có thể làm lần thi sau sai điều kiện. Chưa có xác nhận tiến độ mới.

## Môi trường thực hành đã ghi nhận

- SQL Server local, dùng DBeaver. Các bảng luyện nằm ở `master.QLPT`. Codex đã kết nối bằng Windows Authentication qua `sqlcmd -S lpc:. -E -C -d master`.
- Dữ liệu mẫu đã được thêm và kiểm tra theo điều kiện câu 2 của đề 101 và 102. Có 7 phòng, 5 cư dân, 6 dịch vụ, 10 hợp đồng, 12 phiếu và 36 chi tiết. Có phiếu tháng 11 và 12/2024 cho `HD002`, hợp đồng không có phiếu và cư dân đồng hạng về số hợp đồng.
- Trigger được thấy lần gần nhất là `QLPT.TR_CHITIETTTDV_KiemTraThanhTien` trên bảng `QLPT.CHITIETTTDV` trong `master`. Định nghĩa đọc được dùng `AFTER INSERT` và thông báo `N'...'`. Đây là trạng thái tại lần kiểm tra, nên đối chiếu lại nếu cần dùng trạng thái hiện tại.

## Điểm tiếp tục

- **25/12/2026, bắt đầu đợt ôn thi.** Đã tóm tắt cho người học kiến thức từng câu 1–3.5 của đề 101/102 và điểm khác ở đề 201, 202, 301, 302, dựa trên việc đọc tài liệu và đề gốc. Chưa có bài làm mới, chưa chạy SQL. Mốc xác nhận vẫn là câu 2.2 đề 101. Tiếp theo là tự viết câu 2.3 đề 101, sau đó 3.1–3.5.

- **25/12/2026, ôn lý thuyết câu 3.** Người học hỏi ngoài phép chia còn thiếu phép nào như và, hoặc. Đã đọc slide Lab02, Lab03, Lab03-PhepChia, Lab04 và câu 3 của sáu đề, rồi giải thích bốn phép hợp, giao, trừ, chia cùng JOIN, LEFT JOIN đếm và cực trị. Phép hợp không có trong câu 3 của sáu đề, có ở Quản lý bán hàng Phần III câu 11, 12, 14. Bài Markdown 06 mới có ví dụ UNION tối giản. Đây là phần đã giải thích, chưa có bài tự làm hoặc xác nhận đã nắm. Tiếp theo tự viết 3.1 rồi 3.2 đề 101.

- **25/12/2026, câu 3.1 đề 101.** Người học tự viết và gửi chấm. Đọc SQL thấy đúng hoàn toàn: đủ 4 cột, hai phép nối, lọc `GiaPT > 5000000` và `YEAR(NgayKy) = 2024`, có `DISTINCT`. Góp ý nhỏ là ghi bí danh trước cột trong `WHERE`. Chưa chạy trên SQL Server. Tiếp theo là câu 3.2.

- **25/12/2026, câu 3.2 đề 101, lần 1.** Người học tự chọn đúng `INTERSECT` và tách đúng hai tháng. Đọc SQL thấy cần sửa: `SELECT` để trống cột, thiếu điều kiện `TinhTrangTT` đã thanh toán, mã viết `HD0002` không có nháy thay vì `HD002` trong nháy đơn, `MaHD` mơ hồ vì có ở hai bảng. Nối `HOPDONG` là thừa. Chưa chạy trên SQL Server. Chờ bản sửa.

- **25/12/2026, câu 3.2 đề 101, lần 2.** Người học làm lại và đã sửa đủ năm lỗi của lần 1. Đọc SQL thấy đúng. Còn nối thừa `HOPDONG`, không ảnh hưởng kết quả. Chưa chạy trên SQL Server. Tiếp theo là câu 3.3 (phép chia).

- **25/12/2026, câu 3.3 đề 101.** Người học tự viết phép chia bằng hai `NOT EXISTS`, đúng ngay lần đầu. Đọc SQL thấy đúng vai trò ba lớp, đủ hai điều kiện nối ở lớp trong, năm 2024 đặt ở lớp ngoài và đơn giá đặt ở lớp giữa. Chưa chạy trên SQL Server. Tiếp theo là câu 3.4.

- **25/12/2026, câu 3.4 đề 101.** Người học hỏi vì sao điều kiện của phiếu đặt ở `ON`, tự nêu đúng lý do giữ số 0, rồi tự viết. Đọc SQL thấy logic đúng: `LEFT JOIN`, điều kiện phiếu ở `ON`, `COUNT(ptt.MaPTT)`. Còn một lỗi cú pháp: `GROUP BY MaHD` thiếu bí danh nên mơ hồ, cần `hd.MaHD, hd.MaCD`. Lỗi thiếu bí danh này đã gặp ở câu 3.2 lần 1. Chưa chạy trên SQL Server. Tiếp theo là câu 3.5.

- **Sau phần ôn lý thuyết câu 3, tự kiểm nhận dạng phép (5 câu tự đặt).** Người học tự trả lời đúng hợp, giao, trừ và ba lớp của phép chia. Còn cần bổ sung vế `EXISTS` cho dạng "đã có A nhưng chưa có B" và `LEFT JOIN` cùng `COUNT(DISTINCT ...)` cho dạng "với mỗi". Đã giải thích phép chia khi lớp trong phải nối nhiều bảng và khi tập bắt buộc lấy bằng `DISTINCT`. Chưa gửi SQL. Tiếp theo viết SQL câu tự kiểm 2 và 3, rồi 3.1 và 3.2 đề 101.

- **Giải trực tiếp câu 3.1–3.3 đề 101 theo yêu cầu.** Đã trình bày từng bước và để câu 3.1–3.3 đề 102 cho người học tự viết. Người học chưa gửi SQL và chưa xác nhận đã nắm. Chưa chạy trên SQL Server vì dịch vụ `MSSQLSERVER` đang dừng, ngoài ra lệnh `sqlcmd` ghi ở phần môi trường báo lỗi xung đột `-E` với `-U/-P`. Tiếp theo chấm 3.1–3.3 đề 102.

- **Giải tiếp câu 3.4 và 3.5 đề 101.** Đã trình bày từng bước theo yêu cầu. Người học cho biết đang vừa làm vừa sửa và muốn có note lớn, dễ thấy ngay trước đáp án. Giữ cách trình bày này ở các câu sau. Chưa có SQL gửi chấm, chưa chạy trên SQL Server. Tiếp theo là 3.1–3.5 đề 102.

- **26/12/2026, hướng dẫn chi tiết câu 3.5.** Người học hỏi lại cách làm. Đã giải thích từng bước trên dữ liệu nhỏ cho đề 101, chỉ ra lỗi đếm sau khi nối phiếu, phần đổi sang đề 102 và thứ tự ngược nhau của đề 201, 202. Chưa có SQL gửi chấm, chưa chạy trên SQL Server. Khi ôn tiếp, tự viết 3.5 đề 102 rồi đề 201, 202.

- **27/12/2026, bắt đầu đề thực hành HK1 2025–2026 (`QLRESORT`, đề 101 và 102).** Nguồn: `C:/Users/phuoc/Downloads/DETHI_2025_2026_THUC HANH.pdf`, đề 101 ở trang 1–2, đề 102 ở trang 3–4. Đã đọc đề và đánh giá độ khó, câu khó nhất là 3.4 (hai tầng cực trị) và 3.5 (phép chia với tập chia là top 3). Truy vấn đếm lượt đặt phòng gửi ngày 26/12 khớp câu 3.2 đề 101 này, còn thiếu khóa nối `dp.MaPH = p.MaPH` và cần đối chiếu `ORDER BY SoLanDat DESC`. Chưa có bài làm mới, chưa chạy SQL. Tiếp theo là câu 1 đề 101, chú ý khóa chính ba cột của `CTDICHVU`.

- **27/12/2026, câu 2.1 và 2.2 đề 101 HK1 2025–2026.** Người học tự viết sau khi xem khung chung, dùng `ALTER TABLE ... ADD CONSTRAINT ... CHECK`. Đọc SQL thấy cả hai đúng với đề. Chưa chạy trên SQL Server. Với câu 1, người học chọn khai báo khóa chính, khóa ngoại ở cuối `CREATE TABLE`. Tiếp theo chấm câu 1, sau đó câu 2.3.

- **27/12/2026, câu 2.1 và 2.2 đề 102 HK1 2025–2026.** Người học tự viết, không xem lại bảng gốc nhưng tên thuộc tính đều đúng. Đọc SQL thấy 2.1 đúng. Câu 2.2 đúng phần `LIKE '%@%'`, sai phần không để trống: viết `Email IS NULL` thay vì `Email IS NOT NULL` nên `NULL` vẫn qua được `CHECK`. Chưa chạy trên SQL Server. Khi ôn lại, giải thích vì sao `CHECK` chỉ chặn khi điều kiện là sai. Tiếp theo sửa 2.2 đề 102 và chấm câu 1.

- **27/12/2026, câu 2.3 đề 101 HK1 2025–2026, lần 1.** Người học bỏ qua câu 1 và tự viết trigger sau khi xem khung chung. Đọc SQL thấy đúng bảng, sự kiện `AFTER INSERT, UPDATE`, phép nối `inserted` với `DATPHONG` và phần `RAISERROR`, `ROLLBACK`, `RETURN`. Sai điều kiện: viết `BETWEEN` (trường hợp đúng) trong `IF EXISTS`, cần `NOT BETWEEN`. Chưa chạy trên SQL Server. Khi ôn lại, đọc `IF EXISTS` thành "nếu có dòng sai". Tiếp theo là 2.3 đề 102.

- **27/12/2026, câu 3.1 đề 101 HK1 2025–2026.** Người học tự viết. Đọc SQL thấy đúng ba phép nối, `DISTINCT`, bí danh, lọc thời gian theo `NgayDat` và giá phòng. Thiếu điều kiện `dp.TrangThai` là "Đã xác nhận" (câu 3.2 đề 101 cũ lần 1 cũng từng sót một điều kiện trạng thái). Chưa chạy trên SQL Server. Người học cho biết đã hiểu lỗi ngược điều kiện ở trigger 2.3 và chưa viết 2.3 đề 102. Thứ tự người học chọn: làm đề 25-26, riêng dạng count và cực trị luyện đề cũ 101, 102, 201, 202 (câu 3.4, 3.5) trước. Tiếp theo là 3.1 đề 102, rồi 3.3.

- **27/12/2026, câu 3.1 đề 102 HK1 2025–2026.** Người học tự viết. Đọc SQL thấy đúng bốn phép nối và đủ ba điều kiện, không còn sót điều kiện như 3.1 đề 101. Thiếu `DISTINCT` nên dịch vụ bị lặp. Lọc quý II theo `NgayDat`, trong khi câu chữ đề nghiêng về `NgaySuDung` (đề không ghi rõ cột). Chưa chạy trên SQL Server. Tiếp theo là 3.3 đề 101 và 102.

- **27/12/2026, câu 3.3 đề 101 HK1 2025–2026.** Người học tự chọn hai `EXISTS` thay cho khung `INTERSECT` và viết đúng ngay lần đầu. Đọc SQL thấy đủ điều kiện năm, loại phòng, hai dịch vụ và ngày nhận phòng, truy vấn con nối đúng với đơn ở ngoài. Chưa chạy trên SQL Server. Tiếp theo là 3.3 đề 102 (`EXISTS` và `NOT EXISTS`).

- **27/12/2026, câu 3.2 đề 101 HK1 2025–2026.** Người học tự viết lại sau khi xem khung. Đọc SQL thấy đúng hoàn toàn, đã có khóa nối `dp.MaPH = p.MaPH` từng thiếu ở bản ngày 26/12. Ba cột của `DATPHONG` chưa ghi bí danh, ở câu này không gây lỗi nhưng sang đề 102 `MaDatPhong` sẽ mơ hồ. Chưa chạy trên SQL Server. Người học chọn bỏ qua 3.4 đề cũ để làm thẳng đề 25-26, và chưa viết 3.3 đề 102. Tiếp theo là 3.2 đề 102.

- **27/12/2026, rà các dạng truy vấn.** Đã đọc lại Bán hàng Phần III câu 1–45, Giáo vụ Phần III câu 1–35, câu 3 của sáu đề 24-25 và hai đề 25-26. Sáu dạng đang ôn (nối và lọc, giao và trừ, đếm theo nhóm, cực trị, cực trị hai tầng, phép chia) bao được câu 3 của tám đề, khi học kèm `HAVING`. Dạng có trong lab nhưng chưa thấy ở tám đề: cực trị trong từng nhóm (Bán hàng 43, Giáo vụ 27, 29, 35), lần thi sau cùng (Giáo vụ 17, 32, 34), hợp (Bán hàng 11, 12, 14). Bán hàng 45 cùng dạng 3.4 đề 25-26. Đã giải thích 3.2 đề 102 (`COUNT(DISTINCT tt.MaDatPhong)`) và đưa khung 3.4, người học chưa tự viết hai câu này. File Lab 3 câu 31 gõ sai `KHACHANG`, chưa sửa. Tiếp theo là 3.4 đề 101.

- **27/12/2026, câu 3.4 đề 102 HK1 2025–2026.** Người học tự viết cực trị hai tầng sau khi xem khung, đúng ngay lần đầu. Đọc SQL thấy tầng 1 đếm lượt đặt quý I năm 2025 trực tiếp trên `DATPHONG`, tầng 2 tính tổng `ThanhTien` theo đơn, cả hai có `TOP 1 WITH TIES` và `GROUP BY` đủ cột. Chưa chạy trên SQL Server. Chưa viết 3.4 đề 101. Tiếp theo là 3.4 đề 101, rồi 3.5 (phép chia với `TOP 3`).

- **27/12/2026, câu 3.4 đề 101 HK1 2025–2026, lần 1.** Người học tự viết. Đọc SQL thấy đúng cấu trúc hai tầng, bộ lọc quý III, `GROUP BY` và chiều `ASC`/`DESC`. Cần sửa năm chỗ: tầng 1 dùng `COUNT(SoLuong)` thay vì `SUM(SoLuong)`, tầng 2 thiếu `TOP 1 WITH TIES`, gõ `SELECT DICHVU` thay vì `FROM DICHVU`, sai tên bảng `CHITIETDICHVU` (đúng là `CTDICHVU`), `MaDV` thiếu bí danh ở `WHERE` ngoài nên mơ hồ. Chưa chạy trên SQL Server. Khi ôn lại, phân biệt "số lượt" (`COUNT`) với "tổng số lượng" (`SUM`). Tiếp theo là 3.5.

- **27/12/2026, câu 3.5 đề 101 HK1 2025–2026, chỗ dừng.** Đã giải thích và đưa đáp án theo hai cách: `HAVING COUNT(DISTINCT MaPH) = 3` và hai `NOT EXISTS` với `TOP 3` ở lớp 2. Người học hỏi riêng dạng `NOT EXISTS`, chưa tự viết câu này. Chưa chạy trên SQL Server. **Buổi sau bắt đầu từ 3.5 đề 102** (đổi `MaPH` thành `MaKH`, bỏ "Khu vui chơi"). Còn chưa tự viết ở đề 25-26: câu 1, 2.3 đề 102, 3.2 đề 102, 3.3 đề 102 (phép trừ), và viết lại 3.4 đề 101.

- **16/12/2026, đề 101 và 102, câu 1–3.5.** Người học xác nhận chỉ học cách thêm ràng buộc bằng `ALTER TABLE ... ADD CONSTRAINT`. Đã sửa 9 bài Markdown, dùng mẫu này cho khóa chính, khóa ngoại và CHECK, dùng CREATE TRIGGER ở câu 2.3, thay biến bảng bằng bảng mẫu và viết lại câu 3.5 bằng ALL hoặc TOP 1 WITH TIES. Đã đối chiếu nguyên văn 18 câu với bản trước, kiểm tra cú pháp bằng ScriptDom và thử logic CHECK cùng ví dụ 3.5 sau khi chuyển sang SQLite. Chưa chạy trực tiếp trên SQL Server. Khi ôn lại, tự viết đủ ba dòng ALTER TABLE, ADD CONSTRAINT, CHECK ở câu 2.1 và 2.2 trước khi tiếp tục câu 2.3. Mốc xác nhận vẫn là câu 2.2 đề 101.

Ôn câu 2.3 theo mẫu slide 20. Từ `INSERTED`, nối `DICHVU` lấy đơn giá, dùng `IF EXISTS` tìm thành tiền lệch, rồi giải thích vì sao cập nhật theo cả `MaPTT` và `MaDV`. Thử một lệnh thêm nhiều dòng có một dòng sai ở đề 101. Sau đó chuyển sang `AFTER UPDATE` cho đề 102 và kiểm tra khi thay đổi chỉ số mà giữ nguyên thành tiền.

