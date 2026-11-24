# CSDL thực hành · Câu 2.2 · CHECK danh sách giá trị

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Dùng SQL Server / SSMS. Bôi đen phần bạn muốn chạy, rồi nhấn F5. Dùng CSDL QLPT từ bài 01 để làm hai câu của đề.

## Khi đề nói «chỉ nhận một trong các giá trị»

1. Dùng CHECK (Cot IN (...)). Danh sách ghi rõ từng giá trị hợp lệ.
2. Với NVARCHAR, viết N trước chuỗi, ví dụ N'Đã duyệt', và dùng dấu
   nháy đơn thẳng trong SQL. Dùng đúng từ ngữ và dấu tiếng Việt của đề.
3. CHECK áp dụng cho INSERT lẫn UPDATE. Nếu cột bắt buộc có trạng thái,
   kết hợp NOT NULL vì NULL trong biểu thức IN cho kết quả UNKNOWN.
4. Điều kiện so sánh chuỗi dùng collation của cột. Kiểm tra theo đúng
   giá trị yêu cầu khi nhập dữ liệu thử.

## Ví dụ SQL

```sql
DECLARE @YeuCau TABLE (
    TrangThai NVARCHAR(30) NOT NULL
        CHECK (TrangThai IN (N'Chờ duyệt', N'Đã duyệt'))
);

INSERT INTO @YeuCau (TrangThai) VALUES (N'Chờ duyệt'), (N'Đã duyệt');
SELECT TrangThai FROM @YeuCau;

-- Chạy lại cả ví dụ với lệnh này để xem một trạng thái ngoài danh sách bị từ chối.
-- INSERT INTO @YeuCau (TrangThai) VALUES (N'Hoàn tất');

-- Cú pháp thêm sau khi dbo.YeuCauDemo đã tồn tại.
-- ALTER TABLE dbo.YeuCauDemo
-- ADD CONSTRAINT CK_YeuCauDemo_TrangThai
-- CHECK (TrangThai IN (N'Chờ duyệt', N'Đã duyệt'));
```

## Cách 2 · Nối các giá trị bằng OR

Thử cùng hai giá trị hợp lệ như ví dụ `IN`. Khi danh sách dài, `IN` giúp viết gọn hơn. Nếu kết hợp với `AND`, đặt nhóm điều kiện `OR` trong ngoặc.

```sql
DECLARE @YeuCauDungOR TABLE (
    TrangThai NVARCHAR(30) NOT NULL
        CHECK (TrangThai = N'Chờ duyệt' OR TrangThai = N'Đã duyệt')
);

INSERT INTO @YeuCauDungOR (TrangThai) VALUES (N'Chờ duyệt'), (N'Đã duyệt');
SELECT TrangThai FROM @YeuCauDungOR;
```

## Tự kiểm trước khi gửi

- Thử từng trạng thái đề cho phép, một trạng thái ngoài danh sách và NULL
  nếu trạng thái phải có giá trị.
- Mỗi đề hỏi trạng thái của một loại đối tượng khác nhau. Xác định đúng
  bảng và tên cột trước khi đặt ràng buộc.

## Bài tập từ đề gốc

### Đề 101 · Câu 2.2

*Trang 2 của PDF*

Tình trạng thanh toán của phiếu tính tiền chỉ nhận một trong hai giá trị ‘Chưa thanh
toán’ hoặc ‘Đã thanh toán’. (0.5 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 2.2

*Trang 4 của PDF*

Trạng thái cư dân chỉ nhận một trong hai giá trị ‘Đang ở’ hoặc ‘Đã rời đi’. (0.5 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
