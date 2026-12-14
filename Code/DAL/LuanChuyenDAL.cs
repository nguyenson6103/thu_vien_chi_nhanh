using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Luan chuyen ban sao giua cac chi nhanh.
    ///
    /// Lenh sinh ra theo hai duong: TU DONG khi mot cuon duoc tra o chi
    /// nhanh khac chi nhanh goc, hoac do thu thu tu tao de dieu sach dap
    /// ung mot luot dat truoc.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class LuanChuyenDAL
    {
        public static List<LuanChuyenModel> GetPaged(int? maChiNhanh, byte? trangThai, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LuanChuyen_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<LuanChuyenModel> ds = new List<LuanChuyenModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static LuanChuyenModel GetById(int maLuanChuyen)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LuanChuyen_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaLuanChuyen", maLuanChuyen)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static int GuiDi(int maLuanChuyen, int? nguoiGhi, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_LuanChuyen_GuiDi", CommandType.StoredProcedure,
                DBConnection.Param("@MaLuanChuyen", maLuanChuyen),
                DBConnection.Param("@NguoiGhi", nguoiGhi),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>
        /// Thu thu tu tao mot lenh dieu sach.
        ///
        /// KHONG truyen chi nhanh gui: thu tuc tu doc vi tri hien tai cua ban
        /// sao qua fn_ViTriBanSao. Nhan chi nhanh gui tu ben ngoai la mo ra
        /// kha nang ghi mot lenh "tu HN01" cho mot cuon dang nam o HCM1 -
        /// mot lenh khong ai gui duoc, va khong co gi bao loi.
        /// </summary>
        public static int Tao(int maBanSao, int chiNhanhDen, int? nguoiTao,
                              string ghiChu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_LuanChuyen_Tao", CommandType.StoredProcedure,
                DBConnection.Param("@MaBanSao", maBanSao),
                DBConnection.Param("@ChiNhanhDen", chiNhanhDen),
                DBConnection.Param("@NguoiTao", nguoiTao),
                DBConnection.Param("@GhiChu", ghiChu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int NhanVe(int maLuanChuyen, int? nguoiGhi, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_LuanChuyen_NhanVe", CommandType.StoredProcedure,
                DBConnection.Param("@MaLuanChuyen", maLuanChuyen),
                DBConnection.Param("@NguoiGhi", nguoiGhi),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Huy(int maLuanChuyen, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_LuanChuyen_Huy", CommandType.StoredProcedure,
                DBConnection.Param("@MaLuanChuyen", maLuanChuyen),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh LuanChuyenModel.</summary>
        private static LuanChuyenModel Map_GetPaged(DataRow r)
        {
            return new LuanChuyenModel
            {
                MaLuanChuyen = Convert.ToInt32(r["MaLuanChuyen"]),
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                ChiNhanhTu = Convert.ToInt32(r["ChiNhanhTu"]),
                ChiNhanhDen = Convert.ToInt32(r["ChiNhanhDen"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                NgayGui = r["NgayGui"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgayGui"]),
                NgayNhan = r["NgayNhan"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgayNhan"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TenChiNhanhTu = r["TenChiNhanhTu"] == DBNull.Value ? null : r["TenChiNhanhTu"].ToString(),
                TenChiNhanhDen = r["TenChiNhanhDen"] == DBNull.Value ? null : r["TenChiNhanhDen"].ToString(),
                NguoiTaoTen = r["NguoiTaoTen"] == DBNull.Value ? null : r["NguoiTaoTen"].ToString(),
                SoNgay = Convert.ToInt32(r["SoNgay"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh LuanChuyenModel.</summary>
        private static LuanChuyenModel Map_GetById(DataRow r)
        {
            return new LuanChuyenModel
            {
                MaLuanChuyen = Convert.ToInt32(r["MaLuanChuyen"]),
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                ChiNhanhTu = Convert.ToInt32(r["ChiNhanhTu"]),
                ChiNhanhDen = Convert.ToInt32(r["ChiNhanhDen"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                NgayGui = r["NgayGui"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgayGui"]),
                NgayNhan = r["NgayNhan"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgayNhan"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TenChiNhanhTu = r["TenChiNhanhTu"] == DBNull.Value ? null : r["TenChiNhanhTu"].ToString(),
                TenChiNhanhDen = r["TenChiNhanhDen"] == DBNull.Value ? null : r["TenChiNhanhDen"].ToString()
            };
        }
    }
}
