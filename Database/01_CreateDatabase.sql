/* ============================================================================
   DE 6 - WEBSITE QUAN LY THU VIEN PHAN TAN TRUC TUYEN
   Nhom 06 - lop IT15.055 - Mon IT15 Lap trinh Web
   Truong Dai hoc Mo Ha Noi

   Tep 01: tao CSDL, bang, khoa, chi muc, khung nhin, ham, trigger.
   Chay tep nay TRUOC 02_StoredProcedures.sql va 03_SeedData.sql.

   ---------------------------------------------------------------------------
   QUYET DINH THIET KE TRUNG TAM CUA DE TAI

   De bai: "Nguoi doc co the muon va tra tai lieu o cac chi nhanh khac nhau
   cua thu vien."

   Cau do keo theo mot he qua khong nho: mot ban sao (cuon sach vat ly) co
   CHI NHANH GOC, nhung vi tri THAT cua no thay doi theo tung su kien - cho
   muon, nhan tra o chi nhanh khac, gui luan chuyen ve nha, bao mat, thanh ly.

   Cach lam tu nhien nhat la de tren tblBanSao hai cot sua duoc:
   TrangThai va MaChiNhanhHienTai, roi moi man hinh tu cap nhat chung. Cach
   do SAI, va sai mot cach khong ai thay:

     - Man hinh "cho muon" doi TrangThai nhung quen doi vi tri.
     - Man hinh "nhan tra" doi vi tri nhung quen doi TrangThai.
     - Man hinh "luan chuyen" doi ca hai, nhung neu don hang bi huy giua
       duong thi khong ai hoan lai.
     - Sau vai thang, danh muc bao "sach nay dang co o chi nhanh A" trong khi
       no nam vat ly o chi nhanh B. Khong co ngoai le nao, khong co dong nao
       trong nhat ky, trang van tra ve ma 200.

   O day di duong khac: MOI BIEN DONG VAT LY CUA MOT BAN SAO LA MOT DONG
   TRONG SO SU KIEN CHI-THEM (tblSuKienBanSao). "Ban sao nay dang o dau va
   dang o trang thai gi" duoc SUY RA tu su kien moi nhat, bang dung mot ham:
   fn_ViTriBanSao. Khong co ban thu hai cua quy tac de ma lech.

   Cai gia phai tra la toc do: suy ra tu so su kien thi moi lan tra cuu phai
   doc them. Vi vay co them BON BO DEM GHI SAN va thu tuc sp_ThongKe_KiemTraBoDem doi
   soat chung voi du lieu goc - xem muc cuoi tep nay.
   ---------------------------------------------------------------------------

   Bang su kien la CHI-THEM: khong UPDATE, khong DELETE. Trigger
   trg_SuKienBanSao_ChiThem chan hai lenh do o muc CSDL, vi mot ban ghi su
   kien bi sua la mot lich su khong con dung, va do la thu khong sua lai duoc.
   ============================================================================ */

USE master;
GO

IF DB_ID('ThuVienChiNhanhDB') IS NOT NULL
BEGIN
    ALTER DATABASE ThuVienChiNhanhDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ThuVienChiNhanhDB;
END
GO

CREATE DATABASE ThuVienChiNhanhDB;
GO

USE ThuVienChiNhanhDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================================================
   1. tblChiNhanh - cac chi nhanh thu vien
   ============================================================ */
CREATE TABLE tblChiNhanh (
    MaChiNhanh   INT IDENTITY(1,1) NOT NULL,
    MaSo         VARCHAR(10)   NOT NULL,
    TenChiNhanh  NVARCHAR(150) NOT NULL,
    DiaChi       NVARCHAR(300) NOT NULL,
    DienThoai    VARCHAR(20)   NULL,
    GioMoCua     NVARCHAR(100) NULL,
    KichHoat     BIT           NOT NULL CONSTRAINT DF_tblChiNhanh_KH DEFAULT 1,
    NgayTao      DATETIME      NOT NULL CONSTRAINT DF_tblChiNhanh_Ngay DEFAULT GETDATE(),

    CONSTRAINT PK_tblChiNhanh     PRIMARY KEY (MaChiNhanh),
    CONSTRAINT UQ_tblChiNhanh_Ma  UNIQUE (MaSo),

    /* Ma so chi nhanh in tren the doc gia va tren nhan ban sao nen chi cho
       chu in hoa va so. COLLATE ..._BIN2 la bat buoc: doi chieu mac dinh cua
       SQL Server KHONG phan biet hoa thuong, nen '[^A-Z0-9]' mot minh van cho
       chu thuong di qua. */
    CONSTRAINT CK_tblChiNhanh_MaSo
        CHECK (MaSo COLLATE Latin1_General_BIN2 NOT LIKE '%[^A-Z0-9]%'
               AND LEN(MaSo) BETWEEN 2 AND 10)
);
GO

/* ============================================================
   2. tblUser - tai khoan
   Ba vai tro: Admin (toan he thong) / ThuThu (mot chi nhanh) / DocGia
   ============================================================ */
CREATE TABLE tblUser (
    UserID       INT IDENTITY(1,1) NOT NULL,
    Username     NVARCHAR(50)  NOT NULL,
    PasswordHash NVARCHAR(64)  NOT NULL,
    PasswordSalt NVARCHAR(32)  NOT NULL,
    HoTen        NVARCHAR(100) NOT NULL,
    Email        NVARCHAR(100) NULL,
    DienThoai    VARCHAR(20)   NULL,
    DiaChi       NVARCHAR(300) NULL,
    NgaySinh     DATE          NULL,
    VaiTro       NVARCHAR(20)  NOT NULL,

    /* Thu thu THUOC mot chi nhanh - do la co so de gioi han pham vi lam viec
       cua ho (muc 4 cua ham fn_ThuThuCuaChiNhanh). Admin va doc gia de rong. */
    MaChiNhanh   INT           NULL,

    KichHoat     BIT           NOT NULL CONSTRAINT DF_tblUser_KH   DEFAULT 1,
    NgayTao      DATETIME      NOT NULL CONSTRAINT DF_tblUser_Ngay DEFAULT GETDATE(),

    CONSTRAINT PK_tblUser        PRIMARY KEY (UserID),
    CONSTRAINT UQ_tblUser_Ten    UNIQUE (Username),

    CONSTRAINT FK_tblUser_ChiNhanh
        FOREIGN KEY (MaChiNhanh) REFERENCES tblChiNhanh(MaChiNhanh),

    CONSTRAINT CK_tblUser_VaiTro
        CHECK (VaiTro IN (N'Admin', N'ThuThu', N'DocGia')),

    /* Thu thu BAT BUOC co chi nhanh. Mot thu thu khong thuoc chi nhanh nao la
       trang thai hong: moi man hinh nghiep vu deu gia dinh ho co noi lam viec,
       va se hien danh sach rong ma khong bao loi gi. */
    CONSTRAINT CK_tblUser_ThuThuCoChiNhanh
        CHECK (VaiTro <> N'ThuThu' OR MaChiNhanh IS NOT NULL),

    CONSTRAINT CK_tblUser_MaDuong CHECK (UserID > 0)
);
GO

CREATE INDEX IX_tblUser_ChiNhanh ON tblUser(MaChiNhanh, VaiTro);
GO

/* ============================================================
   3. tblTheDocGia - the doc gia
   Mot nguoi mot the. The co han su dung va co chi nhanh cap.
   ============================================================ */
CREATE TABLE tblTheDocGia (
    MaThe        INT IDENTITY(1,1) NOT NULL,
    SoThe        VARCHAR(20)   NOT NULL,
    UserID       INT           NOT NULL,
    MaChiNhanhCap INT          NOT NULL,
    NgayCap      DATE          NOT NULL CONSTRAINT DF_tblThe_NgayCap DEFAULT CAST(GETDATE() AS DATE),
    NgayHetHan   DATE          NOT NULL,
    TrangThai    TINYINT       NOT NULL CONSTRAINT DF_tblThe_TT DEFAULT 1,
    GhiChu       NVARCHAR(300) NULL,

    CONSTRAINT PK_tblTheDocGia    PRIMARY KEY (MaThe),
    CONSTRAINT UQ_tblThe_SoThe    UNIQUE (SoThe),

    /* Mot nguoi MOT the. Neu chi dat khoa ngoai thi mot doc gia co the co hai
       the, va moi cho trong ma dang viet "the cua nguoi nay" phai tu chon lay
       the nao - moi cho chon mot kieu. */
    CONSTRAINT UQ_tblThe_User     UNIQUE (UserID),

    CONSTRAINT FK_tblThe_User
        FOREIGN KEY (UserID) REFERENCES tblUser(UserID) ON DELETE CASCADE,
    CONSTRAINT FK_tblThe_ChiNhanh
        FOREIGN KEY (MaChiNhanhCap) REFERENCES tblChiNhanh(MaChiNhanh),

    /* 1 dang dung - 2 tam khoa - 3 het han (do thu thu danh dau) */
    CONSTRAINT CK_tblThe_TrangThai CHECK (TrangThai IN (1, 2, 3)),
    CONSTRAINT CK_tblThe_Han       CHECK (NgayHetHan > NgayCap)
);
GO

CREATE INDEX IX_tblThe_ChiNhanh ON tblTheDocGia(MaChiNhanhCap, TrangThai);
GO

/* ============================================================
   4. tblLoaiTaiLieu - loai tai lieu, kem QUY TAC MUON RIENG
   De bai noi ro "dau sach, bao, tap chi" - ba loai nay muon khac nhau:
   bao va tap chi thuong chi doc tai cho hoac muon rat ngan.
   ============================================================ */
CREATE TABLE tblLoaiTaiLieu (
    MaLoai       INT IDENTITY(1,1) NOT NULL,
    TenLoai      NVARCHAR(100) NOT NULL,
    SoNgayMuon   INT           NOT NULL,
    SoLanGiaHan  INT           NOT NULL CONSTRAINT DF_tblLoai_GiaHan DEFAULT 1,
    ChoMuonVeNha BIT           NOT NULL CONSTRAINT DF_tblLoai_VeNha  DEFAULT 1,
    KichHoat     BIT           NOT NULL CONSTRAINT DF_tblLoai_KH     DEFAULT 1,

    CONSTRAINT PK_tblLoaiTaiLieu  PRIMARY KEY (MaLoai),
    CONSTRAINT UQ_tblLoai_Ten     UNIQUE (TenLoai),
    CONSTRAINT CK_tblLoai_SoNgay  CHECK (SoNgayMuon BETWEEN 0 AND 180),
    CONSTRAINT CK_tblLoai_GiaHan  CHECK (SoLanGiaHan BETWEEN 0 AND 5),

    /* Loai khong cho muon ve nha thi so ngay muon phai la 0 - hai cot nay
       khong duoc noi hai chuyen khac nhau. */
    CONSTRAINT CK_tblLoai_HopLe
        CHECK ((ChoMuonVeNha = 1 AND SoNgayMuon > 0)
            OR (ChoMuonVeNha = 0 AND SoNgayMuon = 0))
);
GO

/* ============================================================
   5. tblChuDe - chu de / linh vuc
   ============================================================ */
CREATE TABLE tblChuDe (
    MaChuDe   INT IDENTITY(1,1) NOT NULL,
    TenChuDe  NVARCHAR(150) NOT NULL,
    DuongDan  VARCHAR(80)   NOT NULL,
    ThuTu     INT           NOT NULL CONSTRAINT DF_tblChuDe_ThuTu DEFAULT 0,
    KichHoat  BIT           NOT NULL CONSTRAINT DF_tblChuDe_KH    DEFAULT 1,

    CONSTRAINT PK_tblChuDe      PRIMARY KEY (MaChuDe),
    CONSTRAINT UQ_tblChuDe_Ten  UNIQUE (TenChuDe),
    CONSTRAINT UQ_tblChuDe_Duong UNIQUE (DuongDan),

    CONSTRAINT CK_tblChuDe_Duong
        CHECK (DuongDan COLLATE Latin1_General_BIN2 NOT LIKE '%[^a-z0-9-]%'
               AND LEN(DuongDan) >= 2)
);
GO

/* ============================================================
   6. tblTaiLieu - BAN GHI THU MUC (mot dau tai lieu)
   Day la "dau sach", khong phai cuon sach vat ly.
   ============================================================ */
CREATE TABLE tblTaiLieu (
    MaTaiLieu    INT IDENTITY(1,1) NOT NULL,
    MaISBN       VARCHAR(20)   NULL,
    TieuDe       NVARCHAR(300) NOT NULL,
    TacGia       NVARCHAR(200) NULL,
    NhaXuatBan   NVARCHAR(150) NULL,
    NamXuatBan   INT           NULL,
    MaLoai       INT           NOT NULL,
    MaChuDe      INT           NULL,
    TomTat       NVARCHAR(1000) NULL,
    AnhBia       NVARCHAR(200) NULL,
    KichHoat     BIT           NOT NULL CONSTRAINT DF_tblTaiLieu_KH   DEFAULT 1,
    NgayTao      DATETIME      NOT NULL CONSTRAINT DF_tblTaiLieu_Ngay DEFAULT GETDATE(),

    /* BO DEM GHI SAN so ban sao con dung duoc (chua thanh ly, chua bao mat).
       Co de trang tra cuu khong phai dem lai tren moi dong ket qua. Trigger
       giu cho khop; sp_ThongKe_KiemTraBoDem doi soat. */
    SoBanSao     INT           NOT NULL CONSTRAINT DF_tblTaiLieu_SoBS DEFAULT 0,

    CONSTRAINT PK_tblTaiLieu     PRIMARY KEY (MaTaiLieu),
    CONSTRAINT FK_tblTaiLieu_Loai
        FOREIGN KEY (MaLoai)  REFERENCES tblLoaiTaiLieu(MaLoai),
    CONSTRAINT FK_tblTaiLieu_ChuDe
        FOREIGN KEY (MaChuDe) REFERENCES tblChuDe(MaChuDe),

    CONSTRAINT CK_tblTaiLieu_Nam
        CHECK (NamXuatBan IS NULL OR NamXuatBan BETWEEN 1400 AND 2200)
);
GO

CREATE INDEX IX_tblTaiLieu_Loai   ON tblTaiLieu(MaLoai, KichHoat);
CREATE INDEX IX_tblTaiLieu_ChuDe  ON tblTaiLieu(MaChuDe, KichHoat);
CREATE INDEX IX_tblTaiLieu_TieuDe ON tblTaiLieu(TieuDe);
GO

/* ============================================================
   7. tblBanSao - BAN SAO VAT LY (mot cuon cu the)
   KHONG co cot TrangThai, KHONG co cot MaChiNhanhHienTai.
   Hai thu do duoc suy ra tu tblSuKienBanSao qua fn_ViTriBanSao.
   ============================================================ */
CREATE TABLE tblBanSao (
    MaBanSao       INT IDENTITY(1,1) NOT NULL,
    MaVach         VARCHAR(30)   NOT NULL,
    MaTaiLieu      INT           NOT NULL,

    /* CHI NHANH GOC - noi cuon nay "thuoc ve". Cot nay KHONG doi khi cuon
       sach di luan chuyen; no la dia chi nha, khong phai vi tri hien tai. */
    MaChiNhanhGoc  INT           NOT NULL,

    NgayNhap       DATE          NOT NULL CONSTRAINT DF_tblBanSao_Ngay DEFAULT CAST(GETDATE() AS DATE),
    TinhTrang      NVARCHAR(100) NULL,

    CONSTRAINT PK_tblBanSao       PRIMARY KEY (MaBanSao),
    CONSTRAINT UQ_tblBanSao_MaVach UNIQUE (MaVach),

    CONSTRAINT FK_tblBanSao_TaiLieu
        FOREIGN KEY (MaTaiLieu) REFERENCES tblTaiLieu(MaTaiLieu) ON DELETE CASCADE,
    CONSTRAINT FK_tblBanSao_ChiNhanh
        FOREIGN KEY (MaChiNhanhGoc) REFERENCES tblChiNhanh(MaChiNhanh),

    CONSTRAINT CK_tblBanSao_MaVach
        CHECK (MaVach COLLATE Latin1_General_BIN2 NOT LIKE '%[^A-Z0-9.-]%'
               AND LEN(MaVach) >= 4)
);
GO

CREATE INDEX IX_tblBanSao_TaiLieu  ON tblBanSao(MaTaiLieu);
CREATE INDEX IX_tblBanSao_ChiNhanh ON tblBanSao(MaChiNhanhGoc);
GO

/* ============================================================
   8. tblQuyDinh - tham so cau hinh sua duoc tu man hinh quan tri
   ============================================================ */
CREATE TABLE tblQuyDinh (
    Khoa    VARCHAR(50)   NOT NULL,
    GiaTri  INT           NOT NULL,
    MoTa    NVARCHAR(300) NOT NULL,

    CONSTRAINT PK_tblQuyDinh PRIMARY KEY (Khoa)
);
GO

/* ============================================================
   9. tblLuanChuyen - LENH LUAN CHUYEN giua hai chi nhanh
   Sinh ra khi mot cuon sach duoc tra o chi nhanh khac chi nhanh goc:
   no phai duoc chuyen ve nha.
   ============================================================ */
CREATE TABLE tblLuanChuyen (
    MaLuanChuyen INT IDENTITY(1,1) NOT NULL,
    MaBanSao     INT           NOT NULL,
    ChiNhanhTu   INT           NOT NULL,
    ChiNhanhDen  INT           NOT NULL,
    NgayTao      DATETIME      NOT NULL CONSTRAINT DF_tblLC_Ngay DEFAULT GETDATE(),
    NgayGui      DATETIME      NULL,
    NgayNhan     DATETIME      NULL,
    TrangThai    TINYINT       NOT NULL CONSTRAINT DF_tblLC_TT   DEFAULT 1,
    NguoiTao     INT           NULL,
    GhiChu       NVARCHAR(300) NULL,

    CONSTRAINT PK_tblLuanChuyen PRIMARY KEY (MaLuanChuyen),

    CONSTRAINT FK_tblLC_BanSao
        FOREIGN KEY (MaBanSao) REFERENCES tblBanSao(MaBanSao) ON DELETE CASCADE,
    CONSTRAINT FK_tblLC_Tu
        FOREIGN KEY (ChiNhanhTu)  REFERENCES tblChiNhanh(MaChiNhanh),
    CONSTRAINT FK_tblLC_Den
        FOREIGN KEY (ChiNhanhDen) REFERENCES tblChiNhanh(MaChiNhanh),
    CONSTRAINT FK_tblLC_NguoiTao
        FOREIGN KEY (NguoiTao) REFERENCES tblUser(UserID),

    /* 1 cho gui - 2 dang tren duong - 3 da nhan - 4 da huy */
    CONSTRAINT CK_tblLC_TrangThai CHECK (TrangThai IN (1, 2, 3, 4)),
    CONSTRAINT CK_tblLC_KhacNhau  CHECK (ChiNhanhTu <> ChiNhanhDen),

    /* Da nhan thi bat buoc co moc thoi gian nhan. Bao cao "thoi gian luan
       chuyen trung binh" sap theo cot nay; mot dong da nhan ma cot rong se
       lam phep tinh sai ma khong bao loi. */
    CONSTRAINT CK_tblLC_MocNhan
        CHECK (TrangThai <> 3 OR NgayNhan IS NOT NULL)
);
GO

CREATE INDEX IX_tblLC_TrangThai ON tblLuanChuyen(TrangThai, ChiNhanhDen);
CREATE INDEX IX_tblLC_BanSao    ON tblLuanChuyen(MaBanSao);
GO

/* ============================================================
   10. tblPhieuMuon - phieu muon (dau phieu)
   ChiNhanhMuon la noi LAM THU TUC muon, khong nhat thiet la chi nhanh goc
   cua cac ban sao trong phieu.
   ============================================================ */
CREATE TABLE tblPhieuMuon (
    MaPhieu       INT IDENTITY(1,1) NOT NULL,
    SoPhieu       VARCHAR(20)   NOT NULL,
    MaThe         INT           NOT NULL,
    ChiNhanhMuon  INT           NOT NULL,
    NgayMuon      DATETIME      NOT NULL CONSTRAINT DF_tblPM_NgayMuon DEFAULT GETDATE(),
    NgayHenTra    DATE          NOT NULL,
    TrangThai     TINYINT       NOT NULL CONSTRAINT DF_tblPM_TT       DEFAULT 1,
    NguoiLap      INT           NULL,
    GhiChu        NVARCHAR(300) NULL,

    CONSTRAINT PK_tblPhieuMuon   PRIMARY KEY (MaPhieu),
    CONSTRAINT UQ_tblPM_SoPhieu  UNIQUE (SoPhieu),

    CONSTRAINT FK_tblPM_The
        FOREIGN KEY (MaThe) REFERENCES tblTheDocGia(MaThe),
    CONSTRAINT FK_tblPM_ChiNhanh
        FOREIGN KEY (ChiNhanhMuon) REFERENCES tblChiNhanh(MaChiNhanh),
    CONSTRAINT FK_tblPM_NguoiLap
        FOREIGN KEY (NguoiLap) REFERENCES tblUser(UserID),

    /* 1 cho lay (doc gia dang ky tren web) - 2 dang muon - 3 da tra het
       - 4 da huy */
    CONSTRAINT CK_tblPM_TrangThai CHECK (TrangThai IN (1, 2, 3, 4))
);
GO

CREATE INDEX IX_tblPM_The       ON tblPhieuMuon(MaThe, TrangThai);
CREATE INDEX IX_tblPM_ChiNhanh  ON tblPhieuMuon(ChiNhanhMuon, TrangThai);
CREATE INDEX IX_tblPM_HenTra    ON tblPhieuMuon(NgayHenTra, TrangThai);
GO

/* ============================================================
   11. tblChiTietMuon - tung ban sao trong mot phieu
   ChiNhanhTra la CHO THE HIEN "phan tan": no co the khac ChiNhanhMuon.
   ============================================================ */
CREATE TABLE tblChiTietMuon (
    MaChiTiet    INT IDENTITY(1,1) NOT NULL,
    MaPhieu      INT           NOT NULL,
    MaBanSao     INT           NOT NULL,
    NgayHenTra   DATE          NOT NULL,
    SoLanGiaHan  INT           NOT NULL CONSTRAINT DF_tblCTM_GiaHan DEFAULT 0,

    NgayTra      DATETIME      NULL,
    ChiNhanhTra  INT           NULL,
    NguoiNhanTra INT           NULL,

    /* 1 dang muon - 2 da tra - 3 bao mat */
    TrangThai    TINYINT       NOT NULL CONSTRAINT DF_tblCTM_TT DEFAULT 1,

    CONSTRAINT PK_tblChiTietMuon PRIMARY KEY (MaChiTiet),

    /* Mot ban sao chi xuat hien MOT LAN trong mot phieu. */
    CONSTRAINT UQ_tblCTM_PhieuBanSao UNIQUE (MaPhieu, MaBanSao),

    CONSTRAINT FK_tblCTM_Phieu
        FOREIGN KEY (MaPhieu) REFERENCES tblPhieuMuon(MaPhieu) ON DELETE CASCADE,
    CONSTRAINT FK_tblCTM_BanSao
        FOREIGN KEY (MaBanSao) REFERENCES tblBanSao(MaBanSao),
    CONSTRAINT FK_tblCTM_ChiNhanhTra
        FOREIGN KEY (ChiNhanhTra) REFERENCES tblChiNhanh(MaChiNhanh),
    CONSTRAINT FK_tblCTM_NguoiNhan
        FOREIGN KEY (NguoiNhanTra) REFERENCES tblUser(UserID),

    CONSTRAINT CK_tblCTM_TrangThai CHECK (TrangThai IN (1, 2, 3)),

    /* Da tra thi BAT BUOC co ca moc thoi gian VA chi nhanh nhan tra. Thieu
       chi nhanh nhan tra thi khong con biet cuon sach dang o dau - dung cai
       thong tin ma toan bo de tai nay xoay quanh. */
    CONSTRAINT CK_tblCTM_DaTra
        CHECK (TrangThai <> 2
               OR (NgayTra IS NOT NULL AND ChiNhanhTra IS NOT NULL))
);
GO

CREATE INDEX IX_tblCTM_BanSao ON tblChiTietMuon(MaBanSao, TrangThai);
CREATE INDEX IX_tblCTM_Phieu  ON tblChiTietMuon(MaPhieu);
GO

/* ============================================================
   12. tblGiaHan - nhat ky gia han
   De bai yeu cau ro "Dang ky, gia han muon tai lieu".
   Ghi lai TUNG LAN gia han, khong chi dem so lan: khi co tranh chap ve
   ngay hen tra thi phai tra loi duoc "ai gia han, luc nao, tu ngay nao
   sang ngay nao".
   ============================================================ */
CREATE TABLE tblGiaHan (
    MaGiaHan     INT IDENTITY(1,1) NOT NULL,
    MaChiTiet    INT           NOT NULL,
    NgayGiaHan   DATETIME      NOT NULL CONSTRAINT DF_tblGH_Ngay DEFAULT GETDATE(),
    HenTraCu     DATE          NOT NULL,
    HenTraMoi    DATE          NOT NULL,
    NguoiGiaHan  INT           NULL,

    CONSTRAINT PK_tblGiaHan PRIMARY KEY (MaGiaHan),
    CONSTRAINT FK_tblGH_ChiTiet
        FOREIGN KEY (MaChiTiet) REFERENCES tblChiTietMuon(MaChiTiet) ON DELETE CASCADE,
    CONSTRAINT FK_tblGH_Nguoi
        FOREIGN KEY (NguoiGiaHan) REFERENCES tblUser(UserID),

    CONSTRAINT CK_tblGH_Tien CHECK (HenTraMoi > HenTraCu)
);
GO

CREATE INDEX IX_tblGH_ChiTiet ON tblGiaHan(MaChiTiet);
GO

/* ============================================================
   13. tblDatTruoc - dat truoc mot dau tai lieu
   Doc gia dat truoc theo DAU TAI LIEU (khong theo ban sao cu the), va chon
   CHI NHANH DEN LAY - day cung la mot bieu hien cua "phan tan".
   ============================================================ */
CREATE TABLE tblDatTruoc (
    MaDatTruoc   INT IDENTITY(1,1) NOT NULL,
    MaTaiLieu    INT           NOT NULL,
    MaThe        INT           NOT NULL,
    ChiNhanhLay  INT           NOT NULL,
    NgayDat      DATETIME      NOT NULL CONSTRAINT DF_tblDT_Ngay DEFAULT GETDATE(),
    NgayHetHieuLuc DATE        NOT NULL,
    TrangThai    TINYINT       NOT NULL CONSTRAINT DF_tblDT_TT   DEFAULT 1,
    MaPhieu      INT           NULL,

    CONSTRAINT PK_tblDatTruoc PRIMARY KEY (MaDatTruoc),

    CONSTRAINT FK_tblDT_TaiLieu
        FOREIGN KEY (MaTaiLieu) REFERENCES tblTaiLieu(MaTaiLieu) ON DELETE CASCADE,
    CONSTRAINT FK_tblDT_The
        FOREIGN KEY (MaThe) REFERENCES tblTheDocGia(MaThe),
    CONSTRAINT FK_tblDT_ChiNhanh
        FOREIGN KEY (ChiNhanhLay) REFERENCES tblChiNhanh(MaChiNhanh),
    CONSTRAINT FK_tblDT_Phieu
        FOREIGN KEY (MaPhieu) REFERENCES tblPhieuMuon(MaPhieu),

    /* 1 dang cho - 2 da co sach, moi den lay - 3 da thanh phieu muon
       - 4 het hieu luc - 5 doc gia huy */
    CONSTRAINT CK_tblDT_TrangThai CHECK (TrangThai IN (1, 2, 3, 4, 5)),

    /* Da thanh phieu muon thi bat buoc tro tro toi phieu do. */
    CONSTRAINT CK_tblDT_CoPhieu
        CHECK (TrangThai <> 3 OR MaPhieu IS NOT NULL)
);
GO

CREATE INDEX IX_tblDT_TaiLieu ON tblDatTruoc(MaTaiLieu, TrangThai);
CREATE INDEX IX_tblDT_The     ON tblDatTruoc(MaThe, TrangThai);
GO

/* ============================================================
   14. tblPhiTre - phi tra muon / lam mat
   ============================================================ */
CREATE TABLE tblPhiTre (
    MaPhi       INT IDENTITY(1,1) NOT NULL,
    MaChiTiet   INT           NOT NULL,
    SoNgayTre   INT           NOT NULL,
    SoTien      DECIMAL(12,0) NOT NULL,
    LyDo        NVARCHAR(200) NOT NULL,
    DaThu       BIT           NOT NULL CONSTRAINT DF_tblPT_DaThu DEFAULT 0,
    NgayThu     DATETIME      NULL,
    NguoiThu    INT           NULL,

    CONSTRAINT PK_tblPhiTre PRIMARY KEY (MaPhi),
    CONSTRAINT UQ_tblPT_ChiTiet UNIQUE (MaChiTiet),

    CONSTRAINT FK_tblPT_ChiTiet
        FOREIGN KEY (MaChiTiet) REFERENCES tblChiTietMuon(MaChiTiet) ON DELETE CASCADE,
    CONSTRAINT FK_tblPT_NguoiThu
        FOREIGN KEY (NguoiThu) REFERENCES tblUser(UserID),

    CONSTRAINT CK_tblPT_SoTien CHECK (SoTien >= 0),
    CONSTRAINT CK_tblPT_NgayTre CHECK (SoNgayTre >= 0),

    /* Da thu thi bat buoc co moc thoi gian thu. */
    CONSTRAINT CK_tblPT_MocThu CHECK (DaThu = 0 OR NgayThu IS NOT NULL)
);
GO

/* ============================================================
   15. tblSuKienBanSao - SO SU KIEN CHI-THEM

   TRUNG TAM CUA TOAN BO THIET KE. Moi bien dong vat ly cua mot ban sao la
   mot dong o day, khong bao gio sua, khong bao gio xoa.

   LoaiSuKien:
     1 = nhap kho        (ban sao ve chi nhanh, san sang cho muon)
     2 = cho muon        (ra khoi ke)
     3 = nhan tra        (ve ke tai ChiNhanh cua su kien - CO THE khac goc)
     4 = gui luan chuyen (roi chi nhanh, dang tren duong)
     5 = nhan luan chuyen(ve ke tai chi nhanh dich)
     6 = bao mat
     7 = thanh ly

   Cot ChiNhanh cua tung su kien la "su kien nay xay ra o dau". Ket hop voi
   LoaiSuKien, su kien MOI NHAT cho biet ban sao dang o dau va o trang thai
   gi - xem fn_ViTriBanSao.
   ============================================================ */
CREATE TABLE tblSuKienBanSao (
    MaSuKien    BIGINT IDENTITY(1,1) NOT NULL,
    MaBanSao    INT           NOT NULL,
    LoaiSuKien  TINYINT       NOT NULL,
    MaChiNhanh  INT           NOT NULL,
    ThoiDiem    DATETIME      NOT NULL CONSTRAINT DF_tblSK_ThoiDiem DEFAULT GETDATE(),
    MaChiTiet   INT           NULL,
    MaLuanChuyen INT          NULL,
    NguoiGhi    INT           NULL,
    GhiChu      NVARCHAR(300) NULL,

    CONSTRAINT PK_tblSuKienBanSao PRIMARY KEY (MaSuKien),

    /* KHONG cascade, va do la co y. Xoa mot ban sao ma keo theo lich su cua
       no la tu tay pha chinh thiet ke nay: so su kien la thu duy nhat tra loi
       duoc "cuon sach nay da di nhung dau". Ban sao da tung luu thong thi
       KHONG xoa duoc, chi thanh ly duoc (su kien loai 7).

       Rang buoc nay cung la ly do trigger chi-them ben duoi dung duoc:
       SQL Server tu choi tao INSTEAD OF UPDATE/DELETE tren bang co khoa ngoai
       cascade (loi 2113). */
    CONSTRAINT FK_tblSK_BanSao
        FOREIGN KEY (MaBanSao) REFERENCES tblBanSao(MaBanSao),
    CONSTRAINT FK_tblSK_ChiNhanh
        FOREIGN KEY (MaChiNhanh) REFERENCES tblChiNhanh(MaChiNhanh),
    CONSTRAINT FK_tblSK_NguoiGhi
        FOREIGN KEY (NguoiGhi) REFERENCES tblUser(UserID),

    CONSTRAINT CK_tblSK_Loai CHECK (LoaiSuKien BETWEEN 1 AND 7),

    /* Su kien "cho muon" va "nhan tra" BAT BUOC gan voi mot dong chi tiet
       phieu: khong co no thi khong tra loi duoc "cuon nay dang o cho ai". */
    CONSTRAINT CK_tblSK_CoChiTiet
        CHECK (LoaiSuKien NOT IN (2, 3) OR MaChiTiet IS NOT NULL),

    /* Su kien luan chuyen BAT BUOC gan voi mot lenh luan chuyen. */
    CONSTRAINT CK_tblSK_CoLenh
        CHECK (LoaiSuKien NOT IN (4, 5) OR MaLuanChuyen IS NOT NULL)
);
GO

/* Chi muc nay la chi muc quan trong nhat cua CSDL: fn_ViTriBanSao doc su
   kien MOI NHAT cua tung ban sao, tuc la luon truy van theo
   (MaBanSao, ThoiDiem giam dan, MaSuKien giam dan). */
CREATE INDEX IX_tblSK_BanSao_MoiNhat
    ON tblSuKienBanSao(MaBanSao, ThoiDiem DESC, MaSuKien DESC);
CREATE INDEX IX_tblSK_ChiNhanh ON tblSuKienBanSao(MaChiNhanh, ThoiDiem DESC);
CREATE INDEX IX_tblSK_ChiTiet  ON tblSuKienBanSao(MaChiTiet);
GO


/* ============================================================================
   HAM
   ============================================================================ */

/* ----------------------------------------------------------------------------
   fn_ViTriBanSao - NOI DUY NHAT DINH NGHIA "BAN SAO DANG O DAU, TRANG THAI GI"

   Tra ve mot dong cho MOI ban sao, gom: chi nhanh dang giu, ma trang thai,
   va su kien moi nhat.

   TrangThai suy ra:
     1 = tren ke, cho muon duoc  (su kien moi nhat la nhap kho / nhan tra /
                                  nhan luan chuyen)
     2 = dang cho muon           (su kien moi nhat la cho muon)
     3 = dang luan chuyen        (su kien moi nhat la gui luan chuyen)
     4 = da mat                  (bao mat)
     5 = da thanh ly             (thanh ly)

   VI SAO LA HAM BANG NOI DONG (inline table-valued function):
   Ham noi dong duoc trinh toi uu KHAI TRIEN THANG vao truy van goi no, nen
   dieu kien loc o ngoai di duoc vao trong, chi muc van dung duoc, va uoc
   luong so dong van dung. Ham nhieu cau lenh (khai bao bien bang, chen dan,
   roi RETURN) la mot hop den: SQL Server phai dung du toan bo ket qua roi moi
   loc, va uoc luong so dong bang mot hang so co dinh bat ke thuc te. Bao cao
   muc 5.2 ghi lai so do cu the.

   CROSS APPLY ... TOP 1 la cach dien dat "su kien moi nhat cua ban sao nay";
   no ket hop dung voi chi muc IX_tblSK_BanSao_MoiNhat nen chi doc mot dong
   cho moi ban sao, khong quet ca so su kien.
   ---------------------------------------------------------------------------- */
CREATE FUNCTION dbo.fn_ViTriBanSao ()
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
(
    SELECT  bs.MaBanSao,
            bs.MaVach,
            bs.MaTaiLieu,
            bs.MaChiNhanhGoc,

            /* Su kien moi nhat quyet dinh ca vi tri lan trang thai. Ban sao
               chua co su kien nao (vua them, chua nhap kho) thi coi nhu dang
               o chi nhanh goc va CHUA cho muon duoc. */
            ISNULL(sk.MaChiNhanh, bs.MaChiNhanhGoc) AS MaChiNhanhHienTai,

            CAST(CASE
                WHEN sk.LoaiSuKien IS NULL      THEN 0   -- chua nhap kho
                WHEN sk.LoaiSuKien IN (1, 3, 5) THEN 1   -- tren ke
                WHEN sk.LoaiSuKien = 2          THEN 2   -- dang cho muon
                WHEN sk.LoaiSuKien = 4          THEN 3   -- dang luan chuyen
                WHEN sk.LoaiSuKien = 6          THEN 4   -- da mat
                ELSE 5                                   -- da thanh ly
            END AS TINYINT) AS TrangThai,

            /* Cot tien loi de moi cho khong phai viet lai phep so sanh.
               "Cho muon duoc" = dang tren ke. */
            CAST(CASE WHEN sk.LoaiSuKien IN (1, 3, 5) THEN 1 ELSE 0 END AS BIT)
                AS ChoMuonDuoc,

            /* "Con dung duoc" = chua mat, chua thanh ly. Bo dem SoBanSao dem
               dung tap nay. */
            CAST(CASE WHEN ISNULL(sk.LoaiSuKien, 1) IN (1, 2, 3, 4, 5) THEN 1
                      ELSE 0 END AS BIT) AS ConDungDuoc,

            sk.MaSuKien   AS MaSuKienCuoi,
            sk.LoaiSuKien AS LoaiSuKienCuoi,
            sk.ThoiDiem   AS ThoiDiemCuoi
    FROM    dbo.tblBanSao AS bs
            OUTER APPLY (
                SELECT TOP 1 s.MaSuKien, s.LoaiSuKien, s.MaChiNhanh, s.ThoiDiem
                FROM   dbo.tblSuKienBanSao AS s
                WHERE  s.MaBanSao = bs.MaBanSao
                ORDER BY s.ThoiDiem DESC, s.MaSuKien DESC
            ) AS sk
);
GO

/* ----------------------------------------------------------------------------
   fn_TheConHieuLuc - the doc gia nay co dung duoc khong

   Mot phep hoi duoc goi o RAT NHIEU cho (dang ky muon, gia han, dat truoc,
   thu thu lap phieu), nen phai co dung mot ban.
   ---------------------------------------------------------------------------- */
CREATE FUNCTION dbo.fn_TheConHieuLuc (@maThe INT)
RETURNS BIT
WITH SCHEMABINDING
AS
BEGIN
    IF @maThe IS NULL OR @maThe <= 0 RETURN 0;

    IF EXISTS (SELECT 1 FROM dbo.tblTheDocGia
               WHERE MaThe = @maThe
                 AND TrangThai = 1
                 AND NgayHetHan >= CAST(GETDATE() AS DATE))
        RETURN 1;

    RETURN 0;
END;
GO

/* ----------------------------------------------------------------------------
   fn_SoSachDangMuon - so ban sao mot the dang giu (chua tra)

   Dung de chan vuot han muc muon. Tach thanh ham rieng vi ca thu tuc lap
   phieu, thu tuc dang ky muon tren web va man hinh the doc gia deu can con
   so nay - va ba cho tu dem thi som muon se dem khac nhau.
   ---------------------------------------------------------------------------- */
CREATE FUNCTION dbo.fn_SoSachDangMuon (@maThe INT)
RETURNS INT
WITH SCHEMABINDING
AS
BEGIN
    DECLARE @so INT;

    SELECT @so = COUNT(*)
    FROM   dbo.tblChiTietMuon AS ct
           INNER JOIN dbo.tblPhieuMuon AS pm ON pm.MaPhieu = ct.MaPhieu
    WHERE  pm.MaThe = @maThe
      AND  ct.TrangThai = 1          -- dang muon
      AND  pm.TrangThai IN (1, 2);   -- cho lay hoac dang muon

    RETURN ISNULL(@so, 0);
END;
GO

/* ----------------------------------------------------------------------------
   fn_ThuThuCuaChiNhanh - thu thu nay co quyen tac nghiep tai chi nhanh do khong

   Admin lam duoc o moi chi nhanh. Thu thu CHI lam duoc o chi nhanh cua minh.
   Doc gia khong tac nghiep.

   Day la phep kiem QUYEN SO HUU cua de tai nay: hai thu thu cung vai tro
   'ThuThu' nhung khong duoc lam thay nhau. Kiem bang vai tro la KHONG DU.
   ---------------------------------------------------------------------------- */
CREATE FUNCTION dbo.fn_ThuThuCuaChiNhanh (@userId INT, @maChiNhanh INT)
RETURNS BIT
WITH SCHEMABINDING
AS
BEGIN
    IF @userId IS NULL OR @userId <= 0 RETURN 0;
    IF @maChiNhanh IS NULL OR @maChiNhanh <= 0 RETURN 0;

    IF EXISTS (SELECT 1 FROM dbo.tblUser
               WHERE UserID = @userId AND KichHoat = 1
                 AND VaiTro = N'Admin')
        RETURN 1;

    IF EXISTS (SELECT 1 FROM dbo.tblUser
               WHERE UserID = @userId AND KichHoat = 1
                 AND VaiTro = N'ThuThu'
                 AND MaChiNhanh = @maChiNhanh)
        RETURN 1;

    RETURN 0;
END;
GO


/* ============================================================================
   KHUNG NHIN
   ============================================================================ */

/* Ban sao kem vi tri hien tai va thong tin thu muc - dung o man hinh kho,
   man hinh nhan tra va bao cao. */
CREATE VIEW vw_BanSaoDayDu
AS
SELECT  v.MaBanSao, v.MaVach, v.MaTaiLieu, v.MaChiNhanhGoc,
        v.MaChiNhanhHienTai, v.TrangThai, v.ChoMuonDuoc, v.ConDungDuoc,
        v.ThoiDiemCuoi,
        tl.TieuDe, tl.TacGia, tl.MaLoai, tl.MaChuDe,
        lt.TenLoai,
        cg.TenChiNhanh AS TenChiNhanhGoc,
        ch.TenChiNhanh AS TenChiNhanhHienTai,
        bs.NgayNhap, bs.TinhTrang
FROM    dbo.fn_ViTriBanSao() AS v
        INNER JOIN dbo.tblBanSao      AS bs ON bs.MaBanSao = v.MaBanSao
        INNER JOIN dbo.tblTaiLieu     AS tl ON tl.MaTaiLieu = v.MaTaiLieu
        INNER JOIN dbo.tblLoaiTaiLieu AS lt ON lt.MaLoai = tl.MaLoai
        INNER JOIN dbo.tblChiNhanh    AS cg ON cg.MaChiNhanh = v.MaChiNhanhGoc
        INNER JOIN dbo.tblChiNhanh    AS ch ON ch.MaChiNhanh = v.MaChiNhanhHienTai;
GO

/* Phieu muon kem ten doc gia, chi nhanh va so sach - dung o man hinh quan ly
   phieu va trang "phieu cua toi". */
CREATE VIEW vw_PhieuMuonDayDu
AS
SELECT  pm.MaPhieu, pm.SoPhieu, pm.MaThe, pm.ChiNhanhMuon,
        pm.NgayMuon, pm.NgayHenTra, pm.TrangThai, pm.GhiChu,
        td.SoThe, u.HoTen AS TenDocGia, u.UserID,
        cn.TenChiNhanh AS TenChiNhanhMuon,
        ISNULL(x.SoQuyen, 0)   AS SoQuyen,
        ISNULL(x.SoChuaTra, 0) AS SoChuaTra
FROM    dbo.tblPhieuMuon AS pm
        INNER JOIN dbo.tblTheDocGia AS td ON td.MaThe = pm.MaThe
        INNER JOIN dbo.tblUser      AS u  ON u.UserID = td.UserID
        INNER JOIN dbo.tblChiNhanh  AS cn ON cn.MaChiNhanh = pm.ChiNhanhMuon
        OUTER APPLY (
            SELECT COUNT(*) AS SoQuyen,
                   SUM(CASE WHEN ct.TrangThai = 1 THEN 1 ELSE 0 END) AS SoChuaTra
            FROM   dbo.tblChiTietMuon AS ct
            WHERE  ct.MaPhieu = pm.MaPhieu
        ) AS x;
GO

/* Sach dang qua han - dung o man hinh doi soat va bao cao.
   Tach thanh khung nhin de dinh nghia "qua han" chi co MOT ban: qua han la
   dong chi tiet CHUA TRA va ngay hen tra da lui vao qua khu. */
CREATE VIEW vw_SachQuaHan
AS
SELECT  ct.MaChiTiet, ct.MaPhieu, ct.MaBanSao, ct.NgayHenTra,
        DATEDIFF(DAY, ct.NgayHenTra, CAST(GETDATE() AS DATE)) AS SoNgayTre,
        pm.MaThe, pm.ChiNhanhMuon,
        td.SoThe, u.HoTen AS TenDocGia, u.Email, u.DienThoai,
        tl.TieuDe, bs.MaVach
FROM    dbo.tblChiTietMuon AS ct
        INNER JOIN dbo.tblPhieuMuon  AS pm ON pm.MaPhieu = ct.MaPhieu
        INNER JOIN dbo.tblTheDocGia  AS td ON td.MaThe = pm.MaThe
        INNER JOIN dbo.tblUser       AS u  ON u.UserID = td.UserID
        INNER JOIN dbo.tblBanSao     AS bs ON bs.MaBanSao = ct.MaBanSao
        INNER JOIN dbo.tblTaiLieu    AS tl ON tl.MaTaiLieu = bs.MaTaiLieu
WHERE   ct.TrangThai = 1
  AND   ct.NgayHenTra < CAST(GETDATE() AS DATE);
GO


/* ============================================================================
   TRIGGER
   ============================================================================ */

/* ----------------------------------------------------------------------------
   trg_SuKienBanSao_ChiThem - CHAN SUA VA XOA SO SU KIEN

   So su kien la lich su. Mot dong bi sua la mot lich su khong con dung, va
   khong co cach nao phat hien ra ve sau. Vi vay chan ngay o muc CSDL, khong
   trong vao viec moi doan ma deu nho khong sua.

   INSTEAD OF thay vi AFTER: AFTER se de lenh chay xong roi moi bao loi va
   phai ROLLBACK; INSTEAD OF chan truoc khi bat dau.
   ---------------------------------------------------------------------------- */
CREATE TRIGGER dbo.trg_SuKienBanSao_ChiThem
ON dbo.tblSuKienBanSao
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    RAISERROR (N'So su kien ban sao la chi-them: khong duoc UPDATE hay DELETE. Muon dao nguoc mot su kien thi ghi mot su kien moi.', 16, 1);
END;
GO

/* ----------------------------------------------------------------------------
   trg_BanSao_CapNhatSo - giu tblTaiLieu.SoBanSao khop voi thuc te

   VIET THEO TAP HOP, khong dung bien vo huong. Mot lenh INSERT hay DELETE co
   the cham nhieu dong; doc bang "SELECT @ma = MaTaiLieu FROM inserted" chi lay
   MOT dong bat ky va am tham bo qua phan con lai.
   ---------------------------------------------------------------------------- */
CREATE TRIGGER dbo.trg_BanSao_CapNhatSo
ON dbo.tblBanSao
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @tl TABLE (MaTaiLieu INT PRIMARY KEY);

    INSERT INTO @tl (MaTaiLieu)
    SELECT MaTaiLieu FROM inserted
    UNION
    SELECT MaTaiLieu FROM deleted;

    UPDATE  t
    SET     t.SoBanSao = ISNULL(x.So, 0)
    FROM    dbo.tblTaiLieu AS t
            INNER JOIN @tl AS k ON k.MaTaiLieu = t.MaTaiLieu
            OUTER APPLY (
                SELECT COUNT(*) AS So
                FROM   dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaTaiLieu = t.MaTaiLieu
                  AND  v.ConDungDuoc = 1
            ) AS x;
END;
GO

/* ----------------------------------------------------------------------------
   trg_SuKien_CapNhatSoBanSao - su kien bao mat / thanh ly cung lam doi bo dem

   Bo dem SoBanSao dem "ban sao con dung duoc", va tap do doi khi co su kien
   bao mat (6) hoac thanh ly (7) - tuc la khi CHEN vao so su kien, chu khong
   phai khi sua tblBanSao. Thieu trigger nay thi bao mat mot cuon sach van de
   lai con so cu tren trang tra cuu, va khong co dau hieu gi.
   ---------------------------------------------------------------------------- */
CREATE TRIGGER dbo.trg_SuKien_CapNhatSoBanSao
ON dbo.tblSuKienBanSao
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted WHERE LoaiSuKien IN (1, 6, 7))
        RETURN;

    DECLARE @tl TABLE (MaTaiLieu INT PRIMARY KEY);

    INSERT INTO @tl (MaTaiLieu)
    SELECT DISTINCT bs.MaTaiLieu
    FROM   inserted AS i
           INNER JOIN dbo.tblBanSao AS bs ON bs.MaBanSao = i.MaBanSao
    WHERE  i.LoaiSuKien IN (1, 6, 7);

    UPDATE  t
    SET     t.SoBanSao = ISNULL(x.So, 0)
    FROM    dbo.tblTaiLieu AS t
            INNER JOIN @tl AS k ON k.MaTaiLieu = t.MaTaiLieu
            OUTER APPLY (
                SELECT COUNT(*) AS So
                FROM   dbo.fn_ViTriBanSao() AS v
                WHERE  v.MaTaiLieu = t.MaTaiLieu
                  AND  v.ConDungDuoc = 1
            ) AS x;
END;
GO

PRINT N'01_CreateDatabase.sql : xong. 15 bang, 4 ham, 3 khung nhin, 3 trigger.';
GO
