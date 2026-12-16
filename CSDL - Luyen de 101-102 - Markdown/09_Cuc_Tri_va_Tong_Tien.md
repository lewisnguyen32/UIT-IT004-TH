# CSDL thực hành · Câu 3.5 · Cực trị theo nhóm rồi lọc tổng tiền

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Trong CSDL luyện tập, chạy một lần các lệnh tạo bảng, thêm khóa (nếu có) và nhập dữ liệu mẫu. Sau đó có thể chạy lại từng truy vấn `SELECT`. Khi làm đề, chọn CSDL `QLPT` của bài 01.

## Đọc «trong các X có số lần … nhất, tìm X có tổng tiền …»

1. Tính số lần theo từng X từ bảng phát sinh sự kiện. Chú ý có cần tính 0
   cho đối tượng chưa từng phát sinh không. Nếu xét cả 0, bắt đầu từ bảng
   đối tượng rồi LEFT JOIN và COUNT(khóa của sự kiện).
2. Tính tổng tiền ở một truy vấn khác. Chỉ lấy chứng từ đúng trạng thái và
   đúng kỳ. Chọn cột tổng thanh toán phù hợp theo lược đồ.
3. Tìm các mã có số lượt lớn nhất bằng `HAVING COUNT(*) >= ALL (...)` hoặc `TOP 1 WITH TIES` kết hợp `ORDER BY COUNT(*) DESC`.
4. Dùng `IN` để giữ các mã vừa tìm, rồi lọc tổng tiền bằng `HAVING SUM(...)`.
5. Khi một sự kiện nối được nhiều chứng từ, số dòng sẽ nhân lên. Tách
   truy vấn đếm khỏi truy vấn tính tiền để mỗi phép tính dùng đúng cấp.

## Ví dụ SQL

```sql
CREATE TABLE DocGia35 (
    MaDG INT NOT NULL,
    HoTen NVARCHAR(50)
);

ALTER TABLE DocGia35
ADD CONSTRAINT PK_DocGia35
PRIMARY KEY (MaDG);

CREATE TABLE LuotMuon35 (
    MaLuot INT NOT NULL,
    MaDG INT
);

ALTER TABLE LuotMuon35
ADD CONSTRAINT PK_LuotMuon35
PRIMARY KEY (MaLuot);

CREATE TABLE PhieuThu35 (
    MaThu INT NOT NULL,
    MaLuot INT,
    NgayThu DATE,
    SoTien MONEY
);

ALTER TABLE PhieuThu35
ADD CONSTRAINT PK_PhieuThu35
PRIMARY KEY (MaThu);

INSERT INTO DocGia35 VALUES (1, N'Lan'), (2, N'Minh'), (3, N'Hà'), (4, N'An');
INSERT INTO LuotMuon35 VALUES (11, 1), (12, 1), (21, 2), (22, 2), (31, 3);
INSERT INTO PhieuThu35 VALUES
    (1, 11, '20230101', 60), (2, 11, '20230201', 20), (3, 21, '20230301', 35),
    (4, 31, '20230401', 150), (5, 22, '20240101', 90);
```

**Ví dụ.** Trong các độc giả từng mượn sách, tìm người có nhiều lượt mượn nhất và nộp hơn 50 trong năm 2023.

### Cách 1 · Dùng ALL

Chạy thử phần trong `IN` trước. Mỗi độc giả có một số lượt mượn. Điều kiện `>= ALL` giữ người có số lượt lớn hơn hoặc bằng mọi số đếm trong tập.

```sql
SELECT dg.MaDG, dg.HoTen
FROM DocGia35 dg
JOIN LuotMuon35 lm ON dg.MaDG = lm.MaDG
JOIN PhieuThu35 pt ON lm.MaLuot = pt.MaLuot
WHERE YEAR(pt.NgayThu) = 2023
  AND dg.MaDG IN (
      SELECT MaDG
      FROM LuotMuon35
      GROUP BY MaDG
      HAVING COUNT(*) >= ALL (
          SELECT COUNT(*)
          FROM LuotMuon35
          GROUP BY MaDG
      )
  )
GROUP BY dg.MaDG, dg.HoTen
HAVING SUM(pt.SoTien) > 50;
```

### Cách 2 · Dùng TOP 1 WITH TIES

Sắp xếp số lượt giảm dần. `WITH TIES` giữ tất cả độc giả cùng số lượt với người đứng đầu.

```sql
SELECT dg.MaDG, dg.HoTen
FROM DocGia35 dg
JOIN LuotMuon35 lm ON dg.MaDG = lm.MaDG
JOIN PhieuThu35 pt ON lm.MaLuot = pt.MaLuot
WHERE YEAR(pt.NgayThu) = 2023
  AND dg.MaDG IN (
      SELECT TOP 1 WITH TIES MaDG
      FROM LuotMuon35
      GROUP BY MaDG
      ORDER BY COUNT(*) DESC
  )
GROUP BY dg.MaDG, dg.HoTen
HAVING SUM(pt.SoTien) > 50;
```

Lan và Minh cùng có 2 lượt. Lan nộp 80 trong năm 2023, Minh nộp 35. Hà nộp 150 nhưng chỉ mượn 1 lượt. Cả hai cách đều trả về **Lan**.

Để tìm nhóm ít lượt nhất trong số người từng mượn, đổi `>= ALL` thành `<= ALL` ở cách 1 hoặc `DESC` thành `ASC` ở cách 2. Giữ bộ lọc năm ở truy vấn ngoài để đếm đủ lượt mượn của mọi năm.

## ANY, SOME, ALL và MIN/MAX

Truy vấn con đứng sau các toán tử này trả về **một cột**. `ANY` và `SOME` cùng nghĩa “có ít nhất một”. `ALL` nghĩa là “với mọi”.

| Cú pháp | Cách đọc hoặc đối chiếu |
|---|---|
| `x = ANY (SELECT ...)` | Bằng ít nhất một giá trị, tương đương `x IN (SELECT ...)`. |
| `x <> ALL (SELECT ...)` | Khác mọi giá trị, tương đương `x NOT IN (SELECT ...)`. |
| `x > ANY (...)`, `x >= SOME (...)` | Với tập có giá trị và không có `NULL`, so sánh tương ứng với `> MIN`, `>= MIN`. |
| `x < ANY (...)`, `x <= ANY (...)` | Trong cùng điều kiện, tương ứng với `< MAX`, `<= MAX`. |
| `x > ALL (...)`, `x >= ALL (...)` | Trong cùng điều kiện, tương ứng với `> MAX`, `>= MAX`. |
| `x < ALL (...)`, `x <= ALL (...)` | Trong cùng điều kiện, tương ứng với `< MIN`, `<= MIN`. |

```sql
CREATE TABLE Moc35 (
    Diem INT NOT NULL
);

INSERT INTO Moc35 VALUES (5), (8);

SELECT
    CASE WHEN 5 <= ALL (SELECT Diem FROM Moc35) THEN 1 ELSE 0 END AS NhoNhat,
    CASE WHEN 5 < ALL (SELECT Diem FROM Moc35) THEN 1 ELSE 0 END AS NhoHonTatCa,
    CASE WHEN 6 > ANY (SELECT Diem FROM Moc35) THEN 1 ELSE 0 END AS LonHonItNhatMot,
    CASE WHEN 6 > SOME (SELECT Diem FROM Moc35) THEN 1 ELSE 0 END AS DungSome;
-- Kết quả lần lượt là 1, 0, 1, 1.
```

`<= ALL` giữ trường hợp bằng cực tiểu. Nếu tập so sánh chứa chính số đếm của ứng viên, `< ALL` loại ứng viên vì số đếm không thể nhỏ hơn chính nó. Khi tập con rỗng, `ALL` đúng còn `ANY` sai. `MIN` và `MAX` trả `NULL` cho tập rỗng. Nếu tập con có `NULL`, `ANY` hoặc `ALL` có thể cho `UNKNOWN`, trong khi `MIN` và `MAX` bỏ qua `NULL`.

## Ba dạng TOP trong Lab03

Ví dụ có sáu điểm gồm 10, 9, 9, 9, 8, 7. Chạy lần lượt để quan sát sự khác nhau giữa số dòng và số mức điểm.

```sql
CREATE TABLE DiemThi35 (
    Ma INT NOT NULL,
    Diem INT NOT NULL
);

ALTER TABLE DiemThi35
ADD CONSTRAINT PK_DiemThi35
PRIMARY KEY (Ma);

INSERT INTO DiemThi35 VALUES (1, 10), (2, 9), (3, 9), (4, 9), (5, 8), (6, 7);

-- Đúng 3 dòng. Ma dùng để quyết định chọn ai khi bằng điểm.
SELECT TOP (3) Ma, Diem
FROM DiemThi35
ORDER BY Diem DESC, Ma ASC;

-- Giữ các dòng bằng điểm của người thứ 3. Kết quả có 4 dòng.
SELECT TOP (3) WITH TIES Ma, Diem
FROM DiemThi35
ORDER BY Diem DESC;

-- Lấy mọi người thuộc 3 mức điểm cao nhất. Kết quả có 5 dòng.
SELECT Ma, Diem
FROM DiemThi35
WHERE Diem IN (
    SELECT DISTINCT TOP (3) Diem
    FROM DiemThi35
    ORDER BY Diem DESC
)
ORDER BY Diem DESC, Ma ASC;
```

## Truy vấn con đơn trị và truy vấn con tương quan

| Dạng trong Lab04, slide 6–16 | Cách viết |
|---|---|
| Đơn trị trong `WHERE` | `WHERE Gia > (SELECT AVG(Gia) FROM ...)`. Dùng các toán tử `=`, `<>`, `>`, `<`, `>=`, `<=` với truy vấn con có tối đa một dòng và một cột. |
| Đơn trị trong `HAVING` | `HAVING COUNT(*) > (SELECT COUNT(*) FROM ... WHERE ...)`. So sánh sau khi đã gom nhóm. |
| Đơn trị trong `SELECT` | `SELECT Gia - (SELECT AVG(Gia) FROM ...) AS ChenhLech`. Có thể dùng giá trị con trong phép tính. |
| Bảng dẫn xuất trong `FROM` / `JOIN` | `FROM (SELECT ..., SUM(...) AS Tong FROM ... GROUP BY ...) AS t`. Đặt bí danh cho bảng dẫn xuất và cột tính toán. |
| Tương quan | Truy vấn con tham chiếu bí danh ở bên ngoài, chẳng hạn `WHERE h2.Ma = h1.Ma`. Dùng hai bí danh rõ ràng nếu hai tầng đọc cùng bảng. |

Truy vấn con đơn trị trả 0 dòng được xem là `NULL`. Nếu trả nhiều dòng, SQL Server báo lỗi. Khi thực sự muốn so với một tập, chọn `IN`, `ANY` hoặc `ALL` theo câu hỏi. Truy vấn con không tương quan có thể chạy riêng để kiểm tra. Truy vấn tương quan cần giá trị từ dòng bên ngoài.

Bí danh cột như `TongTien` có thể dùng trong `ORDER BY` cùng cấp. Muốn lọc theo bí danh trong `WHERE`, đặt phép tính trong bảng dẫn xuất rồi dùng `WHERE t.TongTien ...` ở ngoài. Chỉ sắp xếp trong bảng dẫn xuất khi cú pháp cần đến, ví dụ để chọn các dòng với `TOP`. Thứ tự hiển thị cuối cùng do `ORDER BY` ở truy vấn ngoài quyết định.

### Tìm phiếu có số tiền cao nhất của từng độc giả

Hai cách dưới đây giữ các phiếu bằng nhau trong cùng nhóm. Mức cao nhất được tính theo từng độc giả.

```sql
CREATE TABLE Thu35 (
    MaPhieu INT,
    MaDG INT NOT NULL,
    SoTien MONEY NOT NULL
);

INSERT INTO Thu35 VALUES (1, 10, 20), (2, 10, 40), (3, 10, 40), (4, 20, 15);

-- Cách 1. MAX tương quan theo mã của phiếu đang xét.
SELECT p.MaPhieu, p.MaDG, p.SoTien
FROM Thu35 AS p
WHERE p.SoTien = (
    SELECT MAX(q.SoTien)
    FROM Thu35 AS q
    WHERE q.MaDG = p.MaDG
);

-- Cách 2. Gom MAX theo độc giả rồi ghép lại với từng phiếu.
SELECT p.MaPhieu, p.MaDG, p.SoTien
FROM Thu35 AS p
JOIN (
    SELECT MaDG, MAX(SoTien) AS CaoNhat
    FROM Thu35
    GROUP BY MaDG
) AS t ON t.MaDG = p.MaDG AND t.CaoNhat = p.SoTien;

-- Ví dụ thêm. Dùng truy vấn đơn trị trong phép tính ở SELECT.
SELECT p.MaPhieu,
       p.SoTien - (SELECT AVG(q.SoTien) FROM Thu35 AS q) AS ChenhLechTB
FROM Thu35 AS p;

-- Ví dụ thêm. Tìm nhóm có số phiếu nhiều hơn độc giả mã 20.
SELECT MaDG, COUNT(*) AS SoPhieu
FROM Thu35
GROUP BY MaDG
HAVING COUNT(*) > (SELECT COUNT(*) FROM Thu35 WHERE MaDG = 20);
```

Hai cách đầu cho phiếu 2, 3 và 4. Nếu lỡ viết `q.MaDG = q.MaDG` trong cách 1, truy vấn con sẽ lấy cực trị của toàn bộ bảng mẫu thay vì cực trị từng độc giả.

## Tự kiểm trước khi gửi

- Giới hạn «năm 2024» nằm trong phần tính tiền. Kiểm tra thêm hợp đồng
  ký ngoài 2024 để thấy bước đếm hợp đồng và tính tiền khác nhau.
- Thử hai cư dân đồng hạng, nhưng chỉ một cư dân vượt ngưỡng. Thêm một
  cư dân có tổng tiền cao nhưng không thuộc nhóm cực trị.
- Thử thêm nhiều phiếu cho cùng một hợp đồng. Số lần ký phải giữ nguyên.
- Ở đề 102, nếu dữ liệu chứa cư dân chưa từng ký hợp đồng, ghi rõ bạn
  xếp hạng trên toàn bộ cư dân hay trên các cư dân đã ký. Hai tập có
  thể cho giá trị nhỏ nhất khác nhau.

## Bài tập từ đề gốc

### Đề 101 · Câu 3.5

*Trang 2 của PDF*

Trong các cư dân có số lần ký hợp đồng nhiều nhất, tìm cư dân (mã, họ tên) có tổng số
tiền đã thanh toán trong năm 2024 nhiều hơn 15,000,000 VNĐ. (1 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 3.5

*Trang 4 của PDF*

Trong các cư dân có số lần ký hợp đồng ít nhất, tìm cư dân (mã, họ tên) có tổng số tiền
đã thanh toán trong năm 2024 nhiều hơn 5,000,000 VNĐ. (1 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
