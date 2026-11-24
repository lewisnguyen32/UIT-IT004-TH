-- CSDL thực hành · Câu 3.3 · Phép chia và truy vấn tất cả
-- Nguồn bài tập: 2024_2025_HK1_DE THI THUC HANH.pdf
-- Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5.
-- Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

/*
Viết câu «X có liên hệ với tất cả Y trong S» bằng ba tầng

1. Tầng ngoài chọn ứng viên X. Đặt điều kiện áp dụng riêng cho X ở đây.
2. Tầng giữa lấy các Y bắt buộc thuộc tập S. Đặt điều kiện của S ở đây.
3. Tầng trong tìm dòng chứng minh cặp X–Y đã tồn tại. Nối đến mã X từ
   tầng ngoài và mã Y từ tầng giữa.
4. NOT EXISTS bên trong tìm phần tử Y còn thiếu. NOT EXISTS bên ngoài giữ
   X khi danh sách thiếu rỗng. Chỉ cần thiếu một Y thì X bị loại.

Cũng có thể gom nhóm và so COUNT(DISTINCT MaY) với kích thước S. Phải
giới hạn cả hai vế ở cùng S. Nếu S rỗng, hai NOT EXISTS giữ mọi ứng viên
theo định nghĩa «tất cả». Mẫu đếm dùng INNER JOIN bên dưới trả về rỗng khi
S rỗng. Chọn cách viết phù hợp nếu đề hoặc dữ liệu yêu cầu xét trường hợp đó.
*/

DECLARE @HocVien TABLE (MaHV INT PRIMARY KEY);
DECLARE @Mon TABLE (MaMon INT PRIMARY KEY, BatBuoc BIT);
DECLARE @Dat TABLE (MaHV INT, MaMon INT);

INSERT INTO @HocVien VALUES (1), (2), (3);
INSERT INTO @Mon VALUES (10, 1), (20, 1), (30, 0);
INSERT INTO @Dat VALUES (1, 10), (1, 20), (1, 30), (2, 10), (2, 10), (2, 30);

-- Ví dụ. Học viên đã đạt tất cả môn bắt buộc.
SELECT hv.MaHV
FROM @HocVien AS hv
WHERE NOT EXISTS (
    SELECT 1
    FROM @Mon AS m
    WHERE m.BatBuoc = 1
      AND NOT EXISTS (
          SELECT 1
          FROM @Dat AS d
          WHERE d.MaHV = hv.MaHV
            AND d.MaMon = m.MaMon
      )
);
-- Kết quả mẫu là học viên 1.

-- Cùng dữ liệu thử, viết bằng số phần tử của tập.
SELECT d.MaHV
FROM @Dat AS d
JOIN @Mon AS m ON m.MaMon = d.MaMon
WHERE m.BatBuoc = 1
GROUP BY d.MaHV
HAVING COUNT(DISTINCT d.MaMon) = (
    SELECT COUNT(*)
    FROM @Mon AS monBatBuoc
    WHERE monBatBuoc.BatBuoc = 1
);
-- Học viên 2 có hai dòng mã 10 và một môn tự chọn, vẫn thiếu môn 20.

/*
Tự kiểm trước khi gửi

- Đề 101 trả về phiếu. Một phiếu có thêm dịch vụ ngoài tập bắt buộc
  vẫn đạt nếu đã sử dụng đủ các dịch vụ trong tập.
- Đề 102 trả về dịch vụ, còn tập bắt buộc là các phiếu của một ngày.
  Đổi đúng vai trò hai mã. Lọc ngày bằng khoảng từ đầu ngày đến trước
  đầu ngày hôm sau để tính cả phiếu có giờ.
- Tạo một ứng viên đủ, một ứng viên thiếu đúng một phần tử và một ứng
  viên chỉ có phần tử ngoài tập bắt buộc.
*/

-- -----------------------------------------------------------------------------
-- ĐỀ 101 · CÂU 3.3 · TRANG 2 CỦA PDF
-- -----------------------------------------------------------------------------
-- Tìm thông tin các phiếu tính tiền (mã phiếu tính tiền, mã hợp đồng) trong năm 2024 và
-- đã sử dụng tất cả các dịch vụ có đơn giá từ 150,000 VNĐ trở xuống. (1 điểm)

-- BÀI LÀM ĐỀ 101




-- -----------------------------------------------------------------------------
-- ĐỀ 102 · CÂU 3.3 · TRANG 4 CỦA PDF
-- -----------------------------------------------------------------------------
-- Tìm thông tin các dịch vụ (mã, tên dịch vụ) có đơn giá trên 10,000 VNĐ và có trong chi
-- tiết của tất cả các phiếu tính tiền ngày 15/12/2024. (1 điểm)

-- BÀI LÀM ĐỀ 102



