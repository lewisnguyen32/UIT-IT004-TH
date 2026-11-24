-- CSDL thực hành · Câu 2.3 · Trigger kiểm tra dữ liệu qua hai bảng
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Ví dụ trigger nằm trong chú thích. Các câu lệnh tạo trigger cần batch riêng.

/*
Khi công thức cần dữ liệu ở bảng khác

CHECK thông thường dùng biểu thức kiểm tra dòng trong một bảng. Câu 2.3
yêu cầu trigger vì cần lấy đơn giá ở bảng được tham chiếu.

1. Đặt trigger trên bảng phát sinh thao tác. CREATE TRIGGER phải bắt đầu
   một batch. Chạy USE QLPT và GO trước khi chạy đoạn tạo trigger.
2. AFTER INSERT chạy sau khi thêm. AFTER UPDATE chạy sau khi sửa.
   inserted chứa các dòng mới ở cả hai thao tác. deleted chứa các dòng cũ
   nếu UPDATE. Chỉ kiểm tra công thức ở giá trị mới thì đọc inserted.
3. Trigger chạy một lần cho mỗi lệnh, kể cả khi lệnh tác động nhiều dòng.
   Nối toàn bộ inserted với bảng tra cứu. IF EXISTS tìm bất kỳ dòng nào sai,
   rồi THROW để từ chối lệnh. Đừng gán một dòng bất kỳ từ inserted vào biến.
4. So sánh kết quả ở cùng kiểu với cột lưu. Nếu kết hợp FLOAT và MONEY,
   có thể CONVERT kết quả nhân về MONEY trước khi so sánh. Nếu cột tham gia
   phép tính được phép NULL, xác định cách xử lý NULL để tránh bỏ sót dòng.
5. Với ràng buộc kiểm tra, dữ liệu đúng được giữ nguyên và dữ liệu sai bị
   từ chối. Khi thử, xem cả thông báo lỗi lẫn dữ liệu sau thao tác.

Ví dụ mẫu về đăng ký lớp. Nếu muốn chạy, dùng một CSDL luyện tập và bỏ
chú thích ở đoạn tạo bảng và đoạn tạo trigger. Chạy theo thứ tự bên dưới.
*/

-- CREATE TABLE dbo.LOP_DEMO (
--     MaLop INT PRIMARY KEY,
--     SiSoToiDa INT NOT NULL
-- );
-- CREATE TABLE dbo.DANGKY_DEMO (
--     MaDK INT PRIMARY KEY,
--     MaLop INT NOT NULL REFERENCES dbo.LOP_DEMO(MaLop),
--     SoCho INT NOT NULL
-- );
-- INSERT INTO dbo.LOP_DEMO VALUES (1, 30), (2, 24);
-- INSERT INTO dbo.DANGKY_DEMO VALUES (1, 1, 20), (2, 2, 15);
-- GO
-- CREATE TRIGGER dbo.TR_DangKyDemo_GioiHan
-- ON dbo.DANGKY_DEMO
-- AFTER UPDATE
-- AS
-- BEGIN
--     SET NOCOUNT ON;
--
--     IF EXISTS (
--         SELECT 1
--         FROM inserted AS i
--         JOIN dbo.LOP_DEMO AS l ON l.MaLop = i.MaLop
--         WHERE i.SoCho > l.SiSoToiDa
--     )
--     BEGIN
--         THROW 50001, N'Số chỗ vượt giới hạn của lớp.', 1;
--     END;
-- END;
-- GO
-- UPDATE dbo.DANGKY_DEMO SET SoCho = 30 WHERE MaDK = 1;  -- Hợp lệ.
-- UPDATE dbo.DANGKY_DEMO SET SoCho = 25;  -- Dòng thuộc lớp 2 sai, cả lệnh bị từ chối.
-- SELECT MaDK, MaLop, SoCho FROM dbo.DANGKY_DEMO;

/*
Tự kiểm trước khi gửi

- Đề 101 thử thêm một dòng đúng, một dòng sai, rồi thêm hai dòng trong một
  câu lệnh với chỉ một dòng sai. Kiểm tra cả lệnh cuối bị từ chối.
- Đề 102 thử sửa dữ liệu đúng thành sai, rồi sửa thành một bộ giá trị
  mới thỏa công thức. Kiểm tra bằng SELECT sau mỗi lệnh.
- Viết rõ cột nào là số lượng/chỉ số, cột nào là đơn giá và cột nào là
  thành tiền. Gom phần CREATE TRIGGER của từng đề vào batch riêng.
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 2.3 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Số tiền của mỗi dịch vụ đã sử dụng (ThanhTien) trong chi tiết tính tiền được tính bằng
-- chỉ số đã sử dụng (ChiSoDV) nhân với đơn giá (DonGia) của dịch vụ đó. Hãy viết trigger
-- để tạo ràng buộc trên cho thao tác thêm mới một chi tiết sử dụng dịch vụ. (1 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 2.3 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Số tiền của mỗi dịch vụ đã sử dụng (ThanhTien) trong chi tiết tính tiền được tính bằng
-- chỉ số đã sử dụng (ChiSoDV) nhân với đơn giá (DonGia) của dịch vụ đó. Hãy viết trigger
-- để tạo ràng buộc trên cho thao tác sửa một chi tiết sử dụng dịch vụ. (1 điểm)

-- BÀI LÀM ĐỀ 102



