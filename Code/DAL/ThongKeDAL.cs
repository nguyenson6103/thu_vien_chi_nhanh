using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Bao cao va doi soat.
    ///
    /// KiemTraBoDem tra ve MOT DONG CHO MOI CHO LECH giua bo dem ghi san va
    /// du lieu goc. Danh sach rong la trang thai binh thuong.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class ThongKeDAL
    {
        /// <param name="maChiNhanh">null = toan he thong; co gia tri = chi chi nhanh do.</param>
        public static ThongKeModel TongQuan(int? maChiNhanh = null)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ThongKe_TongQuan", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh)
            );

            return dt.Rows.Count == 0 ? null : Map_TongQuan(dt.Rows[0]);
        }

        public static List<ThongKeChiNhanhModel> TheoChiNhanh()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ThongKe_TheoChiNhanh", CommandType.StoredProcedure
            );

            List<ThongKeChiNhanhModel> ds = new List<ThongKeChiNhanhModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_TheoChiNhanh(r));
            return ds;
        }

        public static List<ThongKeLuanChuyenModel> LuanChuyen()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ThongKe_LuanChuyen", CommandType.StoredProcedure
            );

            List<ThongKeLuanChuyenModel> ds = new List<ThongKeLuanChuyenModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_LuanChuyen(r));
            return ds;
        }

        public static List<SachMuonNhieuModel> SachMuonNhieu(int soLuong)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ThongKe_SachMuonNhieu", CommandType.StoredProcedure,
                DBConnection.Param("@SoLuong", soLuong)
            );

            List<SachMuonNhieuModel> ds = new List<SachMuonNhieuModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_SachMuonNhieu(r));
            return ds;
        }

        public static List<QuaHanModel> QuaHan(int? maChiNhanh)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ThongKe_QuaHan", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh)
            );

            List<QuaHanModel> ds = new List<QuaHanModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_QuaHan(r));
            return ds;
        }

        public static List<BoDemLechModel> KiemTraBoDem()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ThongKe_KiemTraBoDem", CommandType.StoredProcedure
            );

            List<BoDemLechModel> ds = new List<BoDemLechModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_KiemTraBoDem(r));
            return ds;
        }

        /// <summary>Doi mot dong ket qua cua TongQuan thanh ThongKeModel.</summary>
        private static ThongKeModel Map_TongQuan(DataRow r)
        {
            return new ThongKeModel
            {
                SoChiNhanh = Convert.ToInt32(r["SoChiNhanh"]),
                SoTaiLieu = Convert.ToInt32(r["SoTaiLieu"]),
                SoBanSao = Convert.ToInt32(r["SoBanSao"]),
                SoTrenKe = Convert.ToInt32(r["SoTrenKe"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"]),
                SoDangLuanChuyen = Convert.ToInt32(r["SoDangLuanChuyen"]),
                SoTheDangDung = Convert.ToInt32(r["SoTheDangDung"]),
                SoThuThu = Convert.ToInt32(r["SoThuThu"]),
                SoPhieuDangMuon = Convert.ToInt32(r["SoPhieuDangMuon"]),
                SoQuaHan = Convert.ToInt32(r["SoQuaHan"]),
                SoDatTruoc = Convert.ToInt32(r["SoDatTruoc"]),
                SoLuanChuyenDangChay = Convert.ToInt32(r["SoLuanChuyenDangChay"]),
                PhiChuaThu = Convert.ToDecimal(r["PhiChuaThu"])
            };
        }

        /// <summary>Doi mot dong ket qua cua TheoChiNhanh thanh ThongKeChiNhanhModel.</summary>
        private static ThongKeChiNhanhModel Map_TheoChiNhanh(DataRow r)
        {
            return new ThongKeChiNhanhModel
            {
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                MaSo = r["MaSo"] == DBNull.Value ? null : r["MaSo"].ToString(),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                SoTrenKe = Convert.ToInt32(r["SoTrenKe"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"]),
                SoPhieu = Convert.ToInt32(r["SoPhieu"]),
                SoQuaHan = Convert.ToInt32(r["SoQuaHan"]),
                SoNhanTraHo = Convert.ToInt32(r["SoNhanTraHo"])
            };
        }

        /// <summary>Doi mot dong ket qua cua LuanChuyen thanh ThongKeLuanChuyenModel.</summary>
        private static ThongKeLuanChuyenModel Map_LuanChuyen(DataRow r)
        {
            return new ThongKeLuanChuyenModel
            {
                TuMaSo = r["TuMaSo"] == DBNull.Value ? null : r["TuMaSo"].ToString(),
                TuTen = r["TuTen"] == DBNull.Value ? null : r["TuTen"].ToString(),
                DenMaSo = r["DenMaSo"] == DBNull.Value ? null : r["DenMaSo"].ToString(),
                DenTen = r["DenTen"] == DBNull.Value ? null : r["DenTen"].ToString(),
                SoLan = Convert.ToInt32(r["SoLan"]),
                SoHoanTat = Convert.ToInt32(r["SoHoanTat"]),
                SoDangChay = Convert.ToInt32(r["SoDangChay"]),
                SoNgayTrungBinh = Convert.ToInt32(r["SoNgayTrungBinh"])
            };
        }

        /// <summary>Doi mot dong ket qua cua SachMuonNhieu thanh SachMuonNhieuModel.</summary>
        private static SachMuonNhieuModel Map_SachMuonNhieu(DataRow r)
        {
            return new SachMuonNhieuModel
            {
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                SoBanSao = Convert.ToInt32(r["SoBanSao"]),
                SoLanMuon = Convert.ToInt32(r["SoLanMuon"])
            };
        }

        /// <summary>Doi mot dong ket qua cua QuaHan thanh QuaHanModel.</summary>
        private static QuaHanModel Map_QuaHan(DataRow r)
        {
            return new QuaHanModel
            {
                MaChiTiet = Convert.ToInt32(r["MaChiTiet"]),
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                NgayHenTra = Convert.ToDateTime(r["NgayHenTra"]),
                SoNgayTre = Convert.ToInt32(r["SoNgayTre"]),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhMuon = Convert.ToInt32(r["ChiNhanhMuon"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua KiemTraBoDem thanh BoDemLechModel.</summary>
        private static BoDemLechModel Map_KiemTraBoDem(DataRow r)
        {
            return new BoDemLechModel
            {
                BoDem = r["BoDem"] == DBNull.Value ? null : r["BoDem"].ToString(),
                Ma = Convert.ToInt32(r["Ma"]),
                Ten = r["Ten"] == DBNull.Value ? null : r["Ten"].ToString(),
                GiaTriLuu = Convert.ToInt32(r["GiaTriLuu"]),
                GiaTriDung = Convert.ToInt32(r["GiaTriDung"])
            };
        }
    }
}
