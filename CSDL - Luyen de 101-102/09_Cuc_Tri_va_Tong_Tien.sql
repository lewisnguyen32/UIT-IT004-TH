-- CSDL thực hành · Câu 3.5 · Cực trị theo nhóm rồi lọc tổng tiền
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

/*
Đọc «trong các X có số lần … nhất, tìm X có tổng tiền …»

1. Tính số lần theo từng X từ bảng phát sinh sự kiện. Chú ý có cần tính 0
   cho đối tượng chưa từng phát sinh không. Nếu xét cả 0, bắt đầu từ bảng
   đối tượng rồi LEFT JOIN và COUNT(khóa của sự kiện).
2. Tính tổng tiền ở một truy vấn khác. Chỉ lấy chứng từ đúng trạng thái và
   đúng kỳ. Chọn cột tổng thanh toán phù hợp theo lược đồ.
3. Xác định nhóm nhiều nhất hoặc ít nhất từ kết quả bước 1. Dùng
   WHERE SoLan = (SELECT MAX(SoLan) FROM SoLan) hoặc MIN cho ít nhất.
   Cách khác là TOP (1) WITH TIES, ORDER BY SoLan DESC/ASC. Chỉ dùng tiêu
   chí cực trị trong ORDER BY của TOP để giữ đủ các dòng đồng hạng.
4. Sau khi chọn nhóm cực trị, nối tới tổng tiền và áp ngưỡng. Nếu lọc
   tổng tiền trước, nhóm dùng để tìm cực trị đã thay đổi.
5. Khi một sự kiện nối được nhiều chứng từ, số dòng sẽ nhân lên. Tách
   truy vấn đếm khỏi truy vấn tính tiền để mỗi phép tính dùng đúng cấp.
*/

DECLARE @DocGia TABLE (MaDG INT PRIMARY KEY, HoTen NVARCHAR(50));
DECLARE @LuotMuon TABLE (MaLuot INT PRIMARY KEY, MaDG INT);
DECLARE @PhieuThu TABLE (MaThu INT PRIMARY KEY, MaLuot INT, NgayThu DATE, SoTien MONEY);

INSERT INTO @DocGia VALUES (1, N'Lan'), (2, N'Minh'), (3, N'Hà'), (4, N'An');
INSERT INTO @LuotMuon VALUES (11, 1), (12, 1), (21, 2), (22, 2), (31, 3);
INSERT INTO @PhieuThu VALUES
    (1, 11, '20230101', 60), (2, 11, '20230201', 20), (3, 21, '20230301', 35),
    (4, 31, '20230401', 150), (5, 22, '20240101', 90);

-- Trong các độc giả mượn nhiều lượt nhất, tìm người đã nộp hơn 50 trong 2023.
;WITH SoLan AS (
    SELECT lm.MaDG, COUNT(*) AS SoLuot
    FROM @LuotMuon AS lm
    GROUP BY lm.MaDG
),
TienTheoDocGia AS (
    SELECT lm.MaDG, SUM(pt.SoTien) AS TongTien
    FROM @LuotMuon AS lm
    JOIN @PhieuThu AS pt ON pt.MaLuot = lm.MaLuot
    WHERE pt.NgayThu >= '20230101' AND pt.NgayThu < '20240101'
    GROUP BY lm.MaDG
),
NhomNhieuNhat AS (
    SELECT MaDG
    FROM SoLan
    WHERE SoLuot = (SELECT MAX(SoLuot) FROM SoLan)
)
SELECT dg.MaDG, dg.HoTen
FROM NhomNhieuNhat AS n
JOIN @DocGia AS dg ON dg.MaDG = n.MaDG
JOIN TienTheoDocGia AS t ON t.MaDG = n.MaDG
WHERE t.TongTien > 50;
-- Lan và Minh cùng có 2 lượt. Chỉ Lan đạt ngưỡng tiền, dù Hà nộp nhiều hơn Lan.

/*
Tự kiểm trước khi gửi

- Giới hạn «năm 2024» nằm trong phần tính tiền. Kiểm tra thêm hợp đồng
  ký ngoài 2024 để thấy bước đếm hợp đồng và tính tiền khác nhau.
- Thử hai cư dân đồng hạng, nhưng chỉ một cư dân vượt ngưỡng. Thêm một
  cư dân có tổng tiền cao nhưng không thuộc nhóm cực trị.
- Thử thêm nhiều phiếu cho cùng một hợp đồng. Số lần ký phải giữ nguyên.
- Ở đề 102, nếu dữ liệu chứa cư dân chưa từng ký hợp đồng, ghi rõ bạn
  xếp hạng trên toàn bộ cư dân hay trên các cư dân đã ký. Hai tập có
  thể cho giá trị nhỏ nhất khác nhau.
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 3.5 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Trong các cư dân có số lần ký hợp đồng nhiều nhất, tìm cư dân (mã, họ tên) có tổng số
-- tiền đã thanh toán trong năm 2024 nhiều hơn 15,000,000 VNĐ. (1 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 3.5 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Trong các cư dân có số lần ký hợp đồng ít nhất, tìm cư dân (mã, họ tên) có tổng số tiền
-- đã thanh toán trong năm 2024 nhiều hơn 5,000,000 VNĐ. (1 điểm)

-- BÀI LÀM ĐỀ 102



