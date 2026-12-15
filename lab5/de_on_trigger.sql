-- Câu 2.3. Chạy riêng từng đề trên các bảng của đề đó.
-- Đề 101 và 201 đều xử lý INSERT trên CHITIETTTDV.
USE QLPT;
GO

-- Đề 101. Tính thành tiền khi thêm chi tiết sử dụng dịch vụ.
CREATE TRIGGER TR_De101_ThanhTien
ON CHITIETTTDV
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN DICHVU dv ON i.MaDV = dv.MaDV
        WHERE i.ThanhTien <> CONVERT(MONEY, i.ChiSoDV * dv.DonGia)
           OR (i.ThanhTien IS NULL AND i.ChiSoDV IS NOT NULL AND dv.DonGia IS NOT NULL)
           OR (i.ThanhTien IS NOT NULL AND (i.ChiSoDV IS NULL OR dv.DonGia IS NULL))
    )
    BEGIN
        PRINT N'Đã vi phạm. Thành tiền dịch vụ đã được tính lại.';

        UPDATE ct
        SET ThanhTien = ct.ChiSoDV * dv.DonGia
        FROM CHITIETTTDV ct
        JOIN INSERTED i ON ct.MaPTT = i.MaPTT AND ct.MaDV = i.MaDV
        JOIN DICHVU dv ON ct.MaDV = dv.MaDV;
    END
END
GO

-- Đề 102. Tính thành tiền khi sửa chi tiết sử dụng dịch vụ.
CREATE TRIGGER TR_De102_ThanhTien
ON CHITIETTTDV
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN DICHVU dv ON i.MaDV = dv.MaDV
        WHERE i.ThanhTien <> CONVERT(MONEY, i.ChiSoDV * dv.DonGia)
           OR (i.ThanhTien IS NULL AND i.ChiSoDV IS NOT NULL AND dv.DonGia IS NOT NULL)
           OR (i.ThanhTien IS NOT NULL AND (i.ChiSoDV IS NULL OR dv.DonGia IS NULL))
    )
    BEGIN
        PRINT N'Đã vi phạm. Thành tiền dịch vụ đã được tính lại.';

        UPDATE ct
        SET ThanhTien = ct.ChiSoDV * dv.DonGia
        FROM CHITIETTTDV ct
        JOIN INSERTED i ON ct.MaPTT = i.MaPTT AND ct.MaDV = i.MaDV
        JOIN DICHVU dv ON ct.MaDV = dv.MaDV;
    END
END
GO

-- Đề 201. Tính tổng tiền dịch vụ khi thêm chi tiết sử dụng dịch vụ.
CREATE TRIGGER TR_De201_SoTienDichVu
ON CHITIETTTDV
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM PHIEUTINHTIEN ptt
        JOIN INSERTED i ON i.MaPTT = ptt.MaPTT
        WHERE ptt.SoTienDichVu IS NULL OR ptt.SoTienDichVu <> (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETTTDV ct
            WHERE ct.MaPTT = ptt.MaPTT
        )
    )
    BEGIN
        PRINT N'Đã vi phạm. Số tiền dịch vụ của phiếu đã được tính lại.';

        UPDATE ptt
        SET SoTienDichVu = (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETTTDV ct
            WHERE ct.MaPTT = ptt.MaPTT
        )
        FROM PHIEUTINHTIEN ptt
        WHERE ptt.MaPTT IN (SELECT MaPTT FROM INSERTED);
    END
END
GO

-- Đề 202. Tính tổng tiền dịch vụ khi xóa chi tiết sử dụng dịch vụ.
CREATE TRIGGER TR_De202_SoTienDichVu
ON CHITIETTTDV
AFTER DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM PHIEUTINHTIEN ptt
        JOIN DELETED d ON d.MaPTT = ptt.MaPTT
        WHERE ptt.SoTienDichVu IS NULL OR ptt.SoTienDichVu <> (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETTTDV ct
            WHERE ct.MaPTT = ptt.MaPTT
        )
    )
    BEGIN
        PRINT N'Đã vi phạm. Số tiền dịch vụ của phiếu đã được tính lại.';

        UPDATE ptt
        SET SoTienDichVu = (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETTTDV ct
            WHERE ct.MaPTT = ptt.MaPTT
        )
        FROM PHIEUTINHTIEN ptt
        WHERE ptt.MaPTT IN (SELECT MaPTT FROM DELETED);
    END
END
GO

USE QLKB;
GO

-- Đề 301. Tính trị giá đơn thuốc khi thêm chi tiết đơn thuốc.
CREATE TRIGGER TR_De301_TriGiaDonThuoc
ON CHITIETDT
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM DONTHUOC dt
        JOIN INSERTED i ON i.MaDT = dt.MaDT
        WHERE dt.TriGiaDT IS NULL OR dt.TriGiaDT <> (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETDT ct
            WHERE ct.MaDT = dt.MaDT
        )
    )
    BEGIN
        PRINT N'Đã vi phạm. Trị giá đơn thuốc đã được tính lại.';

        UPDATE dt
        SET TriGiaDT = (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETDT ct
            WHERE ct.MaDT = dt.MaDT
        )
        FROM DONTHUOC dt
        WHERE dt.MaDT IN (SELECT MaDT FROM INSERTED);
    END
END
GO

-- Đề 302. Tính trị giá đơn thuốc khi xóa chi tiết đơn thuốc.
CREATE TRIGGER TR_De302_TriGiaDonThuoc
ON CHITIETDT
AFTER DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM DONTHUOC dt
        JOIN DELETED d ON d.MaDT = dt.MaDT
        WHERE dt.TriGiaDT IS NULL OR dt.TriGiaDT <> (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETDT ct
            WHERE ct.MaDT = dt.MaDT
        )
    )
    BEGIN
        PRINT N'Đã vi phạm. Trị giá đơn thuốc đã được tính lại.';

        UPDATE dt
        SET TriGiaDT = (
            SELECT ISNULL(SUM(ct.ThanhTien), 0)
            FROM CHITIETDT ct
            WHERE ct.MaDT = dt.MaDT
        )
        FROM DONTHUOC dt
        WHERE dt.MaDT IN (SELECT MaDT FROM DELETED);
    END
END
GO
