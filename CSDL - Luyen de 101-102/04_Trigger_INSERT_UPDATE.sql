-- CSDL thực hành · Câu 2.3 · Trigger kiểm tra dữ liệu qua hai bảng
-- Nguồn cú pháp: ../tmp/Lab05-CSDL.pptx, slide 4–16
-- Ví dụ nằm trong chú thích để có thể chọn và chạy riêng từng batch.

/*
Cú pháp Lab 05

- CREATE TRIGGER schema.TenTrigger ON schema.TenBang
  AFTER hoặc FOR, theo sau là INSERT, UPDATE hoặc DELETE.
- AFTER và FOR có cùng ý nghĩa. Có thể liệt kê nhiều sự kiện cùng bảng.
- INSERT dùng inserted, DELETE dùng deleted, UPDATE có cả giá trị mới
  ở inserted và giá trị cũ ở deleted. Các bảng ảo có thể có nhiều dòng.
- IF EXISTS kiểm tra có bất kỳ dòng vi phạm. Với ràng buộc phải tồn tại
  một dòng liên quan, dùng NOT EXISTS theo từng dòng. Biến vô hướng lấy
  từ inserted chỉ giữ một bộ giá trị.
- RAISERROR(N'Thông báo', 16, 1) báo lỗi. ROLLBACK TRANSACTION hoàn tác
  giao dịch hiện tại. RETURN thoát khỏi trigger. PRINT dùng để quan sát.
- CREATE TRIGGER và ALTER TRIGGER cần batch riêng. Trong SSMS có thể dùng
  GO. Trong DBeaver, chọn và chạy cả định nghĩa trigger như một câu lệnh.
- Câu 2.3 đề 101 kiểm tra thêm chi tiết. Đề 102 kiểm tra sửa chi tiết.
  Cả hai lấy giá trị mới từ inserted. Xem bảng tầm ảnh hưởng ở bản Markdown.
- Kiểm tra ThanhTien cùng kiểu MONEY với kết quả nhân đã CONVERT. Xét NULL
  riêng khi các cột bắt buộc có giá trị.
- Bản ôn trước dùng THROW. Lab 05 minh họa bộ ba lệnh ở ví dụ dưới.
*/

-- Chuẩn bị bảng và dữ liệu mẫu trong database luyện tập.
-- CREATE TABLE dbo.LOP_DEMO (
--     MaLop INT PRIMARY KEY,
--     SiSoToiDa INT NOT NULL
-- );
--
-- CREATE TABLE dbo.DANGKY_DEMO (
--     MaDK INT PRIMARY KEY,
--     MaLop INT NOT NULL REFERENCES dbo.LOP_DEMO(MaLop),
--     SoCho INT NOT NULL
-- );
--
-- INSERT INTO dbo.LOP_DEMO (MaLop, SiSoToiDa) VALUES (1, 30), (2, 24);
-- INSERT INTO dbo.DANGKY_DEMO (MaDK, MaLop, SoCho) VALUES (1, 1, 20), (2, 2, 15);
-- GO

-- Cách 1. Chạy khối CREATE TRIGGER này cùng một batch.
-- CREATE TRIGGER dbo.TR_DangKyDemo_GioiHan
-- ON dbo.DANGKY_DEMO
-- AFTER INSERT, UPDATE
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
--         RAISERROR(N'Số chỗ vượt giới hạn của lớp.', 16, 1);
--         ROLLBACK TRANSACTION;
--         RETURN;
--     END;
-- END;
-- GO

-- Cách 2. Chạy khối ALTER TRIGGER để thay định nghĩa của cách 1.
-- ALTER TRIGGER dbo.TR_DangKyDemo_GioiHan
-- ON dbo.DANGKY_DEMO
-- FOR INSERT, UPDATE
-- AS
-- BEGIN
--     SET NOCOUNT ON;
--
--     IF EXISTS (
--         SELECT 1
--         FROM inserted AS i
--         WHERE EXISTS (
--             SELECT 1
--             FROM dbo.LOP_DEMO AS l
--             WHERE l.MaLop = i.MaLop
--               AND i.SoCho > l.SiSoToiDa
--         )
--     )
--     BEGIN
--         RAISERROR(N'Số chỗ vượt giới hạn của lớp.', 16, 1);
--         ROLLBACK TRANSACTION;
--         RETURN;
--     END;
-- END;
-- GO

-- Chạy từng lệnh thử riêng. Lệnh gặp vi phạm bị hoàn tác và dừng batch.
-- UPDATE dbo.DANGKY_DEMO SET SoCho = 30 WHERE MaDK = 1;  -- Hợp lệ.
-- UPDATE dbo.DANGKY_DEMO SET SoCho = 25;  -- Lớp 2 vi phạm, cả lệnh bị hủy.
-- INSERT INTO dbo.DANGKY_DEMO (MaDK, MaLop, SoCho) VALUES (3, 2, 25);  -- Vi phạm.
-- INSERT INTO dbo.DANGKY_DEMO (MaDK, MaLop, SoCho) VALUES (3, 2, 24);  -- Hợp lệ.
-- SELECT MaDK, MaLop, SoCho FROM dbo.DANGKY_DEMO ORDER BY MaDK;
-- DROP TRIGGER dbo.TR_DangKyDemo_GioiHan;  -- Xóa trigger mẫu khi cần.

/*
Tự kiểm trước khi gửi

- Đề 101 thử thêm một dòng đúng, một dòng sai, rồi thêm nhiều dòng với
  ít nhất một dòng sai. Kiểm tra toàn bộ lệnh vi phạm bị hủy.
- Đề 102 thử sửa thành sai, sau đó sửa thành bộ giá trị mới hợp lệ.
- Chạy SELECT ở batch riêng sau lệnh thử vi phạm.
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



