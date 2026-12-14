using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot tai khoan. Ba vai tro: Admin, ThuThu, DocGia.
    ///
    /// MaChiNhanh = 0 nghia la KHONG THUOC CHI NHANH NAO - dung cho quan tri
    /// vien (lam duoc o moi chi nhanh) va doc gia (giao dich o dau cung
    /// duoc). Chi thu thu moi bat buoc thuoc mot chi nhanh, va con so do la
    /// co so cua AuthGuard.RequireThuThuCuaChiNhanh.
    ///
    /// MaThe = 0 nghia la tai khoan nay khong co the doc gia.
    /// </summary>
    public class UserModel
    {
        public int UserID { get; set; }
        public string Username { get; set; }
        public string PasswordHash { get; set; }
        public string PasswordSalt { get; set; }
        public string HoTen { get; set; }
        public string Email { get; set; }
        public string DienThoai { get; set; }
        public string DiaChi { get; set; }
        public DateTime? NgaySinh { get; set; }
        public string VaiTro { get; set; }
        public int MaChiNhanh { get; set; }
        public bool KichHoat { get; set; }
        public DateTime NgayTao { get; set; }
        public string TenChiNhanh { get; set; }
        public int MaThe { get; set; }
        public string SoThe { get; set; }
    }
}
