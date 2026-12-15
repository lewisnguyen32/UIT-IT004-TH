-- Câu 11. Ngày mua hàng của khách thành viên phải từ ngày đăng ký.
CREATE TRIGGER TR_HD_NgayDangKy
ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN KHACHHANG kh ON i.MAKH = kh.MAKH
        WHERE i.NGHD < kh.NGDK OR i.NGHD IS NULL OR kh.NGDK IS NULL
    )
    BEGIN
        RAISERROR(N'Ngày mua hàng phải từ ngày khách hàng đăng ký thành viên.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_KH_NgayDangKy
ON KHACHHANG
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN HOADON hd ON i.MAKH = hd.MAKH
        WHERE hd.NGHD < i.NGDK OR hd.NGHD IS NULL OR i.NGDK IS NULL
    )
    BEGIN
        RAISERROR(N'Ngày đăng ký không hợp lệ với hóa đơn đã lập.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 12. Ngày bán hàng phải từ ngày nhân viên vào làm.
CREATE TRIGGER TR_HD_NgayVaoLam
ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN NHANVIEN nv ON i.MANV = nv.MANV
        WHERE i.NGHD < nv.NGVL OR i.NGHD IS NULL OR nv.NGVL IS NULL
    )
    BEGIN
        RAISERROR(N'Ngày bán hàng phải từ ngày nhân viên vào làm.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_NV_NgayVaoLam
ON NHANVIEN
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN HOADON hd ON i.MANV = hd.MANV
        WHERE hd.NGHD < i.NGVL OR hd.NGHD IS NULL OR i.NGVL IS NULL
    )
    BEGIN
        RAISERROR(N'Ngày vào làm không hợp lệ với hóa đơn đã lập.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 13. Mỗi hóa đơn phải có ít nhất một chi tiết.
CREATE TRIGGER TR_HD_CanhBaoChiTiet
ON HOADON
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE NOT EXISTS (
            SELECT 1
            FROM CTHD ct
            WHERE ct.SOHD = i.SOHD
        )
    )
    BEGIN
        PRINT N'Hóa đơn mới chưa có chi tiết. Hãy thêm chi tiết hóa đơn.';
    END
END
GO

CREATE TRIGGER TR_CTHD_ItNhatMotChiTiet
ON CTHD
AFTER DELETE, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM DELETED d
        JOIN HOADON hd ON d.SOHD = hd.SOHD
        WHERE NOT EXISTS (
            SELECT 1
            FROM CTHD ct
            WHERE ct.SOHD = d.SOHD
        )
    )
    BEGIN
        RAISERROR(N'Hóa đơn phải còn ít nhất một chi tiết.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 14. Trị giá hóa đơn bằng tổng số lượng nhân với giá bán.
CREATE TRIGGER TR_CTHD_TriGia
ON CTHD
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE hd
    SET TRIGIA = (
        SELECT ISNULL(SUM(ct.SL * sp.GIA), 0)
        FROM CTHD ct
        JOIN SANPHAM sp ON ct.MASP = sp.MASP
        WHERE ct.SOHD = hd.SOHD
    )
    FROM HOADON hd
    WHERE hd.SOHD IN (
        SELECT SOHD FROM INSERTED
        UNION
        SELECT SOHD FROM DELETED
    );
END
GO

CREATE TRIGGER TR_SP_TriGiaHoaDon
ON SANPHAM
AFTER UPDATE
AS
BEGIN
    IF NOT UPDATE(GIA)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN CTHD ct ON i.MASP = ct.MASP
    )
    BEGIN
        PRINT N'Đã tính lại trị giá hóa đơn theo giá bán hiện tại.';

        UPDATE hd
        SET TRIGIA = (
            SELECT ISNULL(SUM(ct.SL * sp.GIA), 0)
            FROM CTHD ct
            JOIN SANPHAM sp ON ct.MASP = sp.MASP
            WHERE ct.SOHD = hd.SOHD
        )
        FROM HOADON hd
        WHERE hd.SOHD IN (
            SELECT ct.SOHD
            FROM CTHD ct
            JOIN INSERTED i ON ct.MASP = i.MASP
        );
    END
END
GO

CREATE TRIGGER TR_HD_KiemTraTriGia
ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE i.TRIGIA IS NULL OR i.TRIGIA <> (
            SELECT ISNULL(SUM(ct.SL * sp.GIA), 0)
            FROM CTHD ct
            JOIN SANPHAM sp ON ct.MASP = sp.MASP
            WHERE ct.SOHD = i.SOHD
        )
    )
    BEGIN
        PRINT N'Trị giá hóa đơn chưa đúng và đã được tính lại.';

        UPDATE hd
        SET TRIGIA = (
            SELECT ISNULL(SUM(ct.SL * sp.GIA), 0)
            FROM CTHD ct
            JOIN SANPHAM sp ON ct.MASP = sp.MASP
            WHERE ct.SOHD = hd.SOHD
        )
        FROM HOADON hd
        JOIN INSERTED i ON hd.SOHD = i.SOHD;
    END
END
GO

-- Câu 15. Doanh số khách hàng bằng tổng trị giá hóa đơn của khách đó.
CREATE TRIGGER TR_HD_DoanhSo
ON HOADON
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE kh
    SET DOANHSO = (
        SELECT ISNULL(SUM(hd.TRIGIA), 0)
        FROM HOADON hd
        WHERE hd.MAKH = kh.MAKH
    )
    FROM KHACHHANG kh
    WHERE kh.MAKH IN (
        SELECT MAKH FROM INSERTED
        UNION
        SELECT MAKH FROM DELETED
    );
END
GO

CREATE TRIGGER TR_KH_KiemTraDoanhSo
ON KHACHHANG
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE i.DOANHSO IS NULL OR i.DOANHSO <> (
            SELECT ISNULL(SUM(hd.TRIGIA), 0)
            FROM HOADON hd
            WHERE hd.MAKH = i.MAKH
        )
    )
    BEGIN
        PRINT N'Doanh số khách hàng chưa đúng và đã được tính lại.';

        UPDATE kh
        SET DOANHSO = (
            SELECT ISNULL(SUM(hd.TRIGIA), 0)
            FROM HOADON hd
            WHERE hd.MAKH = kh.MAKH
        )
        FROM KHACHHANG kh
        JOIN INSERTED i ON kh.MAKH = i.MAKH;
    END
END
GO
