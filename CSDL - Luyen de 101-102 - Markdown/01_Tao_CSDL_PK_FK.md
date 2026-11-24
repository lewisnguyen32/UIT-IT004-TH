# CSDL thực hành · Câu 1 · Tạo CSDL, bảng và khóa

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5. Làm câu 1 trước nếu chưa có QLPT. Lược đồ nằm ở trang PDF 1 và 3.

## Đọc lược đồ trước khi viết SQL

1. Trong SQL Server, CREATE DATABASE tạo CSDL. Dùng GO để tách batch,
   chuyển sang CSDL bằng USE, rồi chạy các lệnh CREATE TABLE.
2. Mỗi hàng trong lược đồ là một cột. Chép kiểu và độ dài theo từng cột.
   Ví dụ, CHAR(5) dành cho mã cố định, NVARCHAR giữ tiếng Việt, MONEY lưu
   tiền, SMALLDATETIME lưu ngày và giờ. Thêm N trước chuỗi Unicode.
3. PRIMARY KEY nhận diện một dòng, đồng thời bắt buộc duy nhất và có giá trị.
   FOREIGN KEY bảo đảm mã tham chiếu có trong bảng đích. Cột cha và cột con
   nên khai báo cùng kiểu và độ dài theo lược đồ.
4. Tạo bảng được tham chiếu trước. Nếu đã tạo hết bảng, có thể khai báo
   khóa ngoại sau bằng ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY.
5. Với bảng chi tiết, thường cặp mã chứng từ và mã mặt hàng tạo thành khóa
   chính. Mỗi mã cũng có thể là một khóa ngoại độc lập.

Ví dụ mẫu về thư viện. Chọn và chạy riêng phần cần thử trong CSDL học tập.

## Ví dụ SQL

```sql
CREATE DATABASE ThuVienDemo;
GO
USE ThuVienDemo;
GO
CREATE TABLE dbo.DocGia (
    MaDG CHAR(5) NOT NULL,
    HoTen NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_DocGia PRIMARY KEY (MaDG)
);
CREATE TABLE dbo.Sach (
    MaSach CHAR(5) NOT NULL,
    TuaSach NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_Sach PRIMARY KEY (MaSach)
);
CREATE TABLE dbo.PhieuMuon (
    MaPM CHAR(5) NOT NULL,
    MaDG CHAR(5) NOT NULL,
    NgayMuon SMALLDATETIME NOT NULL,
    CONSTRAINT PK_PhieuMuon PRIMARY KEY (MaPM),
    CONSTRAINT FK_PhieuMuon_DocGia FOREIGN KEY (MaDG) REFERENCES dbo.DocGia(MaDG)
);
CREATE TABLE dbo.ChiTietMuon (
    MaPM CHAR(5) NOT NULL,
    MaSach CHAR(5) NOT NULL,
    CONSTRAINT PK_ChiTietMuon PRIMARY KEY (MaPM, MaSach),
    CONSTRAINT FK_ChiTietMuon_Phieu FOREIGN KEY (MaPM) REFERENCES dbo.PhieuMuon(MaPM),
    CONSTRAINT FK_ChiTietMuon_Sach FOREIGN KEY (MaSach) REFERENCES dbo.Sach(MaSach)
);
```

## Cách 2 · Khai báo khóa sau khi tạo bảng

Ví dụ trên khai báo khóa trong `CREATE TABLE`. Để thử cách còn lại, giữ nguyên các cột và kiểu dữ liệu của bốn lệnh tạo bảng, bỏ các dòng `CONSTRAINT` và bỏ dấu phẩy cuối phần khai báo cột. Sau khi tạo xong bốn bảng, chạy các lệnh dưới đây. Kết quả là cùng lược đồ.

```sql
ALTER TABLE dbo.DocGia ADD CONSTRAINT PK_DocGia PRIMARY KEY (MaDG);
ALTER TABLE dbo.Sach ADD CONSTRAINT PK_Sach PRIMARY KEY (MaSach);
ALTER TABLE dbo.PhieuMuon ADD CONSTRAINT PK_PhieuMuon PRIMARY KEY (MaPM);
ALTER TABLE dbo.ChiTietMuon ADD CONSTRAINT PK_ChiTietMuon PRIMARY KEY (MaPM, MaSach);
ALTER TABLE dbo.PhieuMuon ADD CONSTRAINT FK_PhieuMuon_DocGia
    FOREIGN KEY (MaDG) REFERENCES dbo.DocGia(MaDG);
ALTER TABLE dbo.ChiTietMuon ADD CONSTRAINT FK_ChiTietMuon_Phieu
    FOREIGN KEY (MaPM) REFERENCES dbo.PhieuMuon(MaPM);
ALTER TABLE dbo.ChiTietMuon ADD CONSTRAINT FK_ChiTietMuon_Sach
    FOREIGN KEY (MaSach) REFERENCES dbo.Sach(MaSach);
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
