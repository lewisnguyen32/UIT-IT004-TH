# CSDL thực hành · Câu 2.1 · CHECK khoảng giá trị

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

**Khi làm đề, bắt đầu từ bước 2** vì bạn đã tạo bảng ở câu 1. Ở đề 101, kiểm tra `PHONGTRO.DienTich`. Ở đề 102, kiểm tra `PHONGTRO.GiaPT`.

## Bước 1 · Tạo bảng mẫu để thử

Ví dụ kho hàng cho phép số lượng từ 1 đến 20. `BETWEEN` lấy cả hai cận, tương đương với `SoLuong >= 1 AND SoLuong <= 20`.

```sql
CREATE TABLE KhoDemo (
    SoLuong INT NOT NULL
);
```

## Bước 2 · Thêm ràng buộc vào bảng đã có

```sql
ALTER TABLE KhoDemo
ADD CONSTRAINT CK_KhoDemo_SoLuong
CHECK (SoLuong BETWEEN 1 AND 20);
```

- `ALTER TABLE` chỉ ra bảng cần sửa.
- `ADD CONSTRAINT` đặt tên cho ràng buộc. Ở đây, `CK_KhoDemo_SoLuong` là tên mình chọn.
- `CHECK` chứa điều kiện mỗi dòng phải thỏa khi thêm hoặc sửa dữ liệu.

Bảng mẫu đã khai báo `NOT NULL`. Nếu cột trong đề cho phép `NULL` và yêu cầu bắt buộc có giá trị, thêm `SoLuong IS NOT NULL AND` trước điều kiện trong `CHECK`, thay `SoLuong` bằng tên cột của đề.

## Bước 3 · Thử dữ liệu

Chạy khối sau một lần trong CSDL luyện tập. Cả ba giá trị đều hợp lệ.

```sql
INSERT INTO KhoDemo (SoLuong) VALUES (1), (12), (20);
SELECT SoLuong FROM KhoDemo;
```

Chạy riêng lệnh sau. SQL Server sẽ từ chối giá trị `21` vì vi phạm ràng buộc.

```sql
INSERT INTO KhoDemo (SoLuong) VALUES (21);
```

## Tự kiểm trước khi gửi

- Với từng mã đề, thử đúng cận dưới, đúng cận trên, thấp hơn cận dưới
  và cao hơn cận trên. Nếu cột cho phép NULL, thử cả NULL.
- Số trong T-SQL viết liền, ví dụ 1200000, dù đề in 1,200,000 để dễ đọc.
- Với UPDATE, đổi một giá trị đang hợp lệ thành giá trị vượt biên.

## Bài tập từ đề gốc

### Đề 101 · Câu 2.1

*Trang 2 của PDF*

Diện tích của một căn phòng trọ có giá trị từ 10 đến 50 m2. (0.5 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 2.1

*Trang 4 của PDF*

Giá thuê phòng trọ có giá trị trong khoảng từ 500,000 VNĐ đến 20,000,000 VNĐ. (0.5
điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
