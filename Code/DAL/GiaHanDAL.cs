using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Gia han muon tai lieu. Ghi lai tung lan chu khong chi dem so lan.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class GiaHanDAL
    {
        public static List<GiaHanModel> GetTheoChiTiet(int maChiTiet)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_GiaHan_GetTheoChiTiet", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiTiet", maChiTiet)
            );

            List<GiaHanModel> ds = new List<GiaHanModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetTheoChiTiet(r));
            return ds;
        }

        public static int GiaHan(int maChiTiet, int? nguoiGiaHan, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_GiaHan_GiaHan", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiTiet", maChiTiet),
                DBConnection.Param("@NguoiGiaHan", nguoiGiaHan),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetTheoChiTiet thanh GiaHanModel.</summary>
        private static GiaHanModel Map_GetTheoChiTiet(DataRow r)
        {
            return new GiaHanModel
            {
                MaGiaHan = Convert.ToInt32(r["MaGiaHan"]),
                MaChiTiet = Convert.ToInt32(r["MaChiTiet"]),
                NgayGiaHan = Convert.ToDateTime(r["NgayGiaHan"]),
                HenTraCu = Convert.ToDateTime(r["HenTraCu"]),
                HenTraMoi = Convert.ToDateTime(r["HenTraMoi"]),
                NguoiGiaHanTen = r["NguoiGiaHanTen"] == DBNull.Value ? null : r["NguoiGiaHanTen"].ToString()
            };
        }
    }
}
