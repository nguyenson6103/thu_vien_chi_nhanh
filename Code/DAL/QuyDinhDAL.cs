using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Tham so cau hinh, sua duoc tu man hinh quan tri.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class QuyDinhDAL
    {
        public static List<QuyDinhModel> GetAll()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_QuyDinh_GetAll", CommandType.StoredProcedure
            );

            List<QuyDinhModel> ds = new List<QuyDinhModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetAll(r));
            return ds;
        }

        public static int Lay(string khoa, int macDinh)
        {
            object o = DBConnection.ExecuteScalar(
                "sp_QuyDinh_Lay", CommandType.StoredProcedure,
                DBConnection.Param("@Khoa", khoa),
                DBConnection.Param("@MacDinh", macDinh)
            );

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Sua(string khoa, int giaTri, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_QuyDinh_Sua", CommandType.StoredProcedure,
                DBConnection.Param("@Khoa", khoa),
                DBConnection.Param("@GiaTri", giaTri),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetAll thanh QuyDinhModel.</summary>
        private static QuyDinhModel Map_GetAll(DataRow r)
        {
            return new QuyDinhModel
            {
                Khoa = r["Khoa"] == DBNull.Value ? null : r["Khoa"].ToString(),
                GiaTri = Convert.ToInt32(r["GiaTri"]),
                MoTa = r["MoTa"] == DBNull.Value ? null : r["MoTa"].ToString()
            };
        }
    }
}
