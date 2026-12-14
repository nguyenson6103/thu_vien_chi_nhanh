using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu luan chuyen ban sao giua cac chi nhanh.
    ///
    /// Lenh luan chuyen sinh ra theo hai duong:
    ///   1. TU DONG, khi mot cuon duoc tra o chi nhanh khac chi nhanh goc.
    ///      Viec nay do sp_PhieuMuon_NhanTra lam, KHONG lam o day.
    ///   2. Do thu thu tu tao de dieu sach dap ung mot luot dat truoc.
    ///
    /// Hai dau cua mot lenh la HAI CHI NHANH KHAC NHAU, va moi dau chi mot
    /// ben bam duoc:
    ///   - "Gui di"  : chi nhanh DANG GIU sach bam.
    ///   - "Nhan ve" : chi nhanh DICH bam.
    /// Cho phep mot nguoi bam ca hai thi con so "dang tren duong" tro thanh
    /// vo nghia, va khong ai biet cuon sach thuc su o dau.
    /// </summary>
    public static class LuanChuyenBLL
    {
        /// <summary>Trang thai: cho gui.</summary>
        public const byte ChoGui = 1;

        /// <summary>Trang thai: dang tren duong.</summary>
        public const byte DangDi = 2;

        /// <summary>Trang thai: da nhan.</summary>
        public const byte DaNhan = 3;

        /// <summary>Trang thai: da huy.</summary>
        public const byte DaHuy = 4;

        public static LuanChuyenModel GetById(int maLuanChuyen)
        {
            if (maLuanChuyen <= 0) return null;
            return LuanChuyenDAL.GetById(maLuanChuyen);
        }

        public static List<LuanChuyenModel> GetPaged(int? maChiNhanh, byte? trangThai,
                                                     int trang, int coTrang,
                                                     out int tongSo)
        {
            return LuanChuyenDAL.GetPaged(maChiNhanh, trangThai, trang, coTrang,
                                          out tongSo);
        }

        /// <summary>
        /// Thu thu tu tao lenh dieu mot cuon sang chi nhanh khac.
        ///
        /// VI SAO CAN DUONG THU CONG, khi he thong da tu tao lenh luc nhan
        /// tra: lenh tu dong chi giai quyet chieu "dua sach VE NHA". Con
        /// chieu nguoc lai - mot chi nhanh co luot dat truoc dang cho nhung
        /// het sach tren ke, trong khi chi nhanh khac con - thi phai co nguoi
        /// quyet dinh. May khong biet nen dieu quyen nao.
        ///
        /// KIEM PHAM VI THEO CHI NHANH DANG GIU SACH, doc tu ban sao chu
        /// khong nhan tu ben ngoai. Chi nhanh dang giu la ben phai dong goi
        /// va mang sach di, nen chi ho moi tao duoc lenh nay. Cho phep chi
        /// nhanh DICH tu tao lenh keo sach ve nghia la mot chi nhanh lay duoc
        /// sach cua noi khac ma khong ai o do dong y.
        /// </summary>
        public static int Tao(int maBanSao, int chiNhanhDen, int nguoiTao,
                              string ghiChu, out string thongBao)
        {
            BanSaoModel b = BanSaoBLL.GetById(maBanSao);
            if (b == null)
            {
                thongBao = "Không tìm thấy bản sao.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(b.MaChiNhanhHienTai))
            {
                thongBao = "Bản sao này đang ở " + b.TenChiNhanhHienTai
                    + ". Chỉ thủ thư tại đó điều chuyển được nó.";
                return 0;
            }

            return LuanChuyenDAL.Tao(maBanSao, chiNhanhDen,
                                     nguoiTao > 0 ? (int?)nguoiTao : null,
                                     ValidationHelper.CatBot(ghiChu, 300),
                                     out thongBao);
        }

        /// <summary>
        /// Chi nhanh dang giu sach xac nhan da gui di.
        /// Chi thu thu CUA CHI NHANH GUI bam duoc.
        /// </summary>
        public static int GuiDi(int maLuanChuyen, int nguoiGhi, out string thongBao)
        {
            LuanChuyenModel lc = LuanChuyenDAL.GetById(maLuanChuyen);
            if (lc == null)
            {
                thongBao = "Không tìm thấy lệnh luân chuyển.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(lc.ChiNhanhTu))
            {
                thongBao = "Chỉ chi nhánh đang giữ sách xác nhận gửi đi được.";
                return 0;
            }

            return LuanChuyenDAL.GuiDi(maLuanChuyen,
                                       nguoiGhi > 0 ? (int?)nguoiGhi : null,
                                       out thongBao);
        }

        /// <summary>
        /// Chi nhanh dich xac nhan da nhan duoc sach.
        /// Chi thu thu CUA CHI NHANH DICH bam duoc.
        /// </summary>
        public static int NhanVe(int maLuanChuyen, int nguoiGhi, out string thongBao)
        {
            LuanChuyenModel lc = LuanChuyenDAL.GetById(maLuanChuyen);
            if (lc == null)
            {
                thongBao = "Không tìm thấy lệnh luân chuyển.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(lc.ChiNhanhDen))
            {
                thongBao = "Chỉ chi nhánh đích xác nhận nhận về được.";
                return 0;
            }

            return LuanChuyenDAL.NhanVe(maLuanChuyen,
                                        nguoiGhi > 0 ? (int?)nguoiGhi : null,
                                        out thongBao);
        }

        /// <summary>
        /// Huy mot lenh CHUA gui. Chi chi nhanh gui huy duoc - sach van dang
        /// nam o cho ho.
        /// </summary>
        public static int Huy(int maLuanChuyen, out string thongBao)
        {
            LuanChuyenModel lc = LuanChuyenDAL.GetById(maLuanChuyen);
            if (lc == null)
            {
                thongBao = "Không tìm thấy lệnh luân chuyển.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(lc.ChiNhanhTu))
            {
                thongBao = "Chỉ chi nhánh đang giữ sách huỷ lệnh được.";
                return 0;
            }

            return LuanChuyenDAL.Huy(maLuanChuyen, out thongBao);
        }
    }
}
