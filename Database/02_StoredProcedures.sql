/* ============================================================================
   DE 6 - WEBSITE QUAN LY THU VIEN PHAN TAN TRUC TUYEN
   Nhom 06 - lop IT15.055

   Tep 02: toan bo stored procedure.
   Chay SAU 01_CreateDatabase.sql va TRUOC 03_SeedData.sql.

   QUY UOC CHUNG CHO MOI THU TUC O DAY:

     - Thu tuc GHI (them / sua / xoa) tra ve MOT tap ket qua mot cot:
       ma ban ghi moi, hoac 1 khi thanh cong, hoac 0 khi tu choi.
       Kem theo @ThongBao NVARCHAR(300) OUTPUT giai thich ly do.

       Vi sao ca hai: ma tra ve de tang goi biet thanh cong hay khong ma
       khong phai doc chuoi; @ThongBao de nguoi dung doc duoc LY DO. Chi tra
       ve 0 thi man hinh chi noi duoc "khong luu duoc" - va nguoi dung khong
       biet phai sua cho nao.

     - Thu tuc DOC co phan trang nhan them @TongSo INT OUTPUT.

     - Moi thu tuc DOC deu boc ISNULL(...) quanh cac cot co the rong, de kieu
       du lieu cua tap ket qua la kieu KHONG NULL. Nho vay lop Model sinh ra
       o tang C# khong phai dung kieu nullable cho nhung cot ma nghiep vu bao
       dam luon co gia tri.
   ============================================================================ */

USE ThuVienChiNhanhDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ----------------------------------------------------------------------------
   Xoa moi thu tuc sp_* cu truoc khi tao lai.

   Sinh dong tu sys.procedures thay vi viet tay mot danh sach DROP: danh sach
   viet tay se lac hau ngay lan dau doi ten mot thu tuc, va thu tuc cu con
   lai trong CSDL van chay duoc - mot ban sao am tham cua logic da bi thay.
   ---------------------------------------------------------------------------- */
DECLARE @sql NVARCHAR(MAX) = N'';

SELECT @sql = @sql + N'DROP PROCEDURE ' + QUOTENAME(SCHEMA_NAME(schema_id))
                   + N'.' + QUOTENAME(name) + N';' + CHAR(13)
FROM   sys.procedures
WHERE  name LIKE 'sp[_]%';

IF LEN(@sql) > 0 EXEC sp_executesql @sql;
GO

/* ============================================================================
   PHAN 1: tai khoan, chi nhanh, the doc gia, tham so
   ============================================================================ */

/* ---------------------------------------------------------------- tblQuyDinh */
CREATE PROCEDURE sp_QuyDinh_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Khoa, GiaTri, MoTa FROM tblQuyDinh ORDER BY Khoa;
END
GO

CREATE PROCEDURE sp_QuyDinh_Lay
    @Khoa    VARCHAR(50),
    @MacDinh INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = @Khoa), @MacDinh);
END
GO

CREATE PROCEDURE sp_QuyDinh_Sua
    @Khoa     VARCHAR(50),
    @GiaTri   INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblQuyDinh WHERE Khoa = @Khoa)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tham số này.';
        SELECT 0; RETURN;
    END

    IF @GiaTri < 0
    BEGIN
        SET @ThongBao = N'Giá trị không được là số âm.';
        SELECT 0; RETURN;
    END

    UPDATE tblQuyDinh SET GiaTri = @GiaTri WHERE Khoa = @Khoa;
    SET @ThongBao = N'Đã lưu tham số.';
    SELECT 1;
END
GO

/* --------------------------------------------------------------- tblChiNhanh */
CREATE PROCEDURE sp_ChiNhanh_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChiNhanh, MaSo, TenChiNhanh, DiaChi, DienThoai, GioMoCua,
           KichHoat, NgayTao
    FROM   tblChiNhanh
    WHERE  (@ChiKichHoat = 0 OR KichHoat = 1)
    ORDER BY MaSo;
END
GO

CREATE PROCEDURE sp_ChiNhanh_GetById
    @MaChiNhanh INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChiNhanh, MaSo, TenChiNhanh, DiaChi, DienThoai, GioMoCua,
           KichHoat, NgayTao
    FROM   tblChiNhanh WHERE MaChiNhanh = @MaChiNhanh;
END
GO

/* Danh sach chi nhanh kem SO SACH DANG CO TAI DO - con so nay suy ra tu
   fn_ViTriBanSao, khong lay tu mot cot luu san nao. */
CREATE PROCEDURE sp_ChiNhanh_GetTongQuan
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  cn.MaChiNhanh, cn.MaSo, cn.TenChiNhanh, cn.DiaChi, cn.DienThoai,
            cn.GioMoCua, cn.KichHoat,
            ISNULL(x.SoTrenKe, 0)    AS SoTrenKe,
            ISNULL(x.SoDangMuon, 0)  AS SoDangMuon,
            ISNULL(y.SoThuThu, 0)    AS SoThuThu,
            ISNULL(z.SoTheCap, 0)    AS SoTheCap
    FROM    tblChiNhanh AS cn
            OUTER APPLY (
                SELECT SUM(CASE WHEN v.TrangThai = 1 THEN 1 ELSE 0 END) AS SoTrenKe,
                       SUM(CASE WHEN v.TrangThai = 2 THEN 1 ELSE 0 END) AS SoDangMuon
                FROM   dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaChiNhanhHienTai = cn.MaChiNhanh
            ) AS x
            OUTER APPLY (
                SELECT COUNT(*) AS SoThuThu FROM tblUser AS u
                WHERE  u.MaChiNhanh = cn.MaChiNhanh AND u.VaiTro = N'ThuThu'
                  AND  u.KichHoat = 1
            ) AS y
            OUTER APPLY (
                SELECT COUNT(*) AS SoTheCap FROM tblTheDocGia AS t
                WHERE  t.MaChiNhanhCap = cn.MaChiNhanh
            ) AS z
    ORDER BY cn.MaSo;
END
GO

CREATE PROCEDURE sp_ChiNhanh_Insert
    @MaSo        VARCHAR(10),
    @TenChiNhanh NVARCHAR(150),
    @DiaChi      NVARCHAR(300),
    @DienThoai   VARCHAR(20)   = NULL,
    @GioMoCua    NVARCHAR(100) = NULL,
    @KichHoat    BIT           = 1,
    @ThongBao    NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @MaSo = UPPER(LTRIM(RTRIM(ISNULL(@MaSo, ''))));

    IF LEN(@MaSo) < 2
    BEGIN
        SET @ThongBao = N'Mã số chi nhánh phải có ít nhất 2 ký tự.';
        SELECT 0; RETURN;
    END

    IF @MaSo COLLATE Latin1_General_BIN2 LIKE '%[^A-Z0-9]%'
    BEGIN
        SET @ThongBao = N'Mã số chi nhánh chỉ gồm chữ in hoa và số.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblChiNhanh WHERE MaSo = @MaSo)
    BEGIN
        SET @ThongBao = N'Mã số chi nhánh này đã được dùng.';
        SELECT 0; RETURN;
    END

    INSERT INTO tblChiNhanh (MaSo, TenChiNhanh, DiaChi, DienThoai, GioMoCua, KichHoat)
    VALUES (@MaSo, LTRIM(RTRIM(@TenChiNhanh)), LTRIM(RTRIM(@DiaChi)),
            @DienThoai, @GioMoCua, @KichHoat);

    SET @ThongBao = N'Đã thêm chi nhánh.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_ChiNhanh_Update
    @MaChiNhanh  INT,
    @TenChiNhanh NVARCHAR(150),
    @DiaChi      NVARCHAR(300),
    @DienThoai   VARCHAR(20)   = NULL,
    @GioMoCua    NVARCHAR(100) = NULL,
    @KichHoat    BIT           = 1,
    @ThongBao    NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh WHERE MaChiNhanh = @MaChiNhanh)
    BEGIN
        SET @ThongBao = N'Không tìm thấy chi nhánh.';
        SELECT 0; RETURN;
    END

    /* Khoa mot chi nhanh dang giu sach dang cho muon la tao ra mot cho khong
       ai nhan tra duoc. Chan tu day. */
    IF @KichHoat = 0 AND EXISTS (
        SELECT 1 FROM dbo.fn_ViTriBanSao() AS v
        WHERE v.MaChiNhanhHienTai = @MaChiNhanh AND v.TrangThai = 2)
    BEGIN
        SET @ThongBao = N'Chi nhánh này còn tài liệu đang cho mượn, chưa thể ngừng hoạt động.';
        SELECT 0; RETURN;
    END

    UPDATE tblChiNhanh
    SET    TenChiNhanh = LTRIM(RTRIM(@TenChiNhanh)),
           DiaChi      = LTRIM(RTRIM(@DiaChi)),
           DienThoai   = @DienThoai,
           GioMoCua    = @GioMoCua,
           KichHoat    = @KichHoat
    WHERE  MaChiNhanh = @MaChiNhanh;

    SET @ThongBao = N'Đã lưu chi nhánh.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_ChiNhanh_Delete
    @MaChiNhanh INT,
    @ThongBao   NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh WHERE MaChiNhanh = @MaChiNhanh)
    BEGIN
        SET @ThongBao = N'Không tìm thấy chi nhánh.';
        SELECT 0; RETURN;
    END

    /* Bon phep kiem, moi phep mot ly do rieng - va tra ve THONG BAO KHAC NHAU.
       Gop ca bon thanh mot cau "khong xoa duoc" thi nguoi dung khong biet phai
       don cho nao truoc. */
    IF EXISTS (SELECT 1 FROM tblBanSao WHERE MaChiNhanhGoc = @MaChiNhanh)
    BEGIN
        SET @ThongBao = N'Chi nhánh này còn bản sao thuộc về nó. Hãy chuyển hoặc thanh lý trước.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblUser WHERE MaChiNhanh = @MaChiNhanh)
    BEGIN
        SET @ThongBao = N'Còn thủ thư thuộc chi nhánh này.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblTheDocGia WHERE MaChiNhanhCap = @MaChiNhanh)
    BEGIN
        SET @ThongBao = N'Chi nhánh này đã cấp thẻ độc giả, không xoá được.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblPhieuMuon WHERE ChiNhanhMuon = @MaChiNhanh)
    BEGIN
        SET @ThongBao = N'Chi nhánh này đã có phiếu mượn, không xoá được.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblChiNhanh WHERE MaChiNhanh = @MaChiNhanh;
    SET @ThongBao = N'Đã xoá chi nhánh.';
    SELECT 1;
END
GO

/* ------------------------------------------------------------------- tblUser */

/* Dang ky tren web: LUON la vai tro DocGia, va tao luon THE DOC GIA trong
   CUNG MOT GIAO DICH.

   Vi sao mot giao dich: trong he thong nay mot doc gia khong co the la mot
   trang thai hong - moi man hinh "the cua toi", "dang ky muon", "dat truoc"
   deu gia dinh the ton tai. Tach lam hai loi goi thi chi can loi goi thu hai
   that bai la sinh ra dung trang thai do, va vi tai khoan da ton tai roi nen
   nguoi do cung khong dang ky lai duoc.

   Thu tuc KHONG nhan tham so vai tro: duong dang ky cong khai chi can them
   mot o an la tu cap duoc quyen quan tri. Viec tao tai khoan co chon vai tro
   nam o sp_User_Them, va chi man hinh quan tri goi tro toi. */
CREATE PROCEDURE sp_User_DangKy
    @Username     NVARCHAR(50),
    @PasswordHash NVARCHAR(64),
    @PasswordSalt NVARCHAR(32),
    @HoTen        NVARCHAR(100),
    @Email        NVARCHAR(100) = NULL,
    @DienThoai    VARCHAR(20)   = NULL,
    @DiaChi       NVARCHAR(300) = NULL,
    @NgaySinh     DATE          = NULL,
    @MaChiNhanhCap INT,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @Username = LTRIM(RTRIM(ISNULL(@Username, '')));

    IF LEN(@Username) < 3
    BEGIN
        SET @ThongBao = N'Tên đăng nhập phải có ít nhất 3 ký tự.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblUser WHERE Username = @Username)
    BEGIN
        SET @ThongBao = N'Tên đăng nhập này đã có người dùng.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh
                   WHERE MaChiNhanh = @MaChiNhanhCap AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Chi nhánh đăng ký không hợp lệ.';
        SELECT 0; RETURN;
    END

    DECLARE @thang INT =
        ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'THE_SO_THANG'), 12);

    DECLARE @ma INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO tblUser (Username, PasswordHash, PasswordSalt, HoTen,
                             Email, DienThoai, DiaChi, NgaySinh, VaiTro, KichHoat)
        VALUES (@Username, @PasswordHash, @PasswordSalt, LTRIM(RTRIM(@HoTen)),
                NULLIF(LTRIM(RTRIM(ISNULL(@Email, ''))), ''),
                NULLIF(LTRIM(RTRIM(ISNULL(@DienThoai, ''))), ''),
                NULLIF(LTRIM(RTRIM(ISNULL(@DiaChi, ''))), ''),
                @NgaySinh, N'DocGia', 1);

        SET @ma = CAST(SCOPE_IDENTITY() AS INT);

        /* So the sinh tu ma so chi nhanh + ma tai khoan: vua duy nhat, vua
           doc ra la biet the do chi nhanh nao cap. */
        DECLARE @maSoCN VARCHAR(10) =
            (SELECT MaSo FROM tblChiNhanh WHERE MaChiNhanh = @MaChiNhanhCap);

        INSERT INTO tblTheDocGia (SoThe, UserID, MaChiNhanhCap, NgayHetHan, TrangThai)
        VALUES (@maSoCN + '-' + RIGHT('000000' + CAST(@ma AS VARCHAR(10)), 6),
                @ma, @MaChiNhanhCap,
                DATEADD(MONTH, @thang, CAST(GETDATE() AS DATE)), 1);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không tạo được tài khoản. Vui lòng thử lại.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã tạo tài khoản và cấp thẻ độc giả.';
    SELECT @ma;
END
GO

/* Quan tri tao tai khoan, duoc chon vai tro. Tach khoi sp_User_DangKy de
   duong dang ky cong khai KHONG BAO GIO nhan tham so vai tro. */
CREATE PROCEDURE sp_User_Them
    @Username     NVARCHAR(50),
    @PasswordHash NVARCHAR(64),
    @PasswordSalt NVARCHAR(32),
    @HoTen        NVARCHAR(100),
    @Email        NVARCHAR(100) = NULL,
    @DienThoai    VARCHAR(20)   = NULL,
    @VaiTro       NVARCHAR(20),
    @MaChiNhanh   INT           = NULL,
    @KichHoat     BIT           = 1,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @Username = LTRIM(RTRIM(ISNULL(@Username, '')));

    IF @VaiTro NOT IN (N'Admin', N'ThuThu', N'DocGia')
    BEGIN
        SET @ThongBao = N'Vai trò không hợp lệ.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblUser WHERE Username = @Username)
    BEGIN
        SET @ThongBao = N'Tên đăng nhập này đã có người dùng.';
        SELECT 0; RETURN;
    END

    IF @VaiTro = N'ThuThu' AND (@MaChiNhanh IS NULL OR NOT EXISTS
        (SELECT 1 FROM tblChiNhanh WHERE MaChiNhanh = @MaChiNhanh))
    BEGIN
        SET @ThongBao = N'Thủ thư bắt buộc phải thuộc một chi nhánh.';
        SELECT 0; RETURN;
    END

    INSERT INTO tblUser (Username, PasswordHash, PasswordSalt, HoTen, Email,
                         DienThoai, VaiTro, MaChiNhanh, KichHoat)
    VALUES (@Username, @PasswordHash, @PasswordSalt, LTRIM(RTRIM(@HoTen)),
            NULLIF(LTRIM(RTRIM(ISNULL(@Email, ''))), ''),
            NULLIF(LTRIM(RTRIM(ISNULL(@DienThoai, ''))), ''),
            @VaiTro,
            CASE WHEN @VaiTro = N'ThuThu' THEN @MaChiNhanh ELSE NULL END,
            @KichHoat);

    SET @ThongBao = N'Đã tạo tài khoản.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_User_GetByUsername
    @Username NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserID, u.Username, u.PasswordHash, u.PasswordSalt, u.HoTen,
           u.Email, u.DienThoai, u.DiaChi, u.NgaySinh, u.VaiTro,
           /* 0 = "khong thuoc chi nhanh nao" (quan tri vien va doc gia).
              Dung 0 chu khong dung null vi AuthGuard.CurrentChiNhanhId va
              phep kiem RequireThuThuCuaChiNhanh deu lam viec tren int, va
              0 khong the trung ma chi nhanh nao (IDENTITY bat dau tu 1). */
           ISNULL(u.MaChiNhanh, 0) AS MaChiNhanh, u.KichHoat, u.NgayTao,
           ISNULL(cn.TenChiNhanh, N'') AS TenChiNhanh,
           ISNULL(td.MaThe, 0)         AS MaThe,
           ISNULL(td.SoThe, '')        AS SoThe
    FROM   tblUser AS u
           LEFT JOIN tblChiNhanh  AS cn ON cn.MaChiNhanh = u.MaChiNhanh
           LEFT JOIN tblTheDocGia AS td ON td.UserID = u.UserID
    WHERE  u.Username = @Username;
END
GO

CREATE PROCEDURE sp_User_GetById
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserID, u.Username, u.PasswordHash, u.PasswordSalt, u.HoTen,
           u.Email, u.DienThoai, u.DiaChi, u.NgaySinh, u.VaiTro,
           /* 0 = "khong thuoc chi nhanh nao" (quan tri vien va doc gia).
              Dung 0 chu khong dung null vi AuthGuard.CurrentChiNhanhId va
              phep kiem RequireThuThuCuaChiNhanh deu lam viec tren int, va
              0 khong the trung ma chi nhanh nao (IDENTITY bat dau tu 1). */
           ISNULL(u.MaChiNhanh, 0) AS MaChiNhanh, u.KichHoat, u.NgayTao,
           ISNULL(cn.TenChiNhanh, N'') AS TenChiNhanh,
           ISNULL(td.MaThe, 0)         AS MaThe,
           ISNULL(td.SoThe, '')        AS SoThe
    FROM   tblUser AS u
           LEFT JOIN tblChiNhanh  AS cn ON cn.MaChiNhanh = u.MaChiNhanh
           LEFT JOIN tblTheDocGia AS td ON td.UserID = u.UserID
    WHERE  u.UserID = @UserID;
END
GO

CREATE PROCEDURE sp_User_GetPaged
    @TuKhoa     NVARCHAR(200) = NULL,
    @VaiTro     NVARCHAR(20)  = NULL,
    @MaChiNhanh INT           = NULL,
    @Trang      INT           = 1,
    @CoTrang    INT           = 20,
    @TongSo     INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(ISNULL(@TuKhoa, ''))), '');

    SELECT @TongSo = COUNT(*)
    FROM   tblUser AS u
    WHERE  (@TuKhoa IS NULL OR u.Username LIKE N'%' + @TuKhoa + N'%'
                            OR u.HoTen COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                            OR u.Email    LIKE N'%' + @TuKhoa + N'%')
      AND  (@VaiTro IS NULL OR u.VaiTro = @VaiTro)
      AND  (@MaChiNhanh IS NULL OR u.MaChiNhanh = @MaChiNhanh);

    SELECT u.UserID, u.Username, u.HoTen, u.Email, u.DienThoai, u.VaiTro,
           ISNULL(u.MaChiNhanh, 0) AS MaChiNhanh, u.KichHoat, u.NgayTao,
           ISNULL(cn.TenChiNhanh, N'') AS TenChiNhanh,
           ISNULL(td.SoThe, '')        AS SoThe
    FROM   tblUser AS u
           LEFT JOIN tblChiNhanh  AS cn ON cn.MaChiNhanh = u.MaChiNhanh
           LEFT JOIN tblTheDocGia AS td ON td.UserID = u.UserID
    WHERE  (@TuKhoa IS NULL OR u.Username LIKE N'%' + @TuKhoa + N'%'
                            OR u.HoTen COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                            OR u.Email    LIKE N'%' + @TuKhoa + N'%')
      AND  (@VaiTro IS NULL OR u.VaiTro = @VaiTro)
      AND  (@MaChiNhanh IS NULL OR u.MaChiNhanh = @MaChiNhanh)
    ORDER BY u.UserID DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_User_SuaHoSo
    @UserID    INT,
    @HoTen     NVARCHAR(100),
    @Email     NVARCHAR(100) = NULL,
    @DienThoai VARCHAR(20)   = NULL,
    @DiaChi    NVARCHAR(300) = NULL,
    @NgaySinh  DATE          = NULL,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài khoản.';
        SELECT 0; RETURN;
    END

    UPDATE tblUser
    SET    HoTen     = LTRIM(RTRIM(@HoTen)),
           Email     = NULLIF(LTRIM(RTRIM(ISNULL(@Email, ''))), ''),
           DienThoai = NULLIF(LTRIM(RTRIM(ISNULL(@DienThoai, ''))), ''),
           DiaChi    = NULLIF(LTRIM(RTRIM(ISNULL(@DiaChi, ''))), ''),
           NgaySinh  = @NgaySinh
    WHERE  UserID = @UserID;

    SET @ThongBao = N'Đã lưu hồ sơ.';
    SELECT 1;
END
GO

/* Doi mat khau SINH SALT MOI. Giu lai salt cu la mot thoi quen xau: hai chuoi
   bam cua cung mot tai khoan o hai thoi diem se dung chung salt, va bat cu ai
   doc duoc ban sao luu cu cung so sanh duoc "mat khau da doi hay chua". */
CREATE PROCEDURE sp_User_DoiMatKhau
    @UserID       INT,
    @PasswordHash NVARCHAR(64),
    @PasswordSalt NVARCHAR(32),
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài khoản.';
        SELECT 0; RETURN;
    END

    UPDATE tblUser
    SET    PasswordHash = @PasswordHash, PasswordSalt = @PasswordSalt
    WHERE  UserID = @UserID;

    SET @ThongBao = N'Đã đổi mật khẩu.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_User_DoiVaiTro
    @UserID     INT,
    @VaiTro     NVARCHAR(20),
    @MaChiNhanh INT = NULL,
    @NguoiThucHien INT,
    @ThongBao   NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF @VaiTro NOT IN (N'Admin', N'ThuThu', N'DocGia')
    BEGIN
        SET @ThongBao = N'Vai trò không hợp lệ.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài khoản.';
        SELECT 0; RETURN;
    END

    /* KHONG cho tu ha vai tro cua chinh minh: nguoi dang lam viec bam nham
       mot lan la tu khoa minh ra ngoai khu quan tri, va khong con duong nao
       vao lai tru viec sua thang trong CSDL. */
    IF @UserID = @NguoiThucHien AND @VaiTro <> N'Admin'
    BEGIN
        SET @ThongBao = N'Không thể tự hạ vai trò của chính mình.';
        SELECT 0; RETURN;
    END

    /* Va khong cho ha nguoi quan tri CUOI CUNG. */
    IF @VaiTro <> N'Admin'
       AND EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID AND VaiTro = N'Admin')
       AND (SELECT COUNT(*) FROM tblUser WHERE VaiTro = N'Admin' AND KichHoat = 1) <= 1
    BEGIN
        SET @ThongBao = N'Đây là người quản trị duy nhất còn hoạt động.';
        SELECT 0; RETURN;
    END

    IF @VaiTro = N'ThuThu' AND (@MaChiNhanh IS NULL OR NOT EXISTS
        (SELECT 1 FROM tblChiNhanh WHERE MaChiNhanh = @MaChiNhanh))
    BEGIN
        SET @ThongBao = N'Thủ thư bắt buộc phải thuộc một chi nhánh.';
        SELECT 0; RETURN;
    END

    UPDATE tblUser
    SET    VaiTro = @VaiTro,
           MaChiNhanh = CASE WHEN @VaiTro = N'ThuThu' THEN @MaChiNhanh ELSE NULL END
    WHERE  UserID = @UserID;

    SET @ThongBao = N'Đã đổi vai trò.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_User_DoiTrangThai
    @UserID   INT,
    @KichHoat BIT,
    @NguoiThucHien INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài khoản.';
        SELECT 0; RETURN;
    END

    IF @KichHoat = 0 AND @UserID = @NguoiThucHien
    BEGIN
        SET @ThongBao = N'Không thể tự khoá tài khoản của chính mình.';
        SELECT 0; RETURN;
    END

    IF @KichHoat = 0
       AND EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID AND VaiTro = N'Admin')
       AND (SELECT COUNT(*) FROM tblUser WHERE VaiTro = N'Admin' AND KichHoat = 1) <= 1
    BEGIN
        SET @ThongBao = N'Đây là người quản trị duy nhất còn hoạt động.';
        SELECT 0; RETURN;
    END

    UPDATE tblUser SET KichHoat = @KichHoat WHERE UserID = @UserID;
    SET @ThongBao = CASE WHEN @KichHoat = 1 THEN N'Đã mở tài khoản.'
                         ELSE N'Đã khoá tài khoản.' END;
    SELECT 1;
END
GO

CREATE PROCEDURE sp_User_Delete
    @UserID   INT,
    @NguoiThucHien INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài khoản.';
        SELECT 0; RETURN;
    END

    IF @UserID = @NguoiThucHien
    BEGIN
        SET @ThongBao = N'Không thể tự xoá tài khoản của chính mình.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblUser WHERE UserID = @UserID AND VaiTro = N'Admin')
       AND (SELECT COUNT(*) FROM tblUser WHERE VaiTro = N'Admin') <= 1
    BEGIN
        SET @ThongBao = N'Đây là người quản trị duy nhất.';
        SELECT 0; RETURN;
    END

    /* ------------------------------------------------------------------
       TAI KHOAN DA CHAM VAO LUU THONG THI KHONG XOA, CHI KHOA.

       Day khong phai su than trong qua muc, ma la he qua truc tiep cua so
       su kien chi-them. Neu xoa tai khoan nay thi phai lam mot trong hai
       viec, va ca hai deu sai:

         - Xoa theo ca nhung dong su kien no da ghi: mat lich su cua nhung
           cuon sach khong lien quan gi den no.
         - Go ten nguoi ghi ra khoi su kien (UPDATE ... SET NguoiGhi = NULL):
           trigger chi-them chan lai, va dung ra la phai chan - mot ban ghi
           lich su bi sua la mot lich su khong con dung.

       Nen luat o day la: tai khoan da tac nghiep thi KHOA (sp_User_DoiTrangThai),
       khong xoa. Chi tai khoan chua tung tac nghiep moi xoa duoc - tuc la
       nhung tai khoan tao nham.
       ------------------------------------------------------------------ */
    IF EXISTS (SELECT 1 FROM tblSuKienBanSao WHERE NguoiGhi = @UserID)
    BEGIN
        SET @ThongBao = N'Tài khoản này đã ghi nhật ký lưu thông tài liệu nên không xoá được. Hãy khoá tài khoản thay vì xoá.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblPhieuMuon    WHERE NguoiLap     = @UserID)
    OR EXISTS (SELECT 1 FROM tblChiTietMuon  WHERE NguoiNhanTra = @UserID)
    OR EXISTS (SELECT 1 FROM tblLuanChuyen   WHERE NguoiTao     = @UserID)
    OR EXISTS (SELECT 1 FROM tblGiaHan       WHERE NguoiGiaHan  = @UserID)
    OR EXISTS (SELECT 1 FROM tblPhiTre       WHERE NguoiThu     = @UserID)
    BEGIN
        SET @ThongBao = N'Tài khoản này đã lập phiếu hoặc xử lý nghiệp vụ nên không xoá được. Hãy khoá tài khoản thay vì xoá.';
        SELECT 0; RETURN;
    END

    /* Doc gia da tung muon sach thi cung khong xoa: xoa tai khoan se cascade
       mat the, va nhung phieu muon tro toi the do se thanh phieu khong biet
       cua ai. */
    IF EXISTS (
        SELECT 1 FROM tblTheDocGia AS td
                 INNER JOIN tblPhieuMuon AS pm ON pm.MaThe = td.MaThe
        WHERE  td.UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Độc giả này đã có phiếu mượn nên không xoá được. Hãy khoá tài khoản hoặc khoá thẻ.';
        SELECT 0; RETURN;
    END

    IF EXISTS (
        SELECT 1 FROM tblTheDocGia AS td
                 INNER JOIN tblDatTruoc AS dt ON dt.MaThe = td.MaThe
        WHERE  td.UserID = @UserID)
    BEGIN
        SET @ThongBao = N'Độc giả này đã có lượt đặt trước nên không xoá được.';
        SELECT 0; RETURN;
    END

    /* Den day thi tai khoan chua he tac nghiep: xoa duoc, va the doc gia
       (neu co) di theo bang cascade. */
    DELETE FROM tblUser WHERE UserID = @UserID;

    SET @ThongBao = N'Đã xoá tài khoản.';
    SELECT 1;
END
GO

/* -------------------------------------------------------------- tblTheDocGia */
CREATE PROCEDURE sp_TheDocGia_GetById
    @MaThe INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT td.MaThe, td.SoThe, td.UserID, td.MaChiNhanhCap, td.NgayCap,
           td.NgayHetHan, td.TrangThai, ISNULL(td.GhiChu, N'') AS GhiChu,
           u.HoTen, u.Email, u.DienThoai, u.KichHoat AS TaiKhoanMo,
           cn.TenChiNhanh,
           /* Ket qua cua ham vo huong nguoi dung tu viet luon duoc SQL Server
              coi la "nhan null". Boc ISNULL de tang tren khong phai viet
              "?? 0" o moi cho dung hai con so nay. */
           ISNULL(dbo.fn_TheConHieuLuc(td.MaThe), 0)  AS ConHieuLuc,
           ISNULL(dbo.fn_SoSachDangMuon(td.MaThe), 0) AS SoDangMuon
    FROM   tblTheDocGia AS td
           INNER JOIN tblUser     AS u  ON u.UserID = td.UserID
           INNER JOIN tblChiNhanh AS cn ON cn.MaChiNhanh = td.MaChiNhanhCap
    WHERE  td.MaThe = @MaThe;
END
GO

CREATE PROCEDURE sp_TheDocGia_GetByUser
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT td.MaThe, td.SoThe, td.UserID, td.MaChiNhanhCap, td.NgayCap,
           td.NgayHetHan, td.TrangThai, ISNULL(td.GhiChu, N'') AS GhiChu,
           u.HoTen, u.Email, u.DienThoai, u.KichHoat AS TaiKhoanMo,
           cn.TenChiNhanh,
           ISNULL(dbo.fn_TheConHieuLuc(td.MaThe), 0)  AS ConHieuLuc,
           ISNULL(dbo.fn_SoSachDangMuon(td.MaThe), 0) AS SoDangMuon
    FROM   tblTheDocGia AS td
           INNER JOIN tblUser     AS u  ON u.UserID = td.UserID
           INNER JOIN tblChiNhanh AS cn ON cn.MaChiNhanh = td.MaChiNhanhCap
    WHERE  td.UserID = @UserID;
END
GO

CREATE PROCEDURE sp_TheDocGia_GetBySoThe
    @SoThe VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT td.MaThe, td.SoThe, td.UserID, td.MaChiNhanhCap, td.NgayCap,
           td.NgayHetHan, td.TrangThai, ISNULL(td.GhiChu, N'') AS GhiChu,
           u.HoTen, u.Email, u.DienThoai, u.KichHoat AS TaiKhoanMo,
           cn.TenChiNhanh,
           ISNULL(dbo.fn_TheConHieuLuc(td.MaThe), 0)  AS ConHieuLuc,
           ISNULL(dbo.fn_SoSachDangMuon(td.MaThe), 0) AS SoDangMuon
    FROM   tblTheDocGia AS td
           INNER JOIN tblUser     AS u  ON u.UserID = td.UserID
           INNER JOIN tblChiNhanh AS cn ON cn.MaChiNhanh = td.MaChiNhanhCap
    WHERE  td.SoThe = LTRIM(RTRIM(@SoThe));
END
GO

CREATE PROCEDURE sp_TheDocGia_GetPaged
    @TuKhoa     NVARCHAR(200) = NULL,
    @MaChiNhanh INT           = NULL,
    @TrangThai  TINYINT       = NULL,
    @Trang      INT           = 1,
    @CoTrang    INT           = 20,
    @TongSo     INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(ISNULL(@TuKhoa, ''))), '');

    SELECT @TongSo = COUNT(*)
    FROM   tblTheDocGia AS td INNER JOIN tblUser AS u ON u.UserID = td.UserID
    WHERE  (@TuKhoa IS NULL OR td.SoThe LIKE '%' + @TuKhoa + '%'
                            OR u.HoTen COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%')
      AND  (@MaChiNhanh IS NULL OR td.MaChiNhanhCap = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR td.TrangThai = @TrangThai);

    SELECT td.MaThe, td.SoThe, td.UserID, td.MaChiNhanhCap, td.NgayCap,
           td.NgayHetHan, td.TrangThai,
           u.HoTen, u.Email, u.DienThoai,
           cn.TenChiNhanh,
           ISNULL(dbo.fn_TheConHieuLuc(td.MaThe), 0)  AS ConHieuLuc,
           ISNULL(dbo.fn_SoSachDangMuon(td.MaThe), 0) AS SoDangMuon
    FROM   tblTheDocGia AS td
           INNER JOIN tblUser     AS u  ON u.UserID = td.UserID
           INNER JOIN tblChiNhanh AS cn ON cn.MaChiNhanh = td.MaChiNhanhCap
    WHERE  (@TuKhoa IS NULL OR td.SoThe LIKE '%' + @TuKhoa + '%'
                            OR u.HoTen COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%')
      AND  (@MaChiNhanh IS NULL OR td.MaChiNhanhCap = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR td.TrangThai = @TrangThai)
    ORDER BY td.MaThe DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_TheDocGia_DoiTrangThai
    @MaThe     INT,
    @TrangThai TINYINT,
    @GhiChu    NVARCHAR(300) = NULL,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF @TrangThai NOT IN (1, 2, 3)
    BEGIN
        SET @ThongBao = N'Trạng thái thẻ không hợp lệ.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblTheDocGia WHERE MaThe = @MaThe)
    BEGIN
        SET @ThongBao = N'Không tìm thấy thẻ.';
        SELECT 0; RETURN;
    END

    UPDATE tblTheDocGia
    SET    TrangThai = @TrangThai,
           GhiChu    = NULLIF(LTRIM(RTRIM(ISNULL(@GhiChu, ''))), '')
    WHERE  MaThe = @MaThe;

    SET @ThongBao = N'Đã cập nhật trạng thái thẻ.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_TheDocGia_GiaHanThe
    @MaThe    INT,
    @SoThang  INT = NULL,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblTheDocGia WHERE MaThe = @MaThe)
    BEGIN
        SET @ThongBao = N'Không tìm thấy thẻ.';
        SELECT 0; RETURN;
    END

    IF @SoThang IS NULL OR @SoThang <= 0
        SET @SoThang = ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'THE_SO_THANG'), 12);

    /* Gia han tinh tu NGAY LON HON giua han cu va hom nay: the con han thi
       cong tiep vao han cu (khong lam nguoi doc mat phan con lai), the da het
       han thi tinh lai tu hom nay (khong cap mot the "het han ngay khi gia
       han"). */
    DECLARE @moc DATE = (
        SELECT CASE WHEN NgayHetHan > CAST(GETDATE() AS DATE)
                    THEN NgayHetHan ELSE CAST(GETDATE() AS DATE) END
        FROM   tblTheDocGia WHERE MaThe = @MaThe);

    UPDATE tblTheDocGia
    SET    NgayHetHan = DATEADD(MONTH, @SoThang, @moc),
           TrangThai  = CASE WHEN TrangThai = 3 THEN 1 ELSE TrangThai END
    WHERE  MaThe = @MaThe;

    SET @ThongBao = N'Đã gia hạn thẻ đến ' +
        CONVERT(NVARCHAR(10), DATEADD(MONTH, @SoThang, @moc), 103) + N'.';
    SELECT 1;
END
GO

/* ============================================================================
   PHAN 2: loai tai lieu, chu de, tai lieu, ban sao
   ============================================================================ */

/* ----------------------------------------------------------- tblLoaiTaiLieu */
CREATE PROCEDURE sp_LoaiTaiLieu_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLoai, TenLoai, SoNgayMuon, SoLanGiaHan, ChoMuonVeNha, KichHoat
    FROM   tblLoaiTaiLieu
    WHERE  (@ChiKichHoat = 0 OR KichHoat = 1)
    ORDER BY TenLoai;
END
GO

CREATE PROCEDURE sp_LoaiTaiLieu_GetById
    @MaLoai INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLoai, TenLoai, SoNgayMuon, SoLanGiaHan, ChoMuonVeNha, KichHoat
    FROM   tblLoaiTaiLieu WHERE MaLoai = @MaLoai;
END
GO

/* Luu (them hoac sua) - mot thu tuc cho ca hai chieu, quyet dinh bang @MaLoai.
   Gop lai de quy tac kiem tra chi co MOT ban: tach thanh Insert va Update thi
   som muon mot ben duoc them dieu kien ma ben kia thi khong. */
CREATE PROCEDURE sp_LoaiTaiLieu_Luu
    @MaLoai       INT,
    @TenLoai      NVARCHAR(100),
    @SoNgayMuon   INT,
    @SoLanGiaHan  INT,
    @ChoMuonVeNha BIT,
    @KichHoat     BIT = 1,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @TenLoai = LTRIM(RTRIM(ISNULL(@TenLoai, '')));

    IF LEN(@TenLoai) < 2
    BEGIN
        SET @ThongBao = N'Tên loại tài liệu quá ngắn.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblLoaiTaiLieu
               WHERE TenLoai = @TenLoai AND MaLoai <> ISNULL(@MaLoai, 0))
    BEGIN
        SET @ThongBao = N'Tên loại tài liệu này đã có.';
        SELECT 0; RETURN;
    END

    /* Hai cot nay khong duoc noi hai chuyen khac nhau: loai khong cho muon ve
       nha thi so ngay muon phai la 0. Rang buoc CHECK o CSDL la lop chan cuoi,
       nhung o day chan truoc de tra ve cau giai thich duoc thay vi loi 547. */
    IF @ChoMuonVeNha = 0 SET @SoNgayMuon = 0;

    IF @ChoMuonVeNha = 1 AND @SoNgayMuon <= 0
    BEGIN
        SET @ThongBao = N'Loại cho mượn về nhà phải có số ngày mượn lớn hơn 0.';
        SELECT 0; RETURN;
    END

    IF @SoNgayMuon > 180
    BEGIN
        SET @ThongBao = N'Số ngày mượn tối đa là 180.';
        SELECT 0; RETURN;
    END

    IF @SoLanGiaHan < 0 OR @SoLanGiaHan > 5
    BEGIN
        SET @ThongBao = N'Số lần gia hạn phải từ 0 đến 5.';
        SELECT 0; RETURN;
    END

    IF ISNULL(@MaLoai, 0) > 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM tblLoaiTaiLieu WHERE MaLoai = @MaLoai)
        BEGIN
            SET @ThongBao = N'Không tìm thấy loại tài liệu.';
            SELECT 0; RETURN;
        END

        UPDATE tblLoaiTaiLieu
        SET    TenLoai = @TenLoai, SoNgayMuon = @SoNgayMuon,
               SoLanGiaHan = @SoLanGiaHan, ChoMuonVeNha = @ChoMuonVeNha,
               KichHoat = @KichHoat
        WHERE  MaLoai = @MaLoai;

        SET @ThongBao = N'Đã lưu loại tài liệu.';
        SELECT @MaLoai; RETURN;
    END

    INSERT INTO tblLoaiTaiLieu (TenLoai, SoNgayMuon, SoLanGiaHan, ChoMuonVeNha, KichHoat)
    VALUES (@TenLoai, @SoNgayMuon, @SoLanGiaHan, @ChoMuonVeNha, @KichHoat);

    SET @ThongBao = N'Đã thêm loại tài liệu.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_LoaiTaiLieu_Delete
    @MaLoai   INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblLoaiTaiLieu WHERE MaLoai = @MaLoai)
    BEGIN
        SET @ThongBao = N'Không tìm thấy loại tài liệu.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblTaiLieu WHERE MaLoai = @MaLoai)
    BEGIN
        SET @ThongBao = N'Còn tài liệu thuộc loại này. Có thể ngừng kích hoạt thay vì xoá.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblLoaiTaiLieu WHERE MaLoai = @MaLoai;
    SET @ThongBao = N'Đã xoá loại tài liệu.';
    SELECT 1;
END
GO

/* ------------------------------------------------------------------ tblChuDe */
CREATE PROCEDURE sp_ChuDe_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  cd.MaChuDe, cd.TenChuDe, cd.DuongDan, cd.ThuTu, cd.KichHoat,
            ISNULL(x.SoTaiLieu, 0) AS SoTaiLieu
    FROM    tblChuDe AS cd
            OUTER APPLY (
                SELECT COUNT(*) AS SoTaiLieu FROM tblTaiLieu AS tl
                WHERE  tl.MaChuDe = cd.MaChuDe AND tl.KichHoat = 1
            ) AS x
    WHERE   (@ChiKichHoat = 0 OR cd.KichHoat = 1)
    ORDER BY cd.ThuTu, cd.TenChuDe;
END
GO

CREATE PROCEDURE sp_ChuDe_GetById
    @MaChuDe INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChuDe, TenChuDe, DuongDan, ThuTu, KichHoat
    FROM   tblChuDe WHERE MaChuDe = @MaChuDe;
END
GO

CREATE PROCEDURE sp_ChuDe_GetByDuongDan
    @DuongDan VARCHAR(80)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChuDe, TenChuDe, DuongDan, ThuTu, KichHoat
    FROM   tblChuDe WHERE DuongDan = LOWER(LTRIM(RTRIM(@DuongDan)));
END
GO

CREATE PROCEDURE sp_ChuDe_Luu
    @MaChuDe  INT,
    @TenChuDe NVARCHAR(150),
    @DuongDan VARCHAR(80),
    @ThuTu    INT = 0,
    @KichHoat BIT = 1,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @TenChuDe = LTRIM(RTRIM(ISNULL(@TenChuDe, '')));
    SET @DuongDan = LOWER(LTRIM(RTRIM(ISNULL(@DuongDan, ''))));

    IF LEN(@TenChuDe) < 2
    BEGIN
        SET @ThongBao = N'Tên chủ đề quá ngắn.';
        SELECT 0; RETURN;
    END

    IF LEN(@DuongDan) < 2
    BEGIN
        SET @ThongBao = N'Đường dẫn chủ đề quá ngắn.';
        SELECT 0; RETURN;
    END

    /* COLLATE ..._BIN2 la bat buoc: doi chieu mac dinh khong phan biet hoa
       thuong nen '[^a-z0-9-]' mot minh van cho 'Chu-De' di qua. */
    IF @DuongDan COLLATE Latin1_General_BIN2 LIKE '%[^a-z0-9-]%'
    BEGIN
        SET @ThongBao = N'Đường dẫn chỉ gồm chữ thường, số và dấu gạch ngang.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblChuDe
               WHERE DuongDan = @DuongDan AND MaChuDe <> ISNULL(@MaChuDe, 0))
    BEGIN
        SET @ThongBao = N'Đường dẫn này đã được dùng cho chủ đề khác.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblChuDe
               WHERE TenChuDe = @TenChuDe AND MaChuDe <> ISNULL(@MaChuDe, 0))
    BEGIN
        SET @ThongBao = N'Tên chủ đề này đã có.';
        SELECT 0; RETURN;
    END

    IF ISNULL(@MaChuDe, 0) > 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM tblChuDe WHERE MaChuDe = @MaChuDe)
        BEGIN
            SET @ThongBao = N'Không tìm thấy chủ đề.';
            SELECT 0; RETURN;
        END

        UPDATE tblChuDe
        SET    TenChuDe = @TenChuDe, DuongDan = @DuongDan,
               ThuTu = @ThuTu, KichHoat = @KichHoat
        WHERE  MaChuDe = @MaChuDe;

        SET @ThongBao = N'Đã lưu chủ đề.';
        SELECT @MaChuDe; RETURN;
    END

    INSERT INTO tblChuDe (TenChuDe, DuongDan, ThuTu, KichHoat)
    VALUES (@TenChuDe, @DuongDan, @ThuTu, @KichHoat);

    SET @ThongBao = N'Đã thêm chủ đề.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_ChuDe_Delete
    @MaChuDe  INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblChuDe WHERE MaChuDe = @MaChuDe)
    BEGIN
        SET @ThongBao = N'Không tìm thấy chủ đề.';
        SELECT 0; RETURN;
    END

    /* Khoa ngoai tblTaiLieu.MaChuDe de NO ACTION chu khong SET NULL, nen
       phai go tay o day. Viet ON DELETE SET NULL thi SQL Server tu choi:
       xoa mot chu de va xoa mot loai tai lieu la hai duong cung tro ve
       tblTaiLieu, va do la loi 1785 "multiple cascade paths".

       Hai lenh phai nam trong CUNG MOT GIAO DICH: neu go xong ma lenh xoa
       that bai thi cac tai lieu da bi mat chu de ma chu de van con. */
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE tblTaiLieu SET MaChuDe = NULL WHERE MaChuDe = @MaChuDe;
        DELETE FROM tblChuDe WHERE MaChuDe = @MaChuDe;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không xoá được chủ đề này.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã xoá chủ đề. Các tài liệu thuộc chủ đề này chuyển về "chưa phân loại".';
    SELECT 1;
END
GO

/* ---------------------------------------------------------------- tblTaiLieu */
CREATE PROCEDURE sp_TaiLieu_GetById
    @MaTaiLieu INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT tl.MaTaiLieu, ISNULL(tl.MaISBN, '') AS MaISBN, tl.TieuDe,
           ISNULL(tl.TacGia, N'') AS TacGia,
           ISNULL(tl.NhaXuatBan, N'') AS NhaXuatBan,
           tl.NamXuatBan, tl.MaLoai, tl.MaChuDe,
           ISNULL(tl.TomTat, N'') AS TomTat,
           ISNULL(tl.AnhBia, '') AS AnhBia,
           tl.KichHoat, tl.NgayTao, tl.SoBanSao,
           lt.TenLoai, lt.SoNgayMuon, lt.SoLanGiaHan, lt.ChoMuonVeNha,
           ISNULL(cd.TenChuDe, N'') AS TenChuDe,
           ISNULL(cd.DuongDan, '')  AS DuongDanChuDe,
           /* So ban sao dang tren ke tren TOAN HE THONG - suy ra tu so su
              kien, khong lay tu cot luu san nao. */
           ISNULL(x.SoTrenKe, 0) AS SoTrenKe
    FROM   tblTaiLieu AS tl
           INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
           LEFT  JOIN tblChuDe       AS cd ON cd.MaChuDe = tl.MaChuDe
           OUTER APPLY (
               SELECT COUNT(*) AS SoTrenKe FROM dbo.fn_ViTriBanSao() AS v
               WHERE  v.MaTaiLieu = tl.MaTaiLieu AND v.ChoMuonDuoc = 1
           ) AS x
    WHERE  tl.MaTaiLieu = @MaTaiLieu;
END
GO

/* TRA CUU - man hinh nguoi doc dung nhieu nhat.

   HAN CHE DA BIET: dieu kien LIKE N'%tu khoa%' co dau phan tram o DAU nen
   KHONG dung duoc chi muc - SQL Server phai quet toan bang. Nhom ghi ro han
   che nay thay vi de nguoi doc ma tuong day la mot cai nhin sot.

   Day la mot danh doi co y: cach nhanh hon la Full-Text Search, nhung thanh
   phan do KHONG duoc cai mac dinh cung SQL Server, nen script se khong chay
   duoc tren may cham bai. Voi quy mo mot bai tap lon thi quet vai nghin dong
   la chap nhan duoc; voi quy mo that thi day la cho phai doi truoc tien. */
/* Tim kiem KHONG PHAN BIET DAU: cac cot chu tieng Viet duoc so sanh voi
   COLLATE Latin1_General_100_CI_AI, nen "lap trinh" khop "Lập trình" va
   "dai cuong" khop "Đại cương". Ap dung cho moi o tim theo ten / tieu de. */
CREATE PROCEDURE sp_TaiLieu_TraCuu
    @TuKhoa      NVARCHAR(200) = NULL,
    @MaLoai      INT           = NULL,
    @MaChuDe     INT           = NULL,
    @MaChiNhanh  INT           = NULL,
    @ChiConTrenKe BIT          = 0,
    @Trang       INT           = 1,
    @CoTrang     INT           = 12,
    @TongSo      INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 12;
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(ISNULL(@TuKhoa, ''))), '');

    /* Bang tam giu so ban sao tren ke theo tung tai lieu, co loc theo chi
       nhanh neu nguoi doc chon mot chi nhanh cu the.

       Tinh truoc mot lan thay vi de OUTER APPLY chay lai o ca hai truy van
       (dem tong so va lay mot trang). */
    DECLARE @ke TABLE (MaTaiLieu INT PRIMARY KEY, SoTrenKe INT);

    INSERT INTO @ke (MaTaiLieu, SoTrenKe)
    SELECT  v.MaTaiLieu, COUNT(*)
    FROM    dbo.fn_ViTriBanSao() AS v
    WHERE   v.ChoMuonDuoc = 1
      AND   (@MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh)
    GROUP BY v.MaTaiLieu;

    SELECT @TongSo = COUNT(*)
    FROM   tblTaiLieu AS tl
           LEFT JOIN @ke AS k ON k.MaTaiLieu = tl.MaTaiLieu
    WHERE  tl.KichHoat = 1
      AND  (@TuKhoa  IS NULL OR tl.TieuDe COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.TacGia COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.NhaXuatBan COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.MaISBN     LIKE '%'  + @TuKhoa + '%')
      AND  (@MaLoai  IS NULL OR tl.MaLoai  = @MaLoai)
      AND  (@MaChuDe IS NULL OR tl.MaChuDe = @MaChuDe)
      AND  (@ChiConTrenKe = 0 OR ISNULL(k.SoTrenKe, 0) > 0);

    SELECT tl.MaTaiLieu, ISNULL(tl.MaISBN, '') AS MaISBN, tl.TieuDe,
           ISNULL(tl.TacGia, N'') AS TacGia,
           ISNULL(tl.NhaXuatBan, N'') AS NhaXuatBan,
           tl.NamXuatBan, tl.MaLoai, tl.MaChuDe,
           ISNULL(tl.TomTat, N'') AS TomTat,
           ISNULL(tl.AnhBia, '')  AS AnhBia,
           tl.SoBanSao,
           lt.TenLoai, lt.ChoMuonVeNha,
           ISNULL(cd.TenChuDe, N'') AS TenChuDe,
           ISNULL(k.SoTrenKe, 0)    AS SoTrenKe
    FROM   tblTaiLieu AS tl
           INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
           LEFT  JOIN tblChuDe       AS cd ON cd.MaChuDe = tl.MaChuDe
           LEFT  JOIN @ke            AS k  ON k.MaTaiLieu = tl.MaTaiLieu
    WHERE  tl.KichHoat = 1
      AND  (@TuKhoa  IS NULL OR tl.TieuDe COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.TacGia COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.NhaXuatBan COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.MaISBN     LIKE '%'  + @TuKhoa + '%')
      AND  (@MaLoai  IS NULL OR tl.MaLoai  = @MaLoai)
      AND  (@MaChuDe IS NULL OR tl.MaChuDe = @MaChuDe)
      AND  (@ChiConTrenKe = 0 OR ISNULL(k.SoTrenKe, 0) > 0)
    ORDER BY tl.TieuDe
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

/* Danh sach quan ly (thu thu / quan tri) - khac sp_TaiLieu_TraCuu o cho no
   hien CA tai lieu da ngung kich hoat. */
CREATE PROCEDURE sp_TaiLieu_GetPaged
    @TuKhoa  NVARCHAR(200) = NULL,
    @MaLoai  INT           = NULL,
    @MaChuDe INT           = NULL,
    @Trang   INT           = 1,
    @CoTrang INT           = 20,
    @TongSo  INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(ISNULL(@TuKhoa, ''))), '');

    SELECT @TongSo = COUNT(*)
    FROM   tblTaiLieu AS tl
    WHERE  (@TuKhoa  IS NULL OR tl.TieuDe COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.TacGia COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.MaISBN LIKE '%'  + @TuKhoa + '%')
      AND  (@MaLoai  IS NULL OR tl.MaLoai  = @MaLoai)
      AND  (@MaChuDe IS NULL OR tl.MaChuDe = @MaChuDe);

    SELECT tl.MaTaiLieu, ISNULL(tl.MaISBN, '') AS MaISBN, tl.TieuDe,
           ISNULL(tl.TacGia, N'') AS TacGia,
           ISNULL(tl.NhaXuatBan, N'') AS NhaXuatBan,
           tl.NamXuatBan, tl.MaLoai, tl.MaChuDe, tl.KichHoat, tl.NgayTao,
           tl.SoBanSao,
           ISNULL(tl.AnhBia, '') AS AnhBia,
           lt.TenLoai,
           ISNULL(cd.TenChuDe, N'') AS TenChuDe
    FROM   tblTaiLieu AS tl
           INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
           LEFT  JOIN tblChuDe       AS cd ON cd.MaChuDe = tl.MaChuDe
    WHERE  (@TuKhoa  IS NULL OR tl.TieuDe COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.TacGia COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%'
                             OR tl.MaISBN LIKE '%'  + @TuKhoa + '%')
      AND  (@MaLoai  IS NULL OR tl.MaLoai  = @MaLoai)
      AND  (@MaChuDe IS NULL OR tl.MaChuDe = @MaChuDe)
    ORDER BY tl.MaTaiLieu DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

/* Ton kho theo chi nhanh cho MOT dau tai lieu - tra loi cau hoi
   "cuon nay dang co o dau". Day la truy van the hien ro nhat tinh "phan tan"
   cua de bai. */
CREATE PROCEDURE sp_TaiLieu_TonKhoTheoChiNhanh
    @MaTaiLieu INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  cn.MaChiNhanh, cn.MaSo, cn.TenChiNhanh, cn.DiaChi, cn.GioMoCua,
            ISNULL(x.SoTrenKe, 0)       AS SoTrenKe,
            ISNULL(x.SoDangMuon, 0)     AS SoDangMuon,
            ISNULL(x.SoDangLuanChuyen, 0) AS SoDangLuanChuyen
    FROM    tblChiNhanh AS cn
            OUTER APPLY (
                SELECT SUM(CASE WHEN v.TrangThai = 1 THEN 1 ELSE 0 END) AS SoTrenKe,
                       SUM(CASE WHEN v.TrangThai = 2 THEN 1 ELSE 0 END) AS SoDangMuon,
                       SUM(CASE WHEN v.TrangThai = 3 THEN 1 ELSE 0 END) AS SoDangLuanChuyen
                FROM   dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaTaiLieu = @MaTaiLieu
                  AND  v.MaChiNhanhHienTai = cn.MaChiNhanh
            ) AS x
    WHERE   cn.KichHoat = 1
    ORDER BY cn.MaSo;
END
GO

CREATE PROCEDURE sp_TaiLieu_Luu
    @MaTaiLieu  INT,
    @MaISBN     VARCHAR(20)   = NULL,
    @TieuDe     NVARCHAR(300),
    @TacGia     NVARCHAR(200) = NULL,
    @NhaXuatBan NVARCHAR(150) = NULL,
    @NamXuatBan INT           = NULL,
    @MaLoai     INT,
    @MaChuDe    INT           = NULL,
    @TomTat     NVARCHAR(1000) = NULL,
    @AnhBia     NVARCHAR(200) = NULL,
    @KichHoat   BIT           = 1,
    @ThongBao   NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @TieuDe = LTRIM(RTRIM(ISNULL(@TieuDe, '')));

    IF LEN(@TieuDe) < 2
    BEGIN
        SET @ThongBao = N'Tiêu đề tài liệu quá ngắn.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblLoaiTaiLieu WHERE MaLoai = @MaLoai)
    BEGIN
        SET @ThongBao = N'Loại tài liệu không hợp lệ.';
        SELECT 0; RETURN;
    END

    IF @MaChuDe IS NOT NULL AND NOT EXISTS
        (SELECT 1 FROM tblChuDe WHERE MaChuDe = @MaChuDe)
    BEGIN
        SET @ThongBao = N'Chủ đề không hợp lệ.';
        SELECT 0; RETURN;
    END

    IF @NamXuatBan IS NOT NULL AND (@NamXuatBan < 1400 OR @NamXuatBan > 2200)
    BEGIN
        SET @ThongBao = N'Năm xuất bản không hợp lệ.';
        SELECT 0; RETURN;
    END

    SET @MaISBN = NULLIF(LTRIM(RTRIM(ISNULL(@MaISBN, ''))), '');

    /* ISBN khong dat UNIQUE o CSDL vi rat nhieu tai lieu that (bao, tap chi,
       sach cu) khong co ISBN, va NULL trung nhau thi UNIQUE cua SQL Server
       van chan tu ban ghi NULL thu hai. Nen kiem trung o day, chi khi CO
       gia tri. */
    IF @MaISBN IS NOT NULL AND EXISTS (
        SELECT 1 FROM tblTaiLieu
        WHERE MaISBN = @MaISBN AND MaTaiLieu <> ISNULL(@MaTaiLieu, 0))
    BEGIN
        SET @ThongBao = N'Mã ISBN này đã có ở một tài liệu khác.';
        SELECT 0; RETURN;
    END

    IF ISNULL(@MaTaiLieu, 0) > 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM tblTaiLieu WHERE MaTaiLieu = @MaTaiLieu)
        BEGIN
            SET @ThongBao = N'Không tìm thấy tài liệu.';
            SELECT 0; RETURN;
        END

        UPDATE tblTaiLieu
        SET    MaISBN = @MaISBN, TieuDe = @TieuDe,
               TacGia = NULLIF(LTRIM(RTRIM(ISNULL(@TacGia, ''))), ''),
               NhaXuatBan = NULLIF(LTRIM(RTRIM(ISNULL(@NhaXuatBan, ''))), ''),
               NamXuatBan = @NamXuatBan, MaLoai = @MaLoai, MaChuDe = @MaChuDe,
               TomTat = NULLIF(LTRIM(RTRIM(ISNULL(@TomTat, ''))), ''),
               AnhBia = COALESCE(NULLIF(@AnhBia, ''), AnhBia),
               KichHoat = @KichHoat
        WHERE  MaTaiLieu = @MaTaiLieu;

        SET @ThongBao = N'Đã lưu tài liệu.';
        SELECT @MaTaiLieu; RETURN;
    END

    INSERT INTO tblTaiLieu (MaISBN, TieuDe, TacGia, NhaXuatBan, NamXuatBan,
                            MaLoai, MaChuDe, TomTat, AnhBia, KichHoat)
    VALUES (@MaISBN, @TieuDe,
            NULLIF(LTRIM(RTRIM(ISNULL(@TacGia, ''))), ''),
            NULLIF(LTRIM(RTRIM(ISNULL(@NhaXuatBan, ''))), ''),
            @NamXuatBan, @MaLoai, @MaChuDe,
            NULLIF(LTRIM(RTRIM(ISNULL(@TomTat, ''))), ''),
            NULLIF(@AnhBia, ''), @KichHoat);

    SET @ThongBao = N'Đã thêm tài liệu.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_TaiLieu_Delete
    @MaTaiLieu INT,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblTaiLieu WHERE MaTaiLieu = @MaTaiLieu)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài liệu.';
        SELECT 0; RETURN;
    END

    /* Khoa ngoai tblBanSao -> tblTaiLieu la ON DELETE CASCADE, nhung
       tblSuKienBanSao -> tblBanSao thi KHONG cascade. Nghia la xoa mot tai
       lieu co ban sao DA TUNG LUU THONG se that bai o tang trong voi mot loi
       khoa ngoai tho.

       Chan o day de tra ve mot cau doc duoc, va de noi ro viec nen lam thay
       the: ngung kich hoat. */
    IF EXISTS (
        SELECT 1 FROM tblBanSao AS bs
                 INNER JOIN tblSuKienBanSao AS sk ON sk.MaBanSao = bs.MaBanSao
        WHERE  bs.MaTaiLieu = @MaTaiLieu)
    BEGIN
        SET @ThongBao = N'Tài liệu này đã có bản sao từng lưu thông nên không xoá được. Hãy ngừng kích hoạt thay vì xoá.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblDatTruoc WHERE MaTaiLieu = @MaTaiLieu
                 AND TrangThai IN (1, 2))
    BEGIN
        SET @ThongBao = N'Tài liệu này đang có người đặt trước.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblTaiLieu WHERE MaTaiLieu = @MaTaiLieu;
    SET @ThongBao = N'Đã xoá tài liệu.';
    SELECT 1;
END
GO

/* ----------------------------------------------------------------- tblBanSao */
CREATE PROCEDURE sp_BanSao_GetById
    @MaBanSao INT
AS
BEGIN
    SET NOCOUNT ON;
    /* Ba cot TrangThai / ChoMuonDuoc / ConDungDuoc di ra tu bieu thuc CASE
       trong fn_ViTriBanSao, nen SQL Server bao chung "nhan null" du moi CASE
       deu co nhanh ELSE. Boc ISNULL de kieu tra ve that tha - xem chu thich
       dau tep 02. */
    SELECT MaBanSao, MaVach, MaTaiLieu, MaChiNhanhGoc, MaChiNhanhHienTai,
           ISNULL(TrangThai, 0)   AS TrangThai,
           ISNULL(ChoMuonDuoc, 0) AS ChoMuonDuoc,
           ISNULL(ConDungDuoc, 0) AS ConDungDuoc,
           ThoiDiemCuoi,
           TieuDe, ISNULL(TacGia, N'') AS TacGia, MaLoai, TenLoai,
           TenChiNhanhGoc, TenChiNhanhHienTai, NgayNhap,
           ISNULL(TinhTrang, N'') AS TinhTrang
    FROM   vw_BanSaoDayDu WHERE MaBanSao = @MaBanSao;
END
GO

CREATE PROCEDURE sp_BanSao_GetByMaVach
    @MaVach VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaBanSao, MaVach, MaTaiLieu, MaChiNhanhGoc, MaChiNhanhHienTai,
           ISNULL(TrangThai, 0)   AS TrangThai,
           ISNULL(ChoMuonDuoc, 0) AS ChoMuonDuoc,
           ISNULL(ConDungDuoc, 0) AS ConDungDuoc,
           ThoiDiemCuoi,
           TieuDe, ISNULL(TacGia, N'') AS TacGia, MaLoai, TenLoai,
           TenChiNhanhGoc, TenChiNhanhHienTai, NgayNhap,
           ISNULL(TinhTrang, N'') AS TinhTrang
    FROM   vw_BanSaoDayDu
    WHERE  MaVach = UPPER(LTRIM(RTRIM(@MaVach)));
END
GO

CREATE PROCEDURE sp_BanSao_GetTheoTaiLieu
    @MaTaiLieu INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaBanSao, MaVach, MaTaiLieu, MaChiNhanhGoc, MaChiNhanhHienTai,
           ISNULL(TrangThai, 0)   AS TrangThai,
           ISNULL(ChoMuonDuoc, 0) AS ChoMuonDuoc,
           ISNULL(ConDungDuoc, 0) AS ConDungDuoc,
           ThoiDiemCuoi,
           TieuDe, MaLoai, TenLoai, TenChiNhanhGoc, TenChiNhanhHienTai,
           NgayNhap, ISNULL(TinhTrang, N'') AS TinhTrang
    FROM   vw_BanSaoDayDu
    WHERE  MaTaiLieu = @MaTaiLieu
    ORDER BY MaVach;
END
GO

CREATE PROCEDURE sp_BanSao_GetPaged
    @TuKhoa     NVARCHAR(200) = NULL,
    @MaChiNhanh INT           = NULL,
    @TrangThai  TINYINT       = NULL,
    @Trang      INT           = 1,
    @CoTrang    INT           = 20,
    @TongSo     INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(ISNULL(@TuKhoa, ''))), '');

    SELECT @TongSo = COUNT(*)
    FROM   vw_BanSaoDayDu AS v
    WHERE  (@TuKhoa IS NULL OR v.MaVach LIKE '%' + @TuKhoa + '%'
                            OR v.TieuDe COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%')
      AND  (@MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR v.TrangThai = @TrangThai);

    SELECT v.MaBanSao, v.MaVach, v.MaTaiLieu, v.MaChiNhanhGoc,
           v.MaChiNhanhHienTai,
           ISNULL(v.TrangThai, 0)   AS TrangThai,
           ISNULL(v.ChoMuonDuoc, 0) AS ChoMuonDuoc,
           ISNULL(v.ConDungDuoc, 0) AS ConDungDuoc,
           v.ThoiDiemCuoi, v.TieuDe, v.MaLoai, v.TenLoai,
           v.TenChiNhanhGoc, v.TenChiNhanhHienTai, v.NgayNhap,
           ISNULL(v.TinhTrang, N'') AS TinhTrang
    FROM   vw_BanSaoDayDu AS v
    WHERE  (@TuKhoa IS NULL OR v.MaVach LIKE '%' + @TuKhoa + '%'
                            OR v.TieuDe COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%')
      AND  (@MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR v.TrangThai = @TrangThai)
    ORDER BY v.MaVach
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

/* Them ban sao VA nhap kho trong CUNG MOT GIAO DICH.

   Mot ban sao khong co su kien nao la mot ban sao "chua nhap kho": nhin thay
   trong danh sach nhung khong cho muon duoc, va khong co man hinh nao giai
   thich tai sao. Do la mot trang thai hong, nen khong duoc de no ton tai qua
   ranh gioi mot loi goi. */
CREATE PROCEDURE sp_BanSao_Insert
    @MaVach       VARCHAR(30),
    @MaTaiLieu    INT,
    @MaChiNhanhGoc INT,
    @TinhTrang    NVARCHAR(100) = NULL,
    @NguoiGhi     INT           = NULL,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @MaVach = UPPER(LTRIM(RTRIM(ISNULL(@MaVach, ''))));

    IF LEN(@MaVach) < 4
    BEGIN
        SET @ThongBao = N'Mã vạch phải có ít nhất 4 ký tự.';
        SELECT 0; RETURN;
    END

    IF @MaVach COLLATE Latin1_General_BIN2 LIKE '%[^A-Z0-9.-]%'
    BEGIN
        SET @ThongBao = N'Mã vạch chỉ gồm chữ in hoa, số, dấu chấm và gạch ngang.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblBanSao WHERE MaVach = @MaVach)
    BEGIN
        SET @ThongBao = N'Mã vạch này đã được dùng.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblTaiLieu WHERE MaTaiLieu = @MaTaiLieu)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài liệu.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh
                   WHERE MaChiNhanh = @MaChiNhanhGoc AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Chi nhánh không hợp lệ.';
        SELECT 0; RETURN;
    END

    DECLARE @ma INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO tblBanSao (MaVach, MaTaiLieu, MaChiNhanhGoc, TinhTrang)
        VALUES (@MaVach, @MaTaiLieu, @MaChiNhanhGoc,
                NULLIF(LTRIM(RTRIM(ISNULL(@TinhTrang, ''))), ''));

        SET @ma = CAST(SCOPE_IDENTITY() AS INT);

        /* Su kien 1 = nhap kho, tai chinh chi nhanh goc. */
        INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh, NguoiGhi, GhiChu)
        VALUES (@ma, 1, @MaChiNhanhGoc, @NguoiGhi, N'Nhập kho lần đầu');

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không thêm được bản sao. Vui lòng thử lại.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã thêm bản sao ' + @MaVach + N' và nhập kho.';
    SELECT @ma;
END
GO

CREATE PROCEDURE sp_BanSao_Delete
    @MaBanSao INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblBanSao WHERE MaBanSao = @MaBanSao)
    BEGIN
        SET @ThongBao = N'Không tìm thấy bản sao.';
        SELECT 0; RETURN;
    END

    /* Ban sao DA TUNG luu thong thi khong xoa duoc, chi thanh ly duoc.
       Xem chu thich cua FK_tblSK_BanSao trong 01_CreateDatabase.sql. */
    IF EXISTS (SELECT 1 FROM tblSuKienBanSao WHERE MaBanSao = @MaBanSao)
    BEGIN
        SET @ThongBao = N'Bản sao này đã có nhật ký lưu thông nên không xoá được. Hãy dùng chức năng thanh lý.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblBanSao WHERE MaBanSao = @MaBanSao;
    SET @ThongBao = N'Đã xoá bản sao.';
    SELECT 1;
END
GO

/* Ghi mot su kien "doi trang thai" cho ban sao: bao mat (6) hoac thanh ly (7).

   KHONG sua tblBanSao. Trang thai la thu suy ra tu su kien moi nhat, nen
   "bao mat" chinh la viec GHI THEM mot dong vao so su kien. */
CREATE PROCEDURE sp_BanSao_GhiSuKienTrangThai
    @MaBanSao   INT,
    @LoaiSuKien TINYINT,
    @NguoiGhi   INT           = NULL,
    @GhiChu     NVARCHAR(300) = NULL,
    @ThongBao   NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF @LoaiSuKien NOT IN (6, 7)
    BEGIN
        SET @ThongBao = N'Thủ tục này chỉ ghi sự kiện báo mất hoặc thanh lý.';
        SELECT 0; RETURN;
    END

    DECLARE @tt TINYINT, @cn INT;
    SELECT @tt = TrangThai, @cn = MaChiNhanhHienTai
    FROM   dbo.fn_ViTriBanSao() WHERE MaBanSao = @MaBanSao;

    IF @cn IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy bản sao.';
        SELECT 0; RETURN;
    END

    IF @tt IN (4, 5)
    BEGIN
        SET @ThongBao = N'Bản sao này đã được báo mất hoặc thanh lý trước đó.';
        SELECT 0; RETURN;
    END

    /* Thanh ly mot cuon dang o cho nguoi doc la sai thu tu: phai nhan tra
       hoac bao mat truoc. Bao mat thi lai duoc phep - do dung la tinh huong
       "nguoi doc lam mat sach". */
    IF @LoaiSuKien = 7 AND @tt = 2
    BEGIN
        SET @ThongBao = N'Bản sao đang cho mượn, chưa thanh lý được. Hãy nhận trả hoặc báo mất trước.';
        SELECT 0; RETURN;
    END

    INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh, NguoiGhi, GhiChu)
    VALUES (@MaBanSao, @LoaiSuKien, @cn, @NguoiGhi,
            NULLIF(LTRIM(RTRIM(ISNULL(@GhiChu, ''))), ''));

    /* Ban sao bi bao mat trong khi dang cho muon: dong chi tiet muon phai
       chuyen sang "bao mat", neu khong no se treo mai o trang thai dang muon
       va lam sai moi con so "dang muon" cua the doc gia. */
    IF @LoaiSuKien = 6 AND @tt = 2
        UPDATE ct
        SET    ct.TrangThai = 3
        FROM   tblChiTietMuon AS ct
        WHERE  ct.MaBanSao = @MaBanSao AND ct.TrangThai = 1;

    SET @ThongBao = CASE WHEN @LoaiSuKien = 6 THEN N'Đã ghi nhận bản sao bị mất.'
                         ELSE N'Đã thanh lý bản sao.' END;
    SELECT 1;
END
GO

/* Nhat ky di chuyen cua MOT ban sao - man hinh "cuon sach nay da di nhung
   dau". Day la cho the hien truc tiep gia tri cua so su kien chi-them. */
CREATE PROCEDURE sp_BanSao_NhatKy
    @MaBanSao INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  sk.MaSuKien, sk.LoaiSuKien, sk.ThoiDiem, sk.MaChiNhanh,
            cn.TenChiNhanh, cn.MaSo AS MaSoChiNhanh,
            ISNULL(sk.GhiChu, N'') AS GhiChu,
            ISNULL(u.HoTen, N'')   AS NguoiGhiTen,
            ISNULL(sk.MaChiTiet, 0)    AS MaChiTiet,
            ISNULL(sk.MaLuanChuyen, 0) AS MaLuanChuyen,
            ISNULL(pm.SoPhieu, '')     AS SoPhieu,
            ISNULL(dg.HoTen, N'')      AS TenDocGia
    FROM    tblSuKienBanSao AS sk
            INNER JOIN tblChiNhanh AS cn ON cn.MaChiNhanh = sk.MaChiNhanh
            LEFT  JOIN tblUser     AS u  ON u.UserID = sk.NguoiGhi
            LEFT  JOIN tblChiTietMuon AS ct ON ct.MaChiTiet = sk.MaChiTiet
            LEFT  JOIN tblPhieuMuon   AS pm ON pm.MaPhieu = ct.MaPhieu
            LEFT  JOIN tblTheDocGia   AS td ON td.MaThe = pm.MaThe
            LEFT  JOIN tblUser        AS dg ON dg.UserID = td.UserID
    WHERE   sk.MaBanSao = @MaBanSao
    ORDER BY sk.ThoiDiem DESC, sk.MaSuKien DESC;
END
GO

/* ============================================================================
   PHAN 3: LOI NGHIEP VU - muon, tra o chi nhanh khac, gia han, dat truoc,
           luan chuyen, phi tre
   ============================================================================ */

/* ------------------------------------------------------------- tblPhieuMuon */

/* Lap phieu muon.

   BAY DIEU KIEN, TAT CA KIEM O DAY - khong kiem o trang.

   Vi sao doi lai o CSDL: bieu mau bi an van gui duoc postback, va mot yeu cau
   HTTP viet tay thi khong di qua trang nao ca. Ngoai ra ba duong khac nhau
   deu dan tới viec lap phieu (thu thu lap tai quay, doc gia dang ky tren web,
   luot dat truoc duoc dap ung), nen ba cho tu kiem thi som muon se kiem khac
   nhau.

   Dieu kien so 5 - "ban sao phai DANG TREN KE TAI DUNG CHI NHANH LAM THU TUC"
   - la dieu kien de quen nhat va la dieu kien rieng cua de tai nay. Bo no di
   thi thu thu chi nhanh A cho muon duoc mot cuon dang nam vat ly o chi nhanh
   B, va phieu muon do khong bao gio giao duoc sach. */
CREATE PROCEDURE sp_PhieuMuon_LapPhieu
    @MaThe        INT,
    @ChiNhanhMuon INT,
    @DanhSachBanSao NVARCHAR(1000),   -- ma ban sao, cach nhau bang dau phay
    @NguoiLap     INT           = NULL,
    @GhiChu       NVARCHAR(300) = NULL,
    @ThongBao     NVARCHAR(300) OUTPUT,

    /* @MaMoi tra lai ma phieu vua tao, GIONG gia tri trong tap ket qua.

       Vi sao can ca hai duong: tang DAL doc tap ket qua (dung chung mot quy
       uoc voi 76 thu tuc con lai), nhung mot thu tuc T-SQL khac muon lay ma
       nay thi phai dung INSERT..EXEC - va INSERT..EXEC KHONG dung duoc voi
       thu tuc co giao dich tuong minh: gap loi 3915 "Cannot use the ROLLBACK
       statement within an INSERT-EXEC statement" ngay khi khoi TRY that bai.
       Con neu thu tuc goi cung dang o trong mot INSERT..EXEC thi gap loi 8164
       "An INSERT EXEC statement cannot be nested".

       Nen duong goi tu T-SQL dung tham so OUTPUT nay. */
    @MaMoi        INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    SET @MaMoi = 0;

    /* --- (1) The phai con hieu luc --- */
    IF dbo.fn_TheConHieuLuc(@MaThe) = 0
    BEGIN
        SET @ThongBao = N'Thẻ độc giả không còn hiệu lực (hết hạn hoặc đang bị khoá).';
        SELECT 0; RETURN;
    END

    /* --- (2) Tai khoan gan voi the phai con mo --- */
    IF NOT EXISTS (
        SELECT 1 FROM tblTheDocGia AS td
                 INNER JOIN tblUser AS u ON u.UserID = td.UserID
        WHERE  td.MaThe = @MaThe AND u.KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Tài khoản của độc giả này đang bị khoá.';
        SELECT 0; RETURN;
    END

    /* --- (3) Chi nhanh lam thu tuc phai dang hoat dong --- */
    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh
                   WHERE MaChiNhanh = @ChiNhanhMuon AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Chi nhánh không hợp lệ hoặc đang ngừng hoạt động.';
        SELECT 0; RETURN;
    END

    /* --- (4) Khong duoc con sach qua han --- */
    IF EXISTS (SELECT 1 FROM vw_SachQuaHan WHERE MaThe = @MaThe)
    BEGIN
        SET @ThongBao = N'Độc giả đang có tài liệu quá hạn, phải trả trước khi mượn tiếp.';
        SELECT 0; RETURN;
    END

    /* Tach danh sach ma ban sao. STRING_SPLIT co tu SQL Server 2016 - dung
       muc tuong thich cua CSDL nay nen goi truc tiep duoc. */
    DECLARE @bs TABLE (MaBanSao INT PRIMARY KEY);

    INSERT INTO @bs (MaBanSao)
    SELECT DISTINCT CAST(LTRIM(RTRIM(value)) AS INT)
    FROM   STRING_SPLIT(ISNULL(@DanhSachBanSao, ''), ',')
    WHERE  LTRIM(RTRIM(value)) <> ''
      AND  TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;

    DECLARE @soQuyen INT = (SELECT COUNT(*) FROM @bs);

    IF @soQuyen = 0
    BEGIN
        SET @ThongBao = N'Chưa chọn tài liệu nào.';
        SELECT 0; RETURN;
    END

    /* --- (5) Moi ban sao phai DANG TREN KE TAI CHI NHANH LAM THU TUC --- */
    DECLARE @maSai NVARCHAR(200);

    SELECT TOP 1 @maSai = v.MaVach
    FROM   @bs AS b
           INNER JOIN dbo.fn_ViTriBanSao() AS v ON v.MaBanSao = b.MaBanSao
    WHERE  v.ChoMuonDuoc = 0 OR v.MaChiNhanhHienTai <> @ChiNhanhMuon;

    IF @maSai IS NOT NULL
    BEGIN
        SET @ThongBao = N'Bản sao ' + @maSai
            + N' không có sẵn trên kệ tại chi nhánh này.';
        SELECT 0; RETURN;
    END

    /* Ma ban sao khong ton tai thi vong loc tren khong bat duoc (INNER JOIN
       lam mat dong). Kiem so luong khop de khong am tham bo qua. */
    IF (SELECT COUNT(*) FROM @bs AS b
        INNER JOIN dbo.fn_ViTriBanSao() AS v ON v.MaBanSao = b.MaBanSao) <> @soQuyen
    BEGIN
        SET @ThongBao = N'Danh sách có bản sao không tồn tại.';
        SELECT 0; RETURN;
    END

    /* --- (6) Loai tai lieu phai cho muon ve nha --- */
    SELECT TOP 1 @maSai = tl.TieuDe
    FROM   @bs AS b
           INNER JOIN tblBanSao      AS s  ON s.MaBanSao = b.MaBanSao
           INNER JOIN tblTaiLieu     AS tl ON tl.MaTaiLieu = s.MaTaiLieu
           INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
    WHERE  lt.ChoMuonVeNha = 0;

    IF @maSai IS NOT NULL
    BEGIN
        SET @ThongBao = N'"' + @maSai + N'" thuộc loại chỉ đọc tại chỗ, không cho mượn về nhà.';
        SELECT 0; RETURN;
    END

    /* --- (7) Khong vuot han muc muon --- */
    DECLARE @hanMuc INT =
        ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'MUON_TOI_DA'), 5);
    DECLARE @dangMuon INT = dbo.fn_SoSachDangMuon(@MaThe);

    IF @dangMuon + @soQuyen > @hanMuc
    BEGIN
        SET @ThongBao = N'Vượt hạn mức: đang mượn ' + CAST(@dangMuon AS NVARCHAR(10))
            + N', hạn mức ' + CAST(@hanMuc AS NVARCHAR(10)) + N' quyển.';
        SELECT 0; RETURN;
    END

    /* --- Ghi phieu --- */
    DECLARE @ma INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        /* KHOA roi KIEM LAI (5) va (7) NGAY TRONG transaction.
           Hai kiem tra do duoc lam truoc BEGIN TRANSACTION nen chi la ban doc
           "lac quan": hai thu thu cung cho muon mot ban sao, hoac mot doc gia
           muon o hai quay cung luc, deu thay "con sach / chua day han muc" va
           cung qua. UPDLOCK + HOLDLOCK buoc nguoi den sau phai doi nguoi den
           truoc xong, roi doc lai thay ban sao da cho muon hoac han muc da day.
           Luon khoa the doc gia truoc roi moi khoa cac ban sao, de giam nguy
           co deadlock giua hai giao dich chong len nhau. */
        DECLARE @khoaThe INT =
            (SELECT MaThe FROM tblTheDocGia WITH (UPDLOCK, HOLDLOCK)
              WHERE MaThe = @MaThe);
        DECLARE @khoaBanSao INT =
            (SELECT COUNT(*) FROM tblBanSao WITH (UPDLOCK, HOLDLOCK)
              WHERE MaBanSao IN (SELECT MaBanSao FROM @bs));

        SET @maSai = NULL;

        SELECT TOP 1 @maSai = v.MaVach
        FROM   @bs AS b
               INNER JOIN dbo.fn_ViTriBanSao() AS v ON v.MaBanSao = b.MaBanSao
        WHERE  v.ChoMuonDuoc = 0 OR v.MaChiNhanhHienTai <> @ChiNhanhMuon;

        IF @maSai IS NOT NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Bản sao ' + @maSai
                + N' vừa được người khác mượn hoặc không còn trên kệ tại chi nhánh này.';
            SELECT 0; RETURN;
        END

        IF dbo.fn_SoSachDangMuon(@MaThe) + @soQuyen > @hanMuc
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Vượt hạn mức mượn: có thao tác mượn khác vừa được ghi nhận. Vui lòng tải lại.';
            SELECT 0; RETURN;
        END

        /* So phieu sinh theo ngay + so thu tu trong ngay, de doc ra la biet
           phieu lap hom nao.

           SO THU TU LAY TU CHINH CAC SO PHIEU DA CO, KHONG DEM SO DONG.

           Ban dau doan nay viet la "COUNT(*) cac phieu co NgayMuon = hom nay,
           cong 1". Cach do sai vi no dua vao mot cot CO THE DOI: chi can mot
           phieu bi sua lai ngay muon (hoac bi xoa) la so dong giam di, va
           phieu tiep theo sinh ra DUNG mot so da dung -> loi 2627 trung khoa.
           Nhom vap dung loi nay khi nap du lieu mau, vi du lieu mau co lui
           ngay muon lai de tao tinh huong qua han.

           Doc MAX cua bon chu so cuoi trong nhung so phieu CUNG TIEN TO ngay
           thi khong con phu thuoc vao cot ngay nua. */
        DECLARE @tienTo VARCHAR(12) = 'PM' + CONVERT(VARCHAR(8), GETDATE(), 112) + '-';

        DECLARE @stt INT = ISNULL((
            SELECT MAX(TRY_CAST(RIGHT(SoPhieu, 4) AS INT))
            FROM   tblPhieuMuon
            WHERE  SoPhieu LIKE @tienTo + '%'), 0) + 1;

        DECLARE @soPhieu VARCHAR(20) = @tienTo + RIGHT('0000' + CAST(@stt AS VARCHAR(10)), 4);

        /* Han tra chung cua phieu lay theo loai NGAN NHAT trong phieu: mot
           phieu co ca sach (14 ngay) va tap chi (3 ngay) thi han cua phieu
           phai la 3 - de khong hien mot con so de hieu nham tren giay. Tung
           dong chi tiet van co han rieng cua no. */
        DECLARE @henTraChung DATE = (
            SELECT MIN(DATEADD(DAY, lt.SoNgayMuon, CAST(GETDATE() AS DATE)))
            FROM   @bs AS b
                   INNER JOIN tblBanSao      AS s  ON s.MaBanSao = b.MaBanSao
                   INNER JOIN tblTaiLieu     AS tl ON tl.MaTaiLieu = s.MaTaiLieu
                   INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai);

        INSERT INTO tblPhieuMuon (SoPhieu, MaThe, ChiNhanhMuon, NgayHenTra,
                                  TrangThai, NguoiLap, GhiChu)
        VALUES (@soPhieu, @MaThe, @ChiNhanhMuon, @henTraChung, 2, @NguoiLap,
                NULLIF(LTRIM(RTRIM(ISNULL(@GhiChu, ''))), ''));

        SET @ma = CAST(SCOPE_IDENTITY() AS INT);

        /* Tung dong chi tiet lay han theo DUNG loai cua no. */
        INSERT INTO tblChiTietMuon (MaPhieu, MaBanSao, NgayHenTra, TrangThai)
        SELECT @ma, b.MaBanSao,
               DATEADD(DAY, lt.SoNgayMuon, CAST(GETDATE() AS DATE)), 1
        FROM   @bs AS b
               INNER JOIN tblBanSao      AS s  ON s.MaBanSao = b.MaBanSao
               INNER JOIN tblTaiLieu     AS tl ON tl.MaTaiLieu = s.MaTaiLieu
               INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai;

        /* Ghi su kien "cho muon" (2) cho tung ban sao. Su kien phai gan voi
           dong chi tiet tuong ung - rang buoc CK_tblSK_CoChiTiet bat buoc. */
        INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh,
                                     MaChiTiet, NguoiGhi)
        SELECT ct.MaBanSao, 2, @ChiNhanhMuon, ct.MaChiTiet, @NguoiLap
        FROM   tblChiTietMuon AS ct
        WHERE  ct.MaPhieu = @ma;

        /* Luot dat truoc dang cho cua chinh doc gia nay, cho dung nhung tai
           lieu vua muon, thi coi nhu da dap ung. */
        UPDATE dt
        SET    dt.TrangThai = 3, dt.MaPhieu = @ma
        FROM   tblDatTruoc AS dt
        WHERE  dt.MaThe = @MaThe
          AND  dt.TrangThai IN (1, 2)
          AND  dt.MaTaiLieu IN (
                SELECT s.MaTaiLieu FROM @bs AS b
                INNER JOIN tblBanSao AS s ON s.MaBanSao = b.MaBanSao);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không lập được phiếu mượn. Vui lòng thử lại.';
        SELECT 0; RETURN;
    END CATCH

    SET @MaMoi = @ma;
    SET @ThongBao = N'Đã lập phiếu mượn ' + CAST(@soQuyen AS NVARCHAR(10)) + N' quyển.';
    SELECT @ma;
END
GO

/* ============================================================================
   NHAN TRA - THU TUC QUAN TRONG NHAT CUA DE TAI

   De bai: "Nguoi doc co the muon va tra tai lieu o cac chi nhanh khac nhau."

   Nghia la @ChiNhanhTra CO THE KHAC chi nhanh goc cua ban sao, va cung co the
   khac chi nhanh da lam thu tuc muon. Khi do thu tuc nay lam ba viec trong
   MOT giao dich:

     1. Dong dong chi tiet muon, ghi ro TRA O DAU.
     2. Ghi su kien "nhan tra" (3) TAI CHI NHANH NHAN - tu day ham
        fn_ViTriBanSao se bao cuon sach dang o chi nhanh do.
     3. Neu chi nhanh nhan KHAC chi nhanh goc thi TU DONG tao lenh luan
        chuyen de dua sach ve nha.

   Viec 3 phai tu dong. De thu thu tu tao thi som muon se co nhung cuon nam
   lai vinh vien o chi nhanh khac, va danh muc van bao chung "co san" - chi la
   o mot noi ma khong ai ngo.
   ============================================================================ */
CREATE PROCEDURE sp_PhieuMuon_NhanTra
    @MaChiTiet    INT,
    @ChiNhanhTra  INT,
    @NguoiNhanTra INT           = NULL,
    @GhiChu       NVARCHAR(300) = NULL,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @maPhieu INT, @maBanSao INT, @tt TINYINT, @henTra DATE, @gocCN INT;

    SELECT @maPhieu = ct.MaPhieu, @maBanSao = ct.MaBanSao,
           @tt = ct.TrangThai, @henTra = ct.NgayHenTra
    FROM   tblChiTietMuon AS ct WHERE ct.MaChiTiet = @MaChiTiet;

    IF @maPhieu IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy dòng chi tiết mượn.';
        SELECT 0; RETURN;
    END

    IF @tt <> 1
    BEGIN
        SET @ThongBao = CASE WHEN @tt = 2 THEN N'Tài liệu này đã được nhận trả trước đó.'
                             ELSE N'Tài liệu này đã ghi nhận bị mất.' END;
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh
                   WHERE MaChiNhanh = @ChiNhanhTra AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Chi nhánh nhận trả không hợp lệ.';
        SELECT 0; RETURN;
    END

    SELECT @gocCN = MaChiNhanhGoc FROM tblBanSao WHERE MaBanSao = @maBanSao;

    DECLARE @soNgayTre INT =
        CASE WHEN CAST(GETDATE() AS DATE) > @henTra
             THEN DATEDIFF(DAY, @henTra, CAST(GETDATE() AS DATE)) ELSE 0 END;
    DECLARE @maLuanChuyen INT = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        /* Doc lai trang thai dong chi tiet TRONG transaction, co khoa -
           tranh TOCTOU: bien @tt o tren doc truoc BEGIN TRANSACTION, nen hai
           thu thu cung nhan tra mot dong (hoac dong vua duoc bao mat / nhan
           tra o quay khac) deu cung thay trang thai cu va cung qua duoc kiem
           tra dau ham. UPDLOCK + HOLDLOCK buoc nguoi den sau phai doi nguoi
           den truoc commit/rollback xong roi moi doc lai. */
        DECLARE @ttLai TINYINT;
        SELECT @ttLai = TrangThai
        FROM   tblChiTietMuon WITH (UPDLOCK, HOLDLOCK)
        WHERE  MaChiTiet = @MaChiTiet;

        IF @ttLai IS NULL OR @ttLai <> 1
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Dòng mượn vừa được cập nhật (đã nhận trả hoặc báo mất trước đó). Vui lòng tải lại trang.';
            SELECT 0; RETURN;
        END

        /* (1) Dong dong chi tiet - GHI RO TRA O DAU.
           Rang buoc CK_tblCTM_DaTra bat buoc ca NgayTra va ChiNhanhTra: thieu
           chi nhanh nhan tra thi mat dung cai thong tin ma de tai nay xoay
           quanh. */
        UPDATE tblChiTietMuon
        SET    TrangThai = 2, NgayTra = GETDATE(),
               ChiNhanhTra = @ChiNhanhTra, NguoiNhanTra = @NguoiNhanTra
        WHERE  MaChiTiet = @MaChiTiet;

        /* (2) Su kien "nhan tra" TAI CHI NHANH NHAN. */
        INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh,
                                     MaChiTiet, NguoiGhi, GhiChu)
        VALUES (@maBanSao, 3, @ChiNhanhTra, @MaChiTiet, @NguoiNhanTra,
                NULLIF(LTRIM(RTRIM(ISNULL(@GhiChu, ''))), ''));

        /* (3) Tra o chi nhanh KHAC chi nhanh goc -> tu dong tao lenh luan
               chuyen dua sach ve nha. */
        IF @ChiNhanhTra <> @gocCN
        BEGIN
            INSERT INTO tblLuanChuyen (MaBanSao, ChiNhanhTu, ChiNhanhDen,
                                       TrangThai, NguoiTao, GhiChu)
            VALUES (@maBanSao, @ChiNhanhTra, @gocCN, 1, @NguoiNhanTra,
                    N'Tự động tạo khi nhận trả tại chi nhánh khác');

            SET @maLuanChuyen = CAST(SCOPE_IDENTITY() AS INT);
        END

        /* Phieu da tra het thi dong phieu. */
        IF NOT EXISTS (SELECT 1 FROM tblChiTietMuon
                       WHERE MaPhieu = @maPhieu AND TrangThai = 1)
            UPDATE tblPhieuMuon SET TrangThai = 3 WHERE MaPhieu = @maPhieu;

        /* Tra tre thi ghi phi. Muc phi lay tu tham so, sua duoc o man hinh
           quan tri, khong cam trong ma. */
        IF @soNgayTre > 0
        BEGIN
            DECLARE @moiNgay INT =
                ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'PHI_TRE_MOI_NGAY'), 2000);

            INSERT INTO tblPhiTre (MaChiTiet, SoNgayTre, SoTien, LyDo, DaThu)
            VALUES (@MaChiTiet, @soNgayTre, @soNgayTre * @moiNgay,
                    N'Trả trễ ' + CAST(@soNgayTre AS NVARCHAR(10)) + N' ngày', 0);
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không ghi nhận được việc trả tài liệu. Vui lòng thử lại.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã nhận trả.'
        + CASE WHEN @soNgayTre > 0
               THEN N' Trễ ' + CAST(@soNgayTre AS NVARCHAR(10)) + N' ngày, đã ghi phí.'
               ELSE N'' END
        + CASE WHEN @maLuanChuyen IS NOT NULL
               THEN N' Sách thuộc chi nhánh khác nên đã tạo lệnh luân chuyển về.'
               ELSE N'' END;
    SELECT 1;
END
GO

CREATE PROCEDURE sp_PhieuMuon_GetById
    @MaPhieu INT
AS
BEGIN
    SET NOCOUNT ON;
    /* NguoiLap = thu thu lap phieu (0 khi doc gia tu dang ky tren web).
       UserID trong khung nhin la tai khoan CUA DOC GIA - khong dung no de
       in ten nguoi ky ben thu thu. */
    SELECT p.MaPhieu, p.SoPhieu, p.MaThe, p.ChiNhanhMuon, p.NgayMuon, p.NgayHenTra,
           p.TrangThai, ISNULL(p.GhiChu, N'') AS GhiChu,
           p.SoThe, p.TenDocGia, p.UserID, p.TenChiNhanhMuon, p.SoQuyen, p.SoChuaTra,
           ISNULL(pm.NguoiLap, 0)  AS NguoiLap,
           ISNULL(nl.HoTen, N'')   AS TenNguoiLap
    FROM   vw_PhieuMuonDayDu AS p
           INNER JOIN tblPhieuMuon AS pm ON pm.MaPhieu = p.MaPhieu
           LEFT  JOIN tblUser      AS nl ON nl.UserID = pm.NguoiLap
    WHERE  p.MaPhieu = @MaPhieu;
END
GO

/* Chi tiet cua mot phieu, kem VI TRI HIEN TAI cua tung ban sao va chi nhanh
   da nhan tra. */
CREATE PROCEDURE sp_PhieuMuon_ChiTiet
    @MaPhieu INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  ct.MaChiTiet, ct.MaPhieu, ct.MaBanSao, ct.NgayHenTra,
            ct.SoLanGiaHan, ct.NgayTra, ct.ChiNhanhTra, ct.TrangThai,
            bs.MaVach, tl.MaTaiLieu, tl.TieuDe,
            ISNULL(tl.TacGia, N'') AS TacGia,
            lt.TenLoai, lt.SoLanGiaHan AS GiaHanToiDa,
            cg.TenChiNhanh AS TenChiNhanhGoc,
            ISNULL(ctr.TenChiNhanh, N'') AS TenChiNhanhTra,
            v.MaChiNhanhHienTai,
            ISNULL(v.TrangThai, 0) AS TrangThaiBanSao,
            ch.TenChiNhanh AS TenChiNhanhHienTai,
            ISNULL(CASE WHEN ct.TrangThai = 1 AND ct.NgayHenTra < CAST(GETDATE() AS DATE)
                        THEN DATEDIFF(DAY, ct.NgayHenTra, CAST(GETDATE() AS DATE))
                        ELSE 0 END, 0) AS SoNgayTre,
            ISNULL(pt.SoTien, 0) AS PhiTre,
            ISNULL(pt.DaThu, 0)  AS DaThuPhi
    FROM    tblChiTietMuon AS ct
            INNER JOIN tblBanSao      AS bs ON bs.MaBanSao = ct.MaBanSao
            INNER JOIN tblTaiLieu     AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
            INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
            INNER JOIN tblChiNhanh    AS cg ON cg.MaChiNhanh = bs.MaChiNhanhGoc
            LEFT  JOIN tblChiNhanh    AS ctr ON ctr.MaChiNhanh = ct.ChiNhanhTra
            INNER JOIN dbo.fn_ViTriBanSao() AS v ON v.MaBanSao = ct.MaBanSao
            INNER JOIN tblChiNhanh    AS ch ON ch.MaChiNhanh = v.MaChiNhanhHienTai
            LEFT  JOIN tblPhiTre      AS pt ON pt.MaChiTiet = ct.MaChiTiet
    WHERE   ct.MaPhieu = @MaPhieu
    ORDER BY ct.MaChiTiet;
END
GO

CREATE PROCEDURE sp_PhieuMuon_GetPaged
    @TuKhoa      NVARCHAR(200) = NULL,
    @MaChiNhanh  INT           = NULL,
    @TrangThai   TINYINT       = NULL,
    @ChiQuaHan   BIT           = 0,
    @Trang       INT           = 1,
    @CoTrang     INT           = 20,
    @TongSo      INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(ISNULL(@TuKhoa, ''))), '');

    SELECT @TongSo = COUNT(*)
    FROM   vw_PhieuMuonDayDu AS p
    WHERE  (@TuKhoa IS NULL OR p.SoPhieu   LIKE '%' + @TuKhoa + '%'
                            OR p.SoThe     LIKE '%' + @TuKhoa + '%'
                            OR p.TenDocGia COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%')
      AND  (@MaChiNhanh IS NULL OR p.ChiNhanhMuon = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR p.TrangThai = @TrangThai)
      AND  (@ChiQuaHan = 0 OR EXISTS
              (SELECT 1 FROM vw_SachQuaHan AS q WHERE q.MaPhieu = p.MaPhieu));

    SELECT p.MaPhieu, p.SoPhieu, p.MaThe, p.ChiNhanhMuon, p.NgayMuon,
           p.NgayHenTra, p.TrangThai, p.SoThe, p.TenDocGia,
           p.TenChiNhanhMuon, p.SoQuyen, p.SoChuaTra,
           ISNULL(CAST(CASE WHEN EXISTS (SELECT 1 FROM vw_SachQuaHan AS q
                                         WHERE q.MaPhieu = p.MaPhieu)
                            THEN 1 ELSE 0 END AS BIT), 0) AS CoQuaHan
    FROM   vw_PhieuMuonDayDu AS p
    WHERE  (@TuKhoa IS NULL OR p.SoPhieu   LIKE '%' + @TuKhoa + '%'
                            OR p.SoThe     LIKE '%' + @TuKhoa + '%'
                            OR p.TenDocGia COLLATE Latin1_General_100_CI_AI LIKE N'%' + @TuKhoa + N'%')
      AND  (@MaChiNhanh IS NULL OR p.ChiNhanhMuon = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR p.TrangThai = @TrangThai)
      AND  (@ChiQuaHan = 0 OR EXISTS
              (SELECT 1 FROM vw_SachQuaHan AS q WHERE q.MaPhieu = p.MaPhieu))
    ORDER BY p.MaPhieu DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_PhieuMuon_GetTheoThe
    @MaThe   INT,
    @Trang   INT = 1,
    @CoTrang INT = 10,
    @TongSo  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 10;

    SELECT @TongSo = COUNT(*) FROM tblPhieuMuon WHERE MaThe = @MaThe;

    SELECT p.MaPhieu, p.SoPhieu, p.MaThe, p.ChiNhanhMuon, p.NgayMuon,
           p.NgayHenTra, p.TrangThai, p.SoThe, p.TenDocGia,
           p.TenChiNhanhMuon, p.SoQuyen, p.SoChuaTra,
           ISNULL(CAST(CASE WHEN EXISTS (SELECT 1 FROM vw_SachQuaHan AS q
                                         WHERE q.MaPhieu = p.MaPhieu)
                            THEN 1 ELSE 0 END AS BIT), 0) AS CoQuaHan
    FROM   vw_PhieuMuonDayDu AS p
    WHERE  p.MaThe = @MaThe
    ORDER BY p.MaPhieu DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_PhieuMuon_Huy
    @MaPhieu  INT,
    @NguoiHuy INT           = NULL,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @tt TINYINT = (SELECT TrangThai FROM tblPhieuMuon WHERE MaPhieu = @MaPhieu);

    IF @tt IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy phiếu mượn.';
        SELECT 0; RETURN;
    END

    /* Chi huy duoc phieu CHO LAY (1). Phieu dang muon (2) nghia la sach da o
       tay nguoi doc: phai nhan tra, khong huy. */
    IF @tt <> 1
    BEGIN
        SET @ThongBao = CASE
            WHEN @tt = 2 THEN N'Phiếu đang mượn, phải nhận trả chứ không huỷ được.'
            WHEN @tt = 3 THEN N'Phiếu đã trả hết.'
            ELSE N'Phiếu đã bị huỷ trước đó.' END;
        SELECT 0; RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        /* Tra ban sao ve ke bang cach GHI SU KIEN "nhan tra" tai chinh chi
           nhanh da lam thu tuc. Khong sua su kien cu - so su kien la chi-them,
           nen dao nguoc mot viec la ghi them mot dong. */
        INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh,
                                     MaChiTiet, NguoiGhi, GhiChu)
        SELECT ct.MaBanSao, 3, pm.ChiNhanhMuon, ct.MaChiTiet, @NguoiHuy,
               N'Huỷ phiếu chờ lấy'
        FROM   tblChiTietMuon AS ct
               INNER JOIN tblPhieuMuon AS pm ON pm.MaPhieu = ct.MaPhieu
        WHERE  ct.MaPhieu = @MaPhieu AND ct.TrangThai = 1;

        UPDATE tblChiTietMuon
        SET    TrangThai = 2, NgayTra = GETDATE(),
               ChiNhanhTra = (SELECT ChiNhanhMuon FROM tblPhieuMuon WHERE MaPhieu = @MaPhieu),
               NguoiNhanTra = @NguoiHuy
        WHERE  MaPhieu = @MaPhieu AND TrangThai = 1;

        UPDATE tblPhieuMuon SET TrangThai = 4 WHERE MaPhieu = @MaPhieu;

        /* Luot dat truoc da chuyen thanh phieu nay thi tra ve trang thai het
           hieu luc, khong de treo o "da thanh phieu muon". */
        UPDATE tblDatTruoc SET TrangThai = 4 WHERE MaPhieu = @MaPhieu AND TrangThai = 3;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không huỷ được phiếu.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã huỷ phiếu và trả tài liệu về kệ.';
    SELECT 1;
END
GO

/* Doc gia dang ky muon tren web -> phieu o trang thai CHO LAY (1).

   Khac sp_PhieuMuon_LapPhieu o hai cho:
     - Sach chua ra khoi ke thuc su, nhung PHAI duoc giu lai cho nguoi dat,
       neu khong hai nguoi cung dat mot cuon va mot nguoi den se khong co sach.
       Vi vay van ghi su kien "cho muon" (2) - cuon sach bi giu.
     - Phieu tu het hieu luc neu khong den lay dung han (tham so
       DAT_GIU_NGAY), do sp_PhieuMuon_DonPhieuQuaHanLay lo. */
CREATE PROCEDURE sp_PhieuMuon_DangKyMuon
    @MaThe          INT,
    @ChiNhanhLay    INT,
    @DanhSachBanSao NVARCHAR(1000),
    @ThongBao       NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @maMoi INT = 0;
    DECLARE @tb NVARCHAR(300);

    /* Goi lai dung thu tuc lap phieu de BAY DIEU KIEN chi ton tai o mot cho.
       Lay ma phieu qua tham so @MaMoi OUTPUT, khong qua INSERT..EXEC - xem
       chu thich cua @MaMoi trong sp_PhieuMuon_LapPhieu. */
    EXEC sp_PhieuMuon_LapPhieu
         @MaThe = @MaThe,
         @ChiNhanhMuon = @ChiNhanhLay,
         @DanhSachBanSao = @DanhSachBanSao,
         @NguoiLap = NULL,
         @GhiChu = N'Độc giả đăng ký trên web',
         @ThongBao = @tb OUTPUT,
         @MaMoi = @maMoi OUTPUT;

    IF ISNULL(@maMoi, 0) <= 0
    BEGIN
        SET @ThongBao = @tb;
        SELECT 0; RETURN;
    END

    /* Chuyen phieu ve trang thai CHO LAY va dat han den lay. */
    DECLARE @ngayGiu INT =
        ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'DAT_GIU_NGAY'), 3);

    UPDATE tblPhieuMuon SET TrangThai = 1 WHERE MaPhieu = @maMoi;

    SET @ThongBao = @tb + N' Vui lòng đến nhận trong '
        + CAST(@ngayGiu AS NVARCHAR(10)) + N' ngày.';
    SELECT @maMoi;
END
GO

/* --------------------------------------------------------------- tblGiaHan */

/* Gia han mot dong chi tiet muon.

   Nam dieu kien, va dieu kien thu tu la dieu kien rieng cua he thong phan
   tan: KHONG cho gia han neu tai lieu do dang co nguoi DAT TRUOC. Bo no di
   thi mot cuon sach co the bi gia han lien tuc va nguoi dat truoc doi mai. */
CREATE PROCEDURE sp_GiaHan_GiaHan
    @MaChiTiet   INT,
    @NguoiGiaHan INT           = NULL,
    @ThongBao    NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @tt TINYINT, @henTra DATE, @soLan INT, @maBanSao INT,
            @maTaiLieu INT, @toiDa INT, @soNgay INT, @maThe INT;

    SELECT @tt = ct.TrangThai, @henTra = ct.NgayHenTra,
           @soLan = ct.SoLanGiaHan, @maBanSao = ct.MaBanSao,
           @maTaiLieu = tl.MaTaiLieu, @toiDa = lt.SoLanGiaHan,
           @soNgay = lt.SoNgayMuon, @maThe = pm.MaThe
    FROM   tblChiTietMuon AS ct
           INNER JOIN tblPhieuMuon   AS pm ON pm.MaPhieu = ct.MaPhieu
           INNER JOIN tblBanSao      AS bs ON bs.MaBanSao = ct.MaBanSao
           INNER JOIN tblTaiLieu     AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
           INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
    WHERE  ct.MaChiTiet = @MaChiTiet;

    /* --- (1) Dong chi tiet phai ton tai va dang muon --- */
    IF @tt IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy dòng chi tiết mượn.';
        SELECT 0; RETURN;
    END

    IF @tt <> 1
    BEGIN
        SET @ThongBao = N'Tài liệu này không còn ở trạng thái đang mượn.';
        SELECT 0; RETURN;
    END

    /* --- (2) The phai con hieu luc --- */
    IF dbo.fn_TheConHieuLuc(@maThe) = 0
    BEGIN
        SET @ThongBao = N'Thẻ độc giả không còn hiệu lực, không gia hạn được.';
        SELECT 0; RETURN;
    END

    /* --- (3) Chua vuot so lan gia han cua LOAI tai lieu --- */
    IF @soLan >= @toiDa
    BEGIN
        SET @ThongBao = N'Đã gia hạn tối đa ' + CAST(@toiDa AS NVARCHAR(10))
            + N' lần cho loại tài liệu này.';
        SELECT 0; RETURN;
    END

    /* --- (4) Khong gia han khi DA qua han --- */
    IF @henTra < CAST(GETDATE() AS DATE)
    BEGIN
        SET @ThongBao = N'Tài liệu đã quá hạn, phải trả chứ không gia hạn được.';
        SELECT 0; RETURN;
    END

    /* --- (5) Khong gia han khi co nguoi DANG DAT TRUOC dau tai lieu nay --- */
    IF EXISTS (SELECT 1 FROM tblDatTruoc
               WHERE MaTaiLieu = @maTaiLieu AND TrangThai IN (1, 2)
                 AND MaThe <> @maThe)
    BEGIN
        SET @ThongBao = N'Tài liệu này đang có người đặt trước nên không gia hạn được.';
        SELECT 0; RETURN;
    END

    DECLARE @henMoi DATE = DATEADD(DAY, @soNgay, @henTra);

    BEGIN TRY
        BEGIN TRANSACTION;

        /* Doc lai dong chi tiet TRONG transaction, co khoa. Cac bien @tt va
           @soLan o tren doc truoc BEGIN TRANSACTION: bam "Gia han" hai lan
           lien tiep (hoac hai quay cung luc) se cung thay so lan cu, cung qua
           kiem tra (3) va gia han vuot so lan toi da, hoac gia han mot dong da
           duoc tra. */
        DECLARE @ttLai TINYINT, @soLanLai INT;

        SELECT @ttLai = TrangThai, @soLanLai = SoLanGiaHan
        FROM   tblChiTietMuon WITH (UPDLOCK, HOLDLOCK)
        WHERE  MaChiTiet = @MaChiTiet;

        IF @ttLai IS NULL OR @ttLai <> 1 OR @soLanLai <> @soLan
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Dòng mượn vừa được cập nhật (gia hạn hoặc trả sách). Vui lòng tải lại trang.';
            SELECT 0; RETURN;
        END

        INSERT INTO tblGiaHan (MaChiTiet, HenTraCu, HenTraMoi, NguoiGiaHan)
        VALUES (@MaChiTiet, @henTra, @henMoi, @NguoiGiaHan);

        UPDATE tblChiTietMuon
        SET    NgayHenTra = @henMoi, SoLanGiaHan = SoLanGiaHan + 1
        WHERE  MaChiTiet = @MaChiTiet;

        /* Han cua PHIEU phai theo dong tra muon nhat con lai, neu khong con
           so tren giay va con so trong CSDL noi hai chuyen khac nhau. */
        UPDATE pm
        SET    pm.NgayHenTra = x.MinHan
        FROM   tblPhieuMuon AS pm
               INNER JOIN tblChiTietMuon AS c ON c.MaPhieu = pm.MaPhieu
               CROSS APPLY (
                   SELECT MIN(c2.NgayHenTra) AS MinHan
                   FROM   tblChiTietMuon AS c2
                   WHERE  c2.MaPhieu = pm.MaPhieu AND c2.TrangThai = 1
               ) AS x
        WHERE  c.MaChiTiet = @MaChiTiet AND x.MinHan IS NOT NULL;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không gia hạn được. Vui lòng thử lại.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã gia hạn đến '
        + CONVERT(NVARCHAR(10), @henMoi, 103) + N'.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_GiaHan_GetTheoChiTiet
    @MaChiTiet INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT gh.MaGiaHan, gh.MaChiTiet, gh.NgayGiaHan, gh.HenTraCu, gh.HenTraMoi,
           ISNULL(u.HoTen, N'(độc giả tự gia hạn)') AS NguoiGiaHanTen
    FROM   tblGiaHan AS gh
           LEFT JOIN tblUser AS u ON u.UserID = gh.NguoiGiaHan
    WHERE  gh.MaChiTiet = @MaChiTiet
    ORDER BY gh.MaGiaHan DESC;
END
GO

/* ============================================================================
   PHAN 4: dat truoc, luan chuyen, phi tre, thong ke, doi soat bo dem
   ============================================================================ */

/* ------------------------------------------------------------- tblDatTruoc */
CREATE PROCEDURE sp_DatTruoc_Insert
    @MaTaiLieu   INT,
    @MaThe       INT,
    @ChiNhanhLay INT,
    @ThongBao    NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF dbo.fn_TheConHieuLuc(@MaThe) = 0
    BEGIN
        SET @ThongBao = N'Thẻ độc giả không còn hiệu lực.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblTaiLieu
                   WHERE MaTaiLieu = @MaTaiLieu AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Không tìm thấy tài liệu.';
        SELECT 0; RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh
                   WHERE MaChiNhanh = @ChiNhanhLay AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Chi nhánh đến lấy không hợp lệ.';
        SELECT 0; RETURN;
    END

    /* Mot the KHONG dat truoc hai lan cung mot dau tai lieu. Khong chan thi
       hang doi day ban trung va thu tu uu tien thanh vo nghia. */
    IF EXISTS (SELECT 1 FROM tblDatTruoc
               WHERE MaTaiLieu = @MaTaiLieu AND MaThe = @MaThe
                 AND TrangThai IN (1, 2))
    BEGIN
        SET @ThongBao = N'Bạn đã đặt trước tài liệu này rồi.';
        SELECT 0; RETURN;
    END

    /* Dang giu chinh cuon do thi dat truoc la vo nghia. */
    IF EXISTS (
        SELECT 1 FROM tblChiTietMuon AS ct
                 INNER JOIN tblPhieuMuon AS pm ON pm.MaPhieu = ct.MaPhieu
                 INNER JOIN tblBanSao    AS bs ON bs.MaBanSao = ct.MaBanSao
        WHERE  pm.MaThe = @MaThe AND ct.TrangThai = 1
          AND  bs.MaTaiLieu = @MaTaiLieu)
    BEGIN
        SET @ThongBao = N'Bạn đang mượn tài liệu này.';
        SELECT 0; RETURN;
    END

    DECLARE @ngay INT =
        ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'DAT_HIEU_LUC_NGAY'), 14);

    INSERT INTO tblDatTruoc (MaTaiLieu, MaThe, ChiNhanhLay, NgayHetHieuLuc, TrangThai)
    VALUES (@MaTaiLieu, @MaThe, @ChiNhanhLay,
            DATEADD(DAY, @ngay, CAST(GETDATE() AS DATE)), 1);

    /* Vi tri trong hang doi: dem nhung luot dat truoc CON HIEU LUC cua cung
       dau tai lieu, dat truoc luot nay. */
    DECLARE @viTri INT = (
        SELECT COUNT(*) FROM tblDatTruoc
        WHERE MaTaiLieu = @MaTaiLieu AND TrangThai IN (1, 2));

    SET @ThongBao = N'Đã đặt trước. Bạn đang ở vị trí ' + CAST(@viTri AS NVARCHAR(10))
        + N' trong hàng đợi.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

/* Doc mot luot dat truoc theo ma - dung de kiem quyen (chu the, chi nhanh
   den lay) truoc khi cho phep huy hoac cac thao tac ghi khac tren luot nay. */
CREATE PROCEDURE sp_DatTruoc_GetById
    @MaDatTruoc INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaDatTruoc, MaTaiLieu, MaThe, ChiNhanhLay, NgayDat,
           NgayHetHieuLuc, TrangThai, ISNULL(MaPhieu, 0) AS MaPhieu
    FROM   tblDatTruoc
    WHERE  MaDatTruoc = @MaDatTruoc;
END
GO

CREATE PROCEDURE sp_DatTruoc_Huy
    @MaDatTruoc INT,
    @MaThe      INT = NULL,   -- khac NULL: doc gia tu huy, phai la cua chinh minh
    @ChiNhanhThuThu INT = NULL,  -- thu thu huy ho (MaThe = NULL): chi nhanh cua
                                 -- thu thu do. NULL = khong gioi han (admin
                                 -- dieu phoi, duoc di qua moi chi nhanh).
    @ThongBao   NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @cuaThe INT, @tt TINYINT, @chiNhanhLay INT;
    SELECT @cuaThe = MaThe, @tt = TrangThai, @chiNhanhLay = ChiNhanhLay
    FROM   tblDatTruoc WHERE MaDatTruoc = @MaDatTruoc;

    IF @cuaThe IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy lượt đặt trước.';
        SELECT 0; RETURN;
    END

    /* KIEM QUYEN SO HUU. @MaThe khac NULL nghia la doc gia tu bam huy tren
       web: khi do luot dat truoc PHAI la cua chinh the do.

       Ma tren dia chi la mot con so DI KEM YEU CAU HTTP - khong phai thu may
       chu tu sinh ra, nen khong tin duoc. Khong kiem lai thi doi con so do la
       huy duoc luot dat truoc cua nguoi khac. */
    IF @MaThe IS NOT NULL AND @cuaThe <> @MaThe
    BEGIN
        SET @ThongBao = N'Lượt đặt trước này không phải của bạn.';
        SELECT 0; RETURN;
    END

    /* KIEM PHAM VI CHI NHANH khi THU THU huy ho (@MaThe = NULL). He thong
       phan tan: thu thu chi duoc huy luot dat truoc TAI CHI NHANH DEN LAY cua
       chinh minh, khong duoc huy ho chi nhanh khac. Thieu kiem tra nay la IDOR
       xuyen chi nhanh - dung ma tren dia chi la huy duoc luot cua chi nhanh
       bat ky. @ChiNhanhThuThu = NULL nghia la admin, duoc di qua moi chi nhanh. */
    IF @MaThe IS NULL AND @ChiNhanhThuThu IS NOT NULL AND @chiNhanhLay <> @ChiNhanhThuThu
    BEGIN
        SET @ThongBao = N'Bạn chỉ huỷ được lượt đặt trước tại chi nhánh của mình.';
        SELECT 0; RETURN;
    END

    IF @tt NOT IN (1, 2)
    BEGIN
        SET @ThongBao = N'Lượt đặt trước này đã kết thúc.';
        SELECT 0; RETURN;
    END

    UPDATE tblDatTruoc SET TrangThai = 5 WHERE MaDatTruoc = @MaDatTruoc;
    SET @ThongBao = N'Đã huỷ lượt đặt trước.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_DatTruoc_GetTheoThe
    @MaThe INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  dt.MaDatTruoc, dt.MaTaiLieu, dt.MaThe, dt.ChiNhanhLay,
            dt.NgayDat, dt.NgayHetHieuLuc, dt.TrangThai,
            ISNULL(dt.MaPhieu, 0) AS MaPhieu,
            tl.TieuDe, ISNULL(tl.TacGia, N'') AS TacGia,
            ISNULL(tl.AnhBia, '') AS AnhBia,
            cn.TenChiNhanh AS TenChiNhanhLay,
            ISNULL(pm.SoPhieu, '') AS SoPhieu,
            /* Vi tri trong hang doi: dem nhung luot dat SOM HON cua cung dau
               tai lieu va con hieu luc. */
            ISNULL(x.ViTri, 0) AS ViTri,
            ISNULL(y.SoTrenKe, 0) AS SoTrenKeChiNhanhLay
    FROM    tblDatTruoc AS dt
            INNER JOIN tblTaiLieu  AS tl ON tl.MaTaiLieu = dt.MaTaiLieu
            INNER JOIN tblChiNhanh AS cn ON cn.MaChiNhanh = dt.ChiNhanhLay
            LEFT  JOIN tblPhieuMuon AS pm ON pm.MaPhieu = dt.MaPhieu
            OUTER APPLY (
                SELECT COUNT(*) + 1 AS ViTri FROM tblDatTruoc AS d2
                WHERE  d2.MaTaiLieu = dt.MaTaiLieu
                  AND  d2.TrangThai IN (1, 2)
                  AND  d2.MaDatTruoc < dt.MaDatTruoc
            ) AS x
            OUTER APPLY (
                SELECT COUNT(*) AS SoTrenKe FROM dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaTaiLieu = dt.MaTaiLieu
                  AND  v.MaChiNhanhHienTai = dt.ChiNhanhLay
                  AND  v.ChoMuonDuoc = 1
            ) AS y
    WHERE   dt.MaThe = @MaThe
    ORDER BY dt.MaDatTruoc DESC;
END
GO

CREATE PROCEDURE sp_DatTruoc_GetPaged
    @MaChiNhanh INT     = NULL,
    @TrangThai  TINYINT = NULL,
    @Trang      INT     = 1,
    @CoTrang    INT     = 20,
    @TongSo     INT     OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    SELECT @TongSo = COUNT(*)
    FROM   tblDatTruoc AS dt
    WHERE  (@MaChiNhanh IS NULL OR dt.ChiNhanhLay = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR dt.TrangThai = @TrangThai);

    SELECT  dt.MaDatTruoc, dt.MaTaiLieu, dt.MaThe, dt.ChiNhanhLay,
            dt.NgayDat, dt.NgayHetHieuLuc, dt.TrangThai,
            tl.TieuDe, ISNULL(tl.TacGia, N'') AS TacGia,
            ISNULL(tl.AnhBia, '') AS AnhBia,
            td.SoThe, u.HoTen AS TenDocGia,
            u.Email, u.DienThoai,
            cn.TenChiNhanh AS TenChiNhanhLay,
            /* Vi tri trong hang doi - cung dinh nghia voi sp_DatTruoc_GetTheoThe.
               Luot da xong / da huy / het han thi khong con xep hang: 0. */
            CASE WHEN dt.TrangThai IN (1, 2) THEN ISNULL(x.ViTri, 0) ELSE 0 END AS ViTri,
            ISNULL(y.SoTrenKe, 0) AS SoTrenKeChiNhanhLay
    FROM    tblDatTruoc AS dt
            INNER JOIN tblTaiLieu   AS tl ON tl.MaTaiLieu = dt.MaTaiLieu
            INNER JOIN tblTheDocGia AS td ON td.MaThe = dt.MaThe
            INNER JOIN tblUser      AS u  ON u.UserID = td.UserID
            INNER JOIN tblChiNhanh  AS cn ON cn.MaChiNhanh = dt.ChiNhanhLay
            OUTER APPLY (
                SELECT COUNT(*) + 1 AS ViTri FROM tblDatTruoc AS d2
                WHERE  d2.MaTaiLieu = dt.MaTaiLieu
                  AND  d2.TrangThai IN (1, 2)
                  AND  d2.MaDatTruoc < dt.MaDatTruoc
            ) AS x
            OUTER APPLY (
                SELECT COUNT(*) AS SoTrenKe FROM dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaTaiLieu = dt.MaTaiLieu
                  AND  v.MaChiNhanhHienTai = dt.ChiNhanhLay
                  AND  v.ChoMuonDuoc = 1
            ) AS y
    WHERE   (@MaChiNhanh IS NULL OR dt.ChiNhanhLay = @MaChiNhanh)
      AND   (@TrangThai  IS NULL OR dt.TrangThai = @TrangThai)
    ORDER BY dt.MaDatTruoc DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

/* Danh dau nhung luot dat truoc DA CO SACH tai chi nhanh nguoi doc chon.
   Chay khi mo man hinh dat truoc cua thu thu - khong chay tu dong theo lich,
   vi de tai nay khong co tien trinh chay nen. */
CREATE PROCEDURE sp_DatTruoc_CapNhatSanSang
    @MaChiNhanh INT = NULL,
    @ThongBao   NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    /* Het hieu luc truoc: mot luot dat qua han khong duoc chuyen sang
       "da co sach". */
    UPDATE tblDatTruoc
    SET    TrangThai = 4
    WHERE  TrangThai IN (1, 2)
      AND  NgayHetHieuLuc < CAST(GETDATE() AS DATE)
      AND  (@MaChiNhanh IS NULL OR ChiNhanhLay = @MaChiNhanh);

    DECLARE @doi INT = 0;

    /* Chi nang luot dat SOM NHAT cua moi dau tai lieu, va chi khi so ban sao
       tren ke tai chi nhanh do du cho so luot da duoc nang.

       Neu nang tat ca thi ba nguoi cung nhan thong bao "sach da co" trong khi
       chi co mot cuon, va hai nguoi den se ve tay khong. */
    ;WITH xep AS (
        SELECT dt.MaDatTruoc, dt.MaTaiLieu, dt.ChiNhanhLay,
               ROW_NUMBER() OVER (PARTITION BY dt.MaTaiLieu, dt.ChiNhanhLay
                                  ORDER BY dt.MaDatTruoc) AS ThuTu
        FROM   tblDatTruoc AS dt
        WHERE  dt.TrangThai = 1
          AND  (@MaChiNhanh IS NULL OR dt.ChiNhanhLay = @MaChiNhanh)
    )
    UPDATE dt
    SET    dt.TrangThai = 2
    FROM   tblDatTruoc AS dt
           INNER JOIN xep ON xep.MaDatTruoc = dt.MaDatTruoc
           CROSS APPLY (
               SELECT COUNT(*) AS SoTrenKe FROM dbo.fn_ViTriBanSao() AS v
               WHERE  v.MaTaiLieu = xep.MaTaiLieu
                 AND  v.MaChiNhanhHienTai = xep.ChiNhanhLay
                 AND  v.ChoMuonDuoc = 1
           ) AS k
    WHERE  xep.ThuTu <= k.SoTrenKe;

    SET @doi = @@ROWCOUNT;
    SET @ThongBao = N'Đã cập nhật ' + CAST(@doi AS NVARCHAR(10))
        + N' lượt đặt trước sang trạng thái có sách.';
    SELECT @doi;
END
GO

/* ------------------------------------------------------------ tblLuanChuyen */
CREATE PROCEDURE sp_LuanChuyen_GetPaged
    @MaChiNhanh INT     = NULL,   -- lien quan: gui di HOAC nhan ve
    @TrangThai  TINYINT = NULL,
    @Trang      INT     = 1,
    @CoTrang    INT     = 20,
    @TongSo     INT     OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    SELECT @TongSo = COUNT(*)
    FROM   tblLuanChuyen AS lc
    WHERE  (@MaChiNhanh IS NULL OR lc.ChiNhanhTu = @MaChiNhanh
                                OR lc.ChiNhanhDen = @MaChiNhanh)
      AND  (@TrangThai  IS NULL OR lc.TrangThai = @TrangThai);

    SELECT  lc.MaLuanChuyen, lc.MaBanSao, lc.ChiNhanhTu, lc.ChiNhanhDen,
            lc.NgayTao, lc.NgayGui, lc.NgayNhan, lc.TrangThai,
            ISNULL(lc.GhiChu, N'') AS GhiChu,
            bs.MaVach, tl.TieuDe,
            ct.TenChiNhanh AS TenChiNhanhTu,
            cd.TenChiNhanh AS TenChiNhanhDen,
            ISNULL(u.HoTen, N'(tự động)') AS NguoiTaoTen,
            /* So ngay da nam tren duong - con so nay lam co so cho bao cao
               "thoi gian luan chuyen trung binh". */
            ISNULL(CASE WHEN lc.TrangThai = 3 AND lc.NgayGui IS NOT NULL
                        THEN DATEDIFF(DAY, lc.NgayGui, lc.NgayNhan)
                        WHEN lc.TrangThai = 2 AND lc.NgayGui IS NOT NULL
                        THEN DATEDIFF(DAY, lc.NgayGui, GETDATE())
                        ELSE 0 END, 0) AS SoNgay
    FROM    tblLuanChuyen AS lc
            INNER JOIN tblBanSao   AS bs ON bs.MaBanSao = lc.MaBanSao
            INNER JOIN tblTaiLieu  AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
            INNER JOIN tblChiNhanh AS ct ON ct.MaChiNhanh = lc.ChiNhanhTu
            INNER JOIN tblChiNhanh AS cd ON cd.MaChiNhanh = lc.ChiNhanhDen
            LEFT  JOIN tblUser     AS u  ON u.UserID = lc.NguoiTao
    WHERE   (@MaChiNhanh IS NULL OR lc.ChiNhanhTu = @MaChiNhanh
                                 OR lc.ChiNhanhDen = @MaChiNhanh)
      AND   (@TrangThai  IS NULL OR lc.TrangThai = @TrangThai)
    ORDER BY lc.MaLuanChuyen DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_LuanChuyen_GetById
    @MaLuanChuyen INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  lc.MaLuanChuyen, lc.MaBanSao, lc.ChiNhanhTu, lc.ChiNhanhDen,
            lc.NgayTao, lc.NgayGui, lc.NgayNhan, lc.TrangThai,
            ISNULL(lc.GhiChu, N'') AS GhiChu,
            bs.MaVach, tl.TieuDe,
            ct.TenChiNhanh AS TenChiNhanhTu,
            cd.TenChiNhanh AS TenChiNhanhDen
    FROM    tblLuanChuyen AS lc
            INNER JOIN tblBanSao   AS bs ON bs.MaBanSao = lc.MaBanSao
            INNER JOIN tblTaiLieu  AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
            INNER JOIN tblChiNhanh AS ct ON ct.MaChiNhanh = lc.ChiNhanhTu
            INNER JOIN tblChiNhanh AS cd ON cd.MaChiNhanh = lc.ChiNhanhDen
    WHERE   lc.MaLuanChuyen = @MaLuanChuyen;
END
GO

/* ---------------------------------------------------------------------------
   sp_LuanChuyen_Tao - THU THU TAO LENH LUAN CHUYEN THU CONG.

   VI SAO CAN THU TUC NAY:
   Lenh luan chuyen tu dong chi sinh ra o mot cho: khi mot cuon duoc TRA o chi
   nhanh khac chi nhanh goc (sp_PhieuMuon_NhanTra). Nhung con mot tinh huong
   nghiep vu nua, va no di theo chieu nguoc lai:

     Chi nhanh HN02 co mot luot dat truoc dang cho, nhung khong con quyen nao
     tren ke. Chi nhanh HN01 thi con. Phai co nguoi CHU DONG dieu mot quyen tu
     HN01 sang HN02.

   Man hinh dat truoc da danh dau dung tinh huong do bang nhan "Chua co sach
   tai chi nhanh nhan". Thieu thu tuc nay thi canh bao do chi ra mot viec ma
   he thong khong lam duoc - va man hinh luan chuyen thi noi rang "thu thu
   cung co the tao thu cong", mot cau khong dung.

   NAM DIEU KIEN, MOI DIEU KIEN MOT THONG BAO RIENG. Gop lai thanh mot cau
   "khong tao duoc lenh" thi thu thu khong biet phai lam gi tiep.
   --------------------------------------------------------------------------- */

CREATE PROCEDURE sp_LuanChuyen_Tao
    @MaBanSao    INT,
    @ChiNhanhDen INT,
    @NguoiTao    INT           = NULL,
    @GhiChu      NVARCHAR(300) = NULL,
    @ThongBao    NVARCHAR(300) OUTPUT,

    /* @MaMoi: xem chu thich cua sp_PhieuMuon_LapPhieu ve ly do co ca hai
       duong tra ket qua. */
    @MaMoi       INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';
    /* 0, KHONG PHAI NULL. Bay muoi bay thu tuc con lai dat @MaMoi = 0
       khi tu choi, va tang goi kiem "kq > 0". Dung NULL o mot thu tuc
       duy nhat se lam moi cho goi phai nho ngoai le do. */
    SET @MaMoi = 0;

    DECLARE @dangO INT, @choMuonDuoc BIT, @maVach NVARCHAR(30);

    SELECT @dangO = v.MaChiNhanhHienTai, @choMuonDuoc = v.ChoMuonDuoc,
           @maVach = v.MaVach
    FROM   dbo.fn_ViTriBanSao() AS v
    WHERE  v.MaBanSao = @MaBanSao;

    /* (1) Ban sao co that */
    IF @dangO IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy bản sao.';
        SELECT 0; RETURN;
    END

    /* (2) Dang TREN KE. Dang cho muon, dang luan chuyen, bao mat hay da thanh
           ly thi khong dong goi gui di duoc - va ghi mot lenh nhu vay se de
           lai mot lich su khong the xay ra trong thuc te. */
    IF @choMuonDuoc = 0
    BEGIN
        SET @ThongBao = N'Bản sao ' + @maVach
            + N' không ở trên kệ nên chưa điều chuyển được.';
        SELECT 0; RETURN;
    END

    /* (3) Chi nhanh den co that va DANG HOAT DONG */
    IF NOT EXISTS (SELECT 1 FROM tblChiNhanh
                   WHERE MaChiNhanh = @ChiNhanhDen AND KichHoat = 1)
    BEGIN
        SET @ThongBao = N'Chi nhánh nhận không tồn tại hoặc đã ngừng hoạt động.';
        SELECT 0; RETURN;
    END

    /* (4) Khong dieu ve chinh cho no dang dung */
    IF @ChiNhanhDen = @dangO
    BEGIN
        SET @ThongBao = N'Bản sao ' + @maVach
            + N' đang ở chính chi nhánh nhận, không cần điều chuyển.';
        SELECT 0; RETURN;
    END

    /* (5) CHUA CO LENH NAO DANG MO cho cuon nay.
           Hai lenh cung mo cho mot cuon sach nghia la hai chi nhanh cung cho
           rang sach dang tren duong den cho minh, va con so "dang tren duong"
           dem doi mot cuon. */
    IF EXISTS (SELECT 1 FROM tblLuanChuyen
               WHERE MaBanSao = @MaBanSao AND TrangThai IN (1, 2))
    BEGIN
        SET @ThongBao = N'Bản sao ' + @maVach
            + N' đã có một lệnh luân chuyển đang mở.';
        SELECT 0; RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        /* Khoa dong ban sao roi KIEM LAI (2) va (5) TRONG transaction. Hai
           kiem tra do duoc lam truoc BEGIN TRANSACTION: hai thu thu cung tao
           lenh cho mot cuon se cung qua (ra hai lenh dang mo - dung dieu (5)
           dinh ngan), hoac lenh duoc tao ngay luc cuon sach vua duoc cho
           muon. Khoa tblBanSao la cung khoa ma sp_PhieuMuon_LapPhieu lay nen
           muon va dieu chuyen cung mot cuon cung duoc xep hang cho nhau. */
        DECLARE @khoaBS INT =
            (SELECT MaBanSao FROM tblBanSao WITH (UPDLOCK, HOLDLOCK)
              WHERE MaBanSao = @MaBanSao);

        IF ISNULL((SELECT v.ChoMuonDuoc FROM dbo.fn_ViTriBanSao() AS v
                    WHERE v.MaBanSao = @MaBanSao), 0) = 0
           OR EXISTS (SELECT 1 FROM tblLuanChuyen
                       WHERE MaBanSao = @MaBanSao AND TrangThai IN (1, 2))
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Bản sao ' + @maVach
                + N' vừa được mượn hoặc đã có lệnh luân chuyển đang mở. Vui lòng tải lại.';
            SELECT 0; RETURN;
        END

        /* KHONG ghi su kien o day. Su kien "gui luan chuyen" (loai 4) chi
           duoc ghi khi ai do bam "Gui di" - truoc luc do cuon sach van dang
           tren ke va van cho muon duoc. Ghi su kien ngay luc tao lenh se lam
           cuon sach bien khoi ke trong khi no van dang nam o day. */
        INSERT INTO tblLuanChuyen (MaBanSao, ChiNhanhTu, ChiNhanhDen,
                                   TrangThai, NguoiTao, GhiChu)
        VALUES (@MaBanSao, @dangO, @ChiNhanhDen, 1, @NguoiTao,
                NULLIF(LTRIM(RTRIM(ISNULL(@GhiChu, ''))), ''));

        SET @MaMoi = CAST(SCOPE_IDENTITY() AS INT);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không tạo được lệnh luân chuyển. Vui lòng thử lại.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã tạo lệnh luân chuyển cho ' + @maVach
        + N'. Bấm "Gửi đi" khi đã đóng gói.';
    SELECT @MaMoi;
END
GO

/* Gui di: chi nhanh dang giu sach xac nhan da dong goi va chuyen.
   Ghi su kien 4 = gui luan chuyen -> ban sao roi khoi ke, khong cho muon
   duoc nua. */
CREATE PROCEDURE sp_LuanChuyen_GuiDi
    @MaLuanChuyen INT,
    @NguoiGhi     INT           = NULL,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @tt TINYINT, @maBanSao INT, @tuCN INT;
    SELECT @tt = TrangThai, @maBanSao = MaBanSao, @tuCN = ChiNhanhTu
    FROM   tblLuanChuyen WHERE MaLuanChuyen = @MaLuanChuyen;

    IF @tt IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy lệnh luân chuyển.';
        SELECT 0; RETURN;
    END

    IF @tt <> 1
    BEGIN
        SET @ThongBao = CASE
            WHEN @tt = 2 THEN N'Lệnh này đã gửi đi trước đó.'
            WHEN @tt = 3 THEN N'Lệnh này đã được nhận.'
            ELSE N'Lệnh này đã bị huỷ.' END;
        SELECT 0; RETURN;
    END

    /* Ban sao phai DANG TREN KE tai chi nhanh gui. Neu no dang cho muon thi
       khong the dong goi gui di - va bo phep kiem nay thi so su kien se ghi
       mot lich su khong the xay ra trong thuc te. */
    IF NOT EXISTS (SELECT 1 FROM dbo.fn_ViTriBanSao()
                   WHERE MaBanSao = @maBanSao
                     AND MaChiNhanhHienTai = @tuCN AND ChoMuonDuoc = 1)
    BEGIN
        SET @ThongBao = N'Bản sao không còn trên kệ tại chi nhánh gửi, chưa gửi đi được.';
        SELECT 0; RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        /* Khoa dong luan chuyen roi KIEM LAI trang thai VA vi tri ban sao
           TRONG transaction - tranh TOCTOU: cac bien @tt / kiem tra ChoMuonDuoc
           o tren doc truoc BEGIN TRANSACTION, nen hai thao tac "Gui di" dong
           thoi cho cung mot lenh (hoac cuon sach vua duoc cho muon giua luc
           kiem tra va ghi) deu cung thay dieu kien hop le va cung qua. */
        DECLARE @ttLai TINYINT;
        SELECT @ttLai = TrangThai
        FROM   tblLuanChuyen WITH (UPDLOCK, HOLDLOCK)
        WHERE  MaLuanChuyen = @MaLuanChuyen;

        IF @ttLai IS NULL OR @ttLai <> 1
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Lệnh luân chuyển vừa được cập nhật. Vui lòng tải lại trang.';
            SELECT 0; RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.fn_ViTriBanSao()
                       WHERE MaBanSao = @maBanSao
                         AND MaChiNhanhHienTai = @tuCN AND ChoMuonDuoc = 1)
        BEGIN
            ROLLBACK TRANSACTION;
            SET @ThongBao = N'Bản sao không còn trên kệ tại chi nhánh gửi, chưa gửi đi được.';
            SELECT 0; RETURN;
        END

        UPDATE tblLuanChuyen
        SET    TrangThai = 2, NgayGui = GETDATE()
        WHERE  MaLuanChuyen = @MaLuanChuyen;

        INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh,
                                     MaLuanChuyen, NguoiGhi)
        VALUES (@maBanSao, 4, @tuCN, @MaLuanChuyen, @NguoiGhi);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không ghi nhận được việc gửi đi.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã ghi nhận gửi đi.';
    SELECT 1;
END
GO

/* Nhan ve: chi nhanh dich xac nhan da nhan duoc sach.
   Ghi su kien 5 = nhan luan chuyen -> ban sao len ke tai chi nhanh dich. */
CREATE PROCEDURE sp_LuanChuyen_NhanVe
    @MaLuanChuyen INT,
    @NguoiGhi     INT           = NULL,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @tt TINYINT, @maBanSao INT, @denCN INT;
    SELECT @tt = TrangThai, @maBanSao = MaBanSao, @denCN = ChiNhanhDen
    FROM   tblLuanChuyen WHERE MaLuanChuyen = @MaLuanChuyen;

    IF @tt IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy lệnh luân chuyển.';
        SELECT 0; RETURN;
    END

    /* Cho phep nhan tu trang thai 1 (cho gui) hoac 2 (dang tren duong):
       thuc te co truong hop hai chi nhanh gan nhau, sach duoc mang sang ngay
       ma khong ai bam "gui di". Chan cung o day chi tao ra mot buoc bam thua. */
    IF @tt NOT IN (1, 2)
    BEGIN
        SET @ThongBao = CASE WHEN @tt = 3 THEN N'Lệnh này đã được nhận trước đó.'
                             ELSE N'Lệnh này đã bị huỷ.' END;
        SELECT 0; RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE tblLuanChuyen
        SET    TrangThai = 3, NgayNhan = GETDATE(),
               NgayGui = ISNULL(NgayGui, GETDATE())
        WHERE  MaLuanChuyen = @MaLuanChuyen;

        /* Su kien 4 (gui) co the chua duoc ghi neu nhan truc tiep tu trang
           thai 1. Ghi bu de nhat ky di chuyen khong nhay mot chang. */
        IF @tt = 1
            INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh,
                                         MaLuanChuyen, NguoiGhi, GhiChu)
            SELECT @maBanSao, 4, lc.ChiNhanhTu, @MaLuanChuyen, @NguoiGhi,
                   N'Ghi bù khi nhận trực tiếp'
            FROM   tblLuanChuyen AS lc WHERE lc.MaLuanChuyen = @MaLuanChuyen;

        INSERT INTO tblSuKienBanSao (MaBanSao, LoaiSuKien, MaChiNhanh,
                                     MaLuanChuyen, NguoiGhi)
        VALUES (@maBanSao, 5, @denCN, @MaLuanChuyen, @NguoiGhi);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @ThongBao = N'Không ghi nhận được việc nhận về.';
        SELECT 0; RETURN;
    END CATCH

    SET @ThongBao = N'Đã nhận về và lên kệ.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_LuanChuyen_Huy
    @MaLuanChuyen INT,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @tt TINYINT = (SELECT TrangThai FROM tblLuanChuyen
                           WHERE MaLuanChuyen = @MaLuanChuyen);

    IF @tt IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy lệnh luân chuyển.';
        SELECT 0; RETURN;
    END

    /* Chi huy duoc lenh CHUA gui. Da gui roi thi sach dang tren duong: huy
       lenh se de lai mot ban sao "dang luan chuyen" mai mai, va khong con
       lenh nao de bam nhan. */
    IF @tt <> 1
    BEGIN
        SET @ThongBao = CASE
            WHEN @tt = 2 THEN N'Sách đã gửi đi, phải bấm nhận về chứ không huỷ được.'
            WHEN @tt = 3 THEN N'Lệnh này đã hoàn tất.'
            ELSE N'Lệnh này đã bị huỷ trước đó.' END;
        SELECT 0; RETURN;
    END

    UPDATE tblLuanChuyen SET TrangThai = 4 WHERE MaLuanChuyen = @MaLuanChuyen;
    SET @ThongBao = N'Đã huỷ lệnh luân chuyển. Sách ở lại chi nhánh hiện tại.';
    SELECT 1;
END
GO

/* --------------------------------------------------------------- tblPhiTre */
CREATE PROCEDURE sp_PhiTre_GetPaged
    @MaChiNhanh INT = NULL,
    @ChiChuaThu BIT = 0,
    @Trang      INT = 1,
    @CoTrang    INT = 20,
    @TongSo     INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Trang   < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    SELECT @TongSo = COUNT(*)
    FROM   tblPhiTre AS pt
           INNER JOIN tblChiTietMuon AS ct ON ct.MaChiTiet = pt.MaChiTiet
           INNER JOIN tblPhieuMuon   AS pm ON pm.MaPhieu = ct.MaPhieu
    WHERE  (@MaChiNhanh IS NULL OR pm.ChiNhanhMuon = @MaChiNhanh)
      AND  (@ChiChuaThu = 0 OR pt.DaThu = 0);

    SELECT  pt.MaPhi, pt.MaChiTiet, pt.SoNgayTre, pt.SoTien, pt.LyDo,
            pt.DaThu, pt.NgayThu,
            pm.SoPhieu, pm.MaPhieu, td.SoThe, u.HoTen AS TenDocGia,
            tl.TieuDe, bs.MaVach,
            cn.TenChiNhanh AS TenChiNhanhMuon,
            ISNULL(nt.HoTen, N'') AS NguoiThuTen
    FROM    tblPhiTre AS pt
            INNER JOIN tblChiTietMuon AS ct ON ct.MaChiTiet = pt.MaChiTiet
            INNER JOIN tblPhieuMuon   AS pm ON pm.MaPhieu = ct.MaPhieu
            INNER JOIN tblTheDocGia   AS td ON td.MaThe = pm.MaThe
            INNER JOIN tblUser        AS u  ON u.UserID = td.UserID
            INNER JOIN tblBanSao      AS bs ON bs.MaBanSao = ct.MaBanSao
            INNER JOIN tblTaiLieu     AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
            INNER JOIN tblChiNhanh    AS cn ON cn.MaChiNhanh = pm.ChiNhanhMuon
            LEFT  JOIN tblUser        AS nt ON nt.UserID = pt.NguoiThu
    WHERE   (@MaChiNhanh IS NULL OR pm.ChiNhanhMuon = @MaChiNhanh)
      AND   (@ChiChuaThu = 0 OR pt.DaThu = 0)
    ORDER BY pt.MaPhi DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_PhiTre_Thu
    @MaPhi    INT,
    @NguoiThu INT           = NULL,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    DECLARE @daThu BIT = (SELECT DaThu FROM tblPhiTre WHERE MaPhi = @MaPhi);

    IF @daThu IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy khoản phí.';
        SELECT 0; RETURN;
    END

    IF @daThu = 1
    BEGIN
        SET @ThongBao = N'Khoản phí này đã thu trước đó.';
        SELECT 0; RETURN;
    END

    UPDATE tblPhiTre
    SET    DaThu = 1, NgayThu = GETDATE(), NguoiThu = @NguoiThu
    WHERE  MaPhi = @MaPhi;

    SET @ThongBao = N'Đã ghi nhận thu phí.';
    SELECT 1;
END
GO

/* Ghi phi lam mat tai lieu. Muc phi tinh theo tham so PHI_MAT_MOI_QUYEN. */
CREATE PROCEDURE sp_PhiTre_GhiPhiMat
    @MaChiTiet INT,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF NOT EXISTS (SELECT 1 FROM tblChiTietMuon
                   WHERE MaChiTiet = @MaChiTiet AND TrangThai = 3)
    BEGIN
        SET @ThongBao = N'Dòng chi tiết này chưa được ghi nhận là bị mất.';
        SELECT 0; RETURN;
    END

    DECLARE @muc INT =
        ISNULL((SELECT GiaTri FROM tblQuyDinh WHERE Khoa = 'PHI_MAT_MOI_QUYEN'), 200000);

    /* UQ_tblPT_ChiTiet cho phep MOT khoan phi tren MOT dong chi tiet. Neu da
       co phi tra tre thi CONG them tien lam mat vao do thay vi chen dong thu
       hai (se bi chi muc chan lai). */
    IF EXISTS (SELECT 1 FROM tblPhiTre WHERE MaChiTiet = @MaChiTiet)
    BEGIN
        UPDATE tblPhiTre
        SET    SoTien = SoTien + @muc,
               LyDo   = LyDo + N' + làm mất tài liệu'
        WHERE  MaChiTiet = @MaChiTiet AND DaThu = 0;

        IF @@ROWCOUNT = 0
        BEGIN
            SET @ThongBao = N'Khoản phí của dòng này đã thu, không cộng thêm được.';
            SELECT 0; RETURN;
        END
    END
    ELSE
        INSERT INTO tblPhiTre (MaChiTiet, SoNgayTre, SoTien, LyDo, DaThu)
        VALUES (@MaChiTiet, 0, @muc, N'Làm mất tài liệu', 0);

    SET @ThongBao = N'Đã ghi phí làm mất tài liệu.';
    SELECT 1;
END
GO

/* --------------------------------------------------------------- THONG KE */
/* @MaChiNhanh = NULL: toan he thong (quan tri, trang chu, bao cao).
   Co gia tri: chi so lieu cua chi nhanh do (bang dieu khien cua thu thu).
     - Ban sao dem theo NOI DANG GIU (fn_ViTriBanSao.MaChiNhanhHienTai), de
       "tren ke + dang muon + luan chuyen + khac" cong lai dung tong so.
     - Phieu, qua han, phi: theo chi nhanh LAP PHIEU.
     - The: theo chi nhanh CAP THE. Dat truoc: theo chi nhanh LAY SACH.
     - Luan chuyen: chi nhanh la DAU GUI hoac DAU NHAN.
     - Dau tai lieu: so dau co ban sao dang o chi nhanh.
     - So chi nhanh luon la toan mang (thong tin chung). */
CREATE PROCEDURE sp_ThongKe_TongQuan
    @MaChiNhanh INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    /* Moi truy van con o day deu boc ISNULL. COUNT(*) khong bao gio tra ve
       null, nhung mot TRUY VAN CON dung lam bieu thuc vo huong thi SQL Server
       luon coi la "nhan null" - va bo sinh ma se sinh ra int? cho ca 12 con
       so, khien man hinh thong ke phai viet "?? 0" o khap noi. */
    SELECT
        ISNULL((SELECT COUNT(*) FROM tblChiNhanh WHERE KichHoat = 1), 0) AS SoChiNhanh,
        ISNULL(CASE WHEN @MaChiNhanh IS NULL
             THEN (SELECT COUNT(*) FROM tblTaiLieu WHERE KichHoat = 1)
             ELSE (SELECT COUNT(DISTINCT v.MaTaiLieu) FROM dbo.fn_ViTriBanSao() AS v
                   WHERE v.MaChiNhanhHienTai = @MaChiNhanh)
        END, 0) AS SoTaiLieu,
        ISNULL((SELECT COUNT(*) FROM dbo.fn_ViTriBanSao() AS v
                WHERE @MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh), 0) AS SoBanSao,
        ISNULL((SELECT COUNT(*) FROM dbo.fn_ViTriBanSao() AS v WHERE v.ChoMuonDuoc = 1
                  AND (@MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh)), 0) AS SoTrenKe,
        ISNULL((SELECT COUNT(*) FROM dbo.fn_ViTriBanSao() AS v WHERE v.TrangThai = 2
                  AND (@MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh)), 0) AS SoDangMuon,
        ISNULL((SELECT COUNT(*) FROM dbo.fn_ViTriBanSao() AS v WHERE v.TrangThai = 3
                  AND (@MaChiNhanh IS NULL OR v.MaChiNhanhHienTai = @MaChiNhanh)), 0) AS SoDangLuanChuyen,
        ISNULL((SELECT COUNT(*) FROM tblTheDocGia WHERE TrangThai = 1
                  AND (@MaChiNhanh IS NULL OR MaChiNhanhCap = @MaChiNhanh)), 0) AS SoTheDangDung,
        ISNULL((SELECT COUNT(*) FROM tblUser WHERE VaiTro = N'ThuThu' AND KichHoat = 1
                  AND (@MaChiNhanh IS NULL OR MaChiNhanh = @MaChiNhanh)), 0) AS SoThuThu,
        ISNULL((SELECT COUNT(*) FROM tblPhieuMuon WHERE TrangThai = 2
                  AND (@MaChiNhanh IS NULL OR ChiNhanhMuon = @MaChiNhanh)), 0) AS SoPhieuDangMuon,
        ISNULL((SELECT COUNT(*) FROM vw_SachQuaHan
                WHERE @MaChiNhanh IS NULL OR ChiNhanhMuon = @MaChiNhanh), 0) AS SoQuaHan,
        ISNULL((SELECT COUNT(*) FROM tblDatTruoc WHERE TrangThai IN (1,2)
                  AND (@MaChiNhanh IS NULL OR ChiNhanhLay = @MaChiNhanh)), 0) AS SoDatTruoc,
        ISNULL((SELECT COUNT(*) FROM tblLuanChuyen WHERE TrangThai IN (1,2)
                  AND (@MaChiNhanh IS NULL OR ChiNhanhTu = @MaChiNhanh
                                           OR ChiNhanhDen = @MaChiNhanh)), 0) AS SoLuanChuyenDangChay,
        ISNULL((SELECT SUM(pt.SoTien)
                FROM   tblPhiTre AS pt
                       INNER JOIN tblChiTietMuon AS ct ON ct.MaChiTiet = pt.MaChiTiet
                       INNER JOIN tblPhieuMuon   AS pm ON pm.MaPhieu = ct.MaPhieu
                WHERE  pt.DaThu = 0
                  AND  (@MaChiNhanh IS NULL OR pm.ChiNhanhMuon = @MaChiNhanh)), 0) AS PhiChuaThu;
END
GO

CREATE PROCEDURE sp_ThongKe_TheoChiNhanh
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  cn.MaChiNhanh, cn.MaSo, cn.TenChiNhanh,
            ISNULL(a.SoTrenKe, 0)   AS SoTrenKe,
            ISNULL(a.SoDangMuon, 0) AS SoDangMuon,
            ISNULL(b.SoPhieu, 0)    AS SoPhieu,
            ISNULL(c.SoQuaHan, 0)   AS SoQuaHan,
            ISNULL(d.SoNhanTraHo, 0) AS SoNhanTraHo
    FROM    tblChiNhanh AS cn
            OUTER APPLY (
                SELECT SUM(CASE WHEN v.TrangThai = 1 THEN 1 ELSE 0 END) AS SoTrenKe,
                       SUM(CASE WHEN v.TrangThai = 2 THEN 1 ELSE 0 END) AS SoDangMuon
                FROM   dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaChiNhanhHienTai = cn.MaChiNhanh
            ) AS a
            OUTER APPLY (
                SELECT COUNT(*) AS SoPhieu FROM tblPhieuMuon AS pm
                WHERE  pm.ChiNhanhMuon = cn.MaChiNhanh
            ) AS b
            OUTER APPLY (
                SELECT COUNT(*) AS SoQuaHan FROM vw_SachQuaHan AS q
                WHERE  q.ChiNhanhMuon = cn.MaChiNhanh
            ) AS c
            /* SO LAN NHAN TRA HO chi nhanh khac - con so nay do dung muc do
               "phan tan" cua he thong. Bang 0 o moi chi nhanh nghia la chua
               ai tra khac cho, tuc la chuc nang chinh cua de bai chua duoc
               dung den. */
            OUTER APPLY (
                SELECT COUNT(*) AS SoNhanTraHo
                FROM   tblChiTietMuon AS ct
                       INNER JOIN tblBanSao AS bs ON bs.MaBanSao = ct.MaBanSao
                WHERE  ct.ChiNhanhTra = cn.MaChiNhanh
                  AND  bs.MaChiNhanhGoc <> cn.MaChiNhanh
            ) AS d
    WHERE   cn.KichHoat = 1
    ORDER BY cn.MaSo;
END
GO

CREATE PROCEDURE sp_ThongKe_SachMuonNhieu
    @SoLuong INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @SoLuong < 1 SET @SoLuong = 10;

    SELECT TOP (@SoLuong)
           tl.MaTaiLieu, tl.TieuDe, ISNULL(tl.TacGia, N'') AS TacGia,
           lt.TenLoai, tl.SoBanSao,
           ISNULL(COUNT(ct.MaChiTiet), 0) AS SoLanMuon
    FROM   tblTaiLieu AS tl
           INNER JOIN tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
           INNER JOIN tblBanSao      AS bs ON bs.MaTaiLieu = tl.MaTaiLieu
           INNER JOIN tblChiTietMuon AS ct ON ct.MaBanSao = bs.MaBanSao
    GROUP BY tl.MaTaiLieu, tl.TieuDe, tl.TacGia, lt.TenLoai, tl.SoBanSao
    ORDER BY COUNT(ct.MaChiTiet) DESC, tl.TieuDe;
END
GO

CREATE PROCEDURE sp_ThongKe_LuanChuyen
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  ct.MaSo AS TuMaSo, ct.TenChiNhanh AS TuTen,
            cd.MaSo AS DenMaSo, cd.TenChiNhanh AS DenTen,
            ISNULL(COUNT(*), 0) AS SoLan,
            ISNULL(SUM(CASE WHEN lc.TrangThai = 3 THEN 1 ELSE 0 END), 0) AS SoHoanTat,
            ISNULL(SUM(CASE WHEN lc.TrangThai IN (1,2) THEN 1 ELSE 0 END), 0) AS SoDangChay,
            ISNULL(AVG(CASE WHEN lc.TrangThai = 3 AND lc.NgayGui IS NOT NULL
                            THEN DATEDIFF(DAY, lc.NgayGui, lc.NgayNhan) END), 0)
                AS SoNgayTrungBinh
    FROM    tblLuanChuyen AS lc
            INNER JOIN tblChiNhanh AS ct ON ct.MaChiNhanh = lc.ChiNhanhTu
            INNER JOIN tblChiNhanh AS cd ON cd.MaChiNhanh = lc.ChiNhanhDen
    GROUP BY ct.MaSo, ct.TenChiNhanh, cd.MaSo, cd.TenChiNhanh
    ORDER BY COUNT(*) DESC;
END
GO

CREATE PROCEDURE sp_ThongKe_QuaHan
    @MaChiNhanh INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChiTiet, MaPhieu, MaBanSao, NgayHenTra,
           ISNULL(SoNgayTre, 0) AS SoNgayTre,
           MaThe, ChiNhanhMuon, SoThe, TenDocGia,
           ISNULL(Email, '') AS Email, ISNULL(DienThoai, '') AS DienThoai,
           TieuDe, MaVach
    FROM   vw_SachQuaHan
    WHERE  (@MaChiNhanh IS NULL OR ChiNhanhMuon = @MaChiNhanh)
    ORDER BY SoNgayTre DESC;
END
GO

/* ----------------------------------------------------------------------------
   sp_ThongKe_KiemTraBoDem - DOI SOAT BO DEM GHI SAN VOI DU LIEU GOC

   Bo dem ghi san ton tai vi ly do toc do, va cai gia phai tra la con so co
   the LECH ma khong co dau hieu gi: khong ngoai le, khong dong nao trong nhat
   ky, chi la hai con so khac nhau o hai man hinh.

   Thu tuc nay tra ve MOT DONG CHO MOI CHO LECH. Tra ve rong nghia la khong
   co cho nao lech. No duoc goi o ba noi: cuoi 03_SeedData.sql, trong bo kiem
   thu tu dong, va tren man hinh Thong ke - de mot cho lech se lam script dung
   lai chu khong im lang.
   ---------------------------------------------------------------------------- */
CREATE PROCEDURE sp_ThongKe_KiemTraBoDem
AS
BEGIN
    SET NOCOUNT ON;

    /* (1) tblTaiLieu.SoBanSao phai bang so ban sao CON DUNG DUOC. */
    SELECT  N'tblTaiLieu.SoBanSao' AS BoDem,
            tl.MaTaiLieu           AS Ma,
            tl.TieuDe              AS Ten,
            tl.SoBanSao            AS GiaTriLuu,
            /* MOI NHANH cua UNION ALL deu phai boc ISNULL, khong chi nhanh
               dau. Tinh "nhan null" cua mot cot trong tap ket qua hop la phep
               HOAC tren tat ca cac nhanh: mot nhanh de lot la ca cot thanh
               nullable, va bo sinh ma se sinh ra int? cho GiaTriDung. */
            ISNULL(x.So, 0)            AS GiaTriDung
    FROM    tblTaiLieu AS tl
            OUTER APPLY (
                SELECT COUNT(*) AS So FROM dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaTaiLieu = tl.MaTaiLieu AND v.ConDungDuoc = 1
            ) AS x
    WHERE   tl.SoBanSao <> ISNULL(x.So, 0)

    UNION ALL

    /* (2) Dong chi tiet DANG MUON thi ban sao phai o trang thai "dang cho
           muon" theo so su kien. Lech nghia la hai nguon noi hai chuyen khac
           nhau - dung loai lech ma toan bo thiet ke nay sinh ra de tranh. */
    SELECT  N'ChiTietMuon vs SuKien', ct.MaChiTiet,
            N'Bản sao ' + bs.MaVach + N' (' + tl.TieuDe + N')',
            1, ISNULL(CAST(v.TrangThai AS INT), 0)
    FROM    tblChiTietMuon AS ct
            INNER JOIN tblBanSao  AS bs ON bs.MaBanSao = ct.MaBanSao
            INNER JOIN tblTaiLieu AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
            INNER JOIN dbo.fn_ViTriBanSao() AS v ON v.MaBanSao = ct.MaBanSao
    WHERE   ct.TrangThai = 1 AND v.TrangThai <> 2

    UNION ALL

    /* (3) Phieu da tra het (3) thi khong con dong chi tiet nao dang muon. */
    SELECT  N'PhieuMuon.TrangThai', pm.MaPhieu, N'Phiếu ' + pm.SoPhieu,
            3, 0
    FROM    tblPhieuMuon AS pm
    WHERE   pm.TrangThai = 3
      AND   EXISTS (SELECT 1 FROM tblChiTietMuon AS ct
                    WHERE ct.MaPhieu = pm.MaPhieu AND ct.TrangThai = 1)

    UNION ALL

    /* (4) Lenh luan chuyen da nhan (3) thi ban sao phai dang o chi nhanh dich. */
    SELECT  N'LuanChuyen vs ViTri', lc.MaLuanChuyen,
            N'Bản sao ' + bs.MaVach, lc.ChiNhanhDen,
            ISNULL(v.MaChiNhanhHienTai, 0)
    FROM    tblLuanChuyen AS lc
            INNER JOIN tblBanSao AS bs ON bs.MaBanSao = lc.MaBanSao
            INNER JOIN dbo.fn_ViTriBanSao() AS v ON v.MaBanSao = lc.MaBanSao
    WHERE   lc.TrangThai = 3
      AND   v.MaChiNhanhHienTai <> lc.ChiNhanhDen
      /* Chi xet lenh MOI NHAT cua ban sao: cuon sach di nhieu chang thi cac
         lenh cu duong nhien khong con khop voi vi tri hien tai. */
      AND   lc.MaLuanChuyen = (SELECT MAX(l2.MaLuanChuyen) FROM tblLuanChuyen AS l2
                               WHERE l2.MaBanSao = lc.MaBanSao AND l2.TrangThai = 3)

    ORDER BY BoDem, Ma;
END
GO

/* ============================================================================ */
DECLARE @so INT = (SELECT COUNT(*) FROM sys.procedures WHERE name LIKE 'sp[_]%');
PRINT N'02_StoredProcedures.sql : xong. ' + CAST(@so AS NVARCHAR(10))
      + N' stored procedure.';
GO
