-- CSDL thực hành · Câu 2.1 · CHECK khoảng giá trị
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

/*
Khi đề nói «từ a đến b»

1. Xác định cột bị ràng buộc và bảng chứa cột. Quy tắc áp dụng trên từng
   dòng nên có thể khai báo bằng CHECK.
2. CHECK (Cot BETWEEN a AND b) nhận cả a lẫn b. Dạng tương đương là
   CHECK (Cot >= a AND Cot <= b). Đọc kỹ nếu đề dùng «trên» hoặc «dưới».
3. Có thể viết CHECK trong CREATE TABLE. Nếu bảng đã tạo ở bài 01, dùng
   ALTER TABLE ... ADD CONSTRAINT <tên> CHECK (...).
4. Khi biểu thức là UNKNOWN vì NULL, một CHECK thông thường vẫn chấp nhận
   dòng. Nếu cột bắt buộc có giá trị, khai báo NOT NULL hoặc kiểm tra
   IS NOT NULL ngay trong biểu thức.
5. Khi thêm CHECK vào bảng đang có dữ liệu, SQL Server kiểm tra dữ liệu
   hiện có theo mặc định. Nếu lỗi, tìm các dòng vượt biên trước khi thử lại.
*/

DECLARE @Kho TABLE (SoLuong INT NOT NULL CHECK (SoLuong BETWEEN 1 AND 20));

INSERT INTO @Kho (SoLuong) VALUES (1), (12), (20);
SELECT SoLuong FROM @Kho;  -- Ba giá trị đều hợp lệ.

-- Chạy lại cả ví dụ với một lệnh dưới đây để thấy lỗi ở ngoài khoảng.
-- INSERT INTO @Kho (SoLuong) VALUES (0);
-- INSERT INTO @Kho (SoLuong) VALUES (21);

-- Cú pháp thêm sau khi dbo.KhoDemo đã tồn tại.
-- ALTER TABLE dbo.KhoDemo
-- ADD CONSTRAINT CK_KhoDemo_SoLuong CHECK (SoLuong BETWEEN 1 AND 20);

/*
Tự kiểm trước khi gửi

- Với từng mã đề, thử đúng cận dưới, đúng cận trên, thấp hơn cận dưới
  và cao hơn cận trên. Nếu cột cho phép NULL, thử cả NULL.
- Số trong T-SQL viết liền, ví dụ 1200000, dù đề in 1,200,000 để dễ đọc.
- Với UPDATE, đổi một giá trị đang hợp lệ thành giá trị vượt biên.
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 2.1 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Diện tích của một căn phòng trọ có giá trị từ 10 đến 50 m2. (0.5 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 2.1 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Giá thuê phòng trọ có giá trị trong khoảng từ 500,000 VNĐ đến 20,000,000 VNĐ. (0.5
-- điểm)

-- BÀI LÀM ĐỀ 102



