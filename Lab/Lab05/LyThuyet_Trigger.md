# Lab 05 · Các cách xử lý Trigger

Tóm tắt slide của cô **Trương Minh Châu**, môn IT004 – Cơ sở dữ liệu, Trường Đại học Công nghệ Thông tin, ĐHQG-HCM. [Slide gốc Lab05-CSDL-CachXuLyTrigger](./Lab05-CSDL-CachXuLyTrigger.pptx)

## Chọn cách xử lý theo ràng buộc

Theo slide 6–7, đọc ràng buộc, lập bảng tầm ảnh hưởng gồm thao tác thêm, xóa, sửa trên các bảng liên quan, rồi chọn cách xử lý. Viết trigger cho các thao tác cần theo dõi và thử dữ liệu đúng, sai.

| Cách | Khi dùng | Khi phát hiện vi phạm |
| --- | --- | --- |
| **1 · Báo lỗi và ROLLBACK** | Điều kiện bắt buộc phải thỏa, chẳng hạn ngày bán phải từ ngày vào làm hoặc mỗi kỳ chỉ được học tối đa 3 môn. | Báo lỗi, hoàn tác giao dịch và thoát trigger. |
| **2 · Cảnh báo và tự động cập nhật** | Giá trị đúng có thể tính lại từ dữ liệu hiện có, chẳng hạn trị giá hóa đơn hoặc sĩ số. | Giữ thao tác và cập nhật cột tính toán cho đúng. |
| **Chỉ cảnh báo** | Trường hợp đặc biệt ở slide 10. Khi vừa thêm hóa đơn, chi tiết chưa thể có vì phải thêm bảng cha trước. | In cảnh báo để người dùng bổ sung chi tiết. |

## Cách 1 · Báo lỗi và hoàn tác

Theo slide 8, đặt **điều kiện vi phạm** trong `IF EXISTS`, chẳng hạn kiểm tra `NGHD < NGVL` khi ràng buộc yêu cầu `NGHD >= NGVL`. `IF EXISTS` xét được cả tập dòng thay đổi. Khi tìm thấy vi phạm, chạy đủ ba lệnh theo thứ tự sau.

```sql
RAISERROR(N'Thông báo lỗi', 16, 1);
ROLLBACK TRANSACTION;
RETURN;
```

## Cách 2 · Cảnh báo và tính lại

- Slide 16–19 tính lại **các dòng bị ảnh hưởng**. Khi tổng hoặc số đếm nằm ở bảng khác, lấy khóa cần tính lại từ `INSERTED` và `DELETED`. Ví dụ chuyển một chi tiết từ hóa đơn A sang B thì tính lại cả A và B. Với tập rỗng, dùng `ISNULL(SUM(...), 0)` cho tổng. `COUNT(*)` trả về 0.
- Slide 20 xử lý trường hợp sửa trực tiếp cột tính toán. Dùng `IF EXISTS` để phát hiện giá trị sai trong `INSERTED`, `PRINT` để cảnh báo, rồi `UPDATE` các dòng tương ứng. Mẫu của cô sửa lại `LOP.SISO` bằng số học viên thực tế.

| Lệnh | `INSERTED` | `DELETED` |
| --- | --- | --- |
| `INSERT` | Dòng vừa thêm | Rỗng |
| `UPDATE` | Giá trị mới | Giá trị cũ |
| `DELETE` | Rỗng | Dòng vừa xóa |

## Lỗi thường gặp theo slide 22

- Gán một biến từ `INSERTED` chỉ kiểm tra được một dòng. Dùng `IF EXISTS` để xét tập các dòng vừa thay đổi.
- Ở Cách 1, `RAISERROR` mức 16 cần đi cùng `ROLLBACK TRANSACTION` và `RETURN`.
- Khi kiểm tra không có chi tiết liên quan, dùng `NOT EXISTS` hoặc `LEFT JOIN` để giữ được trường hợp thiếu dòng.
- Đối chiếu lại bảng tầm ảnh hưởng để đủ sự kiện. Khi trigger đã tồn tại, slide hướng dẫn dùng `CREATE OR ALTER TRIGGER` hoặc xóa trigger cũ trước khi tạo lại.

Câu 2.3 đề 101/102 áp dụng mẫu slide 20 để tính lại `ThanhTien`. [Hướng dẫn thực hành 2.3](<../../CSDL - Luyen de 101-102 - Markdown/04_Trigger_INSERT_UPDATE.md>)
