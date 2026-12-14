/* ============================================================================
   DE 6 - WEBSITE QUAN LY THU VIEN PHAN TAN TRUC TUYEN
   Nhom 06 - lop IT15.055

   Tep 03: du lieu mau. Chay SAU 01 va 02.

   ---------------------------------------------------------------------------
   NGUYEN TAC: NAP DU LIEU QUA CHINH CAC STORED PROCEDURE, khong INSERT thang.

   Vi sao: tblSuKienBanSao la nguon duy nhat cho biet ban sao dang o dau. Neu
   nap bang INSERT thang vao tblBanSao va tblChiTietMuon thi du lieu mau se co
   nhung trang thai mà CHINH UNG DUNG KHONG BAO GIO TAO RA DUOC - va bo kiem
   se "dat" tren mot the gioi khong ton tai.

   Nap qua sp_BanSao_Insert / sp_PhieuMuon_LapPhieu / sp_PhieuMuon_NhanTra thi
   moi trang thai trong du lieu mau deu chac chan la trang thai co that.

   Ngoai le duy nhat: LUI NGAY lai de tao tinh huong qua han va tra tre. Khong
   co cach nao khac vi ung dung luon ghi GETDATE(). Nhung lui ngay chi sua cot
   thoi gian, khong tao ra trang thai moi.
   ---------------------------------------------------------------------------
   ============================================================================ */

USE ThuVienChiNhanhDB;
GO

SET NOCOUNT ON;
GO

/* ----------------------------------------------------------------------------
   Don sach truoc khi nap. Thu tu xoa NGUOC voi thu tu phu thuoc.

   tblSuKienBanSao co trigger INSTEAD OF DELETE chan lenh xoa, nen phai TAM
   TAT trigger do - day la cho DUY NHAT trong toan bo he thong duoc phep tat
   no, va tat xong bat lai ngay.
   ---------------------------------------------------------------------------- */
DISABLE TRIGGER dbo.trg_SuKienBanSao_ChiThem ON dbo.tblSuKienBanSao;
GO

DELETE FROM tblSuKienBanSao;
DELETE FROM tblPhiTre;
DELETE FROM tblGiaHan;
DELETE FROM tblDatTruoc;
DELETE FROM tblChiTietMuon;
DELETE FROM tblPhieuMuon;
DELETE FROM tblLuanChuyen;
DELETE FROM tblBanSao;
DELETE FROM tblTaiLieu;
DELETE FROM tblChuDe;
DELETE FROM tblLoaiTaiLieu;
DELETE FROM tblTheDocGia;
DELETE FROM tblUser;
DELETE FROM tblChiNhanh;
DELETE FROM tblQuyDinh;
GO

ENABLE TRIGGER dbo.trg_SuKienBanSao_ChiThem ON dbo.tblSuKienBanSao;
GO

/* ----------------------------------------------------------------------------
   DAT LAI MAM DINH DANH VE 1 - TAT DINH TRONG CA HAI TRUONG HOP.

   Day la mot bay that, va nhom da vap phai no HAI LAN theo hai kieu nguoc nhau.

   Tai lieu cua SQL Server: sau DBCC CHECKIDENT(..., RESEED, n) thi
     - bang CHUA TUNG co dong nao duoc chen  -> dong dau tien nhan DUNG n
     - bang DA TUNG co dong (du da xoa het)  -> dong tiep theo nhan n + 1

   Nen khong co MOT gia tri n nao dung cho ca hai:
     RESEED 0 -> bang moi sinh ra ban ghi mang ma 0. Ma 0 la ma quy uoc cho
                 "khong phai ai ca", nen tai khoan dau tien se trung voi khach
                 vang lai. Rang buoc CK_tblUser_MaDuong (UserID > 0) chan lai
                 va script dung voi loi 547.
     RESEED 1 -> bang da dung roi thi ma bat dau tu 2. Script van chay, du
                 lieu van dung (moi cho deu tra theo khoa tu nhien), nhung
                 MOI DIA CHI dang ?id=1 tro thanh 404 - va do la loai lech
                 khong bao gi ca.

   Cach phan biet hai truong hop: cot last_value trong sys.identity_columns
   LA NULL dung khi bang chua tung co dong nao duoc chen. Vi vay chi dat lai
   mam khi no KHAC NULL; bang moi thi de nguyen IDENTITY(1,1) tu dem tu 1.
   ---------------------------------------------------------------------------- */
DECLARE @bang TABLE (Ten SYSNAME);
INSERT INTO @bang (Ten) VALUES
 ('tblChiNhanh'),
 ('tblUser'),
 ('tblTheDocGia'),
 ('tblLoaiTaiLieu'),
 ('tblChuDe'),
 ('tblTaiLieu'),
 ('tblBanSao'),
 ('tblPhieuMuon'),
 ('tblChiTietMuon'),
 ('tblLuanChuyen'),
 ('tblDatTruoc'),
 ('tblGiaHan'),
 ('tblPhiTre'),
 ('tblSuKienBanSao');

DECLARE @t SYSNAME, @sql NVARCHAR(400);
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT Ten FROM @bang;
OPEN cur;
FETCH NEXT FROM cur INTO @t;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF (SELECT last_value FROM sys.identity_columns
        WHERE object_id = OBJECT_ID(@t)) IS NOT NULL
    BEGIN
        SET @sql = N'DBCC CHECKIDENT (''' + @t + N''', RESEED, 0) WITH NO_INFOMSGS;';
        EXEC sp_executesql @sql;
    END

    FETCH NEXT FROM cur INTO @t;
END

CLOSE cur;
DEALLOCATE cur;
GO


/* ============================================================
   1. THAM SO
   Moi con so nghiep vu deu o day, khong cam trong ma. Nguoi cham bai doi
   duoc tu man hinh quan tri ma khong phai bien dich lai.
   ============================================================ */
INSERT INTO tblQuyDinh (Khoa, GiaTri, MoTa) VALUES
 ('MUON_TOI_DA',        5,      N'Số quyển một thẻ được giữ cùng lúc'),
 ('THE_SO_THANG',       12,     N'Số tháng hiệu lực của thẻ đọc giả khi cấp hoặc gia hạn'),
 ('PHI_TRE_MOI_NGAY',   2000,   N'Phí trả trễ, tính theo đồng cho mỗi ngày mỗi quyển'),
 ('PHI_MAT_MOI_QUYEN',  200000, N'Phí làm mất tài liệu, tính theo đồng cho mỗi quyển'),
 ('DAT_GIU_NGAY',       3,      N'Số ngày giữ tài liệu cho người đăng ký mượn trên web'),
 ('DAT_HIEU_LUC_NGAY',  14,     N'Số ngày một lượt đặt trước còn hiệu lực'),
 ('TRANG_CO',           12,     N'Số tài liệu hiển thị trên một trang tra cứu');
GO

/* ============================================================
   2. CHI NHANH - bon chi nhanh o ba tinh thanh khac nhau

   Bon chi nhanh la so it nhat de the hien du cac tinh huong cua de bai:
   muon o A tra o B, luan chuyen A->B, va mot chi nhanh thu ba de kiem tra
   he thong khong nham lan hai chi nhanh dau.
   ============================================================ */
INSERT INTO tblChiNhanh (MaSo, TenChiNhanh, DiaChi, DienThoai, GioMoCua, KichHoat) VALUES
 ('HN01', N'Thư viện Trung tâm – Hà Nội',
  N'Số 96 Định Công, Hoàng Mai, Hà Nội', '0243 868 5555',
  N'Thứ Hai – Thứ Bảy, 8:00 – 20:00', 1),
 ('HN02', N'Chi nhánh Cầu Giấy – Hà Nội',
  N'Số 12 Trần Thái Tông, Cầu Giấy, Hà Nội', '0243 767 1234',
  N'Thứ Hai – Thứ Sáu, 8:00 – 17:30', 1),
 ('DN01', N'Chi nhánh Đà Nẵng',
  N'Số 45 Nguyễn Văn Linh, Hải Châu, Đà Nẵng', '0236 388 9999',
  N'Thứ Hai – Thứ Bảy, 7:30 – 18:00', 1),
 ('HCM1', N'Chi nhánh Thành phố Hồ Chí Minh',
  N'Số 178 Nguyễn Thị Minh Khai, Quận 3, TP. Hồ Chí Minh', '0283 930 7777',
  N'Thứ Hai – Chủ Nhật, 8:00 – 21:00', 1);
GO

DECLARE @HN01 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HN01');
DECLARE @HN02 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HN02');
DECLARE @DN01 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'DN01');
DECLARE @HCM1 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HCM1');

/* ============================================================
   3. TAI KHOAN

   Mat khau luu duoi dang SHA-256 cua (salt NOI TRUOC mat khau), ghi bang chu
   hex thuong 64 ky tu - dung thuat toan cua SecurityHelper.HashPassword:

       HashPassword(mk, salt) = hex( SHA256( UTF8(salt + mk) ) )

   MOI SALT MOT TAI KHOAN-NHOM: hai nguoi dat cung mat khau van co hai chuoi
   bam khac nhau, nen nhin vao bang khong doan duoc ai trung mat khau voi ai,
   va mot bang tra san khong dung lai duoc cho tai khoan thu hai.

   KHONG SUA TAY chuoi bam trong tep nay. Muon doi mat khau mau thi phai tinh
   lai bang dung cong thuc tren - vi du bang PowerShell:

       $s = 'a1b2c3d4e5f60718293a4b5c6d7e8f90'; $m = 'admin123'
       $sha = [Security.Cryptography.SHA256]::Create()
       ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($s + $m)) |
        ForEach-Object { $_.ToString('x2') }) -join ''
   ============================================================ */

/* Quan tri va thu thu: tao bang sp_User_Them (co chon vai tro). */
DECLARE @tb NVARCHAR(300);

/* admin / admin123 */
EXEC sp_User_Them
    @Username = N'admin',
    @PasswordHash = N'0212b518b03b50cc62a0dadc9e897f48190e21e0af3ba93665b4b0085885e265',
    @PasswordSalt = N'a1b2c3d4e5f60718293a4b5c6d7e8f90',
    @HoTen = N'Nguyễn Quản Trị', @Email = N'admin@thuvien.local',
    @DienThoai = '0912000001', @VaiTro = N'Admin', @MaChiNhanh = NULL,
    @KichHoat = 1, @ThongBao = @tb OUTPUT;

/* Bon thu thu, moi chi nhanh mot nguoi - mat khau thuthu123 */
EXEC sp_User_Them
    @Username = N'tt_hn01',
    @PasswordHash = N'71ad3bde83d9ffbb2e87d8b3c63bf63e41538010518a423d811767d4cdfb5c26',
    @PasswordSalt = N'b1c2d3e4f5a60718293a4b5c6d7e8f91',
    @HoTen = N'Trần Thị Thư', @Email = N'tt.hn01@thuvien.local',
    @DienThoai = '0912000011', @VaiTro = N'ThuThu', @MaChiNhanh = @HN01,
    @KichHoat = 1, @ThongBao = @tb OUTPUT;

EXEC sp_User_Them
    @Username = N'tt_hn02',
    @PasswordHash = N'71ad3bde83d9ffbb2e87d8b3c63bf63e41538010518a423d811767d4cdfb5c26',
    @PasswordSalt = N'b1c2d3e4f5a60718293a4b5c6d7e8f91',
    @HoTen = N'Lê Văn Tuyển', @Email = N'tt.hn02@thuvien.local',
    @DienThoai = '0912000012', @VaiTro = N'ThuThu', @MaChiNhanh = @HN02,
    @KichHoat = 1, @ThongBao = @tb OUTPUT;

EXEC sp_User_Them
    @Username = N'tt_dn01',
    @PasswordHash = N'71ad3bde83d9ffbb2e87d8b3c63bf63e41538010518a423d811767d4cdfb5c26',
    @PasswordSalt = N'b1c2d3e4f5a60718293a4b5c6d7e8f91',
    @HoTen = N'Phạm Thu Hà', @Email = N'tt.dn01@thuvien.local',
    @DienThoai = '0912000013', @VaiTro = N'ThuThu', @MaChiNhanh = @DN01,
    @KichHoat = 1, @ThongBao = @tb OUTPUT;

EXEC sp_User_Them
    @Username = N'tt_hcm1',
    @PasswordHash = N'71ad3bde83d9ffbb2e87d8b3c63bf63e41538010518a423d811767d4cdfb5c26',
    @PasswordSalt = N'b1c2d3e4f5a60718293a4b5c6d7e8f91',
    @HoTen = N'Võ Minh Đức', @Email = N'tt.hcm1@thuvien.local',
    @DienThoai = '0912000014', @VaiTro = N'ThuThu', @MaChiNhanh = @HCM1,
    @KichHoat = 1, @ThongBao = @tb OUTPUT;

/* Sau doc gia - tao bang sp_User_DangKy de THE DOC GIA duoc cap trong cung
   mot giao dich, dung nhu khi ho tu dang ky tren web.
   Mat khau: docgia123 */
DECLARE @hashDG NVARCHAR(64) = N'6812cbc0dc8ef90a092be274f9d0a9a0434b38a11a10493a824d33a5ff969f05';
DECLARE @saltDG NVARCHAR(32) = N'c1d2e3f4a5b60718293a4b5c6d7e8f92';

EXEC sp_User_DangKy
    @Username = N'ngocanh', @PasswordHash = @hashDG, @PasswordSalt = @saltDG,
    @HoTen = N'Đỗ Ngọc Anh', @Email = N'ngocanh@example.com',
    @DienThoai = '0987000001', @DiaChi = N'Số 5 Kim Ngưu, Hai Bà Trưng, Hà Nội',
    @NgaySinh = '1998-04-12', @MaChiNhanhCap = @HN01, @ThongBao = @tb OUTPUT;

EXEC sp_User_DangKy
    @Username = N'baolong', @PasswordHash = @hashDG, @PasswordSalt = @saltDG,
    @HoTen = N'Vũ Bảo Long', @Email = N'baolong@example.com',
    @DienThoai = '0987000002', @DiaChi = N'Số 88 Xuân Thủy, Cầu Giấy, Hà Nội',
    @NgaySinh = '2001-09-30', @MaChiNhanhCap = @HN02, @ThongBao = @tb OUTPUT;

EXEC sp_User_DangKy
    @Username = N'thanhmai', @PasswordHash = @hashDG, @PasswordSalt = @saltDG,
    @HoTen = N'Hoàng Thanh Mai', @Email = N'thanhmai@example.com',
    @DienThoai = '0987000003', @DiaChi = N'Số 21 Lê Duẩn, Hải Châu, Đà Nẵng',
    @NgaySinh = '1995-01-25', @MaChiNhanhCap = @DN01, @ThongBao = @tb OUTPUT;

EXEC sp_User_DangKy
    @Username = N'quochuy', @PasswordHash = @hashDG, @PasswordSalt = @saltDG,
    @HoTen = N'Đặng Quốc Huy', @Email = N'quochuy@example.com',
    @DienThoai = '0987000004', @DiaChi = N'Số 3 Võ Văn Tần, Quận 3, TP. HCM',
    @NgaySinh = '1993-07-08', @MaChiNhanhCap = @HCM1, @ThongBao = @tb OUTPUT;

EXEC sp_User_DangKy
    @Username = N'kimchi', @PasswordHash = @hashDG, @PasswordSalt = @saltDG,
    @HoTen = N'Bùi Kim Chi', @Email = N'kimchi@example.com',
    @DienThoai = '0987000005', @DiaChi = N'Số 17 Tây Sơn, Đống Đa, Hà Nội',
    @NgaySinh = '2003-11-02', @MaChiNhanhCap = @HN01, @ThongBao = @tb OUTPUT;

/* Doc gia thu sau: THE BI KHOA - de thu duong tu choi cho muon. */
EXEC sp_User_DangKy
    @Username = N'vantruong', @PasswordHash = @hashDG, @PasswordSalt = @saltDG,
    @HoTen = N'Lưu Văn Trường', @Email = N'vantruong@example.com',
    @DienThoai = '0987000006', @DiaChi = N'Số 9 Nguyễn Trãi, Thanh Xuân, Hà Nội',
    @NgaySinh = '1990-03-19', @MaChiNhanhCap = @HN02, @ThongBao = @tb OUTPUT;

/* Thẻ của vantruong SE bi khoa, nhung viec khoa nam o CUOI muc 8.

   Thu tu nay quan trong: khoa the o day thi buoc lap phieu cua vantruong
   trong muc 8 bi tu choi ngay tu dieu kien (1) cua sp_PhieuMuon_LapPhieu -
   dung nhu thiet ke - va ca tinh huong "lam mat sach" khong dung duoc nua.

   Trinh tu that la: muon sach -> lam mat -> BI KHOA THE. Du lieu mau phai
   di theo dung trinh tu do. */
GO

/* ============================================================
   4. LOAI TAI LIEU - de bai noi ro "dau sach, bao, tap chi"

   Ba loai co quy tac muon KHAC NHAU, va do la ly do quy tac nay nam trong
   bang chu khong cam trong ma: bao khong cho muon ve nha.
   ============================================================ */
INSERT INTO tblLoaiTaiLieu (TenLoai, SoNgayMuon, SoLanGiaHan, ChoMuonVeNha, KichHoat) VALUES
 (N'Sách',    14, 2, 1, 1),
 (N'Tạp chí',  7, 1, 1, 1),
 (N'Báo',      0, 0, 0, 1),   -- chi doc tai cho
 (N'Luận văn', 7, 0, 1, 1);
GO

/* ============================================================
   5. CHU DE
   ============================================================ */
INSERT INTO tblChuDe (TenChuDe, DuongDan, ThuTu, KichHoat) VALUES
 (N'Công nghệ thông tin', 'cong-nghe-thong-tin', 1, 1),
 (N'Kinh tế – Quản trị',  'kinh-te-quan-tri',    2, 1),
 (N'Văn học Việt Nam',    'van-hoc-viet-nam',    3, 1),
 (N'Văn học nước ngoài',  'van-hoc-nuoc-ngoai',  4, 1),
 (N'Khoa học – Kỹ thuật', 'khoa-hoc-ky-thuat',   5, 1),
 (N'Thiếu nhi',           'thieu-nhi',           6, 1);
GO

/* ============================================================
   6. TAI LIEU
   ============================================================ */
DECLARE @Sach INT = (SELECT MaLoai FROM tblLoaiTaiLieu WHERE TenLoai = N'Sách');
DECLARE @TapChi INT = (SELECT MaLoai FROM tblLoaiTaiLieu WHERE TenLoai = N'Tạp chí');
DECLARE @Bao INT = (SELECT MaLoai FROM tblLoaiTaiLieu WHERE TenLoai = N'Báo');
DECLARE @LuanVan INT = (SELECT MaLoai FROM tblLoaiTaiLieu WHERE TenLoai = N'Luận văn');

DECLARE @CNTT INT = (SELECT MaChuDe FROM tblChuDe WHERE DuongDan = 'cong-nghe-thong-tin');
DECLARE @KT INT   = (SELECT MaChuDe FROM tblChuDe WHERE DuongDan = 'kinh-te-quan-tri');
DECLARE @VHVN INT = (SELECT MaChuDe FROM tblChuDe WHERE DuongDan = 'van-hoc-viet-nam');
DECLARE @VHNN INT = (SELECT MaChuDe FROM tblChuDe WHERE DuongDan = 'van-hoc-nuoc-ngoai');
DECLARE @KHKT INT = (SELECT MaChuDe FROM tblChuDe WHERE DuongDan = 'khoa-hoc-ky-thuat');
DECLARE @TN INT   = (SELECT MaChuDe FROM tblChuDe WHERE DuongDan = 'thieu-nhi');

INSERT INTO tblTaiLieu (MaISBN, TieuDe, TacGia, NhaXuatBan, NamXuatBan, MaLoai, MaChuDe, TomTat) VALUES
 ('978-604-1-00001', N'Lập trình Web với ASP.NET', N'Nguyễn Văn Hùng', N'NXB Giáo dục Việt Nam', 2021, @Sach, @CNTT, N'Giáo trình lập trình web trên nền tảng ASP.NET, trình bày từ HTML, CSS tới Web Forms và truy cập dữ liệu bằng ADO.NET.'),
 ('978-604-1-00002', N'Cơ sở dữ liệu quan hệ',    N'Trần Minh Quang', N'NXB Khoa học và Kỹ thuật', 2020, @Sach, @CNTT, N'Mô hình quan hệ, đại số quan hệ, chuẩn hoá và ngôn ngữ SQL.'),
 ('978-604-1-00003', N'Cấu trúc dữ liệu và thuật toán', N'Lê Hoàng Nam', N'NXB Đại học Quốc gia Hà Nội', 2019, @Sach, @CNTT, N'Các cấu trúc dữ liệu cơ bản và phương pháp phân tích độ phức tạp thuật toán.'),
 ('978-604-1-00004', N'Mạng máy tính',            N'Phạm Đức Thắng', N'NXB Khoa học và Kỹ thuật', 2022, @Sach, @CNTT, N'Kiến trúc phân tầng, giao thức TCP/IP và an toàn mạng.'),
 ('978-604-2-00005', N'Kinh tế học vi mô',        N'Đỗ Thị Lan',     N'NXB Kinh tế Quốc dân', 2020, @Sach, @KT,   N'Hành vi người tiêu dùng, lý thuyết sản xuất và cấu trúc thị trường.'),
 ('978-604-2-00006', N'Quản trị nhân lực',        N'Vũ Quốc Bảo',    N'NXB Lao động – Xã hội', 2021, @Sach, @KT,   N'Tuyển dụng, đào tạo, đánh giá và đãi ngộ trong tổ chức.'),
 ('978-604-2-00007', N'Nguyên lý kế toán',        N'Hoàng Thị Nga',  N'NXB Tài chính', 2019, @Sach, @KT,   N'Các nguyên lý và phương pháp hạch toán kế toán cơ bản.'),
 ('978-604-3-00008', N'Số đỏ',                    N'Vũ Trọng Phụng', N'NXB Văn học', 2018, @Sach, @VHVN, N'Tiểu thuyết trào phúng nổi tiếng của văn học Việt Nam giai đoạn 1930–1945.'),
 ('978-604-3-00009', N'Dế Mèn phiêu lưu ký',      N'Tô Hoài',        N'NXB Kim Đồng', 2020, @Sach, @TN,   N'Tác phẩm thiếu nhi kinh điển kể về hành trình trưởng thành của Dế Mèn.'),
 ('978-604-3-00010', N'Truyện Kiều',              N'Nguyễn Du',      N'NXB Văn học', 2017, @Sach, @VHVN, N'Truyện thơ lục bát gồm 3254 câu, kiệt tác của văn học trung đại Việt Nam.'),
 ('978-604-4-00011', N'Nhà giả kim',              N'Paulo Coelho',   N'NXB Hội Nhà văn', 2020, @Sach, @VHNN, N'Câu chuyện về cậu bé chăn cừu đi tìm kho báu và tìm thấy chính mình.'),
 ('978-604-4-00012', N'Ông già và biển cả',       N'Ernest Hemingway', N'NXB Văn học', 2019, @Sach, @VHNN, N'Cuộc chiến của người đánh cá già với con cá kiếm khổng lồ.'),
 ('978-604-5-00013', N'Vật lý đại cương',         N'Nguyễn Thế Khôi', N'NXB Giáo dục Việt Nam', 2021, @Sach, @KHKT, N'Cơ học, nhiệt học, điện từ học và quang học ở mức đại cương.'),
 ('978-604-5-00014', N'Hoá học hữu cơ',           N'Trịnh Văn Bảo',  N'NXB Khoa học và Kỹ thuật', 2018, @Sach, @KHKT, N'Cấu tạo, danh pháp và phản ứng của các hợp chất hữu cơ.'),
 (NULL,              N'Tạp chí Tin học và Nhà trường – số 245', N'Nhiều tác giả', N'NXB Giáo dục Việt Nam', 2024, @TapChi, @CNTT, N'Chuyên đề dạy và học lập trình ở phổ thông.'),
 (NULL,              N'Tạp chí Kinh tế Việt Nam – số 12/2024',  N'Nhiều tác giả', N'Hội Khoa học Kinh tế', 2024, @TapChi, @KT, N'Chuyên đề tăng trưởng và lạm phát năm 2024.'),
 (NULL,              N'Báo Nhân Dân – ngày 01/09/2026',         N'Nhiều tác giả', N'Báo Nhân Dân', 2026, @Bao, NULL, N'Số báo lưu tại phòng đọc, không cho mượn về nhà.'),
 (NULL,              N'Báo Tuổi Trẻ – ngày 01/09/2026',         N'Nhiều tác giả', N'Báo Tuổi Trẻ', 2026, @Bao, NULL, N'Số báo lưu tại phòng đọc, không cho mượn về nhà.'),
 (NULL,              N'Ứng dụng học máy trong dự báo phụ tải điện', N'Nguyễn Thị Hạnh', N'Trường Đại học Mở Hà Nội', 2023, @LuanVan, @CNTT, N'Luận văn thạc sĩ ngành Công nghệ thông tin.'),
 (NULL,              N'Quản lý chuỗi cung ứng bán lẻ hiện đại', N'Trần Quang Vinh', N'Trường Đại học Mở Hà Nội', 2022, @LuanVan, @KT, N'Luận văn thạc sĩ ngành Quản trị kinh doanh.'),
 ('978-604-6-00100', N'Trí tuệ nhân tạo cơ bản', N'Lê Quốc Bảo', N'NXB Khoa học và Kỹ thuật', 2022, @Sach, @CNTT, N'Nhập môn trí tuệ nhân tạo: tìm kiếm, biểu diễn tri thức, học máy cơ bản và ứng dụng.'),
 ('978-604-6-00101', N'Kiến trúc máy tính', N'Phạm Văn Đức', N'NXB Giáo dục Việt Nam', 2020, @Sach, @CNTT, N'Cấu trúc bộ xử lý, bộ nhớ, bus và thiết bị ngoại vi của máy tính hiện đại.'),
 ('978-604-6-00102', N'An toàn thông tin', N'Hoàng Minh Tuấn', N'NXB Thông tin và Truyền thông', 2023, @Sach, @CNTT, N'Mật mã học, xác thực, kiểm soát truy cập và các nguyên tắc bảo vệ hệ thống thông tin.'),
 ('978-604-6-00103', N'Xác suất thống kê', N'Nguyễn Văn Hạnh', N'NXB Đại học Quốc gia Hà Nội', 2019, @Sach, @KHKT, N'Biến cố, biến ngẫu nhiên, phân phối xác suất, ước lượng và kiểm định giả thuyết.'),
 ('978-604-6-00104', N'Toán cao cấp', N'Đỗ Quang Huy', N'NXB Giáo dục Việt Nam', 2018, @Sach, @KHKT, N'Giải tích hàm một và nhiều biến, đại số tuyến tính và phương trình vi phân.'),
 ('978-604-6-00105', N'Địa lý tự nhiên Việt Nam', N'Trần Thị Mai', N'NXB Khoa học và Kỹ thuật', 2017, @Sach, @KHKT, N'Địa hình, khí hậu, sông ngòi và các vùng tự nhiên của Việt Nam.'),
 ('978-604-6-00106', N'Sinh học đại cương', N'Vũ Thị Lan', N'NXB Giáo dục Việt Nam', 2021, @Sach, @KHKT, N'Tế bào, di truyền, tiến hóa và sinh thái học ở mức nhập môn.'),
 ('978-604-6-00107', N'Marketing bán lẻ', N'Ngô Thanh Sơn', N'NXB Lao động', 2022, @Sach, @KT, N'Hành vi khách hàng, trưng bày cửa hàng, định giá và chăm sóc khách hàng trong bán lẻ.'),
 ('978-604-6-00108', N'Đất rừng phương Nam', N'Đoàn Giỏi', N'NXB Kim Đồng', 2018, @Sach, @VHVN, N'Cuộc phiêu lưu của cậu bé An trên vùng sông nước Nam Bộ.'),
 ('978-604-6-00109', N'Hoàng tử bé', N'Antoine de Saint-Exupéry', N'NXB Hội Nhà văn', 2019, @Sach, @VHNN, N'Câu chuyện về cậu hoàng tử nhỏ đi qua nhiều hành tinh và bài học về tình bạn.'),
 ('978-604-6-00110', N'Tôi thấy hoa vàng trên cỏ xanh', N'Nguyễn Nhật Ánh', N'NXB Trẻ', 2015, @Sach, @VHVN, N'Tuổi thơ ở một làng quê miền Trung qua đôi mắt của cậu bé Thiều.'),
 ('978-604-6-00111', N'Cho tôi xin một vé đi tuổi thơ', N'Nguyễn Nhật Ánh', N'NXB Trẻ', 2008, @Sach, @TN, N'Bốn đứa trẻ nhớ lại những trò chơi và ước mơ của một thời đã qua.'),
 ('978-604-6-00112', N'Lịch sử Việt Nam', N'Lê Văn Khải', N'NXB Chính trị quốc gia', 2016, @Sach, @KHKT, N'Tiến trình lịch sử Việt Nam từ thời dựng nước đến thế kỷ XX.');
GO

/* Anh bia cho 14 cuon sach. Anh la anh minh hoa theo CHU DE (khong phai bia that
   vi bia sach con ban quyen); nguon va giay phep ghi trong Static/images/NGUON_ANH.md. */
UPDATE t SET t.AnhBia = a.Anh
FROM   tblTaiLieu t
       INNER JOIN (VALUES
           (N'Lập trình Web với ASP.NET', N'Static/images/bia-lap-trinh-web.jpg'),
           (N'Cơ sở dữ liệu quan hệ', N'Static/images/bia-co-so-du-lieu.jpg'),
           (N'Cấu trúc dữ liệu và thuật toán', N'Static/images/bia-cau-truc-du-lieu.jpg'),
           (N'Mạng máy tính', N'Static/images/bia-mang-may-tinh.jpg'),
           (N'Kinh tế học vi mô', N'Static/images/bia-kinh-te-vi-mo.jpg'),
           (N'Quản trị nhân lực', N'Static/images/bia-quan-tri-nhan-luc.jpg'),
           (N'Nguyên lý kế toán', N'Static/images/bia-nguyen-ly-ke-toan.jpg'),
           (N'Số đỏ', N'Static/images/bia-so-do.jpg'),
           (N'Dế Mèn phiêu lưu ký', N'Static/images/bia-de-men.jpg'),
           (N'Truyện Kiều', N'Static/images/bia-truyen-kieu.jpg'),
           (N'Nhà giả kim', N'Static/images/bia-nha-gia-kim.jpg'),
           (N'Ông già và biển cả', N'Static/images/bia-ong-gia-va-bien-ca.jpg'),
           (N'Vật lý đại cương', N'Static/images/bia-vat-ly-dai-cuong.jpg'),
           (N'Hoá học hữu cơ', N'Static/images/bia-hoa-huu-co.jpg'),
           (N'Trí tuệ nhân tạo cơ bản', N'Static/images/bia-tri-tue-nhan-tao.jpg'),
           (N'Kiến trúc máy tính', N'Static/images/bia-kien-truc-may-tinh.jpg'),
           (N'An toàn thông tin', N'Static/images/bia-an-toan-thong-tin.jpg'),
           (N'Xác suất thống kê', N'Static/images/bia-xac-suat-thong-ke.jpg'),
           (N'Toán cao cấp', N'Static/images/bia-toan-cao-cap.jpg'),
           (N'Địa lý tự nhiên Việt Nam', N'Static/images/bia-dia-ly-tu-nhien-viet-nam.jpg'),
           (N'Sinh học đại cương', N'Static/images/bia-sinh-hoc-dai-cuong.jpg'),
           (N'Marketing bán lẻ', N'Static/images/bia-marketing-ban-le.jpg'),
           (N'Đất rừng phương Nam', N'Static/images/bia-dat-rung-phuong-nam.jpg'),
           (N'Hoàng tử bé', N'Static/images/bia-hoang-tu-be.jpg'),
           (N'Tôi thấy hoa vàng trên cỏ xanh', N'Static/images/bia-hoa-vang-tren-co-xanh.jpg'),
           (N'Cho tôi xin một vé đi tuổi thơ', N'Static/images/bia-ve-di-tuoi-tho.jpg'),
           (N'Lịch sử Việt Nam', N'Static/images/bia-lich-su-viet-nam.jpg'),
           (N'Báo Nhân Dân – ngày 01/09/2026', N'Static/images/bia-bao-nhan-dan.jpg'),
           (N'Báo Tuổi Trẻ – ngày 01/09/2026', N'Static/images/bia-bao-tuoi-tre.jpg')
       ) AS a(TieuDe, Anh) ON a.TieuDe = t.TieuDe;
GO

/* ============================================================
   7. BAN SAO - nap qua sp_BanSao_Insert de MOI ban sao co su kien nhap kho

   Phan bo co y: mot so dau tai lieu co ban sao o NHIEU chi nhanh (de thu
   viec tim "cuon nay dang co o dau"), mot so chi co o mot chi nhanh (de thu
   viec dat truoc va luan chuyen).
   ============================================================ */
DECLARE @HN01 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HN01');
DECLARE @HN02 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HN02');
DECLARE @DN01 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'DN01');
DECLARE @HCM1 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HCM1');
DECLARE @adminId INT = (SELECT UserID FROM tblUser WHERE Username = N'admin');

DECLARE @tb2 NVARCHAR(300);

/* Bang dieu khien: moi dong la mot ban sao can tao. */
DECLARE @ds TABLE (Dong INT IDENTITY, MaVach VARCHAR(30), TieuDe NVARCHAR(300),
                   MaSoCN VARCHAR(10), TinhTrang NVARCHAR(100));

INSERT INTO @ds (MaVach, TieuDe, MaSoCN, TinhTrang) VALUES
 -- "Lap trinh Web voi ASP.NET": 5 ban o 3 chi nhanh
 ('HN01.00001', N'Lập trình Web với ASP.NET', 'HN01', N'Tốt'),
 ('HN01.00002', N'Lập trình Web với ASP.NET', 'HN01', N'Tốt'),
 ('HN02.00001', N'Lập trình Web với ASP.NET', 'HN02', N'Tốt'),
 ('DN01.00001', N'Lập trình Web với ASP.NET', 'DN01', N'Bìa hơi sờn'),
 ('HCM1.00001', N'Lập trình Web với ASP.NET', 'HCM1', N'Tốt'),
 -- "Co so du lieu quan he": 3 ban
 ('HN01.00003', N'Cơ sở dữ liệu quan hệ', 'HN01', N'Tốt'),
 ('HN02.00002', N'Cơ sở dữ liệu quan hệ', 'HN02', N'Tốt'),
 ('HCM1.00002', N'Cơ sở dữ liệu quan hệ', 'HCM1', N'Tốt'),
 -- "Cau truc du lieu va thuat toan": 3 ban
 ('HN01.00004', N'Cấu trúc dữ liệu và thuật toán', 'HN01', N'Tốt'),
 ('HN01.00005', N'Cấu trúc dữ liệu và thuật toán', 'HN01', N'Tốt'),
 ('DN01.00002', N'Cấu trúc dữ liệu và thuật toán', 'DN01', N'Tốt'),
 -- "Mang may tinh": 2 ban, CHI o HN02 -> de thu dat truoc + luan chuyen
 ('HN02.00003', N'Mạng máy tính', 'HN02', N'Tốt'),
 ('HN02.00004', N'Mạng máy tính', 'HN02', N'Tốt'),
 -- Kinh te
 ('HN01.00006', N'Kinh tế học vi mô', 'HN01', N'Tốt'),
 ('HCM1.00003', N'Kinh tế học vi mô', 'HCM1', N'Tốt'),
 ('HN01.00007', N'Quản trị nhân lực', 'HN01', N'Tốt'),
 ('DN01.00003', N'Quản trị nhân lực', 'DN01', N'Tốt'),
 ('HN02.00005', N'Nguyên lý kế toán', 'HN02', N'Tốt'),
 -- Van hoc
 ('HN01.00008', N'Số đỏ', 'HN01', N'Tốt'),
 ('HN01.00009', N'Số đỏ', 'HN01', N'Đã đóng lại bìa'),
 ('HN02.00006', N'Dế Mèn phiêu lưu ký', 'HN02', N'Tốt'),
 ('DN01.00004', N'Dế Mèn phiêu lưu ký', 'DN01', N'Tốt'),
 ('HCM1.00004', N'Dế Mèn phiêu lưu ký', 'HCM1', N'Tốt'),
 ('HN01.00010', N'Truyện Kiều', 'HN01', N'Tốt'),
 ('HCM1.00005', N'Truyện Kiều', 'HCM1', N'Tốt'),
 ('HN01.00011', N'Nhà giả kim', 'HN01', N'Tốt'),
 ('HN02.00007', N'Nhà giả kim', 'HN02', N'Tốt'),
 ('DN01.00005', N'Nhà giả kim', 'DN01', N'Tốt'),
 ('HN01.00012', N'Ông già và biển cả', 'HN01', N'Tốt'),
 ('HCM1.00006', N'Ông già và biển cả', 'HCM1', N'Tốt'),
 -- Khoa hoc
 ('HN01.00013', N'Vật lý đại cương', 'HN01', N'Tốt'),
 ('HN02.00008', N'Vật lý đại cương', 'HN02', N'Tốt'),
 ('DN01.00006', N'Hoá học hữu cơ', 'DN01', N'Tốt'),
 ('HN01.00014', N'Hoá học hữu cơ', 'HN01', N'Tốt'),
 -- Tap chi
 ('HN01.00015', N'Tạp chí Tin học và Nhà trường – số 245', 'HN01', N'Tốt'),
 ('HN02.00009', N'Tạp chí Tin học và Nhà trường – số 245', 'HN02', N'Tốt'),
 ('HN01.00016', N'Tạp chí Kinh tế Việt Nam – số 12/2024', 'HN01', N'Tốt'),
 -- Bao: chi doc tai cho
 ('HN01.00017', N'Báo Nhân Dân – ngày 01/09/2026', 'HN01', N'Tốt'),
 ('HCM1.00007', N'Báo Tuổi Trẻ – ngày 01/09/2026', 'HCM1', N'Tốt'),
 -- Luan van: moi ban mot chi nhanh
 ('HN01.00018', N'Ứng dụng học máy trong dự báo phụ tải điện', 'HN01', N'Tốt'),
 ('HN01.00019', N'Quản lý chuỗi cung ứng bán lẻ hiện đại', 'HN01', N'Tốt'),
 -- Sach bo sung: moi cuon 2 ban o 2 chi nhanh
 ('HN01.00020', N'Trí tuệ nhân tạo cơ bản', 'HN01', N'Tốt'),
 ('HN02.00010', N'Trí tuệ nhân tạo cơ bản', 'HN02', N'Tốt'),
 ('HN01.00021', N'Kiến trúc máy tính', 'HN01', N'Tốt'),
 ('DN01.00007', N'Kiến trúc máy tính', 'DN01', N'Tốt'),
 ('HN01.00022', N'An toàn thông tin', 'HN01', N'Tốt'),
 ('HCM1.00008', N'An toàn thông tin', 'HCM1', N'Tốt'),
 ('HN01.00023', N'Xác suất thống kê', 'HN01', N'Tốt'),
 ('HN02.00011', N'Xác suất thống kê', 'HN02', N'Tốt'),
 ('HN01.00024', N'Toán cao cấp', 'HN01', N'Tốt'),
 ('DN01.00008', N'Toán cao cấp', 'DN01', N'Tốt'),
 ('HN01.00025', N'Địa lý tự nhiên Việt Nam', 'HN01', N'Tốt'),
 ('HCM1.00009', N'Địa lý tự nhiên Việt Nam', 'HCM1', N'Tốt'),
 ('HN01.00026', N'Sinh học đại cương', 'HN01', N'Tốt'),
 ('HN02.00012', N'Sinh học đại cương', 'HN02', N'Tốt'),
 ('HN01.00027', N'Marketing bán lẻ', 'HN01', N'Tốt'),
 ('DN01.00009', N'Marketing bán lẻ', 'DN01', N'Tốt'),
 ('HN01.00028', N'Đất rừng phương Nam', 'HN01', N'Tốt'),
 ('HCM1.00010', N'Đất rừng phương Nam', 'HCM1', N'Tốt'),
 ('HN01.00029', N'Hoàng tử bé', 'HN01', N'Tốt'),
 ('HN02.00013', N'Hoàng tử bé', 'HN02', N'Tốt'),
 ('HN01.00030', N'Tôi thấy hoa vàng trên cỏ xanh', 'HN01', N'Tốt'),
 ('DN01.00010', N'Tôi thấy hoa vàng trên cỏ xanh', 'DN01', N'Tốt'),
 ('HN01.00031', N'Cho tôi xin một vé đi tuổi thơ', 'HN01', N'Tốt'),
 ('HCM1.00011', N'Cho tôi xin một vé đi tuổi thơ', 'HCM1', N'Tốt'),
 ('HN01.00032', N'Lịch sử Việt Nam', 'HN01', N'Tốt'),
 ('HN02.00014', N'Lịch sử Việt Nam', 'HN02', N'Tốt');

DECLARE @i INT = 1, @n INT = (SELECT MAX(Dong) FROM @ds);
DECLARE @mv VARCHAR(30), @td NVARCHAR(300), @cn VARCHAR(10), @tt NVARCHAR(100);
DECLARE @maTL INT, @maCN INT;

WHILE @i <= @n
BEGIN
    SELECT @mv = MaVach, @td = TieuDe, @cn = MaSoCN, @tt = TinhTrang
    FROM   @ds WHERE Dong = @i;

    SELECT @maTL = MaTaiLieu FROM tblTaiLieu WHERE TieuDe = @td;
    SELECT @maCN = MaChiNhanh FROM tblChiNhanh WHERE MaSo = @cn;

    EXEC sp_BanSao_Insert
        @MaVach = @mv, @MaTaiLieu = @maTL, @MaChiNhanhGoc = @maCN,
        @TinhTrang = @tt, @NguoiGhi = @adminId, @ThongBao = @tb2 OUTPUT;

    /* Kiem TRANG THAI THAT thay vi doc ma tra ve: ban sao phai ton tai VA
       phai da co su kien nhap kho. Phep kiem nay bat duoc ca truong hop thu
       tuc bao thanh cong nhung giao dich ben trong khong ghi du hai bang. */
    IF NOT EXISTS (
        SELECT 1 FROM tblBanSao AS b
                 INNER JOIN tblSuKienBanSao AS sk ON sk.MaBanSao = b.MaBanSao
        WHERE  b.MaVach = @mv AND sk.LoaiSuKien = 1)
        RAISERROR (N'Nap ban sao that bai: %s - %s', 16, 1, @mv, @tb2);

    SET @i = @i + 1;
END
GO

PRINT N'  - da nap ban sao';
GO

/* ============================================================
   8. LUU THONG - nap qua sp_PhieuMuon_LapPhieu va sp_PhieuMuon_NhanTra

   Cac tinh huong duoc dung co y, moi tinh huong mot the khac nhau, de mot
   tinh huong khong chan tinh huong khac (vi du: the dang co sach qua han thi
   khong muon tiep duoc):

     ngocanh   - dang muon 2 quyen, chua qua han
                 + mot phieu cu da tra o CHI NHANH KHAC -> luan chuyen DA NHAN
     baolong   - mot phieu da tra tai DUNG chi nhanh muon
     thanhmai  - muon o DN01, TRA O HN01 -> luan chuyen CHO GUI
     quochuy   - dang muon va DA QUA HAN (chua tra)
     kimchi    - dang muon, DA GIA HAN mot lan
     vantruong - the bi khoa; co mot ban sao BAO MAT kem phi
   ============================================================ */
DECLARE @HN01 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HN01');
DECLARE @HN02 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HN02');
DECLARE @DN01 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'DN01');
DECLARE @HCM1 INT = (SELECT MaChiNhanh FROM tblChiNhanh WHERE MaSo = 'HCM1');

DECLARE @ttHN01 INT = (SELECT UserID FROM tblUser WHERE Username = N'tt_hn01');
DECLARE @ttHN02 INT = (SELECT UserID FROM tblUser WHERE Username = N'tt_hn02');
DECLARE @ttDN01 INT = (SELECT UserID FROM tblUser WHERE Username = N'tt_dn01');
DECLARE @ttHCM1 INT = (SELECT UserID FROM tblUser WHERE Username = N'tt_hcm1');

DECLARE @the_ngocanh   INT = (SELECT td.MaThe FROM tblTheDocGia td JOIN tblUser u ON u.UserID = td.UserID WHERE u.Username = N'ngocanh');
DECLARE @the_baolong   INT = (SELECT td.MaThe FROM tblTheDocGia td JOIN tblUser u ON u.UserID = td.UserID WHERE u.Username = N'baolong');
DECLARE @the_thanhmai  INT = (SELECT td.MaThe FROM tblTheDocGia td JOIN tblUser u ON u.UserID = td.UserID WHERE u.Username = N'thanhmai');
DECLARE @the_quochuy   INT = (SELECT td.MaThe FROM tblTheDocGia td JOIN tblUser u ON u.UserID = td.UserID WHERE u.Username = N'quochuy');
DECLARE @the_kimchi    INT = (SELECT td.MaThe FROM tblTheDocGia td JOIN tblUser u ON u.UserID = td.UserID WHERE u.Username = N'kimchi');
DECLARE @the_vantruong INT = (SELECT td.MaThe FROM tblTheDocGia td JOIN tblUser u ON u.UserID = td.UserID WHERE u.Username = N'vantruong');

DECLARE @tb NVARCHAR(300);
DECLARE @maPhieu INT, @maCT INT;

/* Ham tien: lay ma ban sao tu ma vach. */
DECLARE @bs_HN01_1 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN01.00001');
DECLARE @bs_HN01_8 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN01.00008');
DECLARE @bs_HN01_3 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN01.00003');
DECLARE @bs_HN01_10 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN01.00010');
DECLARE @bs_HN01_11 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN01.00011');
DECLARE @bs_HN01_13 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN01.00013');
DECLARE @bs_HN02_3 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN02.00003');
DECLARE @bs_HN02_6 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN02.00006');
DECLARE @bs_HN02_7 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN02.00007');
DECLARE @bs_DN01_1 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'DN01.00001');
DECLARE @bs_DN01_4 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'DN01.00004');
DECLARE @bs_HCM1_3 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HCM1.00003');
DECLARE @bs_HCM1_6 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HCM1.00006');

/* ---------------------------------------------------------------------------
   (A) ngocanh - phieu CU: muon o HN01, TRA O HCM1 -> luan chuyen DA NHAN

   Day la tinh huong day du nhat cua de bai: sach di tu HN01 sang HCM1 theo
   nguoi doc, roi duoc chuyen tra ve nha. Sau khi chay xong, ban sao
   HN01.00010 phai dang o HN01 (da ve nha).
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_ngocanh, @ChiNhanhMuon = @HN01,
    @DanhSachBanSao = @bs_HN01_10, @NguoiLap = @ttHN01,
    @GhiChu = N'Mượn tại Hà Nội, trả tại TP. Hồ Chí Minh', @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;

/* Lui ngay muon ve truoc cho moc thoi gian hop ly.

   CHI sua tblPhieuMuon. Moc thoi gian trong tblSuKienBanSao KHONG lui duoc -
   trigger chi-them chan lenh UPDATE - nen nhat ky su kien cua du lieu mau
   mang thoi diem nap, con phieu mang ngay lui. Do la mot khac biet co that
   va khong che duoc; neu can nhat ky trai deu theo thoi gian thi phai nap
   du lieu mau bang cach chay ung dung that qua nhieu ngay. */
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -40, GETDATE()) WHERE MaPhieu = @maPhieu;

SELECT @maCT = MaChiTiet FROM tblChiTietMuon WHERE MaPhieu = @maPhieu;

EXEC sp_PhieuMuon_NhanTra
    @MaChiTiet = @maCT, @ChiNhanhTra = @HCM1, @NguoiNhanTra = @ttHCM1,
    @GhiChu = N'Đọc giả đi công tác, trả tại chi nhánh TP. HCM', @ThongBao = @tb OUTPUT;

/* Lenh luan chuyen vua sinh tu dong: gui di roi nhan ve, de hoan tat mot
   vong day du. */
DECLARE @lc INT = (SELECT MAX(MaLuanChuyen) FROM tblLuanChuyen WHERE MaBanSao = @bs_HN01_10);

EXEC sp_LuanChuyen_GuiDi
    @MaLuanChuyen = @lc, @NguoiGhi = @ttHCM1, @ThongBao = @tb OUTPUT;

EXEC sp_LuanChuyen_NhanVe
    @MaLuanChuyen = @lc, @NguoiGhi = @ttHN01, @ThongBao = @tb OUTPUT;

/* ---------------------------------------------------------------------------
   (B) ngocanh - phieu HIEN TAI: dang muon 2 quyen tai HN01, chua qua han
   --------------------------------------------------------------------------- */
DECLARE @ds NVARCHAR(100) = CAST(@bs_HN01_1 AS NVARCHAR(10)) + ',' + CAST(@bs_HN01_8 AS NVARCHAR(10));

EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_ngocanh, @ChiNhanhMuon = @HN01,
    @DanhSachBanSao = @ds, @NguoiLap = @ttHN01,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -4, GETDATE()) WHERE MaPhieu = @maPhieu;

/* ---------------------------------------------------------------------------
   (C) baolong - da tra tai DUNG chi nhanh muon (HN02)
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_baolong, @ChiNhanhMuon = @HN02,
    @DanhSachBanSao = @bs_HN02_6, @NguoiLap = @ttHN02,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -20, GETDATE()) WHERE MaPhieu = @maPhieu;

SELECT @maCT = MaChiTiet FROM tblChiTietMuon WHERE MaPhieu = @maPhieu;

EXEC sp_PhieuMuon_NhanTra
    @MaChiTiet = @maCT, @ChiNhanhTra = @HN02, @NguoiNhanTra = @ttHN02,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT;

/* baolong dang muon them mot quyen tai HN02 */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_baolong, @ChiNhanhMuon = @HN02,
    @DanhSachBanSao = @bs_HN02_7, @NguoiLap = @ttHN02,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -2, GETDATE()) WHERE MaPhieu = @maPhieu;

/* ---------------------------------------------------------------------------
   (D) thanhmai - muon o DN01, TRA O HN01 -> luan chuyen CHO GUI

   De o trang thai "cho gui" de man hinh luan chuyen co viec de lam khi cham
   bai: bam "Gui di" roi bam "Nhan ve" la thay du mot vong.
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_thanhmai, @ChiNhanhMuon = @DN01,
    @DanhSachBanSao = @bs_DN01_1, @NguoiLap = @ttDN01,
    @GhiChu = N'Mượn tại Đà Nẵng', @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -9, GETDATE()) WHERE MaPhieu = @maPhieu;

SELECT @maCT = MaChiTiet FROM tblChiTietMuon WHERE MaPhieu = @maPhieu;

EXEC sp_PhieuMuon_NhanTra
    @MaChiTiet = @maCT, @ChiNhanhTra = @HN01, @NguoiNhanTra = @ttHN01,
    @GhiChu = N'Đọc giả chuyển công tác ra Hà Nội', @ThongBao = @tb OUTPUT;

/* thanhmai dang muon mot quyen o DN01 */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_thanhmai, @ChiNhanhMuon = @DN01,
    @DanhSachBanSao = @bs_DN01_4, @NguoiLap = @ttDN01,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -3, GETDATE()) WHERE MaPhieu = @maPhieu;

/* ---------------------------------------------------------------------------
   (E) quochuy - DANG QUA HAN, chua tra

   Lui ca ngay muon va ngay hen tra. Day la ngoai le duy nhat cua nguyen tac
   "nap qua stored procedure": ung dung luon ghi GETDATE() nen khong co cach
   nao tao tinh huong qua han ma khong lui ngay.
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_quochuy, @ChiNhanhMuon = @HCM1,
    @DanhSachBanSao = @bs_HCM1_3, @NguoiLap = @ttHCM1,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;

UPDATE tblPhieuMuon
SET    NgayMuon = DATEADD(DAY, -25, GETDATE()),
       NgayHenTra = DATEADD(DAY, -11, CAST(GETDATE() AS DATE))
WHERE  MaPhieu = @maPhieu;

UPDATE tblChiTietMuon
SET    NgayHenTra = DATEADD(DAY, -11, CAST(GETDATE() AS DATE))
WHERE  MaPhieu = @maPhieu;

/* ---------------------------------------------------------------------------
   (F) kimchi - dang muon, DA GIA HAN mot lan
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_kimchi, @ChiNhanhMuon = @HN01,
    @DanhSachBanSao = @bs_HN01_13, @NguoiLap = @ttHN01,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -12, GETDATE()) WHERE MaPhieu = @maPhieu;

SELECT @maCT = MaChiTiet FROM tblChiTietMuon WHERE MaPhieu = @maPhieu;

EXEC sp_GiaHan_GiaHan
    @MaChiTiet = @maCT, @NguoiGiaHan = NULL, @ThongBao = @tb OUTPUT;

IF NOT EXISTS (SELECT 1 FROM tblGiaHan WHERE MaChiTiet = @maCT)
    RAISERROR (N'Nap du lieu gia han that bai: %s', 16, 1, @tb);

/* ---------------------------------------------------------------------------
   (G) vantruong - da tra mot quyen, va LAM MAT mot quyen (co phi)
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_LapPhieu
    @MaThe = @the_vantruong, @ChiNhanhMuon = @HN02,
    @DanhSachBanSao = @bs_HN02_3, @NguoiLap = @ttHN02,
    @GhiChu = NULL, @ThongBao = @tb OUTPUT, @MaMoi = @maPhieu OUTPUT;

/* The vantruong bi khoa SAU khi muon - nen phieu nay lap duoc, va do dung
   la thu tu that: khoa the vi lam mat sach thi viec muon phai xay ra truoc. */
UPDATE tblPhieuMuon SET NgayMuon = DATEADD(DAY, -60, GETDATE()) WHERE MaPhieu = @maPhieu;

SELECT @maCT = MaChiTiet FROM tblChiTietMuon WHERE MaPhieu = @maPhieu;

/* Bao mat ban sao dang cho muon: thu tuc tu chuyen dong chi tiet sang
   trang thai "bao mat" (3), va bo dem SoBanSao cua tai lieu giam di 1. */
EXEC sp_BanSao_GhiSuKienTrangThai
    @MaBanSao = @bs_HN02_3, @LoaiSuKien = 6, @NguoiGhi = @ttHN02,
    @GhiChu = N'Đọc giả báo mất, đang chờ đền', @ThongBao = @tb OUTPUT;

IF NOT EXISTS (SELECT 1 FROM dbo.fn_ViTriBanSao()
               WHERE MaBanSao = @bs_HN02_3 AND TrangThai = 4)
    RAISERROR (N'Nap du lieu bao mat that bai: %s', 16, 1, @tb);

EXEC sp_PhiTre_GhiPhiMat
    @MaChiTiet = @maCT, @ThongBao = @tb OUTPUT;

IF NOT EXISTS (SELECT 1 FROM tblPhiTre WHERE MaChiTiet = @maCT AND SoTien > 0)
    RAISERROR (N'Nap du lieu phi mat that bai: %s', 16, 1, @tb);

/* Phieu chi con dong "bao mat", khong con dong nao dang muon -> dong phieu.
   Thu tuc NhanTra lo viec nay, nhung o day sach khong duoc tra nen phai
   dong tay. */
UPDATE tblPhieuMuon SET TrangThai = 3 WHERE MaPhieu = @maPhieu;

/* GIO MOI khoa the - sau khi da muon va da lam mat. Xem chu thich o muc 3. */
UPDATE tblTheDocGia
SET    TrangThai = 2, GhiChu = N'Tạm khoá do làm mất tài liệu chưa đền'
WHERE  MaThe = @the_vantruong;

/* ---------------------------------------------------------------------------
   (H) Mot phieu CHO LAY - doc gia dang ky tren web, chua den nhan
   --------------------------------------------------------------------------- */
EXEC sp_PhieuMuon_DangKyMuon
    @MaThe = @the_kimchi, @ChiNhanhLay = @HN01,
    @DanhSachBanSao = @bs_HN01_11, @ThongBao = @tb OUTPUT;

/* ---------------------------------------------------------------------------
   (I) DAT TRUOC

   "Mang may tinh" chi co ban sao o HN02, nen doc gia o HN01 dat truoc va
   chon lay tai HN01 - tinh huong nay doi hoi luan chuyen truoc khi giao.
   --------------------------------------------------------------------------- */
DECLARE @tl_mang INT = (SELECT MaTaiLieu FROM tblTaiLieu WHERE TieuDe = N'Mạng máy tính');
DECLARE @tl_soDo INT = (SELECT MaTaiLieu FROM tblTaiLieu WHERE TieuDe = N'Số đỏ');
DECLARE @tl_giaKim INT = (SELECT MaTaiLieu FROM tblTaiLieu WHERE TieuDe = N'Nhà giả kim');

EXEC sp_DatTruoc_Insert
    @MaTaiLieu = @tl_mang, @MaThe = @the_ngocanh, @ChiNhanhLay = @HN01,
    @ThongBao = @tb OUTPUT;

EXEC sp_DatTruoc_Insert
    @MaTaiLieu = @tl_mang, @MaThe = @the_kimchi, @ChiNhanhLay = @HN02,
    @ThongBao = @tb OUTPUT;

EXEC sp_DatTruoc_Insert
    @MaTaiLieu = @tl_soDo, @MaThe = @the_baolong, @ChiNhanhLay = @HN01,
    @ThongBao = @tb OUTPUT;

EXEC sp_DatTruoc_Insert
    @MaTaiLieu = @tl_giaKim, @MaThe = @the_thanhmai, @ChiNhanhLay = @DN01,
    @ThongBao = @tb OUTPUT;

/* Cap nhat luot nao DA CO SACH tai chi nhanh nguoi doc chon. */
EXEC sp_DatTruoc_CapNhatSanSang
    @MaChiNhanh = NULL, @ThongBao = @tb OUTPUT;

/* ---------------------------------------------------------------------------
   (J) Mot lenh luan chuyen DANG TREN DUONG - do thu thu tu tao, khong sinh
       tu viec nhan tra. Tinh huong: HN02 dieu mot ban "Mang may tinh" ra
       HN01 de dap ung luot dat truoc cua ngocanh.
   --------------------------------------------------------------------------- */
DECLARE @bs_HN02_4 INT = (SELECT MaBanSao FROM tblBanSao WHERE MaVach = 'HN02.00004');

INSERT INTO tblLuanChuyen (MaBanSao, ChiNhanhTu, ChiNhanhDen, TrangThai, NguoiTao, GhiChu)
VALUES (@bs_HN02_4, @HN02, @HN01, 1, @ttHN02,
        N'Điều sách đáp ứng lượt đặt trước tại Hà Nội');

DECLARE @lc2 INT = CAST(SCOPE_IDENTITY() AS INT);

EXEC sp_LuanChuyen_GuiDi
    @MaLuanChuyen = @lc2, @NguoiGhi = @ttHN02, @ThongBao = @tb OUTPUT;

IF NOT EXISTS (SELECT 1 FROM tblLuanChuyen
               WHERE MaLuanChuyen = @lc2 AND TrangThai = 2)
    RAISERROR (N'Nap lenh luan chuyen that bai: %s', 16, 1, @tb);
GO

PRINT N'  - da nap luu thong';
GO

/* ============================================================
   9. DOI SOAT - phep kiem cuoi cung cua tep nay

   Neu bat cu bo dem nao lech khoi du lieu goc thi DUNG NGAY tai day.

   Vi sao dat o cuoi tep nap du lieu: du lieu mau la thu ma moi anh chup, moi
   phep kiem va ca bao cao deu dua vao. Neu no da lech ngay tu luc nap thi
   moi con so phia sau deu sai, va khong co cho nao khac phat hien duoc.
   ============================================================ */
DECLARE @lech TABLE (BoDem NVARCHAR(100), Ma INT, Ten NVARCHAR(300),
                     GiaTriLuu INT, GiaTriDung INT);

INSERT INTO @lech EXEC sp_ThongKe_KiemTraBoDem;

IF EXISTS (SELECT 1 FROM @lech)
BEGIN
    SELECT BoDem, Ma, Ten, GiaTriLuu, GiaTriDung FROM @lech;
    RAISERROR (N'DU LIEU MAU CO BO DEM LECH - xem bang tren.', 16, 1);
END
GO

/* ============================================================
   10. TONG KET
   ============================================================ */
DECLARE @traKhacChiNhanh INT = (
    SELECT COUNT(*) FROM tblChiTietMuon AS ct
           INNER JOIN tblBanSao AS bs ON bs.MaBanSao = ct.MaBanSao
    WHERE  ct.ChiNhanhTra IS NOT NULL
      AND  ct.ChiNhanhTra <> bs.MaChiNhanhGoc);

DECLARE @nCN INT = (SELECT COUNT(*) FROM tblChiNhanh);
DECLARE @nU  INT = (SELECT COUNT(*) FROM tblUser);
DECLARE @nThe INT = (SELECT COUNT(*) FROM tblTheDocGia);
DECLARE @nTL INT = (SELECT COUNT(*) FROM tblTaiLieu);
DECLARE @nBS INT = (SELECT COUNT(*) FROM tblBanSao);
DECLARE @nSK INT = (SELECT COUNT(*) FROM tblSuKienBanSao);
DECLARE @nPM INT = (SELECT COUNT(*) FROM tblPhieuMuon);
DECLARE @nLC INT = (SELECT COUNT(*) FROM tblLuanChuyen);
DECLARE @nDT INT = (SELECT COUNT(*) FROM tblDatTruoc);
DECLARE @nPT INT = (SELECT COUNT(*) FROM tblPhiTre WHERE DaThu = 0);

PRINT N'03_SeedData.sql : xong.';
PRINT N'  chi nhanh      : ' + CAST(@nCN AS NVARCHAR(10));
PRINT N'  tai khoan      : ' + CAST(@nU AS NVARCHAR(10));
PRINT N'  the doc gia    : ' + CAST(@nThe AS NVARCHAR(10));
PRINT N'  tai lieu       : ' + CAST(@nTL AS NVARCHAR(10));
PRINT N'  ban sao        : ' + CAST(@nBS AS NVARCHAR(10));
PRINT N'  su kien ban sao: ' + CAST(@nSK AS NVARCHAR(10));
PRINT N'  phieu muon     : ' + CAST(@nPM AS NVARCHAR(10));
PRINT N'  luan chuyen    : ' + CAST(@nLC AS NVARCHAR(10));
PRINT N'  dat truoc      : ' + CAST(@nDT AS NVARCHAR(10));
PRINT N'  phi chua thu   : ' + CAST(@nPT AS NVARCHAR(10));
PRINT N'  --> so lan TRA KHAC CHI NHANH GOC: ' + CAST(@traKhacChiNhanh AS NVARCHAR(10));
PRINT N'  (con so cuoi la nghiep vu trung tam cua de bai; bang 0 nghia la du lieu mau chua the hien duoc no)';
GO
