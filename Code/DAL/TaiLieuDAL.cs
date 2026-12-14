using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Dau tai lieu - ban ghi thu muc.
    ///
    /// TonKhoTheoChiNhanh la ham the hien ro nhat tinh phan tan: no tra loi
    /// "dau sach nay dang co bao nhieu ban o tung chi nhanh", va ca ba con
    /// so deu suy ra tu so su kien chu khong lay tu cot luu san nao.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class TaiLieuDAL
    {
        public static TaiLieuModel GetById(int maTaiLieu)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TaiLieu_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaTaiLieu", maTaiLieu)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static List<TaiLieuModel> TraCuu(string tuKhoa, int? maLoai, int? maChuDe, int? maChiNhanh, bool chiConTrenKe, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TaiLieu_TraCuu", CommandType.StoredProcedure,
                DBConnection.Param("@TuKhoa", tuKhoa),
                DBConnection.Param("@MaLoai", maLoai),
                DBConnection.Param("@MaChuDe", maChuDe),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@ChiConTrenKe", chiConTrenKe),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<TaiLieuModel> ds = new List<TaiLieuModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_TraCuu(r));
            return ds;
        }

        public static List<TaiLieuModel> GetPaged(string tuKhoa, int? maLoai, int? maChuDe, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TaiLieu_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@TuKhoa", tuKhoa),
                DBConnection.Param("@MaLoai", maLoai),
                DBConnection.Param("@MaChuDe", maChuDe),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<TaiLieuModel> ds = new List<TaiLieuModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static List<TonKhoChiNhanhModel> TonKhoTheoChiNhanh(int maTaiLieu)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TaiLieu_TonKhoTheoChiNhanh", CommandType.StoredProcedure,
                DBConnection.Param("@MaTaiLieu", maTaiLieu)
            );

            List<TonKhoChiNhanhModel> ds = new List<TonKhoChiNhanhModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_TonKhoTheoChiNhanh(r));
            return ds;
        }

        public static int Luu(int maTaiLieu, string maISBN, string tieuDe, string tacGia, string nhaXuatBan, int? namXuatBan, int maLoai, int? maChuDe, string tomTat, string anhBia, bool kichHoat, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_TaiLieu_Luu", CommandType.StoredProcedure,
                DBConnection.Param("@MaTaiLieu", maTaiLieu),
                DBConnection.Param("@MaISBN", maISBN),
                DBConnection.Param("@TieuDe", tieuDe),
                DBConnection.Param("@TacGia", tacGia),
                DBConnection.Param("@NhaXuatBan", nhaXuatBan),
                DBConnection.Param("@NamXuatBan", namXuatBan),
                DBConnection.Param("@MaLoai", maLoai),
                DBConnection.Param("@MaChuDe", maChuDe),
                DBConnection.Param("@TomTat", tomTat),
                DBConnection.Param("@AnhBia", anhBia),
                DBConnection.Param("@KichHoat", kichHoat),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Delete(int maTaiLieu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_TaiLieu_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaTaiLieu", maTaiLieu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh TaiLieuModel.</summary>
        private static TaiLieuModel Map_GetById(DataRow r)
        {
            return new TaiLieuModel
            {
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaISBN = r["MaISBN"] == DBNull.Value ? null : r["MaISBN"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                NhaXuatBan = r["NhaXuatBan"] == DBNull.Value ? null : r["NhaXuatBan"].ToString(),
                NamXuatBan = r["NamXuatBan"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["NamXuatBan"]),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                MaChuDe = r["MaChuDe"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["MaChuDe"]),
                TomTat = r["TomTat"] == DBNull.Value ? null : r["TomTat"].ToString(),
                AnhBia = r["AnhBia"] == DBNull.Value ? null : r["AnhBia"].ToString(),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                SoBanSao = Convert.ToInt32(r["SoBanSao"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                SoNgayMuon = Convert.ToInt32(r["SoNgayMuon"]),
                SoLanGiaHan = Convert.ToInt32(r["SoLanGiaHan"]),
                ChoMuonVeNha = Convert.ToBoolean(r["ChoMuonVeNha"]),
                TenChuDe = r["TenChuDe"] == DBNull.Value ? null : r["TenChuDe"].ToString(),
                DuongDanChuDe = r["DuongDanChuDe"] == DBNull.Value ? null : r["DuongDanChuDe"].ToString(),
                SoTrenKe = Convert.ToInt32(r["SoTrenKe"])
            };
        }

        /// <summary>Doi mot dong ket qua cua TraCuu thanh TaiLieuModel.</summary>
        private static TaiLieuModel Map_TraCuu(DataRow r)
        {
            return new TaiLieuModel
            {
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaISBN = r["MaISBN"] == DBNull.Value ? null : r["MaISBN"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                NhaXuatBan = r["NhaXuatBan"] == DBNull.Value ? null : r["NhaXuatBan"].ToString(),
                NamXuatBan = r["NamXuatBan"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["NamXuatBan"]),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                MaChuDe = r["MaChuDe"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["MaChuDe"]),
                TomTat = r["TomTat"] == DBNull.Value ? null : r["TomTat"].ToString(),
                AnhBia = r["AnhBia"] == DBNull.Value ? null : r["AnhBia"].ToString(),
                SoBanSao = Convert.ToInt32(r["SoBanSao"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                ChoMuonVeNha = Convert.ToBoolean(r["ChoMuonVeNha"]),
                TenChuDe = r["TenChuDe"] == DBNull.Value ? null : r["TenChuDe"].ToString(),
                SoTrenKe = Convert.ToInt32(r["SoTrenKe"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh TaiLieuModel.</summary>
        private static TaiLieuModel Map_GetPaged(DataRow r)
        {
            return new TaiLieuModel
            {
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaISBN = r["MaISBN"] == DBNull.Value ? null : r["MaISBN"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                NhaXuatBan = r["NhaXuatBan"] == DBNull.Value ? null : r["NhaXuatBan"].ToString(),
                NamXuatBan = r["NamXuatBan"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["NamXuatBan"]),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                MaChuDe = r["MaChuDe"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["MaChuDe"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                SoBanSao = Convert.ToInt32(r["SoBanSao"]),
                AnhBia = r["AnhBia"] == DBNull.Value ? null : r["AnhBia"].ToString(),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                TenChuDe = r["TenChuDe"] == DBNull.Value ? null : r["TenChuDe"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua TonKhoTheoChiNhanh thanh TonKhoChiNhanhModel.</summary>
        private static TonKhoChiNhanhModel Map_TonKhoTheoChiNhanh(DataRow r)
        {
            return new TonKhoChiNhanhModel
            {
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                MaSo = r["MaSo"] == DBNull.Value ? null : r["MaSo"].ToString(),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                DiaChi = r["DiaChi"] == DBNull.Value ? null : r["DiaChi"].ToString(),
                GioMoCua = r["GioMoCua"] == DBNull.Value ? null : r["GioMoCua"].ToString(),
                SoTrenKe = Convert.ToInt32(r["SoTrenKe"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"]),
                SoDangLuanChuyen = Convert.ToInt32(r["SoDangLuanChuyen"])
            };
        }
    }
}
