# CSDL thực hành · Câu 1 · Tạo CSDL, bảng và khóa

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5. Làm câu 1 trước nếu chưa có QLPT. Lược đồ nằm ở trang PDF 1 và 3.

## Đọc lược đồ trước khi viết SQL

1. Chạy riêng `CREATE DATABASE`, sau đó chọn CSDL vừa tạo để chạy `CREATE TABLE`.
2. Mỗi hàng trong lược đồ là một cột. Chép kiểu và độ dài theo từng cột.
   Ví dụ, CHAR(5) dành cho mã cố định, NVARCHAR giữ tiếng Việt, MONEY lưu
   tiền, SMALLDATETIME lưu ngày và giờ. Thêm N trước chuỗi Unicode.
3. PRIMARY KEY nhận diện một dòng, đồng thời bắt buộc duy nhất và có giá trị.
   FOREIGN KEY bảo đảm mã tham chiếu có trong bảng đích. Cột cha và cột con
   nên khai báo cùng kiểu và độ dài theo lược đồ.
4. Tạo đủ các bảng, sau đó dùng `ALTER TABLE ... ADD CONSTRAINT` để thêm khóa chính trước và khóa ngoại sau.
5. Với bảng chi tiết, thường cặp mã chứng từ và mã mặt hàng tạo thành khóa
   chính. Mỗi mã cũng có thể là một khóa ngoại độc lập.

Ví dụ mẫu về thư viện. Chọn và chạy riêng phần cần thử trong CSDL học tập.

## Bước 1 · Tạo cơ sở dữ liệu

```sql
CREATE DATABASE ThuVienDemo;
```

## Bước 2 · Chọn ThuVienDemo và tạo bốn bảng

```sql
CREATE TABLE DocGia (
    MaDG CHAR(5) NOT NULL,
    HoTen NVARCHAR(50) NOT NULL
);

CREATE TABLE Sach (
    MaSach CHAR(5) NOT NULL,
    TuaSach NVARCHAR(100) NOT NULL
);

CREATE TABLE PhieuMuon (
    MaPM CHAR(5) NOT NULL,
    MaDG CHAR(5) NOT NULL,
    NgayMuon SMALLDATETIME NOT NULL
);

CREATE TABLE ChiTietMuon (
    MaPM CHAR(5) NOT NULL,
    MaSach CHAR(5) NOT NULL
);
```

## Bước 3 · Thêm bốn khóa chính

```sql
ALTER TABLE DocGia
ADD CONSTRAINT PK_DocGia
PRIMARY KEY (MaDG);

ALTER TABLE Sach
ADD CONSTRAINT PK_Sach
PRIMARY KEY (MaSach);

ALTER TABLE PhieuMuon
ADD CONSTRAINT PK_PhieuMuon
PRIMARY KEY (MaPM);

ALTER TABLE ChiTietMuon
ADD CONSTRAINT PK_ChiTietMuon
PRIMARY KEY (MaPM, MaSach);
```

## Bước 4 · Thêm ba khóa ngoại

```sql
ALTER TABLE PhieuMuon
ADD CONSTRAINT FK_PhieuMuon_DocGia
FOREIGN KEY (MaDG) REFERENCES DocGia(MaDG);

ALTER TABLE ChiTietMuon
ADD CONSTRAINT FK_ChiTietMuon_Phieu
FOREIGN KEY (MaPM) REFERENCES PhieuMuon(MaPM);

ALTER TABLE ChiTietMuon
ADD CONSTRAINT FK_ChiTietMuon_Sach
FOREIGN KEY (MaSach) REFERENCES Sach(MaSach);
```

## Tự kiểm trước khi gửi

- Hai mã đề dùng chung lược đồ. Mở trang 1 hoặc 3 của PDF và làm câu 1 một lần.
- CSDL có đủ sáu bảng. Kiểm lại tên cột, kiểu, độ dài và hai khóa của bảng chi tiết.
- Với dữ liệu thử, một chi tiết trùng cặp mã phải bị từ chối. Hai chi tiết
  có cùng mã phiếu và khác mã dịch vụ vẫn thêm được nếu khóa ngoại hợp lệ.
- SQL Server có thể đã có CSDL QLPT từ lần luyện trước. Nếu đã tạo đúng,
  dùng lại CSDL đó để làm 2.x và 3.x.

## Bài tập từ đề gốc

### Đề 101 · Câu 1

*Trang 2 của PDF*

Tạo cơ sở dữ liệu tên “QLPT” bao gồm các quan hệ như bảng thuộc tính trên. Khai báo
khóa chính, khóa ngoại. (3 điểm) [G2]

### Đề 102 · Câu 1

*Trang 4 của PDF*

Tạo cơ sở dữ liệu tên “QLPT” bao gồm các quan hệ như bảng thuộc tính trên. Khai báo
khóa chính, khóa ngoại. (3 điểm) [G2]

**Bài làm chung cho đề 101 và 102**

```sql
-- Viết SQL của bạn ở đây
```
