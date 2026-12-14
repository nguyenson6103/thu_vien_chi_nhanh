using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot khoan phi tra tre hoac lam mat tai lieu. Muc phi lay tu tblQuyDinh
    /// nen sua duoc tu man hinh quan tri, khong cam trong ma.
    /// </summary>
    public class PhiTreModel
    {
        public int MaPhi { get; set; }
        public int MaChiTiet { get; set; }
        public int SoNgayTre { get; set; }
        public decimal SoTien { get; set; }
        public string LyDo { get; set; }
        public bool DaThu { get; set; }
        public DateTime? NgayThu { get; set; }
        public string SoPhieu { get; set; }
        public int MaPhieu { get; set; }
        public string SoThe { get; set; }
        public string TenDocGia { get; set; }
        public string TieuDe { get; set; }
        public string MaVach { get; set; }
        public string TenChiNhanhMuon { get; set; }
        public string NguoiThuTen { get; set; }
    }
}
