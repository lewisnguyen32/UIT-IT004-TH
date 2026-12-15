# Ôn tập Cơ sở dữ liệu thực hành

Tài liệu ôn thực hành **IT004 – Cơ sở dữ liệu** tại Trường Đại học Công nghệ Thông tin, ĐHQG-HCM. Nội dung dùng **Microsoft SQL Server (T-SQL)** và tập trung luyện đề **101, 102** trên lược đồ Quản lý phòng trọ.

[Bảng tra 6 đề thực hành](./Phan%20tich%206%20de%20CSDL.pdf) ghi chủ đề của từng câu trong các đề **101, 102, 201, 202, 301 và 302**. Dùng bảng này để chọn bài cần ôn.

## Bắt đầu

1. Kết nối tới SQL Server bằng SQL Server Management Studio (SSMS) hoặc DBeaver.
2. Mở [câu 1](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/01_Tao_CSDL_PK_FK.md) và dùng trang lược đồ trong đề gốc để tạo database thực hành `QLPT`. Đề 101 và 102 dùng chung lược đồ.
3. Mở bài cần luyện trong bảng bên dưới. Đọc ví dụ, chạy các khối SQL cần thử và đối chiếu kết quả. Các ví dụ có nhiều cách viết dùng chung dữ liệu mẫu để dễ so sánh.
4. Tự viết lời giải trong khối **Bài làm đề 101** hoặc **Bài làm đề 102**. Dùng mục **Tự kiểm trước khi gửi** để thử các trường hợp biên.

## Bài luyện đề 101 và 102

| Câu | Bài học |
| --- | --- |
| 1 | [Tạo database, bảng, khóa chính và khóa ngoại](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/01_Tao_CSDL_PK_FK.md) |
| 2.1 | [Ràng buộc khoảng giá trị với `CHECK`](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/02_CHECK_Khoang.md) |
| 2.2 | [Ràng buộc danh sách giá trị với `CHECK`](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/03_CHECK_Danh_Sach.md) |
| 2.3 | [Trigger `INSERT` và `UPDATE` theo Lab 05](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/04_Trigger_INSERT_UPDATE.md) |
| 3.1 | [Nối bảng, lọc và xử lý ngày tháng](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/05_JOIN_va_loc.md) |
| 3.2 | [Phép toán tập hợp và `NOT EXISTS`](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/06_Phep_Giao_va_NOT_EXISTS.md) |
| 3.3 | [Phép chia cho truy vấn “tất cả”](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/07_Phep_Chia.md) |
| 3.4 | [Gom nhóm, đếm và giữ kết quả bằng 0](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/08_Dem_Theo_Tung_Doi_Tuong.md) |
| 3.5 | [Tìm cực trị theo nhóm và lọc theo tổng tiền](./CSDL%20-%20Luyen%20de%20101-102%20-%20Markdown/09_Cuc_Tri_va_Tong_Tien.md) |

## Tài liệu thực hành

- [Bộ bài dạng `.sql`](./CSDL%20-%20Luyen%20de%20101-102/) có thể mở trực tiếp trong trình soạn SQL. Bản Markdown ở bảng trên có thêm phần giải thích cú pháp và các cách viết tương đương.
- **Lab 03 – Quản lý bán hàng** gồm [PDF câu hỏi](./Lab/Lab03/QlyBanHang_Cauhoi-3.pdf) và [script truy vấn](./Lab/Lab03/qlybanhang_buoi03.sql). Script sử dụng lược đồ Quản lý bán hàng.
- **Lab 05 – Trigger** gồm [lý thuyết hai cách xử lý](./Lab/Lab05/LyThuyet_Trigger.md) và [slide của cô Trương Minh Châu](./Lab/Lab05/Lab05-CSDL-CachXuLyTrigger.pptx).

## Nguồn tham khảo

Đề thi thực hành môn Cơ sở dữ liệu, học kỳ 1 năm học 2024–2025, cùng các slide Lab 02, Lab 03, Lab 03 – Phép chia, Lab 04, [Lab 05 – Trigger](./tmp/Lab05-CSDL.pptx) và [Lab 05 – Các cách xử lý Trigger](./Lab/Lab05/Lab05-CSDL-CachXuLyTrigger.pptx) của Trường Đại học Công nghệ Thông tin, ĐHQG-HCM.

