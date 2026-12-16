# CSDL thực hành · Câu 3.3 · Phép chia và truy vấn tất cả

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Trong CSDL luyện tập, chạy một lần các lệnh tạo bảng, thêm khóa (nếu có) và nhập dữ liệu mẫu. Sau đó có thể chạy lại từng truy vấn `SELECT`. Khi làm đề, chọn CSDL `QLPT` của bài 01.

## Viết câu «X có liên hệ với tất cả Y trong S» bằng ba tầng

1. Tầng ngoài chọn ứng viên X. Đặt điều kiện áp dụng riêng cho X ở đây.
2. Tầng giữa lấy các Y bắt buộc thuộc tập S. Đặt điều kiện của S ở đây.
3. Tầng trong tìm dòng chứng minh cặp X–Y đã tồn tại. Nối đến mã X từ
   tầng ngoài và mã Y từ tầng giữa.
4. NOT EXISTS bên trong tìm phần tử Y còn thiếu. NOT EXISTS bên ngoài giữ
   X khi danh sách thiếu rỗng. Chỉ cần thiếu một Y thì X bị loại.

Ví dụ bên dưới thực hiện cùng câu hỏi bằng hai `NOT EXISTS`, đếm số phần tử hoặc trừ tập bằng `EXCEPT`.

## Ví dụ SQL

```sql
CREATE TABLE HocVien33 (
    MaHV INT NOT NULL
);

ALTER TABLE HocVien33
ADD CONSTRAINT PK_HocVien33
PRIMARY KEY (MaHV);

CREATE TABLE Mon33 (
    MaMon INT NOT NULL,
    BatBuoc BIT
);

ALTER TABLE Mon33
ADD CONSTRAINT PK_Mon33
PRIMARY KEY (MaMon);

CREATE TABLE Dat33 (
    MaHV INT,
    MaMon INT
);

INSERT INTO HocVien33 VALUES (1), (2), (3);
INSERT INTO Mon33 VALUES (10, 1), (20, 1), (30, 0);
INSERT INTO Dat33 VALUES (1, 10), (1, 20), (1, 30), (2, 10), (2, 10), (2, 30);

-- Cách 1. Hai NOT EXISTS để tìm học viên đã đạt tất cả môn bắt buộc.
SELECT hv.MaHV
FROM HocVien33 AS hv
WHERE NOT EXISTS (
    SELECT 1
    FROM Mon33 AS m
    WHERE m.BatBuoc = 1
      AND NOT EXISTS (
          SELECT 1
          FROM Dat33 AS d
          WHERE d.MaHV = hv.MaHV
            AND d.MaMon = m.MaMon
      )
);
-- Kết quả mẫu là học viên 1.

-- Cách 2. Đếm các mã môn khác nhau trong đúng tập bắt buộc.
SELECT d.MaHV
FROM Dat33 AS d
JOIN Mon33 AS m ON m.MaMon = d.MaMon
WHERE m.BatBuoc = 1
GROUP BY d.MaHV
HAVING COUNT(DISTINCT d.MaMon) = (
    SELECT COUNT(*)
    FROM Mon33 AS monBatBuoc
    WHERE monBatBuoc.BatBuoc = 1
);
-- Học viên 2 có hai dòng mã 10 và một môn tự chọn, vẫn thiếu môn 20.

-- Cách 3. Lấy tập môn bắt buộc trừ tập môn học viên đã đạt.
SELECT hv.MaHV
FROM HocVien33 AS hv
WHERE NOT EXISTS (
    SELECT m.MaMon
    FROM Mon33 AS m
    WHERE m.BatBuoc = 1
    EXCEPT
    SELECT d.MaMon
    FROM Dat33 AS d
    WHERE d.MaHV = hv.MaHV
);
-- Cả ba cách trả về học viên 1 trên dữ liệu mẫu.
```

## Chọn một trong ba cách

| Cách trong Lab03 và slide Phép chia | Điều cần kiểm |
|---|---|
| Hai `NOT EXISTS` lồng nhau | Điều kiện của tập bắt buộc ở lớp giữa. Lớp trong nối cả mã ứng viên và mã phần tử. |
| `GROUP BY` + `HAVING COUNT(DISTINCT ...)` | Cả hai vế đếm theo cùng điều kiện của tập bắt buộc. `DISTINCT` loại trường hợp đạt lặp cùng một môn. |
| `NOT EXISTS` + `EXCEPT` | Vế trái là tập bắt buộc. Vế phải là tập đã có của ứng viên đang xét. Hai vế trả về cùng loại mã. |

Thử đổi toàn bộ môn mẫu thành tự chọn. Hai truy vấn `NOT EXISTS` giữ cả ba ứng viên vì tập yêu cầu rỗng. Mẫu đếm dùng `INNER JOIN` và `WHERE` không còn dòng để lập nhóm, nên trả về rỗng.

## Tự kiểm trước khi gửi

- Đề 101 trả về phiếu. Một phiếu có thêm dịch vụ ngoài tập bắt buộc
  vẫn đạt nếu đã sử dụng đủ các dịch vụ trong tập.
- Đề 102 trả về dịch vụ, còn tập bắt buộc là các phiếu của một ngày.
  Đổi đúng vai trò hai mã. Lọc ngày bằng khoảng từ đầu ngày đến trước
  đầu ngày hôm sau để tính cả phiếu có giờ.
- Tạo một ứng viên đủ, một ứng viên thiếu đúng một phần tử và một ứng
  viên chỉ có phần tử ngoài tập bắt buộc.

## Bài tập từ đề gốc

### Đề 101 · Câu 3.3

*Trang 2 của PDF*

Tìm thông tin các phiếu tính tiền (mã phiếu tính tiền, mã hợp đồng) trong năm 2024 và
đã sử dụng tất cả các dịch vụ có đơn giá từ 150,000 VNĐ trở xuống. (1 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 3.3

*Trang 4 của PDF*

Tìm thông tin các dịch vụ (mã, tên dịch vụ) có đơn giá trên 10,000 VNĐ và có trong chi
tiết của tất cả các phiếu tính tiền ngày 15/12/2024. (1 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
