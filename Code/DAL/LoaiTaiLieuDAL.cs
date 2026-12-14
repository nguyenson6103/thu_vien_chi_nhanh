using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Loai tai lieu, kem quy tac muon rieng cua tung loai.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class LoaiTaiLieuDAL
    {
        public static List<LoaiTaiLieuModel> GetAll(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LoaiTaiLieu_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat)
            );

            List<LoaiTaiLieuModel> ds = new List<LoaiTaiLieuModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetAll(r));
            return ds;
        }

        public static LoaiTaiLieuModel GetById(int maLoai)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LoaiTaiLieu_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", maLoai)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static int Luu(int maLoai, string tenLoai, int soNgayMuon, int soLanGiaHan, bool choMuonVeNha, bool kichHoat, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_LoaiTaiLieu_Luu", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", maLoai),
                DBConnection.Param("@TenLoai", tenLoai),
                DBConnection.Param("@SoNgayMuon", soNgayMuon),
                DBConnection.Param("@SoLanGiaHan", soLanGiaHan),
                DBConnection.Param("@ChoMuonVeNha", choMuonVeNha),
                DBConnection.Param("@KichHoat", kichHoat),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Delete(int maLoai, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_LoaiTaiLieu_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", maLoai),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetAll thanh LoaiTaiLieuModel.</summary>
        private static LoaiTaiLieuModel Map_GetAll(DataRow r)
        {
            return new LoaiTaiLieuModel
            {
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                SoNgayMuon = Convert.ToInt32(r["SoNgayMuon"]),
                SoLanGiaHan = Convert.ToInt32(r["SoLanGiaHan"]),
                ChoMuonVeNha = Convert.ToBoolean(r["ChoMuonVeNha"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"])
            };
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh LoaiTaiLieuModel.</summary>
        private static LoaiTaiLieuModel Map_GetById(DataRow r)
        {
            return new LoaiTaiLieuModel
            {
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                SoNgayMuon = Convert.ToInt32(r["SoNgayMuon"]),
                SoLanGiaHan = Convert.ToInt32(r["SoLanGiaHan"]),
                ChoMuonVeNha = Convert.ToBoolean(r["ChoMuonVeNha"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"])
            };
        }
    }
}
