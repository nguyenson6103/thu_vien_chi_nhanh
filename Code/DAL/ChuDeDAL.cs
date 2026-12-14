using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Chu de / linh vuc cua tai lieu.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class ChuDeDAL
    {
        public static List<ChuDeModel> GetAll(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChuDe_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat)
            );

            List<ChuDeModel> ds = new List<ChuDeModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetAll(r));
            return ds;
        }

        public static ChuDeModel GetById(int maChuDe)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChuDe_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuDe", maChuDe)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static ChuDeModel GetByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChuDe_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan)
            );

            return dt.Rows.Count == 0 ? null : Map_GetByDuongDan(dt.Rows[0]);
        }

        public static int Luu(int maChuDe, string tenChuDe, string duongDan, int thuTu, bool kichHoat, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_ChuDe_Luu", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuDe", maChuDe),
                DBConnection.Param("@TenChuDe", tenChuDe),
                DBConnection.Param("@DuongDan", duongDan),
                DBConnection.Param("@ThuTu", thuTu),
                DBConnection.Param("@KichHoat", kichHoat),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Delete(int maChuDe, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_ChuDe_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuDe", maChuDe),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetAll thanh ChuDeModel.</summary>
        private static ChuDeModel Map_GetAll(DataRow r)
        {
            return new ChuDeModel
            {
                MaChuDe = Convert.ToInt32(r["MaChuDe"]),
                TenChuDe = r["TenChuDe"] == DBNull.Value ? null : r["TenChuDe"].ToString(),
                DuongDan = r["DuongDan"] == DBNull.Value ? null : r["DuongDan"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                SoTaiLieu = Convert.ToInt32(r["SoTaiLieu"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh ChuDeModel.</summary>
        private static ChuDeModel Map_GetById(DataRow r)
        {
            return new ChuDeModel
            {
                MaChuDe = Convert.ToInt32(r["MaChuDe"]),
                TenChuDe = r["TenChuDe"] == DBNull.Value ? null : r["TenChuDe"].ToString(),
                DuongDan = r["DuongDan"] == DBNull.Value ? null : r["DuongDan"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetByDuongDan thanh ChuDeModel.</summary>
        private static ChuDeModel Map_GetByDuongDan(DataRow r)
        {
            return new ChuDeModel
            {
                MaChuDe = Convert.ToInt32(r["MaChuDe"]),
                TenChuDe = r["TenChuDe"] == DBNull.Value ? null : r["TenChuDe"].ToString(),
                DuongDan = r["DuongDan"] == DBNull.Value ? null : r["DuongDan"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"])
            };
        }
    }
}
