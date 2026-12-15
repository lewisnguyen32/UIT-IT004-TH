# CSDL thực hành · Câu 2.3 · Trigger tính thành tiền dịch vụ

Nguồn bài tập · [Đề thi thực hành HK1 2024–2025](../tmp/2024_2025_HK1_DE%20THI%20THUC%20HANH.pdf), trang 1–4.

Áp dụng **Cách 2 – Cảnh báo và tự động cập nhật** theo hướng dẫn của cô Trương Minh Châu ở slide 6–7 và 20. `ThanhTien` là cột có thể tính lại từ `ChiSoDV × DonGia`. Khi phát hiện giá trị chưa đúng, trigger in cảnh báo và cập nhật lại `ThanhTien`. [Lý thuyết Lab 05](../Lab/Lab05/LyThuyet_Trigger.md) · [Slide của cô](../Lab/Lab05/Lab05-CSDL-CachXuLyTrigger.pptx)

## 1. Đọc ràng buộc và lập bảng tầm ảnh hưởng

`CHITIETTTDV` giữ `ChiSoDV` và `ThanhTien`. Nối với `DICHVU` theo `MaDV` để lấy `DonGia`. Khóa của một dòng chi tiết là **cặp** `(MaPTT, MaDV)`.

| Bảng | Thêm | Xóa | Sửa |
| --- | --- | --- | --- |
| `CHITIETTTDV` | **Đề 101** · Tính tiền cho chi tiết vừa thêm. | Chi tiết đã xóa không còn thành tiền để tính lại. | **Đề 102** · Tính lại cho chi tiết vừa sửa, kể cả khi sửa `ChiSoDV`, `MaDV` hoặc `ThanhTien`. |
| `DICHVU` | Dịch vụ mới chưa có chi tiết tham chiếu. | Khóa ngoại kiểm soát dịch vụ đang được tham chiếu. | Đổi `DonGia` có thể ảnh hưởng đến các chi tiết đã có. Câu 2.3 chỉ yêu cầu sự kiện trên `CHITIETTTDV`. |

## 2. Viết theo khuôn mẫu ở slide 20

1. Gắn trigger vào `CHITIETTTDV`. Chọn `AFTER INSERT` cho đề 101 hoặc `AFTER UPDATE` cho đề 102. Cả hai đọc giá trị mới từ `INSERTED`.
2. Dùng `IF EXISTS` để tìm chi tiết có `ThanhTien` khác kết quả tính lại. Chuyển kết quả nhân sang `MONEY` để so sánh cùng kiểu với `ThanhTien`. Mẫu dưới xét riêng trường hợp chỉ một vế là `NULL` vì phép so sánh `<>` không bắt được trường hợp này.
3. Nếu có dòng sai, dùng `PRINT` để cảnh báo rồi `UPDATE` theo mẫu của cô. Giới hạn `UPDATE` vào các dòng có **cả hai mã** khớp với `INSERTED`.

### Mẫu áp dụng cho đề 101

Chạy định nghĩa trigger như một batch riêng trong database luyện tập. Mẫu đặt bảng trong schema `dbo`. Nếu đang luyện trên `master.QLPT`, chọn database `master` và đổi tất cả tiền tố `dbo.` thành `QLPT.`. `CREATE OR ALTER TRIGGER` là cú pháp ở slide 22 khi trigger có thể đã tồn tại.

```sql
CREATE OR ALTER TRIGGER dbo.TR_CHITIETTTDV_KiemTraThanhTien
ON dbo.CHITIETTTDV
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED AS i
        JOIN dbo.DICHVU AS dv ON dv.MaDV = i.MaDV
        WHERE i.ThanhTien <> CONVERT(MONEY, i.ChiSoDV * dv.DonGia)
           OR (i.ThanhTien IS NULL AND i.ChiSoDV IS NOT NULL AND dv.DonGia IS NOT NULL)
           OR (i.ThanhTien IS NOT NULL AND (i.ChiSoDV IS NULL OR dv.DonGia IS NULL))
    )
    BEGIN
        PRINT N'Cảnh báo: Thành tiền đã được tính lại theo chỉ số và đơn giá.';

        UPDATE dbo.CHITIETTTDV
        SET ThanhTien = (
            SELECT CONVERT(MONEY, CHITIETTTDV.ChiSoDV * dv.DonGia)
            FROM dbo.DICHVU AS dv
            WHERE dv.MaDV = CHITIETTTDV.MaDV
        )
        WHERE EXISTS (
            SELECT 1
            FROM INSERTED AS i
            WHERE i.MaPTT = CHITIETTTDV.MaPTT
              AND i.MaDV = CHITIETTTDV.MaDV
        );
    END;
END;
```

### Đổi sang đề 102

Trong cùng mẫu, đổi `AFTER INSERT` thành `AFTER UPDATE`. `INSERTED` lúc này giữ các giá trị **sau khi sửa**, nên vẫn dùng cùng công thức và cùng cặp khóa để cập nhật. Nếu chạy lại với cùng tên trigger, định nghĩa mới áp dụng cho sự kiện của đề 102.

## 3. Thử dữ liệu đúng và sai

Giả sử dịch vụ có đơn giá 10.000 đồng và dùng chỉ số 3, thành tiền đúng là 30.000 đồng.

| Thử | Kết quả cần kiểm tra |
| --- | --- |
| Đề 101 · Thêm chi tiết với `ChiSoDV = 3` và `ThanhTien = 30000`. | Chi tiết được lưu với thành tiền 30.000 đồng, không có cảnh báo. |
| Đề 101 · Thêm chi tiết với `ChiSoDV = 3` và `ThanhTien = 100`. | Có cảnh báo. Chi tiết được lưu với thành tiền đã sửa thành 30.000 đồng. |
| Đề 102 · Sửa chỉ số của chi tiết từ 3 thành 4 và giữ nguyên thành tiền. | Có cảnh báo. Chỉ số mới được lưu và thành tiền được sửa thành 40.000 đồng. |
| Thêm hoặc sửa nhiều chi tiết trong một lệnh, có chi tiết sai. | Các chi tiết trong lệnh có thành tiền đúng sau khi trigger chạy. Chi tiết ngoài lệnh không bị cập nhật. |

Chạy `SELECT` theo cả `MaPTT` và `MaDV` sau mỗi lần thử để kiểm tra giá trị đã lưu.

## Bài tập từ đề gốc

### Đề 101 · Câu 2.3

*Trang 2 của PDF*

Số tiền của mỗi dịch vụ đã sử dụng (ThanhTien) trong chi tiết tính tiền được tính bằng
chỉ số đã sử dụng (ChiSoDV) nhân với đơn giá (DonGia) của dịch vụ đó. Hãy viết trigger
để tạo ràng buộc trên cho thao tác thêm mới một chi tiết sử dụng dịch vụ. (1 điểm)

**Bài làm đề 101**

```sql
-- Viết SQL của bạn ở đây
```

### Đề 102 · Câu 2.3

*Trang 4 của PDF*

Số tiền của mỗi dịch vụ đã sử dụng (ThanhTien) trong chi tiết tính tiền được tính bằng
chỉ số đã sử dụng (ChiSoDV) nhân với đơn giá (DonGia) của dịch vụ đó. Hãy viết trigger
để tạo ràng buộc trên cho thao tác sửa một chi tiết sử dụng dịch vụ. (1 điểm)

**Bài làm đề 102**

```sql
-- Viết SQL của bạn ở đây
```
