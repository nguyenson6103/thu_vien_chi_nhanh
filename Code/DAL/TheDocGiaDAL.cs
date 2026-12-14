using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// The doc gia. Mot nguoi mot the, cap tai mot chi nhanh
    /// nhung dung duoc o MOI chi nhanh - do la yeu cau cua de bai.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class TheDocGiaDAL
    {
        public static TheDocGiaModel GetById(int maThe)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TheDocGia_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static TheDocGiaModel GetByUser(int userID)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TheDocGia_GetByUser", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID)
            );

            return dt.Rows.Count == 0 ? null : Map_GetByUser(dt.Rows[0]);
        }

        public static TheDocGiaModel GetBySoThe(string soThe)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TheDocGia_GetBySoThe", CommandType.StoredProcedure,
                DBConnection.Param("@SoThe", soThe)
            );

            return dt.Rows.Count == 0 ? null : Map_GetBySoThe(dt.Rows[0]);
        }

        public static List<TheDocGiaModel> GetPaged(string tuKhoa, int? maChiNhanh, byte? trangThai, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TheDocGia_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@TuKhoa", tuKhoa),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<TheDocGiaModel> ds = new List<TheDocGiaModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static int DoiTrangThai(int maThe, byte trangThai, string ghiChu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_TheDocGia_DoiTrangThai", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@GhiChu", ghiChu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int GiaHanThe(int maThe, int? soThang, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_TheDocGia_GiaHanThe", CommandType.StoredProcedure,
                DBConnection.Param("@MaThe", maThe),
                DBConnection.Param("@SoThang", soThang),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh TheDocGiaModel.</summary>
        private static TheDocGiaModel Map_GetById(DataRow r)
        {
            return new TheDocGiaModel
            {
                MaThe = Convert.ToInt32(r["MaThe"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                UserID = Convert.ToInt32(r["UserID"]),
                MaChiNhanhCap = Convert.ToInt32(r["MaChiNhanhCap"]),
                NgayCap = Convert.ToDateTime(r["NgayCap"]),
                NgayHetHan = Convert.ToDateTime(r["NgayHetHan"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                TaiKhoanMo = Convert.ToBoolean(r["TaiKhoanMo"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                ConHieuLuc = Convert.ToBoolean(r["ConHieuLuc"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetByUser thanh TheDocGiaModel.</summary>
        private static TheDocGiaModel Map_GetByUser(DataRow r)
        {
            return new TheDocGiaModel
            {
                MaThe = Convert.ToInt32(r["MaThe"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                UserID = Convert.ToInt32(r["UserID"]),
                MaChiNhanhCap = Convert.ToInt32(r["MaChiNhanhCap"]),
                NgayCap = Convert.ToDateTime(r["NgayCap"]),
                NgayHetHan = Convert.ToDateTime(r["NgayHetHan"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                TaiKhoanMo = Convert.ToBoolean(r["TaiKhoanMo"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                ConHieuLuc = Convert.ToBoolean(r["ConHieuLuc"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetBySoThe thanh TheDocGiaModel.</summary>
        private static TheDocGiaModel Map_GetBySoThe(DataRow r)
        {
            return new TheDocGiaModel
            {
                MaThe = Convert.ToInt32(r["MaThe"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                UserID = Convert.ToInt32(r["UserID"]),
                MaChiNhanhCap = Convert.ToInt32(r["MaChiNhanhCap"]),
                NgayCap = Convert.ToDateTime(r["NgayCap"]),
                NgayHetHan = Convert.ToDateTime(r["NgayHetHan"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                TaiKhoanMo = Convert.ToBoolean(r["TaiKhoanMo"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                ConHieuLuc = Convert.ToBoolean(r["ConHieuLuc"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh TheDocGiaModel.</summary>
        private static TheDocGiaModel Map_GetPaged(DataRow r)
        {
            return new TheDocGiaModel
            {
                MaThe = Convert.ToInt32(r["MaThe"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                UserID = Convert.ToInt32(r["UserID"]),
                MaChiNhanhCap = Convert.ToInt32(r["MaChiNhanhCap"]),
                NgayCap = Convert.ToDateTime(r["NgayCap"]),
                NgayHetHan = Convert.ToDateTime(r["NgayHetHan"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                ConHieuLuc = Convert.ToBoolean(r["ConHieuLuc"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"])
            };
        }
    }
}
