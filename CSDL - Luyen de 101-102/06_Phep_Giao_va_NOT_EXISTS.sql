-- CSDL thực hành · Câu 3.2 · Phép giao và điều kiện không tồn tại
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

/*
Hai cấu trúc xuất hiện ở câu 3.2

A. «Có ở cả hai nhóm»
   Tạo hai truy vấn cùng trả về mã đối tượng. Ghép bằng INTERSECT. SQL Server
   giữ mỗi mã chung một lần. Nếu cần tên hoặc thông tin khác, lấy từ bảng
   danh mục theo tập mã nhận được. Cùng áp dụng các điều kiện chung ở cả
   hai nhánh, chỉ thay đổi tháng hoặc loại cần giao.

B. «Có A nhưng không có B»
   Bắt đầu từ bảng đối tượng cần trả về. Viết EXISTS cho điều kiện A, rồi
   NOT EXISTS cho B. Cả hai truy vấn con đều phải nối về đúng đối tượng của
   truy vấn ngoài. Sao chép điều kiện chung vào nhánh B nếu B chỉ được xét
   trong phạm vi A. Tách từng nhánh ra kiểm tra khi kết quả bất ngờ.
*/

DECLARE @DocGia TABLE (MaDG INT PRIMARY KEY);
DECLARE @Phieu TABLE (MaPhieu INT PRIMARY KEY, MaDG INT, NgayMuon DATE, DaTra BIT);
DECLARE @ChiTiet TABLE (MaPhieu INT, MaSach INT, QuaHan BIT);

INSERT INTO @DocGia VALUES (1), (2), (3);
INSERT INTO @Phieu VALUES
    (1, 1, '20230102', 1), (2, 2, '20230202', 1), (3, 1, '20230210', 1),
    (4, 3, '20230210', 0), (5, 2, '20230101', 1), (6, 1, '20240107', 1);
INSERT INTO @ChiTiet VALUES
    (1, 10, 0), (2, 10, 1), (2, 20, 0), (3, 20, 0),
    (4, 10, 1), (5, 30, 0), (6, 10, 1);

-- A. Sách có trên phiếu đã trả của cả tháng 1 và tháng 2 năm 2023.
SELECT ct.MaSach
FROM @Phieu AS p
JOIN @ChiTiet AS ct ON ct.MaPhieu = p.MaPhieu
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20230201'
INTERSECT
SELECT ct.MaSach
FROM @Phieu AS p
JOIN @ChiTiet AS ct ON ct.MaPhieu = p.MaPhieu
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230201' AND p.NgayMuon < '20230301';
-- Kết quả mẫu là sách 10.

-- B. Có phiếu đã trả trong năm 2023 và không có sách quá hạn trong các phiếu đó.
SELECT dg.MaDG
FROM @DocGia AS dg
WHERE EXISTS (
    SELECT 1
    FROM @Phieu AS p
    WHERE p.MaDG = dg.MaDG AND p.DaTra = 1
      AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
)
AND NOT EXISTS (
    SELECT 1
    FROM @Phieu AS p
    JOIN @ChiTiet AS ct ON ct.MaPhieu = p.MaPhieu
    WHERE p.MaDG = dg.MaDG AND p.DaTra = 1
      AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
      AND ct.QuaHan = 1
);
-- Kết quả mẫu là độc giả 1. Độc giả 2 có một phiếu sạch và một phiếu lỗi.

/*
Tự kiểm trước khi gửi

- Đề 101 thử một dịch vụ chỉ có trong một tháng, một dịch vụ có ở cả
  hai tháng, và một dịch vụ có dòng chưa thanh toán ở một tháng.
- Đề 102 thử hợp đồng không có phiếu đã thanh toán, hợp đồng có hai phiếu
  đã thanh toán và một phiếu có chỉ số đúng 5, và hợp đồng chỉ có vi phạm
  trong phiếu ngoài năm 2024. Xét phạm vi «phiếu tính tiền đó».
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 3.2 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Liệt kê các dịch vụ (mã, tên dịch vụ) đã được thanh toán trong các phiếu tính tiền của
-- cả hai tháng 11 và tháng 12 năm 2024 cho hợp đồng có mã ‘HD002’. (1 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 3.2 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Tìm các hợp đồng (mã hợp đồng, mã phòng trọ) đã thanh toán các phiếu tính tiền trong
-- năm 2024 nhưng không sử dụng dịch vụ nào có chỉ số từ 5 trở lên trong những chi tiết
-- của phiếu tính tiền đó. (1 điểm)

-- BÀI LÀM ĐỀ 102



