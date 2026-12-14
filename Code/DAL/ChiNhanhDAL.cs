using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Chi nhanh thu vien - goc cua moi thu trong he thong phan tan nay.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class ChiNhanhDAL
    {
        public static List<ChiNhanhModel> GetAll(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChiNhanh_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat)
            );

            List<ChiNhanhModel> ds = new List<ChiNhanhModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetAll(r));
            return ds;
        }

        public static List<ChiNhanhModel> GetTongQuan()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChiNhanh_GetTongQuan", CommandType.StoredProcedure
            );

            List<ChiNhanhModel> ds = new List<ChiNhanhModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetTongQuan(r));
            return ds;
        }

        public static ChiNhanhModel GetById(int maChiNhanh)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChiNhanh_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static int Insert(string maSo, string tenChiNhanh, string diaChi, string dienThoai, string gioMoCua, bool kichHoat, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_ChiNhanh_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@MaSo", maSo),
                DBConnection.Param("@TenChiNhanh", tenChiNhanh),
                DBConnection.Param("@DiaChi", diaChi),
                DBConnection.Param("@DienThoai", dienThoai),
                DBConnection.Param("@GioMoCua", gioMoCua),
                DBConnection.Param("@KichHoat", kichHoat),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Update(int maChiNhanh, string tenChiNhanh, string diaChi, string dienThoai, string gioMoCua, bool kichHoat, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_ChiNhanh_Update", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@TenChiNhanh", tenChiNhanh),
                DBConnection.Param("@DiaChi", diaChi),
                DBConnection.Param("@DienThoai", dienThoai),
                DBConnection.Param("@GioMoCua", gioMoCua),
                DBConnection.Param("@KichHoat", kichHoat),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Delete(int maChiNhanh, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_ChiNhanh_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetAll thanh ChiNhanhModel.</summary>
        private static ChiNhanhModel Map_GetAll(DataRow r)
        {
            return new ChiNhanhModel
            {
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                MaSo = r["MaSo"] == DBNull.Value ? null : r["MaSo"].ToString(),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                DiaChi = r["DiaChi"] == DBNull.Value ? null : r["DiaChi"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                GioMoCua = r["GioMoCua"] == DBNull.Value ? null : r["GioMoCua"].ToString(),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetTongQuan thanh ChiNhanhModel.</summary>
        private static ChiNhanhModel Map_GetTongQuan(DataRow r)
        {
            return new ChiNhanhModel
            {
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                MaSo = r["MaSo"] == DBNull.Value ? null : r["MaSo"].ToString(),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                DiaChi = r["DiaChi"] == DBNull.Value ? null : r["DiaChi"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                GioMoCua = r["GioMoCua"] == DBNull.Value ? null : r["GioMoCua"].ToString(),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                SoTrenKe = Convert.ToInt32(r["SoTrenKe"]),
                SoDangMuon = Convert.ToInt32(r["SoDangMuon"]),
                SoThuThu = Convert.ToInt32(r["SoThuThu"]),
                SoTheCap = Convert.ToInt32(r["SoTheCap"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh ChiNhanhModel.</summary>
        private static ChiNhanhModel Map_GetById(DataRow r)
        {
            return new ChiNhanhModel
            {
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                MaSo = r["MaSo"] == DBNull.Value ? null : r["MaSo"].ToString(),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                DiaChi = r["DiaChi"] == DBNull.Value ? null : r["DiaChi"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                GioMoCua = r["GioMoCua"] == DBNull.Value ? null : r["GioMoCua"].ToString(),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"])
            };
        }
    }
}
