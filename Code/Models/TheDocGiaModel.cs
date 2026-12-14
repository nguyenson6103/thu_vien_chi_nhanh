using System;

namespace WebApp.Models
{
    /// <summary>
    /// The doc gia. Mot nguoi mot the (UQ_tblThe_User).
    ///
    /// TrangThai: 1 dang dung - 2 tam khoa - 3 het han.
    ///
    /// ConHieuLuc KHONG phai TrangThai = 1: no la ket qua cua
    /// fn_TheConHieuLuc, tuc la "dang dung VA chua qua NgayHetHan". Mot the
    /// mang TrangThai = 1 nhung da qua han thi ConHieuLuc = false, va do
    /// moi la dieu kien that de cho muon.
    /// </summary>
    public class TheDocGiaModel
    {
        public int MaThe { get; set; }
        public string SoThe { get; set; }
        public int UserID { get; set; }
        public int MaChiNhanhCap { get; set; }
        public DateTime NgayCap { get; set; }
        public DateTime NgayHetHan { get; set; }
        public byte TrangThai { get; set; }
        public string GhiChu { get; set; }
        public string HoTen { get; set; }
        public string Email { get; set; }
        public string DienThoai { get; set; }
        public bool TaiKhoanMo { get; set; }
        public string TenChiNhanh { get; set; }
        /// <summary>Dang dung VA chua qua han. Khac voi TrangThai = 1.</summary>
        public bool ConHieuLuc { get; set; }
        /// <summary>So quyen the nay dang giu. Suy ra tu fn_SoSachDangMuon.</summary>
        public int SoDangMuon { get; set; }
    }
}
