using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Dat truoc mot dau tai lieu, chon chi nhanh den lay.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class DatTruocDAL
    {
        public static List<DatTruocModel> GetTheoThe(int maThe)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DatTruoc_GetTheoThe", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe)
            );

            List<DatTruocModel> ds = new List<DatTruocModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetTheoThe(r));
            return ds;
        }

        public static List<DatTruocModel> GetPaged(int? maChiNhanh, byte? trangThai, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DatTruoc_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<DatTruocModel> ds = new List<DatTruocModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static int Insert(int maTaiLieu, int maThe, int chiNhanhLay, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_DatTruoc_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@MaTaiLieu", maTaiLieu),
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@ChiNhanhLay", chiNhanhLay),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>
        /// Doc mot luot dat truoc theo ma. Dung de kiem quyen (chu the, chi
        /// nhanh den lay) truoc khi cho phep huy hoac cac thao tac ghi khac.
        /// </summary>
        public static DatTruocModel GetById(int maDatTruoc)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DatTruoc_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaDatTruoc", maDatTruoc)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static int Huy(int maDatTruoc, int? maThe, int? chiNhanhThuThu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_DatTruoc_Huy", CommandType.StoredProcedure,
                DBConnection.Param("@MaDatTruoc", maDatTruoc),
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@ChiNhanhThuThu", chiNhanhThuThu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int CapNhatSanSang(int? maChiNhanh, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_DatTruoc_CapNhatSanSang", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh DatTruocModel.</summary>
        private static DatTruocModel Map_GetById(DataRow r)
        {
            return new DatTruocModel
            {
                MaDatTruoc = Convert.ToInt32(r["MaDatTruoc"]),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhLay = Convert.ToInt32(r["ChiNhanhLay"]),
                NgayDat = Convert.ToDateTime(r["NgayDat"]),
                NgayHetHieuLuc = Convert.ToDateTime(r["NgayHetHieuLuc"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                MaPhieu = Convert.ToInt32(r["MaPhieu"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetTheoThe thanh DatTruocModel.</summary>
        private static DatTruocModel Map_GetTheoThe(DataRow r)
        {
            return new DatTruocModel
            {
                MaDatTruoc = Convert.ToInt32(r["MaDatTruoc"]),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhLay = Convert.ToInt32(r["ChiNhanhLay"]),
                NgayDat = Convert.ToDateTime(r["NgayDat"]),
                NgayHetHieuLuc = Convert.ToDateTime(r["NgayHetHieuLuc"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                AnhBia = r["AnhBia"] == DBNull.Value ? null : r["AnhBia"].ToString(),
                TenChiNhanhLay = r["TenChiNhanhLay"] == DBNull.Value ? null : r["TenChiNhanhLay"].ToString(),
                SoPhieu = r["SoPhieu"] == DBNull.Value ? null : r["SoPhieu"].ToString(),
                ViTri = Convert.ToInt32(r["ViTri"]),
                SoTrenKeChiNhanhLay = Convert.ToInt32(r["SoTrenKeChiNhanhLay"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh DatTruocModel.</summary>
        private static DatTruocModel Map_GetPaged(DataRow r)
        {
            return new DatTruocModel
            {
                MaDatTruoc = Convert.ToInt32(r["MaDatTruoc"]),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaThe = Convert.ToInt32(r["MaThe"]),
                ChiNhanhLay = Convert.ToInt32(r["ChiNhanhLay"]),
                NgayDat = Convert.ToDateTime(r["NgayDat"]),
                NgayHetHieuLuc = Convert.ToDateTime(r["NgayHetHieuLuc"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                AnhBia = r["AnhBia"] == DBNull.Value ? null : r["AnhBia"].ToString(),
                ViTri = Convert.ToInt32(r["ViTri"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                TenChiNhanhLay = r["TenChiNhanhLay"] == DBNull.Value ? null : r["TenChiNhanhLay"].ToString(),
                SoTrenKeChiNhanhLay = Convert.ToInt32(r["SoTrenKeChiNhanhLay"])
            };
        }
    }
}
