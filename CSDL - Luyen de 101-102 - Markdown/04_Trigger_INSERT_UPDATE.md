# CSDL thực hành · Câu 2.3 · Trigger kiểm tra dữ liệu qua hai bảng

Nguồn bài tập · 2024_2025_HK1_DE THI THUC HANH.pdf

Cú pháp theo [Lab 05 – Trigger](../tmp/Lab05-CSDL.pptx), slide 4–16. Chọn database luyện tập trong SSMS hoặc DBeaver và chạy mỗi khối tạo hoặc sửa trigger như một batch riêng. Trong SSMS, dùng `GO` để tách batch. Trong DBeaver, có thể bôi đen và chạy cả khối từ `CREATE TRIGGER` hoặc `ALTER TRIGGER` đến `END;` cuối.

## Khi công thức cần dữ liệu ở bảng khác

`CHECK` kiểm tra điều kiện trên một dòng. Câu 2.3 cần đối chiếu chỉ số và thành tiền trong bảng chi tiết với đơn giá trong bảng dịch vụ, nên dùng trigger DML.

| Thành phần | Vai trò |
| --- | --- |
| `CREATE TRIGGER schema.TenTrigger` | Tạo trigger trong schema của bảng gắn trigger. |
| `ON schema.TenBang` | Chọn bảng được theo dõi. |
| `AFTER INSERT` hoặc `FOR INSERT` | Hai cách viết cùng ý nghĩa trong SQL Server. Trigger chạy sau khi lệnh thêm đã thực hiện và trước khi giao dịch chốt. |
| `AFTER INSERT, UPDATE` | Tổ hợp hai sự kiện của cùng bảng. SQL Server hỗ trợ thêm sự kiện `DELETE`. |
| `AS BEGIN ... END` | Phần thân kiểm tra, chạy một lần cho mỗi câu lệnh và có thể nhận nhiều dòng. |

Hai bảng ảo có cùng cột với bảng gắn trigger.

| Lệnh | `inserted` | `deleted` |
| --- | --- | --- |
| `INSERT` | Giá trị của các dòng vừa thêm | Rỗng |
| `UPDATE` | Giá trị mới của các dòng vừa sửa | Giá trị cũ của các dòng vừa sửa |
| `DELETE` | Rỗng | Giá trị của các dòng vừa xóa |

### Bảng tầm ảnh hưởng cho câu 2.3

| Bảng | Thêm | Xóa | Sửa |
| --- | --- | --- | --- |
| `CHITIETTTDV` | Có thể thêm chi tiết sai thành tiền. Đề **101** kiểm tra thao tác này. | Bỏ dòng chi tiết khỏi tập cần kiểm tra. | Có thể sửa thành tiền hoặc dữ liệu dùng trong phép tính. Đề **102** kiểm tra thao tác này. |
| `DICHVU` | Thêm một dịch vụ mới. | Áp dụng ràng buộc khóa ngoại của đề. | Đổi `DonGia` có thể ảnh hưởng công thức của chi tiết cũ. Đề 101 và 102 chỉ yêu cầu trigger trên `CHITIETTTDV`. |

Cả hai đề kiểm tra giá trị mới từ `inserted`. Dùng `IF EXISTS` để tìm **ít nhất một dòng sai**. Biến vô hướng lấy từ `inserted` chỉ giữ một bộ giá trị nên không đủ để kiểm tra cả lệnh tác động nhiều dòng. Với ràng buộc yêu cầu phải có một dòng liên quan, dùng `NOT EXISTS` tương quan theo từng dòng mới.

Trong phép tính của đề, `CONVERT(MONEY, ...)` đưa kết quả nhân `FLOAT` với `MONEY` về cùng kiểu với `ThanhTien`. Khi một giá trị bắt buộc có thể nhận `NULL` theo khai báo cột, kiểm tra riêng bằng `IS NULL`.

## Ba lệnh xử lý vi phạm trong Lab 05

1. `RAISERROR(N'Thông báo', 16, 1)` gửi lỗi. `16` là mức nghiêm trọng thường dùng khi dữ liệu nhập vi phạm quy tắc. `1` là trạng thái để nhận diện chỗ báo lỗi.
2. `ROLLBACK TRANSACTION` hoàn tác **toàn bộ giao dịch hiện tại**, gồm lệnh kích hoạt trigger. `ROLLBACK` và `ROLLBACK TRAN` là các cách viết ngắn.
3. `RETURN` thoát khỏi trigger sau khi hoàn tác.

`PRINT` hiển thị thông báo để quan sát khi gỡ lỗi. Trong bài ôn trước, bạn đã dùng `THROW 50001, N'Thông báo', 1`. `THROW` tuân theo `SET XACT_ABORT`, vốn mặc định bật trong trigger. Hai ví dụ dưới đây dùng bộ ba lệnh của slide để luyện cú pháp Lab 05. [ROLLBACK trong trigger](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/rollback-transaction-transact-sql#interoperability) · [XACT_ABORT](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-xact-abort-transact-sql)

## Ví dụ đăng ký lớp

Mỗi dòng đăng ký có số chỗ tối đa theo lớp. Lớp 1 nhận tối đa 30 chỗ và lớp 2 nhận tối đa 24 chỗ. Chạy khối chuẩn bị một lần trong database luyện tập rồi tạo trigger bằng cách 1. Sau đó có thể dùng cách 2 để thay định nghĩa của chính trigger này.

```sql
CREATE TABLE dbo.LOP_DEMO (
    MaLop INT PRIMARY KEY,
    SiSoToiDa INT NOT NULL
);

CREATE TABLE dbo.DANGKY_DEMO (
    MaDK INT PRIMARY KEY,
    MaLop INT NOT NULL REFERENCES dbo.LOP_DEMO(MaLop),
    SoCho INT NOT NULL
);

INSERT INTO dbo.LOP_DEMO (MaLop, SiSoToiDa) VALUES (1, 30), (2, 24);
INSERT INTO dbo.DANGKY_DEMO (MaDK, MaLop, SoCho) VALUES (1, 1, 20), (2, 2, 15);
```

### Cách 1 · AFTER và IF EXISTS với JOIN

```sql
CREATE TRIGGER dbo.TR_DangKyDemo_GioiHan
ON dbo.DANGKY_DEMO
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.LOP_DEMO AS l ON l.MaLop = i.MaLop
        WHERE i.SoCho > l.SiSoToiDa
    )
    BEGIN
        RAISERROR(N'Số chỗ vượt giới hạn của lớp.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
```

### Cách 2 · FOR và EXISTS tương quan

`ALTER TRIGGER` sửa trigger đã tạo bằng cả phần định nghĩa. Trong khối này, truy vấn con bên trong tìm lớp vi phạm ứng với từng dòng `i` của `inserted`. Cả hai cách kiểm tra cùng ràng buộc trên cùng dữ liệu.

```sql
ALTER TRIGGER dbo.TR_DangKyDemo_GioiHan
ON dbo.DANGKY_DEMO
FOR INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE EXISTS (
            SELECT 1
            FROM dbo.LOP_DEMO AS l
            WHERE l.MaLop = i.MaLop
              AND i.SoCho > l.SiSoToiDa
        )
    )
    BEGIN
        RAISERROR(N'Số chỗ vượt giới hạn của lớp.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
```

### Chạy thử

Chạy riêng từng lệnh để quan sát kết quả. Khi trigger hoàn tác, SQL Server dừng các lệnh còn lại trong batch đã kích hoạt nó.

| Lệnh | Kết quả dự kiến |
| --- | --- |
| `UPDATE dbo.DANGKY_DEMO SET SoCho = 30 WHERE MaDK = 1;` | Được chấp nhận vì đúng giới hạn của lớp 1. |
| `UPDATE dbo.DANGKY_DEMO SET SoCho = 25;` | Bị từ chối vì lớp 2 chỉ nhận 24 chỗ. Cả hai dòng giữ giá trị trước lệnh này. |
| `INSERT INTO dbo.DANGKY_DEMO (MaDK, MaLop, SoCho) VALUES (3, 2, 25);` | Bị từ chối. |
| `INSERT INTO dbo.DANGKY_DEMO (MaDK, MaLop, SoCho) VALUES (3, 2, 24);` | Được chấp nhận. |

```sql
SELECT MaDK, MaLop, SoCho
FROM dbo.DANGKY_DEMO
ORDER BY MaDK;
```

Để xóa trigger mẫu, dùng `DROP TRIGGER dbo.TR_DangKyDemo_GioiHan;`. Từ slide 15, `UPDATE(TenCot)` có thể kiểm tra cột được nhắc tới trong lệnh sửa. Khi cần biết giá trị thật sự đổi, đối chiếu hai bảng ảo theo khóa.

## Tự kiểm trước khi gửi

- Đề 101 dùng sự kiện `AFTER INSERT` hoặc `FOR INSERT`. Thử một dòng đúng, một dòng sai và một lệnh thêm nhiều dòng có đúng một dòng sai.
- Đề 102 dùng `AFTER UPDATE` hoặc `FOR UPDATE`. Thử sửa thành sai rồi kiểm tra giá trị cũ, sau đó thử một bộ giá trị mới thỏa công thức.
- Kiểm tra riêng trường hợp `NULL` nếu cột cho phép rỗng và ràng buộc yêu cầu đủ dữ liệu.
- Khi thử trên nhiều dòng, dùng `SELECT` ở một batch riêng để kiểm tra kết quả sau lần báo lỗi.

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
