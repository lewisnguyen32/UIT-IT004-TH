# CSDL thực hành · Câu 3.1 · JOIN nhiều bảng và lọc dòng

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Trong CSDL luyện tập, chạy một lần các lệnh tạo bảng, thêm khóa (nếu có) và nhập dữ liệu mẫu. Sau đó có thể chạy lại từng truy vấn `SELECT`. Khi làm đề, chọn CSDL `QLPT` của bài 01.

## Tách đề thành kết quả, đường nối và điều kiện

1. Gạch dưới các cột cần hiển thị. Xác định bảng chứa từng cột đó.
2. Xác định bảng trung gian nối các đối tượng. Dùng bí danh và ghi rõ
   ON khóa ngoại = khóa chính cho từng cạnh trong lược đồ.
3. Viết FROM/JOIN trước. Chạy thử với vài cột mã để kiểm tra từng cặp khớp.
   Sau đó thêm WHERE cho giá, ngày hoặc trạng thái.
4. Chọn đúng ngày theo câu chữ. «Ký … trong năm» dùng ngày ký. Mốc năm
   nên viết >= ngày đầu năm và < ngày đầu năm sau để giữ cả giờ cuối kỳ.
5. Đọc lại cấp độ kết quả. Khi chỉ cần mỗi cặp đối tượng một lần, dùng
   DISTINCT trên các cột cần hiển thị nếu nhiều dòng trung gian có thể trùng.

## Ví dụ SQL

```sql
CREATE TABLE DocGia31 (
    MaDG INT,
    HoTen NVARCHAR(50)
);

CREATE TABLE Sach31 (
    MaSach INT,
    TuaSach NVARCHAR(50)
);

CREATE TABLE PhieuMuon31 (
    MaDG INT,
    MaSach INT,
    NgayMuon DATETIME
);

INSERT INTO DocGia31 VALUES (1, N'Lan'), (2, N'Minh');
INSERT INTO Sach31 VALUES (10, N'SQL căn bản'), (20, N'Đại số quan hệ');
INSERT INTO PhieuMuon31 VALUES
    (1, 10, '2023-12-31T18:00:00'),
    (1, 10, '2023-01-04T09:00:00'),
    (2, 20, '2024-01-01T00:00:00');

-- Cách 1. Mỗi cặp độc giả và sách từng mượn trong năm 2023 bằng JOIN ... ON.
SELECT DISTINCT dg.MaDG, dg.HoTen, s.MaSach, s.TuaSach
FROM PhieuMuon31 AS pm
JOIN DocGia31 AS dg ON dg.MaDG = pm.MaDG
JOIN Sach31 AS s ON s.MaSach = pm.MaSach
WHERE pm.NgayMuon >= '20230101'
  AND pm.NgayMuon < '20240101';
-- Cách 2. Kết bảng bằng dấu phẩy và đặt điều kiện nối trong WHERE.
SELECT DISTINCT dg.MaDG, dg.HoTen, s.MaSach, s.TuaSach
FROM PhieuMuon31 AS pm, DocGia31 AS dg, Sach31 AS s
WHERE dg.MaDG = pm.MaDG
  AND s.MaSach = pm.MaSach
  AND pm.NgayMuon >= '20230101'
  AND pm.NgayMuon < '20240101';

-- Cách 3. Dùng YEAR để lọc năm, vẫn dùng JOIN ... ON để nối.
SELECT DISTINCT dg.MaDG, dg.HoTen, s.MaSach, s.TuaSach
FROM PhieuMuon31 AS pm
JOIN DocGia31 AS dg ON dg.MaDG = pm.MaDG
JOIN Sach31 AS s ON s.MaSach = pm.MaSach
WHERE YEAR(pm.NgayMuon) = 2023;
```

Cả ba cách cho một cặp gồm Lan và sách SQL căn bản. Dùng `JOIN ... ON` để nhìn rõ điều kiện nối. Với cột ngày có chỉ mục, lọc bằng khoảng ngày thường dễ tận dụng chỉ mục hơn gọi `YEAR` trên từng dòng.

## Cú pháp SELECT, WHERE và ORDER BY

Cú pháp tổng quát của Lab02, slide 7–10. Dấu ngoặc vuông ở đây đánh dấu phần tùy chọn.

```text
SELECT [DISTINCT] [TOP (n)] cột_hoặc_biểu_thức
FROM nguồn_dữ_liệu
[WHERE điều_kiện_dòng]
[GROUP BY cột_nhóm]
[HAVING điều_kiện_nhóm]
[ORDER BY cột_hoặc_biểu_thức [ASC | DESC]];
```

- Thứ tự xử lý logic đi từ `FROM` và phép nối đến `WHERE`, `GROUP BY`, `HAVING`, `SELECT`, `DISTINCT`, rồi sắp xếp và lấy `TOP`.
- `SELECT *` lấy mọi cột. `SELECT DISTINCT A, B` bỏ trùng theo **cả cặp** `(A, B)`. Dùng `AS [Tên hiển thị]` khi bí danh có khoảng trắng.
- Toán tử số học gồm `+`, `-`, `*`, `/`, `%`. Ví dụ `7 / 2` ra 3, `7 / 2.0` ra 3.5 và `7 % 2` ra 1.
- `WHERE` hỗ trợ `=`, `<>`, `!=`, `>`, `<`, `>=`, `<=`, `BETWEEN a AND b`, `IN (...)`, `LIKE` và `IS NULL` / `IS NOT NULL`. `LIKE N'Nguyễn%'` khớp chuỗi bắt đầu bằng Nguyễn. `NOT` được xét trước `AND`, rồi đến `OR`. Dùng ngoặc để thể hiện rõ ý.
- `ORDER BY A ASC, B DESC` sắp trước theo A tăng, rồi theo B giảm nếu A bằng nhau. Có thể dùng bí danh cột trong `ORDER BY`. Khi cần top theo tiêu chí cụ thể, luôn viết `ORDER BY`. Xem ba dạng top ở [bài 3.5](09_Cuc_Tri_va_Tong_Tien.md).

## Các loại JOIN

| Dạng trong Lab02, slide 14–18 | Kết quả |
|---|---|
| `A INNER JOIN B ON ...` hoặc `A JOIN B ON ...` | Chỉ trả các cặp khớp. Điều kiện bằng là equijoin. |
| `A LEFT [OUTER] JOIN B ON ...` | Giữ mọi dòng A và điền `NULL` cho phía B khi thiếu dòng khớp. |
| `A RIGHT [OUTER] JOIN B ON ...` | Giữ mọi dòng B. Đổi chỗ A và B để viết bằng `LEFT JOIN`. |
| `A FULL [OUTER] JOIN B ON ...` | Giữ cả dòng không khớp ở A lẫn B. |
| `A CROSS JOIN B` | Ghép mọi cặp, được m × n dòng, không có `ON`. Thêm điều kiện lọc cặp để mô phỏng inner join. |
| `A AS a1 JOIN A AS a2 ON ...` | Tự kết một bảng. Hai bí danh biểu diễn hai vai trò. |

```sql
CREATE TABLE Nguoi31 (
    Ma INT,
    Ten NVARCHAR(20),
    MaQuanLy INT
);

CREATE TABLE Nhom31 (
    MaNhom INT
);

INSERT INTO Nguoi31 VALUES (1, N'Lan', NULL), (2, N'Minh', 1);
INSERT INTO Nhom31 VALUES (10), (20);

-- Tự kết. Mỗi dòng nhân viên ghép với một dòng quản lý.
SELECT nv.Ten AS NhanVien, ql.Ten AS QuanLy
FROM Nguoi31 AS nv
JOIN Nguoi31 AS ql ON ql.Ma = nv.MaQuanLy;

-- Tích Descartes. Hai người và hai nhóm tạo bốn cặp.
SELECT n.Ten, g.MaNhom
FROM Nguoi31 AS n
CROSS JOIN Nhom31 AS g;
```

## Hàm chuỗi và ngày tháng

| Hàm trong Lab02, slide 11–12 | Ví dụ |
|---|---|
| `LEN` | `LEN('SQL')` ra 3, bỏ qua khoảng trắng cuối. |
| `LEFT`, `RIGHT`, `SUBSTRING` | Với `'DG001'`, `LEFT('DG001', 2)` ra `DG`, `RIGHT('DG001', 3)` ra `001`, `SUBSTRING('DG001', 3, 3)` cũng ra `001`. Vị trí bắt đầu từ 1. |
| `UPPER`, `LOWER` | `UPPER('sql')` ra `SQL`, `LOWER('SQL')` ra `sql`. |
| `TRIM`, `LTRIM`, `RTRIM` | Cắt khoảng trắng ở hai đầu, bên trái hoặc bên phải. `LTRIM(RTRIM('  ab  '))` cho cùng kết quả với `TRIM('  ab  ')`. |
| `CHARINDEX`, `REPLACE` | `CHARINDEX('QL', 'SQL')` ra 2. `REPLACE('2024-01', '-', '/')` ra `2024/01`. |
| `CONCAT`, `+` | `CONCAT(N'Lan', N' - ', N'01')` và `N'Lan' + N' - ' + N'01'` đều ra `Lan - 01`. `CONCAT` xem `NULL` như chuỗi rỗng. |
| `GETDATE`, `YEAR`, `MONTH`, `DAY` | `GETDATE()` lấy ngày giờ hiện tại. `YEAR('20240929')`, `MONTH('20240929')`, `DAY('20240929')` lần lượt ra 2024, 9, 29. |
| `DATEPART`, `DATEADD`, `DATEDIFF` | `DATEPART(QUARTER, '20240929')` ra 3. `DATEADD(DAY, 5, '20240929')` cho ngày 04/10/2024. `DATEDIFF(DAY, '20240101', '20240131')` ra 30. |
| `CONVERT` | `CONVERT(VARCHAR(10), NgayMuon, 103)` hiển thị ngày 29 tháng 9 năm 2024 thành `29/09/2024`. Dùng để hiển thị ngày theo định dạng này. |

## Tự kiểm trước khi gửi

- Liệt kê các cột đầu ra đúng thứ tự đề. Nếu cùng cư dân và phòng có
  nhiều hợp đồng thỏa, quyết định có cần loại cặp trùng.
- Thử một hợp đồng ký cuối năm 2024 và một hợp đồng ký đầu năm 2025.
- Đề 102 hỏi hợp đồng có trạng thái «Đã hết hạn» và ký trong năm 2024.
  Ngày hết hạn là một cột khác với ngày ký.

## Bài tập từ đề gốc

### Đề 101 · Câu 3.1

*Trang 2 của PDF*

Liệt kê thông tin các phòng trọ (mã, tên phòng) có giá thuê trên 5,000,000 VNĐ cùng với
thông tin cư dân (mã, họ tên) đã ký hợp đồng thuê các phòng đó trong năm 2024. (1 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 3.1

*Trang 4 của PDF*

Liệt kê thông tin các cư dân (mã, họ tên) cùng thông tin phòng trọ (mã, tên phòng) mà
cư dân đó đã ký hợp đồng với trạng thái hợp đồng ‘Đã hết hạn’ trong năm 2024. (1 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
