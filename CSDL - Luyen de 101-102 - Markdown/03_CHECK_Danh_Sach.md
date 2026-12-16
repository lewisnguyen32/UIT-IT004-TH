# CSDL thực hành · Câu 2.2 · CHECK danh sách giá trị

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

**Khi làm đề, bắt đầu từ bước 2** vì bạn đã tạo bảng ở câu 1. Ở đề 101, kiểm tra `PHIEUTINHTIEN.TinhTrangTT`. Ở đề 102, kiểm tra `CUDAN.TrangThaiCD`.

## Bước 1 · Tạo bảng mẫu để thử

Ví dụ yêu cầu chỉ nhận hai trạng thái. Dùng `IN` để liệt kê các giá trị được phép. Với cột `NVARCHAR`, đặt `N` trước chuỗi tiếng Việt như `N'Đã duyệt'`.

```sql
CREATE TABLE YeuCauDemo (
    TrangThai NVARCHAR(30) NOT NULL
);
```

## Bước 2 · Thêm ràng buộc vào bảng đã có

```sql
ALTER TABLE YeuCauDemo
ADD CONSTRAINT CK_YeuCauDemo_TrangThai
CHECK (TrangThai IN (N'Chờ duyệt', N'Đã duyệt'));
```

- `ALTER TABLE` chỉ ra bảng cần sửa.
- `ADD CONSTRAINT` đặt tên cho ràng buộc. Ở đây, `CK_YeuCauDemo_TrangThai` là tên mình chọn.
- `CHECK` chứa điều kiện mỗi dòng phải thỏa khi thêm hoặc sửa dữ liệu.

Bảng mẫu đã khai báo `NOT NULL`. Nếu cột trong đề cho phép `NULL` và yêu cầu bắt buộc có giá trị, thêm `TrangThai IS NOT NULL AND` trước điều kiện trong `CHECK`, thay `TrangThai` bằng tên cột của đề.

## Bước 3 · Thử dữ liệu

Chạy khối sau một lần trong CSDL luyện tập. Cả hai giá trị đều hợp lệ.

```sql
INSERT INTO YeuCauDemo (TrangThai) VALUES (N'Chờ duyệt'), (N'Đã duyệt');
SELECT TrangThai FROM YeuCauDemo;
```

Chạy riêng lệnh sau. SQL Server sẽ từ chối giá trị `N'Hoàn tất'` vì vi phạm ràng buộc.

```sql
INSERT INTO YeuCauDemo (TrangThai) VALUES (N'Hoàn tất');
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
