# CSDL thực hành · Câu 3.2 · Phép giao và điều kiện không tồn tại

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Trong CSDL luyện tập, chạy một lần các lệnh tạo bảng, thêm khóa (nếu có) và nhập dữ liệu mẫu. Sau đó có thể chạy lại từng truy vấn `SELECT`. Khi làm đề, chọn CSDL `QLPT` của bài 01.

## Hai cấu trúc xuất hiện ở câu 3.2

### A. «Có ở cả hai nhóm»

Tạo hai truy vấn cùng trả về mã đối tượng. Ghép bằng INTERSECT. SQL Server
giữ mỗi mã chung một lần. Nếu cần tên hoặc thông tin khác, lấy từ bảng
danh mục theo tập mã nhận được. Cùng áp dụng các điều kiện chung ở cả
hai nhánh, chỉ thay đổi tháng hoặc loại cần giao.

### B. «Có A nhưng không có B»

Bắt đầu từ bảng đối tượng cần trả về. Viết EXISTS cho điều kiện A, rồi
NOT EXISTS cho B. Cả hai truy vấn con đều phải nối về đúng đối tượng của
truy vấn ngoài. Sao chép điều kiện chung vào nhánh B nếu B chỉ được xét
trong phạm vi A. Tách từng nhánh ra kiểm tra khi kết quả bất ngờ.

## Ví dụ SQL

```sql
CREATE TABLE DocGia32 (
    MaDG INT NOT NULL
);

ALTER TABLE DocGia32
ADD CONSTRAINT PK_DocGia32
PRIMARY KEY (MaDG);

CREATE TABLE Phieu32 (
    MaPhieu INT NOT NULL,
    MaDG INT,
    NgayMuon DATE,
    DaTra BIT
);

ALTER TABLE Phieu32
ADD CONSTRAINT PK_Phieu32
PRIMARY KEY (MaPhieu);

CREATE TABLE ChiTiet32 (
    MaPhieu INT,
    MaSach INT,
    QuaHan BIT
);

INSERT INTO DocGia32 VALUES (1), (2), (3);
INSERT INTO Phieu32 VALUES
    (1, 1, '20230102', 1), (2, 2, '20230202', 1), (3, 1, '20230210', 1),
    (4, 3, '20230210', 0), (5, 2, '20230101', 1), (6, 1, '20240107', 1);
INSERT INTO ChiTiet32 VALUES
    (1, 10, 0), (2, 10, 1), (2, 20, 0), (3, 20, 0),
    (4, 10, 1), (5, 30, 0), (6, 10, 1);

-- A1. Sách có trên phiếu đã trả của cả tháng 1 và tháng 2 năm 2023.
SELECT ct.MaSach
FROM Phieu32 AS p
JOIN ChiTiet32 AS ct ON ct.MaPhieu = p.MaPhieu
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20230201'
INTERSECT
SELECT ct.MaSach
FROM Phieu32 AS p
JOIN ChiTiet32 AS ct ON ct.MaPhieu = p.MaPhieu
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230201' AND p.NgayMuon < '20230301';
-- A2. Gom theo sách và yêu cầu xuất hiện ở đúng hai tháng cần xét.
SELECT ct.MaSach
FROM Phieu32 AS p
JOIN ChiTiet32 AS ct ON ct.MaPhieu = p.MaPhieu
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20230301'
GROUP BY ct.MaSach
HAVING COUNT(DISTINCT MONTH(p.NgayMuon)) = 2;
-- Cả A1 và A2 trả về sách 10.

-- B1. Có phiếu đã trả trong năm 2023 và không có sách quá hạn trong các phiếu đó.
SELECT dg.MaDG
FROM DocGia32 AS dg
WHERE EXISTS (
    SELECT 1
    FROM Phieu32 AS p
    WHERE p.MaDG = dg.MaDG AND p.DaTra = 1
      AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
)
AND NOT EXISTS (
    SELECT 1
    FROM Phieu32 AS p
    JOIN ChiTiet32 AS ct ON ct.MaPhieu = p.MaPhieu
    WHERE p.MaDG = dg.MaDG AND p.DaTra = 1
      AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
      AND ct.QuaHan = 1
);
-- B2. Lấy tập độc giả có phiếu đã trả, rồi trừ tập có chi tiết quá hạn.
SELECT p.MaDG
FROM Phieu32 AS p
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
EXCEPT
SELECT p.MaDG
FROM Phieu32 AS p
JOIN ChiTiet32 AS ct ON ct.MaPhieu = p.MaPhieu
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
  AND ct.QuaHan = 1;

-- B3. Lấy tập có phiếu đã trả và LEFT JOIN với tập vi phạm.
SELECT DISTINCT p.MaDG
FROM Phieu32 AS p
LEFT JOIN (
    SELECT p2.MaDG
    FROM Phieu32 AS p2
    JOIN ChiTiet32 AS ct ON ct.MaPhieu = p2.MaPhieu
    WHERE p2.DaTra = 1 AND p2.NgayMuon >= '20230101' AND p2.NgayMuon < '20240101'
      AND ct.QuaHan = 1
) AS loi ON loi.MaDG = p.MaDG
WHERE p.DaTra = 1 AND p.NgayMuon >= '20230101' AND p.NgayMuon < '20240101'
  AND loi.MaDG IS NULL;
-- Cả ba cách trả về độc giả 1. Độc giả 2 có một phiếu sạch và một phiếu lỗi.

-- C. Tìm độc giả từng mượn sách 10, đi qua hai tầng IN không tương quan.
SELECT dg.MaDG
FROM DocGia32 AS dg
WHERE dg.MaDG IN (
    SELECT p.MaDG
    FROM Phieu32 AS p
    WHERE p.MaPhieu IN (
        SELECT ct.MaPhieu FROM ChiTiet32 AS ct WHERE ct.MaSach = 10
    )
);

-- Cách 2. Nối theo cùng đường khóa, rồi bỏ các mã lặp.
SELECT DISTINCT dg.MaDG
FROM DocGia32 AS dg
JOIN Phieu32 AS p ON p.MaDG = dg.MaDG
JOIN ChiTiet32 AS ct ON ct.MaPhieu = p.MaPhieu
WHERE ct.MaSach = 10;
-- Hai cách trả về các độc giả 1, 2 và 3.
```

## Phép toán tập hợp và truy vấn tồn tại

| Cú pháp trong Lab02 và Lab03 | Ý nghĩa |
|---|---|
| `A UNION B` | Các dòng xuất hiện ở một hoặc cả hai phía, bỏ trùng. |
| `A UNION ALL B` | Nối hai kết quả, giữ mọi lần xuất hiện. |
| `A INTERSECT B` | Các dòng xuất hiện ở cả hai phía, bỏ trùng. |
| `A EXCEPT B` | Các dòng có trong A và vắng ở B, bỏ trùng. |
| `x IN (SELECT cột ...)` | Kiểm tra x có bằng một giá trị trong tập một cột. |
| `EXISTS (SELECT 1 ...)` | Đúng khi truy vấn con có ít nhất một dòng. `SELECT 1` và `SELECT *` có cùng hiệu lực ở đây. |
| `NOT EXISTS (SELECT 1 ...)` | Đúng khi truy vấn con rỗng. Ghép điều kiện tương quan để kiểm tra đúng đối tượng. |
| `x NOT IN (SELECT cột ...)` | Kiểm tra x khác mọi giá trị. Khi tập con có `NULL`, các x không khớp giá trị nào có thể cho `UNKNOWN` và bị `WHERE` loại. Với phép trừ theo mã, dùng `NOT EXISTS` hoặc lọc `NULL` ở tập con khi phù hợp. |

Hai vế của phép toán tập hợp phải có cùng số cột và kiểu tương thích theo từng vị trí. Tên cột lấy từ câu `SELECT` đầu. `ORDER BY` đặt một lần ở cuối.

```sql
SELECT 10 AS MaSach
UNION
SELECT 10
ORDER BY MaSach;  -- Một dòng 10.

SELECT 10 AS MaSach
UNION ALL
SELECT 10;        -- Hai dòng 10.
```

### Ba cách tìm độc giả có ít nhất một phiếu

`IN` diễn đạt tập mã, `EXISTS` kiểm tra sự tồn tại, còn `JOIN` ghép từng dòng nên cần `DISTINCT` để khử trùng. Ví dụ làm trên một tập riêng để có thể chạy cả khối độc lập.

```sql
CREATE TABLE Nguoi32 (
    Ma INT NOT NULL
);

ALTER TABLE Nguoi32
ADD CONSTRAINT PK_Nguoi32
PRIMARY KEY (Ma);

CREATE TABLE Muon32 (
    MaNguoi INT,
    MaPhieu INT
);

INSERT INTO Nguoi32 VALUES (1), (2), (3);
INSERT INTO Muon32 VALUES (1, 10), (1, 11), (2, 12);

SELECT n.Ma
FROM Nguoi32 AS n
WHERE n.Ma IN (SELECT m.MaNguoi FROM Muon32 AS m);

SELECT n.Ma
FROM Nguoi32 AS n
WHERE EXISTS (SELECT 1 FROM Muon32 AS m WHERE m.MaNguoi = n.Ma);

SELECT DISTINCT n.Ma
FROM Nguoi32 AS n
JOIN Muon32 AS m ON m.MaNguoi = n.Ma;
-- Cả ba cách trả về mã 1 và 2.
```

Khi đi qua nhiều bảng bằng `IN`, có thể lồng từng tầng theo đường khóa ngoại, chẳng hạn độc giả → phiếu mượn → chi tiết → sách. Các tầng lấy tập mã độc lập với truy vấn cha là **không tương quan**. Khi phải hiển thị cột ở nhiều tầng, nối theo cùng đường khóa thường thuận tiện hơn.

## Tự kiểm trước khi gửi

- Đề 101 thử một dịch vụ chỉ có trong một tháng, một dịch vụ có ở cả
  hai tháng, và một dịch vụ có dòng chưa thanh toán ở một tháng.
- Đề 102 thử hợp đồng không có phiếu đã thanh toán, hợp đồng có hai phiếu
  đã thanh toán và một phiếu có chỉ số đúng 5, và hợp đồng chỉ có vi phạm
  trong phiếu ngoài năm 2024. Xét phạm vi «phiếu tính tiền đó».

## Bài tập từ đề gốc

### Đề 101 · Câu 3.2

*Trang 2 của PDF*

Liệt kê các dịch vụ (mã, tên dịch vụ) đã được thanh toán trong các phiếu tính tiền của
cả hai tháng 11 và tháng 12 năm 2024 cho hợp đồng có mã ‘HD002’. (1 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 3.2

*Trang 4 của PDF*

Tìm các hợp đồng (mã hợp đồng, mã phòng trọ) đã thanh toán các phiếu tính tiền trong
năm 2024 nhưng không sử dụng dịch vụ nào có chỉ số từ 5 trở lên trong những chi tiết
của phiếu tính tiền đó. (1 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
