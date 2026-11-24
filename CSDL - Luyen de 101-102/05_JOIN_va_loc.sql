-- CSDL thực hành · Câu 3.1 · JOIN nhiều bảng và lọc dòng
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

/*
Tách đề thành kết quả, đường nối và điều kiện

1. Gạch dưới các cột cần hiển thị. Xác định bảng chứa từng cột đó.
2. Xác định bảng trung gian nối các đối tượng. Dùng bí danh và ghi rõ
   ON khóa ngoại = khóa chính cho từng cạnh trong lược đồ.
3. Viết FROM/JOIN trước. Chạy thử với vài cột mã để kiểm tra từng cặp khớp.
   Sau đó thêm WHERE cho giá, ngày hoặc trạng thái.
4. Chọn đúng ngày theo câu chữ. «Ký … trong năm» dùng ngày ký. Mốc năm
   nên viết >= ngày đầu năm và < ngày đầu năm sau để giữ cả giờ cuối kỳ.
5. Đọc lại cấp độ kết quả. Khi chỉ cần mỗi cặp đối tượng một lần, dùng
   DISTINCT trên các cột cần hiển thị nếu nhiều dòng trung gian có thể trùng.
*/

DECLARE @DocGia TABLE (MaDG INT, HoTen NVARCHAR(50));
DECLARE @Sach TABLE (MaSach INT, TuaSach NVARCHAR(50));
DECLARE @PhieuMuon TABLE (MaDG INT, MaSach INT, NgayMuon DATETIME);

INSERT INTO @DocGia VALUES (1, N'Lan'), (2, N'Minh');
INSERT INTO @Sach VALUES (10, N'SQL căn bản'), (20, N'Đại số quan hệ');
INSERT INTO @PhieuMuon VALUES
    (1, 10, '2023-12-31T18:00:00'),
    (1, 10, '2023-01-04T09:00:00'),
    (2, 20, '2024-01-01T00:00:00');

-- Mỗi cặp độc giả và sách từng mượn trong năm 2023.
SELECT DISTINCT dg.MaDG, dg.HoTen, s.MaSach, s.TuaSach
FROM @PhieuMuon AS pm
JOIN @DocGia AS dg ON dg.MaDG = pm.MaDG
JOIN @Sach AS s ON s.MaSach = pm.MaSach
WHERE pm.NgayMuon >= '20230101'
  AND pm.NgayMuon < '20240101';
-- Kết quả mẫu có một cặp, Lan và sách SQL căn bản.

/*
Tự kiểm trước khi gửi

- Liệt kê các cột đầu ra đúng thứ tự đề. Nếu cùng cư dân và phòng có
  nhiều hợp đồng thỏa, quyết định có cần loại cặp trùng.
- Thử một hợp đồng ký cuối năm 2024 và một hợp đồng ký đầu năm 2025.
- Đề 102 hỏi hợp đồng có trạng thái «Đã hết hạn» và ký trong năm 2024.
  Ngày hết hạn là một cột khác với ngày ký.
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 3.1 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Liệt kê thông tin các phòng trọ (mã, tên phòng) có giá thuê trên 5,000,000 VNĐ cùng với
-- thông tin cư dân (mã, họ tên) đã ký hợp đồng thuê các phòng đó trong năm 2024. (1 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 3.1 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Liệt kê thông tin các cư dân (mã, họ tên) cùng thông tin phòng trọ (mã, tên phòng) mà
-- cư dân đó đã ký hợp đồng với trạng thái hợp đồng ‘Đã hết hạn’ trong năm 2024. (1 điểm)

-- BÀI LÀM ĐỀ 102



