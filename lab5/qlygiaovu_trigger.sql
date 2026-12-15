-- Câu 9. Lớp trưởng phải là học viên của lớp đó.
CREATE TRIGGER TR_LOP_LopTruong
ON LOP
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE i.TRGLOP IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM HOCVIEN hv
            WHERE hv.MAHV = i.TRGLOP AND hv.MALOP = i.MALOP
        )
    )
    BEGIN
        RAISERROR(N'Lớp trưởng phải là học viên của lớp đó.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_HV_LopTruong
ON HOCVIEN
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN LOP l ON i.MAHV = l.TRGLOP
        WHERE i.MALOP <> l.MALOP OR i.MALOP IS NULL
    )
    BEGIN
        RAISERROR(N'Học viên làm lớp trưởng phải thuộc lớp mình phụ trách.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 10. Trưởng khoa thuộc khoa đó và có học vị TS hoặc PTS.
CREATE TRIGGER TR_KHOA_TruongKhoa
ON KHOA
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE i.TRGKHOA IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM GIAOVIEN gv
            WHERE gv.MAGV = i.TRGKHOA
              AND gv.MAKHOA = i.MAKHOA
              AND gv.HOCVI IN ('TS', 'PTS')
        )
    )
    BEGIN
        RAISERROR(N'Trưởng khoa phải thuộc khoa đó và có học vị TS hoặc PTS.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_GV_TruongKhoa
ON GIAOVIEN
AFTER UPDATE
AS
BEGIN
    IF NOT (UPDATE(MAKHOA) OR UPDATE(HOCVI))
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN KHOA k ON i.MAGV = k.TRGKHOA
        WHERE i.MAKHOA <> k.MAKHOA OR i.MAKHOA IS NULL
           OR i.HOCVI NOT IN ('TS', 'PTS') OR i.HOCVI IS NULL
    )
    BEGIN
        RAISERROR(N'Trưởng khoa phải thuộc khoa đó và có học vị TS hoặc PTS.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 15 và câu 22. Lớp phải học xong môn trước ngày học viên thi.
CREATE TRIGGER TR_KQ_DaHocXong
ON KETQUATHI
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN HOCVIEN hv ON i.MAHV = hv.MAHV
        WHERE NOT EXISTS (
            SELECT 1
            FROM GIANGDAY gd
            WHERE gd.MALOP = hv.MALOP AND gd.MAMH = i.MAMH
              AND gd.DENNGAY < i.NGTHI
        )
    )
    BEGIN
        RAISERROR(N'Lớp phải học xong môn trước ngày học viên thi.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_GD_DaHocXong
ON GIANGDAY
AFTER DELETE, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM DELETED d
        JOIN HOCVIEN hv ON d.MALOP = hv.MALOP
        JOIN KETQUATHI kq ON hv.MAHV = kq.MAHV AND d.MAMH = kq.MAMH
        WHERE NOT EXISTS (
            SELECT 1
            FROM GIANGDAY gd
            WHERE gd.MALOP = hv.MALOP AND gd.MAMH = kq.MAMH
              AND gd.DENNGAY < kq.NGTHI
        )
    )
    BEGIN
        RAISERROR(N'Thay đổi lịch học khiến lớp chưa học xong môn trước ngày thi.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_HV_DaHocXong
ON HOCVIEN
AFTER UPDATE
AS
BEGIN
    IF NOT UPDATE(MALOP)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN KETQUATHI kq ON i.MAHV = kq.MAHV
        WHERE NOT EXISTS (
            SELECT 1
            FROM GIANGDAY gd
            WHERE gd.MALOP = i.MALOP AND gd.MAMH = kq.MAMH
              AND gd.DENNGAY < kq.NGTHI
        )
    )
    BEGIN
        RAISERROR(N'Lớp mới phải học xong các môn trước ngày học viên đã thi.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 16. Mỗi lớp học tối đa 3 môn trong một học kỳ của một năm học.
CREATE TRIGGER TR_GD_ToiDaBaMon
ON GIANGDAY
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN GIANGDAY gd ON i.MALOP = gd.MALOP
                        AND i.HOCKY = gd.HOCKY
                        AND i.NAM = gd.NAM
        GROUP BY gd.MALOP, gd.HOCKY, gd.NAM
        HAVING COUNT(DISTINCT gd.MAMH) > 3
    )
    BEGIN
        RAISERROR(N'Mỗi lớp chỉ được học tối đa 3 môn trong một học kỳ.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 17. Sĩ số lớp bằng số học viên đang thuộc lớp.
CREATE TRIGGER TR_HV_SiSo
ON HOCVIEN
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE l
    SET SISO = (
        SELECT COUNT(*)
        FROM HOCVIEN hv
        WHERE hv.MALOP = l.MALOP
    )
    FROM LOP l
    WHERE l.MALOP IN (
        SELECT MALOP FROM INSERTED
        UNION
        SELECT MALOP FROM DELETED
    );
END
GO

CREATE TRIGGER TR_LOP_KiemTraSiSo
ON LOP
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE i.SISO IS NULL OR i.SISO <> (
            SELECT COUNT(*)
            FROM HOCVIEN hv
            WHERE hv.MALOP = i.MALOP
        )
    )
    BEGIN
        PRINT N'Sĩ số chưa đúng và đã được tính lại.';

        UPDATE l
        SET SISO = (
            SELECT COUNT(*)
            FROM HOCVIEN hv
            WHERE hv.MALOP = l.MALOP
        )
        FROM LOP l
        JOIN INSERTED i ON l.MALOP = i.MALOP;
    END
END
GO

-- Câu 18. Cấm (A, A) và cấm có đồng thời (A, B) với (B, A).
CREATE TRIGGER TR_DK_CapMonHoc
ON DIEUKIEN
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        WHERE i.MAMH = i.MAMH_TRUOC OR EXISTS (
            SELECT 1
            FROM DIEUKIEN dk
            WHERE dk.MAMH = i.MAMH_TRUOC AND dk.MAMH_TRUOC = i.MAMH
        )
    )
    BEGIN
        RAISERROR(N'Hai môn phải khác nhau và không được là môn học trước của nhau.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 19. Cùng học vị, học hàm, hệ số thì phải có cùng mức lương.
CREATE TRIGGER TR_GV_MucLuong
ON GIAOVIEN
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN GIAOVIEN gv ON (i.HOCVI = gv.HOCVI OR (i.HOCVI IS NULL AND gv.HOCVI IS NULL))
                        AND (i.HOCHAM = gv.HOCHAM OR (i.HOCHAM IS NULL AND gv.HOCHAM IS NULL))
                        AND (i.HESO = gv.HESO OR (i.HESO IS NULL AND gv.HESO IS NULL))
        WHERE i.MUCLUONG <> gv.MUCLUONG
           OR (i.MUCLUONG IS NULL AND gv.MUCLUONG IS NOT NULL)
           OR (i.MUCLUONG IS NOT NULL AND gv.MUCLUONG IS NULL)
    )
    BEGIN
        RAISERROR(N'Giáo viên cùng học vị, học hàm và hệ số phải có cùng mức lương.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 20. Thi lại khi lần thi liền trước tồn tại và có điểm dưới 5.
CREATE TRIGGER TR_KQ_DiemThiLai
ON KETQUATHI
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM KETQUATHI kq
        WHERE kq.LANTHI > 1
          AND kq.MAMH IN (
              SELECT i.MAMH FROM INSERTED i WHERE i.MAHV = kq.MAHV
              UNION
              SELECT d.MAMH FROM DELETED d WHERE d.MAHV = kq.MAHV
          )
          AND NOT EXISTS (
              SELECT 1
              FROM KETQUATHI truoc
              WHERE truoc.MAHV = kq.MAHV AND truoc.MAMH = kq.MAMH
                AND truoc.LANTHI = kq.LANTHI - 1
                AND truoc.DIEM < 5
          )
    )
    BEGIN
        RAISERROR(N'Chỉ được thi lại nếu lần thi liền trước có điểm dưới 5.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 21. Cùng học viên, cùng môn, lần thi sau phải có ngày thi lớn hơn.
CREATE TRIGGER TR_KQ_ThuTuNgayThi
ON KETQUATHI
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN KETQUATHI kq ON i.MAHV = kq.MAHV AND i.MAMH = kq.MAMH
                         AND i.LANTHI <> kq.LANTHI
        WHERE (i.LANTHI > kq.LANTHI AND i.NGTHI <= kq.NGTHI)
           OR (i.LANTHI < kq.LANTHI AND i.NGTHI >= kq.NGTHI)
           OR i.NGTHI IS NULL OR kq.NGTHI IS NULL
    )
    BEGIN
        RAISERROR(N'Ngày thi của lần sau phải lớn hơn ngày thi của lần trước.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 22 dùng chung bộ trigger với câu 15 ở trên.

-- Câu 23. Lớp phải học xong từng môn tiên quyết trước khi học môn sau.
CREATE TRIGGER TR_GD_MonHocTruoc
ON GIANGDAY
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM GIANGDAY gd
        JOIN DIEUKIEN dk ON gd.MAMH = dk.MAMH
        WHERE (
            EXISTS (
                SELECT 1
                FROM INSERTED i
                WHERE i.MALOP = gd.MALOP AND i.MAMH = gd.MAMH
            )
            OR EXISTS (
                SELECT 1
                FROM DELETED d
                WHERE d.MALOP = gd.MALOP AND d.MAMH = dk.MAMH_TRUOC
            )
        ) AND NOT EXISTS (
            SELECT 1
            FROM GIANGDAY truoc
            WHERE truoc.MALOP = gd.MALOP AND truoc.MAMH = dk.MAMH_TRUOC
              AND truoc.DENNGAY < gd.TUNGAY
        )
    )
    BEGIN
        RAISERROR(N'Lớp phải học xong các môn tiên quyết trước khi bắt đầu môn sau.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_DK_MonHocTruoc
ON DIEUKIEN
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN GIANGDAY gd ON i.MAMH = gd.MAMH
        WHERE NOT EXISTS (
            SELECT 1
            FROM GIANGDAY truoc
            WHERE truoc.MALOP = gd.MALOP AND truoc.MAMH = i.MAMH_TRUOC
              AND truoc.DENNGAY < gd.TUNGAY
        )
    )
    BEGIN
        RAISERROR(N'Điều kiện môn học chưa phù hợp với lịch giảng dạy của lớp.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- Câu 24. Giáo viên chỉ dạy những môn thuộc khoa mình.
CREATE TRIGGER TR_GD_GiaoVienCungKhoa
ON GIANGDAY
AFTER INSERT, UPDATE
AS
BEGIN
    IF NOT (UPDATE(MAGV) OR UPDATE(MAMH))
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN MONHOC mh ON i.MAMH = mh.MAMH
        WHERE NOT EXISTS (
            SELECT 1
            FROM GIAOVIEN gv
            WHERE gv.MAGV = i.MAGV AND gv.MAKHOA = mh.MAKHOA
        )
    )
    BEGIN
        RAISERROR(N'Giáo viên chỉ được dạy môn thuộc khoa mình.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_GV_GiaoVienCungKhoa
ON GIAOVIEN
AFTER UPDATE
AS
BEGIN
    IF NOT UPDATE(MAKHOA)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN GIANGDAY gd ON i.MAGV = gd.MAGV
        JOIN MONHOC mh ON gd.MAMH = mh.MAMH
        WHERE i.MAKHOA <> mh.MAKHOA OR i.MAKHOA IS NULL OR mh.MAKHOA IS NULL
    )
    BEGIN
        RAISERROR(N'Khoa mới của giáo viên phải phù hợp với các môn đã được phân công.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

CREATE TRIGGER TR_MH_GiaoVienCungKhoa
ON MONHOC
AFTER UPDATE
AS
BEGIN
    IF NOT UPDATE(MAKHOA)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM INSERTED i
        JOIN GIANGDAY gd ON i.MAMH = gd.MAMH
        WHERE NOT EXISTS (
            SELECT 1
            FROM GIAOVIEN gv
            WHERE gv.MAGV = gd.MAGV AND gv.MAKHOA = i.MAKHOA
        )
    )
    BEGIN
        RAISERROR(N'Khoa mới của môn học phải phù hợp với giáo viên đã được phân công.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO
