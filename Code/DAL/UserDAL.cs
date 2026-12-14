using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Truy cap du lieu tai khoan.
    ///
    /// Ba vai tro Admin / ThuThu / DocGia. Rieng thu thu THUOC MOT CHI NHANH,
    /// va con so do la co so cua moi phep kiem pham vi tac nghiep - xem
    /// AuthGuard.RequireThuThuCuaChiNhanh.
    ///
    /// Chi ADO.NET, khong dung Entity Framework. Moi cau lenh la mot stored
    /// procedure voi tham so - tang nay KHONG NOI CHUOI SQL bao gio.
    /// </summary>
    public static class UserDAL
    {
        public static UserModel GetById(int userID)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_User_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID)
            );

            return dt.Rows.Count == 0 ? null : Map_GetById(dt.Rows[0]);
        }

        public static UserModel GetByUsername(string username)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_User_GetByUsername", CommandType.StoredProcedure,
                DBConnection.Param("@Username", username)
            );

            return dt.Rows.Count == 0 ? null : Map_GetByUsername(dt.Rows[0]);
        }

        public static List<UserModel> GetPaged(string tuKhoa, string vaiTro, int? maChiNhanh, int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTongSo = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_User_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@TuKhoa", tuKhoa),
                DBConnection.Param("@VaiTro", vaiTro),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTongSo
            );

            tongSo = pTongSo.Value == null || pTongSo.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTongSo.Value);

            List<UserModel> ds = new List<UserModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map_GetPaged(r));
            return ds;
        }

        public static int DangKy(string username, string passwordHash, string passwordSalt, string hoTen, string email, string dienThoai, string diaChi, DateTime? ngaySinh, int maChiNhanhCap, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_DangKy", CommandType.StoredProcedure,
                DBConnection.Param("@Username", username),
                DBConnection.Param("@PasswordHash", passwordHash),
                DBConnection.Param("@PasswordSalt", passwordSalt),
                DBConnection.Param("@HoTen", hoTen),
                DBConnection.Param("@Email", email),
                DBConnection.Param("@DienThoai", dienThoai),
                DBConnection.Param("@DiaChi", diaChi),
                DBConnection.Param("@NgaySinh", ngaySinh),
                DBConnection.Param("@MaChiNhanhCap", maChiNhanhCap),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Them(string username, string passwordHash, string passwordSalt, string hoTen, string email, string dienThoai, string vaiTro, int? maChiNhanh, bool kichHoat, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_Them", CommandType.StoredProcedure,
                DBConnection.Param("@Username", username),
                DBConnection.Param("@PasswordHash", passwordHash),
                DBConnection.Param("@PasswordSalt", passwordSalt),
                DBConnection.Param("@HoTen", hoTen),
                DBConnection.Param("@Email", email),
                DBConnection.Param("@DienThoai", dienThoai),
                DBConnection.Param("@VaiTro", vaiTro),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@KichHoat", kichHoat),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int SuaHoSo(int userID, string hoTen, string email, string dienThoai, string diaChi, DateTime? ngaySinh, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_SuaHoSo", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID),
                DBConnection.Param("@HoTen", hoTen),
                DBConnection.Param("@Email", email),
                DBConnection.Param("@DienThoai", dienThoai),
                DBConnection.Param("@DiaChi", diaChi),
                DBConnection.Param("@NgaySinh", ngaySinh),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int DoiMatKhau(int userID, string passwordHash, string passwordSalt, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_DoiMatKhau", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID),
                DBConnection.Param("@PasswordHash", passwordHash),
                DBConnection.Param("@PasswordSalt", passwordSalt),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int DoiVaiTro(int userID, string vaiTro, int? maChiNhanh, int nguoiThucHien, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_DoiVaiTro", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID),
                DBConnection.Param("@VaiTro", vaiTro),
                DBConnection.Param("@MaChiNhanh", maChiNhanh),
                DBConnection.Param("@NguoiThucHien", nguoiThucHien),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int DoiTrangThai(int userID, bool kichHoat, int nguoiThucHien, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_DoiTrangThai", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID),
                DBConnection.Param("@KichHoat", kichHoat),
                DBConnection.Param("@NguoiThucHien", nguoiThucHien),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        public static int Delete(int userID, int nguoiThucHien, out string thongBao)
        {
            SqlParameter pThongBao = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object o = DBConnection.ExecuteScalar(
                "sp_User_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@UserID", userID),
                DBConnection.Param("@NguoiThucHien", nguoiThucHien),
                pThongBao
            );

            thongBao = pThongBao.Value == null || pThongBao.Value == DBNull.Value
                       ? string.Empty : pThongBao.Value.ToString();

            return o == null || o == DBNull.Value
                   ? 0 : Convert.ToInt32(o);
        }

        /// <summary>Doi mot dong ket qua cua GetById thanh UserModel.</summary>
        private static UserModel Map_GetById(DataRow r)
        {
            return new UserModel
            {
                UserID = Convert.ToInt32(r["UserID"]),
                Username = r["Username"] == DBNull.Value ? null : r["Username"].ToString(),
                PasswordHash = r["PasswordHash"] == DBNull.Value ? null : r["PasswordHash"].ToString(),
                PasswordSalt = r["PasswordSalt"] == DBNull.Value ? null : r["PasswordSalt"].ToString(),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                DiaChi = r["DiaChi"] == DBNull.Value ? null : r["DiaChi"].ToString(),
                NgaySinh = r["NgaySinh"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgaySinh"]),
                VaiTro = r["VaiTro"] == DBNull.Value ? null : r["VaiTro"].ToString(),
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                MaThe = Convert.ToInt32(r["MaThe"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua GetByUsername thanh UserModel.</summary>
        private static UserModel Map_GetByUsername(DataRow r)
        {
            return new UserModel
            {
                UserID = Convert.ToInt32(r["UserID"]),
                Username = r["Username"] == DBNull.Value ? null : r["Username"].ToString(),
                PasswordHash = r["PasswordHash"] == DBNull.Value ? null : r["PasswordHash"].ToString(),
                PasswordSalt = r["PasswordSalt"] == DBNull.Value ? null : r["PasswordSalt"].ToString(),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                DiaChi = r["DiaChi"] == DBNull.Value ? null : r["DiaChi"].ToString(),
                NgaySinh = r["NgaySinh"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NgaySinh"]),
                VaiTro = r["VaiTro"] == DBNull.Value ? null : r["VaiTro"].ToString(),
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                MaThe = Convert.ToInt32(r["MaThe"]),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString()
            };
        }

        /// <summary>Doi mot dong ket qua cua GetPaged thanh UserModel.</summary>
        private static UserModel Map_GetPaged(DataRow r)
        {
            return new UserModel
            {
                UserID = Convert.ToInt32(r["UserID"]),
                Username = r["Username"] == DBNull.Value ? null : r["Username"].ToString(),
                HoTen = r["HoTen"] == DBNull.Value ? null : r["HoTen"].ToString(),
                Email = r["Email"] == DBNull.Value ? null : r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value ? null : r["DienThoai"].ToString(),
                VaiTro = r["VaiTro"] == DBNull.Value ? null : r["VaiTro"].ToString(),
                MaChiNhanh = Convert.ToInt32(r["MaChiNhanh"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                TenChiNhanh = r["TenChiNhanh"] == DBNull.Value ? null : r["TenChiNhanh"].ToString(),
                SoThe = r["SoThe"] == DBNull.Value ? null : r["SoThe"].ToString()
            };
        }
    }
}
