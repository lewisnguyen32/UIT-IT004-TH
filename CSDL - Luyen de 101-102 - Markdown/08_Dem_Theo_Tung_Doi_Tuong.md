# CSDL thực hành · Câu 3.4 · Đếm theo từng đối tượng và giữ số 0

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Trong CSDL luyện tập, chạy một lần các lệnh tạo bảng, thêm khóa (nếu có) và nhập dữ liệu mẫu. Sau đó có thể chạy lại từng truy vấn `SELECT`. Khi làm đề, chọn CSDL `QLPT` của bài 01.

## Từ khóa «với mỗi» yêu cầu giữ mọi đối tượng đủ điều kiện ở bảng cha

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

## Ví dụ SQL

```sql
CREATE TABLE DocGia34 (
    MaDG INT NOT NULL,
    HoTen NVARCHAR(50)
);

ALTER TABLE DocGia34
ADD CONSTRAINT PK_DocGia34
PRIMARY KEY (MaDG);

CREATE TABLE Phieu34 (
    MaPhieu INT NOT NULL,
    MaDG INT,
    NgayMuon DATE,
    DaTra BIT
);

ALTER TABLE Phieu34
ADD CONSTRAINT PK_Phieu34
PRIMARY KEY (MaPhieu);

INSERT INTO DocGia34 VALUES (1, N'Lan'), (2, N'Minh'), (3, N'Hà');
INSERT INTO Phieu34 VALUES
    (1, 1, '20230101', 1), (2, 1, '20231231', 1),
    (3, 2, '20230201', 0), (4, 2, '20240101', 1);

-- Cách 1. Với mỗi độc giả, LEFT JOIN rồi đếm phiếu đã trả trong năm 2023.
SELECT dg.MaDG, dg.HoTen, COUNT(p.MaPhieu) AS SoPhieu
FROM DocGia34 AS dg
LEFT JOIN Phieu34 AS p
    ON p.MaDG = dg.MaDG
   AND p.DaTra = 1
   AND p.NgayMuon >= '20230101'
   AND p.NgayMuon < '20240101'
GROUP BY dg.MaDG, dg.HoTen
ORDER BY dg.MaDG;
-- Kết quả mẫu. Lan = 2, Minh = 0, Hà = 0.

-- Cách 2. COUNT trong truy vấn con tương quan.
SELECT dg.MaDG, dg.HoTen,
       (SELECT COUNT(*)
        FROM Phieu34 AS p
        WHERE p.MaDG = dg.MaDG
          AND p.DaTra = 1
          AND p.NgayMuon >= '20230101'
          AND p.NgayMuon < '20240101') AS SoPhieu
FROM DocGia34 AS dg
ORDER BY dg.MaDG;

-- Cách 3. Gom nhóm phiếu trước, rồi LEFT JOIN bảng kết quả với độc giả.
SELECT dg.MaDG, dg.HoTen, ISNULL(t.SoPhieu, 0) AS SoPhieu
FROM DocGia34 AS dg
LEFT JOIN (
    SELECT p.MaDG, COUNT(*) AS SoPhieu
    FROM Phieu34 AS p
    WHERE p.DaTra = 1
      AND p.NgayMuon >= '20230101'
      AND p.NgayMuon < '20240101'
    GROUP BY p.MaDG
) AS t ON t.MaDG = dg.MaDG
ORDER BY dg.MaDG;
-- Cả ba cách cho Lan = 2, Minh = 0, Hà = 0.
```

## Hàm tập hợp và HAVING

| Cú pháp trong Lab03, slide 4–10 | Ý nghĩa |
|---|---|
| `COUNT(*)` | Đếm mọi dòng trong nhóm. |
| `COUNT(Cot)` | Đếm dòng mà `Cot` khác `NULL`. |
| `COUNT(DISTINCT Cot)` | Đếm số giá trị khác nhau, bỏ `NULL`. |
| `SUM(Cot)`, `AVG(Cot)` | Tính tổng và trung bình, bỏ `NULL`. Dùng `AVG(Cot * 1.0)` để giữ phần thập phân khi cột kiểu `INT`. |
| `MIN(Cot)`, `MAX(Cot)` | Lấy giá trị nhỏ nhất và lớn nhất trong nhóm, bỏ `NULL`. |
| `GROUP BY Cot` | Lập một nhóm cho mỗi giá trị. Các cột chọn trực tiếp trong `SELECT` cũng cần có trong `GROUP BY`. |
| `HAVING COUNT(*) >= 2` | Giữ những nhóm đã gom có từ hai dòng. Lọc dữ liệu đầu vào bằng `WHERE` trước khi gom. |

Truy vấn con dùng như bảng trong `FROM` hoặc `JOIN` cần bí danh, ví dụ `) AS t`. Đặt tên cột tính toán trong truy vấn con để truy vấn ngoài tham chiếu được, như `t.SoPhieu`. Ở ví dụ trên, `ISNULL` đổi số đếm `NULL` của độc giả không có dòng khớp thành 0.

## CASE đơn giản và CASE tìm kiếm

`CASE BieuThuc WHEN GiaTri THEN KetQua ... END` so sánh bằng. Dạng `CASE WHEN DieuKien THEN KetQua ... END` cho phép dùng khoảng, toán tử logic hoặc kiểm tra `NULL`. SQL Server chọn nhánh `WHEN` đúng đầu tiên. Khi thiếu `ELSE` và không có điều kiện đúng, kết quả là `NULL`. Chọn kiểu dữ liệu tương thích cho các nhánh.

```sql
CREATE TABLE PhieuViDu34 (
    Ma INT,
    Ngay DATE,
    DaTra BIT,
    Phi INT
);

INSERT INTO PhieuViDu34 VALUES
    (1, '20230101', 1, 10), (2, '20230201', 0, 25), (3, '20230301', 1, 20),
    (4, '20240101', 1, NULL);

-- Hai dạng cho cùng nhãn khi DaTra chỉ có giá trị 0 và 1.
SELECT Ma,
       CASE DaTra WHEN 1 THEN N'Đã trả' ELSE N'Chưa trả' END AS Nhan1,
       CASE WHEN DaTra = 1 THEN N'Đã trả' ELSE N'Chưa trả' END AS Nhan2
FROM PhieuViDu34
ORDER BY CASE WHEN DaTra = 0 THEN 0 ELSE 1 END, Ma;

-- Hai cách đếm các phiếu đã trả theo năm và lọc nhóm có ít nhất hai phiếu.
SELECT YEAR(p.Ngay) AS Nam,
       SUM(CASE WHEN p.DaTra = 1 THEN 1 ELSE 0 END) AS SoDaTra1,
       COUNT(CASE WHEN p.DaTra = 1 THEN 1 END) AS SoDaTra2,
       AVG(p.Phi * 1.0) AS PhiTB
FROM PhieuViDu34 AS p
GROUP BY YEAR(p.Ngay)
HAVING SUM(CASE WHEN p.DaTra = 1 THEN 1 ELSE 0 END) >= 2;
-- Riêng năm 2023 đạt ngưỡng. Hai số đếm cùng bằng 2.

-- Có thể dùng cùng biểu thức CASE ở SELECT và GROUP BY.
SELECT CASE DaTra WHEN 1 THEN N'Đã trả' ELSE N'Chưa trả' END AS Nhan,
       COUNT(*) AS SoPhieu
FROM PhieuViDu34
GROUP BY CASE DaTra WHEN 1 THEN N'Đã trả' ELSE N'Chưa trả' END;
```

`CASE` có thể dùng trong `SELECT`, `WHERE`, `GROUP BY`, `ORDER BY` và bên trong hàm tập hợp. Khi viết trong `WHERE`, so sánh giá trị trả về với một giá trị phù hợp. Ví dụ `WHERE (CASE WHEN DaTra = 1 THEN 1 ELSE 0 END) = 1` lọc được các phiếu đã trả.

## Tự kiểm trước khi gửi

- Có một hợp đồng chưa có phiếu, một hợp đồng chỉ có phiếu chưa thanh toán
  và một hợp đồng có ít nhất hai phiếu thỏa điều kiện. Kiểm tra các số đếm.
- Đề 101 kiểm tra thêm một phiếu đã thanh toán tiền mặt.
- Đề 102 kiểm tra thêm một hợp đồng còn hiệu lực có phiếu đã thanh toán.
  Điều kiện «đã hết hạn» áp cho tập hợp đồng ở bảng cha.

## Bài tập từ đề gốc

### Đề 101 · Câu 3.4

*Trang 2 của PDF*

Với mỗi hợp đồng, hãy cho biết số lượng phiếu tính tiền đã được thanh toán bằng phương
thức ‘Chuyển khoản’ trong năm 2024. Thông tin hiển thị: Mã hợp đồng, mã cư dân, số
lượng. (1 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 3.4

*Trang 4 của PDF*

Với mỗi hợp đồng đã hết hạn, hãy cho biết số lượng phiếu tính tiền trong năm 2024 đã
được thanh toán. Thông tin hiển thị: Mã hợp đồng, mã cư dân, số lượng. (1 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
