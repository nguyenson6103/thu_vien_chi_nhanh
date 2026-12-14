using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Phi tra tre va phi lam mat tai lieu.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class PhiTreDAL
    {
        public static List<PhiTreModel> GetPaged(int? maChiNhanh, bool chiChuaThu, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_PhiTre_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@ChiChuaThu", chiChuaThu),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<PhiTreModel> ds = new List<PhiTreModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static int Thu(int maPhi, int? nguoiThu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_PhiTre_Thu", CommandType.StoredProcedure,
                DBConnection.Param("@MaPhi", maPhi),
                DBConnection.Param("@NguoiThu", nguoiThu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int GhiPhiMat(int maChiTiet, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_PhiTre_GhiPhiMat", CommandType.StoredProcedure,
                DBConnection.Param("@MaChiTiet", maChiTiet),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh PhiTreModel.</summary>
        private static PhiTreModel Map_GetPaged(DataRow r)
        {
            return new PhiTreModel
            {
                MaPhi = Convert.ToInt32(r["MaPhi"]),
                MaChiTiet = Convert.ToInt32(r["MaChiTiet"]),
                SoNgayTre = Convert.ToInt32(r["SoNgayTre"]),
                SoTien = Convert.ToDecimal(r["SoTien"]),
                LyDo = r["LyDo"] == DBNull.Value ? null : r["LyDo"].ToString(),
                DaThu = Convert.ToBoolean(r["DaThu"]),
                NgayThu = r["NgayThu"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgayThu"]),
                SoPhieu = r["SoPhieu"] == DBNull.Value ? null : r["SoPhieu"].ToString(),
                MaPhieu = Convert.ToInt32(r["MaPhieu"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString(),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                TenChiNhanhMuon = r["TenChiNhanhMuon"] == DBNull.Value ? null : r["TenChiNhanhMuon"].ToString(),
                NguoiThuTen = r["NguoiThuTen"] == DBNull.Value ? null : r["NguoiThuTen"].ToString()
            };
        }
    }
}
