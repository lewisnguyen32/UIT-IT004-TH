# CSDL thực hành · Câu 3.5 · Cực trị theo nhóm rồi lọc tổng tiền

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5. Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

## Đọc «trong các X có số lần … nhất, tìm X có tổng tiền …»

1. Tính số lần theo từng X từ bảng phát sinh sự kiện. Chú ý có cần tính 0
   cho đối tượng chưa từng phát sinh không. Nếu xét cả 0, bắt đầu từ bảng
   đối tượng rồi LEFT JOIN và COUNT(khóa của sự kiện).
2. Tính tổng tiền ở một truy vấn khác. Chỉ lấy chứng từ đúng trạng thái và
   đúng kỳ. Chọn cột tổng thanh toán phù hợp theo lược đồ.
3. Xác định nhóm nhiều nhất hoặc ít nhất từ kết quả bước 1. Dùng
   WHERE SoLan = (SELECT MAX(SoLan) FROM SoLan) hoặc MIN cho ít nhất.
   Có thể dùng `>= ALL` / `<= ALL` hoặc `TOP (1) WITH TIES` với thứ tự
   `DESC` / `ASC`. Chỉ xếp theo tiêu chí cực trị để giữ đủ các dòng đồng hạng.
4. Sau khi chọn nhóm cực trị, nối tới tổng tiền và áp ngưỡng. Nếu lọc
   tổng tiền trước, nhóm dùng để tìm cực trị đã thay đổi.
5. Khi một sự kiện nối được nhiều chứng từ, số dòng sẽ nhân lên. Tách
   truy vấn đếm khỏi truy vấn tính tiền để mỗi phép tính dùng đúng cấp.

## Ví dụ SQL

```sql
DECLARE @DocGia TABLE (MaDG INT PRIMARY KEY, HoTen NVARCHAR(50));
DECLARE @LuotMuon TABLE (MaLuot INT PRIMARY KEY, MaDG INT);
DECLARE @PhieuThu TABLE (MaThu INT PRIMARY KEY, MaLuot INT, NgayThu DATE, SoTien MONEY);

INSERT INTO @DocGia VALUES (1, N'Lan'), (2, N'Minh'), (3, N'Hà'), (4, N'An');
INSERT INTO @LuotMuon VALUES (11, 1), (12, 1), (21, 2), (22, 2), (31, 3);
INSERT INTO @PhieuThu VALUES
    (1, 11, '20230101', 60), (2, 11, '20230201', 20), (3, 21, '20230301', 35),
    (4, 31, '20230401', 150), (5, 22, '20240101', 90);

-- Chuẩn bị chung. Một dòng cho mỗi độc giả đã từng mượn.
DECLARE @ThongKe TABLE (MaDG INT, HoTen NVARCHAR(50), SoLuot INT NOT NULL, TongTien MONEY);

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
)
INSERT INTO @ThongKe (MaDG, HoTen, SoLuot, TongTien)
SELECT dg.MaDG, dg.HoTen, s.SoLuot, t.TongTien
FROM SoLan AS s
JOIN @DocGia AS dg ON dg.MaDG = s.MaDG
LEFT JOIN TienTheoDocGia AS t ON t.MaDG = s.MaDG;

-- Đề mẫu. Trong nhóm mượn nhiều lượt nhất, tìm người nộp hơn 50 trong 2023.
-- Cách 1. So sánh với giá trị MAX của toàn bộ nhóm ứng viên.
SELECT k.MaDG, k.HoTen
FROM @ThongKe AS k
WHERE k.SoLuot = (SELECT MAX(a.SoLuot) FROM @ThongKe AS a)
  AND k.TongTien > 50;

-- Cách 2. Số lượt phải lớn hơn hoặc bằng số lượt của mọi ứng viên.
SELECT k.MaDG, k.HoTen
FROM @ThongKe AS k
WHERE k.SoLuot >= ALL (SELECT a.SoLuot FROM @ThongKe AS a)
  AND k.TongTien > 50;

-- Cách 3. TOP WITH TIES chọn nhóm cực trị trước, sau đó mới lọc tiền.
SELECT h.MaDG, h.HoTen
FROM (
    SELECT TOP (1) WITH TIES MaDG, HoTen, TongTien
    FROM @ThongKe
    ORDER BY SoLuot DESC
) AS h
WHERE h.TongTien > 50;
-- Lan và Minh đều có 2 lượt. Cả ba cách trả về Lan vì chỉ Lan đạt ngưỡng.
```

Để lấy nhóm **ít nhất**, lần lượt đổi `MAX` thành `MIN`, `>= ALL` thành `<= ALL`, hoặc `DESC` thành `ASC`. Tập `@ThongKe` vẫn gồm mọi ứng viên có số lượt đã tính, kể cả ứng viên có tổng tiền `NULL` do không có phiếu đúng kỳ.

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
DECLARE @Moc TABLE (Diem INT NOT NULL);
INSERT INTO @Moc VALUES (5), (8);

SELECT
    CASE WHEN 5 <= ALL (SELECT Diem FROM @Moc) THEN 1 ELSE 0 END AS NhoNhat,
    CASE WHEN 5 < ALL (SELECT Diem FROM @Moc) THEN 1 ELSE 0 END AS NhoHonTatCa,
    CASE WHEN 6 > ANY (SELECT Diem FROM @Moc) THEN 1 ELSE 0 END AS LonHonItNhatMot,
    CASE WHEN 6 > SOME (SELECT Diem FROM @Moc) THEN 1 ELSE 0 END AS DungSome;
-- Kết quả lần lượt là 1, 0, 1, 1.
```

`<= ALL` giữ trường hợp bằng cực tiểu. Nếu tập so sánh chứa chính số đếm của ứng viên, `< ALL` loại ứng viên vì số đếm không thể nhỏ hơn chính nó. Khi tập con rỗng, `ALL` đúng còn `ANY` sai. `MIN` và `MAX` trả `NULL` cho tập rỗng. Nếu tập con có `NULL`, `ANY` hoặc `ALL` có thể cho `UNKNOWN`, trong khi `MIN` và `MAX` bỏ qua `NULL`.

## Ba dạng TOP trong Lab03

Ví dụ có sáu điểm gồm 10, 9, 9, 9, 8, 7. Chạy lần lượt để quan sát sự khác nhau giữa số dòng và số mức điểm.

```sql
DECLARE @DiemThi TABLE (Ma INT PRIMARY KEY, Diem INT NOT NULL);
INSERT INTO @DiemThi VALUES (1, 10), (2, 9), (3, 9), (4, 9), (5, 8), (6, 7);

-- Đúng 3 dòng. Ma dùng để quyết định chọn ai khi bằng điểm.
SELECT TOP (3) Ma, Diem
FROM @DiemThi
ORDER BY Diem DESC, Ma ASC;

-- Giữ các dòng bằng điểm của người thứ 3. Kết quả có 4 dòng.
SELECT TOP (3) WITH TIES Ma, Diem
FROM @DiemThi
ORDER BY Diem DESC;

-- Lấy mọi người thuộc 3 mức điểm cao nhất. Kết quả có 5 dòng.
SELECT Ma, Diem
FROM @DiemThi
WHERE Diem IN (
    SELECT DISTINCT TOP (3) Diem
    FROM @DiemThi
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
DECLARE @Thu TABLE (MaPhieu INT, MaDG INT NOT NULL, SoTien MONEY NOT NULL);
INSERT INTO @Thu VALUES (1, 10, 20), (2, 10, 40), (3, 10, 40), (4, 20, 15);

-- Cách 1. MAX tương quan theo mã của phiếu đang xét.
SELECT p.MaPhieu, p.MaDG, p.SoTien
FROM @Thu AS p
WHERE p.SoTien = (
    SELECT MAX(q.SoTien)
    FROM @Thu AS q
    WHERE q.MaDG = p.MaDG
);

-- Cách 2. Gom MAX theo độc giả rồi ghép lại với từng phiếu.
SELECT p.MaPhieu, p.MaDG, p.SoTien
FROM @Thu AS p
JOIN (
    SELECT MaDG, MAX(SoTien) AS CaoNhat
    FROM @Thu
    GROUP BY MaDG
) AS t ON t.MaDG = p.MaDG AND t.CaoNhat = p.SoTien;

-- Ví dụ thêm. Dùng truy vấn đơn trị trong phép tính ở SELECT.
SELECT p.MaPhieu,
       p.SoTien - (SELECT AVG(q.SoTien) FROM @Thu AS q) AS ChenhLechTB,
       p.SoTien * 100.0 / NULLIF((SELECT SUM(q.SoTien) FROM @Thu AS q), 0) AS TiLePhanTram
FROM @Thu AS p;

-- Ví dụ thêm. Tìm nhóm có số phiếu nhiều hơn độc giả mã 20.
SELECT MaDG, COUNT(*) AS SoPhieu
FROM @Thu
GROUP BY MaDG
HAVING COUNT(*) > (SELECT COUNT(*) FROM @Thu WHERE MaDG = 20);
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
