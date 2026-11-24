-- CSDL thực hành · Câu 3.4 · Đếm theo từng đối tượng và giữ số 0
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

/*
Từ khóa «với mỗi» yêu cầu giữ mọi đối tượng đủ điều kiện ở bảng cha

1. Chọn bảng cha làm FROM. Nếu đề giới hạn đối tượng cha, ví dụ chỉ hợp
   đồng đã hết hạn, áp điều kiện của cha trong WHERE.
2. LEFT JOIN bảng con. Đặt điều kiện ngày, trạng thái, phương thức của
   dòng con trong ON. Nếu đem điều kiện này ra WHERE, dòng cha không có
   con khớp sẽ bị loại.
3. GROUP BY các cột hiển thị của cha. COUNT(con.Ma) đếm mã con khác NULL.
   Sau LEFT JOIN, COUNT(*) vẫn đếm một dòng khi không có con khớp.
4. Nếu JOIN thêm chi tiết làm một dòng con lặp nhiều lần, đếm từ nguồn
   có đúng một dòng cho mỗi mã cần đếm, hoặc dùng COUNT(DISTINCT con.Ma).
5. Cách khác là SELECT thêm một truy vấn con COUNT(*) tương quan về cha.
   COUNT(*) trong truy vấn con này đếm bảng con và trả về 0 khi rỗng.
*/

DECLARE @DocGia TABLE (MaDG INT PRIMARY KEY, HoTen NVARCHAR(50));
DECLARE @Phieu TABLE (MaPhieu INT PRIMARY KEY, MaDG INT, NgayMuon DATE, DaTra BIT);

INSERT INTO @DocGia VALUES (1, N'Lan'), (2, N'Minh'), (3, N'Hà');
INSERT INTO @Phieu VALUES
    (1, 1, '20230101', 1), (2, 1, '20231231', 1),
    (3, 2, '20230201', 0), (4, 2, '20240101', 1);

-- Với mỗi độc giả, đếm phiếu đã trả được lập trong năm 2023.
SELECT dg.MaDG, dg.HoTen, COUNT(p.MaPhieu) AS SoPhieu
FROM @DocGia AS dg
LEFT JOIN @Phieu AS p
    ON p.MaDG = dg.MaDG
   AND p.DaTra = 1
   AND p.NgayMuon >= '20230101'
   AND p.NgayMuon < '20240101'
GROUP BY dg.MaDG, dg.HoTen
ORDER BY dg.MaDG;
-- Kết quả mẫu. Lan = 2, Minh = 0, Hà = 0.

-- Cách tương đương dùng COUNT trong truy vấn con tương quan.
SELECT dg.MaDG, dg.HoTen,
       (SELECT COUNT(*)
        FROM @Phieu AS p
        WHERE p.MaDG = dg.MaDG
          AND p.DaTra = 1
          AND p.NgayMuon >= '20230101'
          AND p.NgayMuon < '20240101') AS SoPhieu
FROM @DocGia AS dg
ORDER BY dg.MaDG;

/*
Tự kiểm trước khi gửi

- Có một hợp đồng chưa có phiếu, một hợp đồng chỉ có phiếu chưa thanh toán
  và một hợp đồng có ít nhất hai phiếu thỏa điều kiện. Kiểm tra các số đếm.
- Đề 101 kiểm tra thêm một phiếu đã thanh toán tiền mặt.
- Đề 102 kiểm tra thêm một hợp đồng còn hiệu lực có phiếu đã thanh toán.
  Điều kiện «đã hết hạn» áp cho tập hợp đồng ở bảng cha.
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 3.4 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Với mỗi hợp đồng, hãy cho biết số lượng phiếu tính tiền đã được thanh toán bằng phương
-- thức ‘Chuyển khoản’ trong năm 2024. Thông tin hiển thị: Mã hợp đồng, mã cư dân, số
-- lượng. (1 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 3.4 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Với mỗi hợp đồng đã hết hạn, hãy cho biết số lượng phiếu tính tiền trong năm 2024 đã
-- được thanh toán. Thông tin hiển thị: Mã hợp đồng, mã cư dân, số lượng. (1 điểm)

-- BÀI LÀM ĐỀ 102



