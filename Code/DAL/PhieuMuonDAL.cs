using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Muon va tra tai lieu.
    ///
    /// NhanTra la thu tuc quan trong nhat cua de tai: chi nhanh nhan tra CO
    /// THE khac chi nhanh muon va khac chi nhanh goc cua ban sao. Khi do
    /// thu tuc o CSDL tu tao lenh luan chuyen dua sach ve nha - tang nay
    /// khong lam gi them, va cung khong duoc lam gi them.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class PhieuMuonDAL
    {
        public static PhieuMuonModel GetById(int maPhieu)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_PhieuMuon_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaPhieu", maPhieu)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static List<PhieuMuonModel> GetPaged(string tuKhoa, int? maChiNhanh, byte? trangThai, bool chiQuaHan, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_PhieuMuon_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@TuKhoa", tuKhoa),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@ChiQuaHan", chiQuaHan),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<PhieuMuonModel> ds = new List<PhieuMuonModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static List<PhieuMuonModel> GetTheoThe(int maThe, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_PhieuMuon_GetTheoThe", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<PhieuMuonModel> ds = new List<PhieuMuonModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetTheoThe(r));
            return ds;
        }

        public static List<ChiTietMuonModel> ChiTiet(int maPhieu)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_PhieuMuon_ChiTiet", CommandType.StoredProcedure,
                DBConnection.Param("@MaPhieu", maPhieu)
            );

            List<ChiTietMuonModel> ds = new List<ChiTietMuonModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_ChiTiet(r));
            return ds;
        }

        public static int LapPhieu(int maThe, int chiNhanhMuon, string danhSachBanSao, int? nguoiLap, string ghiChu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_PhieuMuon_LapPhieu", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@ChiNhanhMuon", chiNhanhMuon),
                DBConnection.Param("@DanhSachBanSao", danhSachBanSao),
                DBConnection.Param("@NguoiLap", nguoiLap),
                DBConnection.Param("@GhiChu", ghiChu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int DangKyMuon(int maThe, int chiNhanhLay, string danhSachBanSao, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_PhieuMuon_DangKyMuon", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@ChiNhanhLay", chiNhanhLay),
                DBConnection.Param("@DanhSachBanSao", danhSachBanSao),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int NhanTra(int maChiTiet, int chiNhanhTra, int? nguoiNhanTra, string ghiChu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_PhieuMuon_NhanTra", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiTiet", maChiTiet),
                DBConnection.Param("@ChiNhanhTra", chiNhanhTra),
                DBConnection.Param("@NguoiNhanTra", nguoiNhanTra),
                DBConnection.Param("@GhiChu", ghiChu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Huy(int maPhieu, int? nguoiHuy, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_PhieuMuon_Huy", CommandType.StoredProcedure,
                DBConnection.Param("@MaPhieu", maPhieu),
                DBConnection.Param("@NguoiHuy", nguoiHuy),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh PhieuMuonModel.</summary>
        private static PhieuMuonModel Map_GetById(DataRow r)
        {
            return new PhieuMuonModel
            {
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                SoPhieu = r["SoPhieu"] == DBNull.Value ? null : r["SoPhieu"].ToString(),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhMuon = Convert.ToInt32(r["ChiNhanhMuon"]),
                NgayMuon = Convert.ToDateTime(r["NgayMuon"]),
                NgayHenTra = Convert.ToDateTime(r["NgayHenTra"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString(),
                UserID = Convert.ToInt32(r["UserID"]),
                TenChiNhanhMuon = r["TenChiNhanhMuon"] == DBNull.Value ? null : r["TenChiNhanhMuon"].ToString(),
                SoQuyen = Convert.ToInt32(r["SoQuyen"]),
                SoChuaTra = Convert.ToInt32(r["SoChuaTra"]),
                NguoiLap = Convert.ToInt32(r["NguoiLap"]),
                TenNguoiLap = r["TenNguoiLap"] == DBNull.Value ? null : r["TenNguoiLap"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh PhieuMuonModel.</summary>
        private static PhieuMuonModel Map_GetPaged(DataRow r)
        {
            return new PhieuMuonModel
            {
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                SoPhieu = r["SoPhieu"] == DBNull.Value ? null : r["SoPhieu"].ToString(),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhMuon = Convert.ToInt32(r["ChiNhanhMuon"]),
                NgayMuon = Convert.ToDateTime(r["NgayMuon"]),
                NgayHenTra = Convert.ToDateTime(r["NgayHenTra"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString(),
                TenChiNhanhMuon = r["TenChiNhanhMuon"] == DBNull.Value ? null : r["TenChiNhanhMuon"].ToString(),
                SoQuyen = Convert.ToInt32(r["SoQuyen"]),
                SoChuaTra = Convert.ToInt32(r["SoChuaTra"]),
                CoQuaHan = Convert.ToBoolean(r["CoQuaHan"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetTheoThe thanh PhieuMuonModel.</summary>
        private static PhieuMuonModel Map_GetTheoThe(DataRow r)
        {
            return new PhieuMuonModel
            {
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                SoPhieu = r["SoPhieu"] == DBNull.Value ? null : r["SoPhieu"].ToString(),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhMuon = Convert.ToInt32(r["ChiNhanhMuon"]),
                NgayMuon = Convert.ToDateTime(r["NgayMuon"]),
                NgayHenTra = Convert.ToDateTime(r["NgayHenTra"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString(),
                TenChiNhanhMuon = r["TenChiNhanhMuon"] == DBNull.Value ? null : r["TenChiNhanhMuon"].ToString(),
                SoQuyen = Convert.ToInt32(r["SoQuyen"]),
                SoChuaTra = Convert.ToInt32(r["SoChuaTra"]),
                CoQuaHan = Convert.ToBoolean(r["CoQuaHan"])
            };
        }

        /// <summary>Doi mot dong ket qua cua ChiTiet thanh ChiTietMuonModel.</summary>
        private static ChiTietMuonModel Map_ChiTiet(DataRow r)
        {
            return new ChiTietMuonModel
            {
                MaChiTiet = Convert.ToInt32(r["MaChiTiet"]),
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                NgayHenTra = Convert.ToDateTime(r["NgayHenTra"]),
                SoLanGiaHan = Convert.ToInt32(r["SoLanGiaHan"]),
                NgayTra = r["NgayTra"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgayTra"]),
                ChiNhanhTra = r["ChiNhanhTra"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["ChiNhanhTra"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                GiaHanToiDa = Convert.ToInt32(r["GiaHanToiDa"]),
                TenChiNhanhGoc = r["TenChiNhanhGoc"] == DBNull.Value ? null : r["TenChiNhanhGoc"].ToString(),
                TenChiNhanhTra = r["TenChiNhanhTra"] == DBNull.Value ? null : r["TenChiNhanhTra"].ToString(),
                MaChiNhanhHienTai = Convert.ToInt32(r["MaChiNhanhHienTai"]),
                TrangThaiBanSao = Convert.ToByte(r["TrangThaiBanSao"]),
                TenChiNhanhHienTai = r["TenChiNhanhHienTai"] == DBNull.Value ? null : r["TenChiNhanhHienTai"].ToString(),
                SoNgayTre = Convert.ToInt32(r["SoNgayTre"]),
                PhiTre = Convert.ToDecimal(r["PhiTre"]),
                DaThuPhi = Convert.ToBoolean(r["DaThuPhi"])
            };
        }
    }
}
