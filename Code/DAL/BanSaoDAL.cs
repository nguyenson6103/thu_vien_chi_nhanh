using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Ban sao vat ly. TANG NAY KHONG TU SUY RA VI TRI:
    /// moi ham doc deu di qua vw_BanSaoDayDu, tuc la qua fn_ViTriBanSao -
    /// noi duy nhat dinh nghia "cuon nay dang o dau, trang thai gi".
    ///
    /// GhiSuKienTrangThai la duong DUY NHAT de bao mat hoac thanh ly: cach
    /// do la GHI THEM mot dong vao so su kien, khong phai sua tblBanSao.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class BanSaoDAL
    {
        public static BanSaoModel GetById(int maBanSao)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_BanSao_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaBanSao", maBanSao)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static BanSaoModel GetByMaVach(string maVach)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_BanSao_GetByMaVach", CommandType.StoredProcedure,
                DBConnection.Param("@MaVach", maVach)
            );

            return dt.Rows.Count == 0 ? null : Map_GetByMaVach(dt.Rows[0]);
        }

        public static List<BanSaoModel> GetPaged(string tuKhoa, int? maChiNhanh, byte? trangThai, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_BanSao_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@TuKhoa", tuKhoa),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<BanSaoModel> ds = new List<BanSaoModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static List<BanSaoModel> GetTheoTaiLieu(int maTaiLieu)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_BanSao_GetTheoTaiLieu", CommandType.StoredProcedure,
                DBConnection.Param("@MaTaiLieu", maTaiLieu)
            );

            List<BanSaoModel> ds = new List<BanSaoModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetTheoTaiLieu(r));
            return ds;
        }

        public static List<SuKienBanSaoModel> NhatKy(int maBanSao)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_BanSao_NhatKy", CommandType.StoredProcedure,
                DBConnection.Param("@MaBanSao", maBanSao)
            );

            List<SuKienBanSaoModel> ds = new List<SuKienBanSaoModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_NhatKy(r));
            return ds;
        }

        public static int Insert(string maVach, int maTaiLieu, int maChiNhanhGoc, string tinhTrang, int? nguoiGhi, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_BanSao_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@MaVach", maVach),
                DBConnection.Param("@MaTaiLieu", maTaiLieu),
                DBConnection.Param("@MaChiNhanhGoc", maChiNhanhGoc),
                DBConnection.Param("@TinhTrang", tinhTrang),
                DBConnection.Param("@NguoiGhi", nguoiGhi),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int GhiSuKienTrangThai(int maBanSao, byte loaiSuKien, int? nguoiGhi, string ghiChu, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_BanSao_GhiSuKienTrangThai", CommandType.StoredProcedure,
                DBConnection.Param("@MaBanSao", maBanSao),
                DBConnection.Param("@LoaiSuKien", loaiSuKien),
                DBConnection.Param("@NguoiGhi", nguoiGhi),
                DBConnection.Param("@GhiChu", ghiChu),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Delete(int maBanSao, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_BanSao_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaBanSao", maBanSao),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh BanSaoModel.</summary>
        private static BanSaoModel Map_GetById(DataRow r)
        {
            return new BanSaoModel
            {
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaChiNhanhGoc = Convert.ToInt32(r["MaChiNhanhGoc"]),
                MaChiNhanhHienTai = Convert.ToInt32(r["MaChiNhanhHienTai"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                ChoMuonDuoc = Convert.ToBoolean(r["ChoMuonDuoc"]),
                ConDungDuoc = Convert.ToBoolean(r["ConDungDuoc"]),
                ThoiDiemCuoi = r["ThoiDiemCuoi"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["ThoiDiemCuoi"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                TenChiNhanhGoc = r["TenChiNhanhGoc"] == DBNull.Value ? null : r["TenChiNhanhGoc"].ToString(),
                TenChiNhanhHienTai = r["TenChiNhanhHienTai"] == DBNull.Value ? null : r["TenChiNhanhHienTai"].ToString(),
                NgayNhap = Convert.ToDateTime(r["NgayNhap"]),
                TinhTrang = r["TinhTrang"] == DBNull.Value ? null : r["TinhTrang"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua GetByMaVach thanh BanSaoModel.</summary>
        private static BanSaoModel Map_GetByMaVach(DataRow r)
        {
            return new BanSaoModel
            {
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaChiNhanhGoc = Convert.ToInt32(r["MaChiNhanhGoc"]),
                MaChiNhanhHienTai = Convert.ToInt32(r["MaChiNhanhHienTai"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                ChoMuonDuoc = Convert.ToBoolean(r["ChoMuonDuoc"]),
                ConDungDuoc = Convert.ToBoolean(r["ConDungDuoc"]),
                ThoiDiemCuoi = r["ThoiDiemCuoi"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["ThoiDiemCuoi"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                TacGia = r["TacGia"] == DBNull.Value ? null : r["TacGia"].ToString(),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                TenChiNhanhGoc = r["TenChiNhanhGoc"] == DBNull.Value ? null : r["TenChiNhanhGoc"].ToString(),
                TenChiNhanhHienTai = r["TenChiNhanhHienTai"] == DBNull.Value ? null : r["TenChiNhanhHienTai"].ToString(),
                NgayNhap = Convert.ToDateTime(r["NgayNhap"]),
                TinhTrang = r["TinhTrang"] == DBNull.Value ? null : r["TinhTrang"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh BanSaoModel.</summary>
        private static BanSaoModel Map_GetPaged(DataRow r)
        {
            return new BanSaoModel
            {
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaChiNhanhGoc = Convert.ToInt32(r["MaChiNhanhGoc"]),
                MaChiNhanhHienTai = Convert.ToInt32(r["MaChiNhanhHienTai"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                ChoMuonDuoc = Convert.ToBoolean(r["ChoMuonDuoc"]),
                ConDungDuoc = Convert.ToBoolean(r["ConDungDuoc"]),
                ThoiDiemCuoi = r["ThoiDiemCuoi"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["ThoiDiemCuoi"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                TenChiNhanhGoc = r["TenChiNhanhGoc"] == DBNull.Value ? null : r["TenChiNhanhGoc"].ToString(),
                TenChiNhanhHienTai = r["TenChiNhanhHienTai"] == DBNull.Value ? null : r["TenChiNhanhHienTai"].ToString(),
                NgayNhap = Convert.ToDateTime(r["NgayNhap"]),
                TinhTrang = r["TinhTrang"] == DBNull.Value ? null : r["TinhTrang"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua GetTheoTaiLieu thanh BanSaoModel.</summary>
        private static BanSaoModel Map_GetTheoTaiLieu(DataRow r)
        {
            return new BanSaoModel
            {
                MaBanSao = Convert.ToInt32(r["MaBanSao"]),
                MaVach = r["MaVach"] == DBNull.Value ? null : r["MaVach"].ToString(),
                MaTaiLieu = Convert.ToInt32(r["MaTaiLieu"]),
                MaChiNhanhGoc = Convert.ToInt32(r["MaChiNhanhGoc"]),
                MaChiNhanhHienTai = Convert.ToInt32(r["MaChiNhanhHienTai"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                ChoMuonDuoc = Convert.ToBoolean(r["ChoMuonDuoc"]),
                ConDungDuoc = Convert.ToBoolean(r["ConDungDuoc"]),
                ThoiDiemCuoi = r["ThoiDiemCuoi"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["ThoiDiemCuoi"]),
                TieuDe = r["TieuDe"] == DBNull.Value ? null : r["TieuDe"].ToString(),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                TenLoai = r["TenLoai"] == DBNull.Value ? null : r["TenLoai"].ToString(),
                TenChiNhanhGoc = r["TenChiNhanhGoc"] == DBNull.Value ? null : r["TenChiNhanhGoc"].ToString(),
                TenChiNhanhHienTai = r["TenChiNhanhHienTai"] == DBNull.Value ? null : r["TenChiNhanhHienTai"].ToString(),
                NgayNhap = Convert.ToDateTime(r["NgayNhap"]),
                TinhTrang = r["TinhTrang"] == DBNull.Value ? null : r["TinhTrang"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua NhatKy thanh SuKienBanSaoModel.</summary>
        private static SuKienBanSaoModel Map_NhatKy(DataRow r)
        {
            return new SuKienBanSaoModel
            {
                MaSuKien = Convert.ToInt64(r["MaSuKien"]),
                LoaiSuKien = Convert.ToByte(r["LoaiSuKien"]),
                ThoiDiem = Convert.ToDateTime(r["ThoiDiem"]),
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                MaSoChiNhanh = r["MaSoChiNhanh"] == DBNull.Value ? null : r["MaSoChiNhanh"].ToString(),
                GhiChu = r["GhiChu"] == DBNull.Value ? null : r["GhiChu"].ToString(),
                NguoiGhiTen = r["NguoiGhiTen"] == DBNull.Value ? null : r["NguoiGhiTen"].ToString(),
                MaChiTiet = Convert.ToInt32(r["MaChiTiet"]),
                MaLuanChuyen = Convert.ToInt32(r["MaLuanChuyen"]),
                SoPhieu = r["SoPhieu"] == DBNull.Value ? null : r["SoPhieu"].ToString(),
                TenDocGia = r["TenDocGia"] == DBNull.Value ? null : r["TenDocGia"].ToString()
            };
        }
    }
}
