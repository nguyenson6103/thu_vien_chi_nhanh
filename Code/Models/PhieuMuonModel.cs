using System;

namespace WebApp.Models
{
    /// <summary>
    /// Dau phieu muon.
    ///
    /// ChiNhanhMuon la noi LAM THU TUC muon - khong nhat thiet la chi nhanh
    /// goc cua cac ban sao trong phieu, va cung khong nhat thiet la noi sach
    /// se duoc tra.
    ///
    /// TrangThai: 1 cho lay - 2 dang muon - 3 da tra het - 4 da huy.
    /// </summary>
    public class PhieuMuonModel
    {
        public int MaPhieu { get; set; }
        public string SoPhieu { get; set; }
        public int MaThe { get; set; }
        public int ChiNhanhMuon { get; set; }
        public DateTime NgayMuon { get; set; }
        public DateTime NgayHenTra { get; set; }
        public byte TrangThai { get; set; }
        public string GhiChu { get; set; }
        public string SoThe { get; set; }
        public string TenDocGia { get; set; }
        public int UserID { get; set; }
        public string TenChiNhanhMuon { get; set; }
        public int SoQuyen { get; set; }
        public int SoChuaTra { get; set; }
        public bool CoQuaHan { get; set; }

        /// <summary>Thu thu lap phieu (0 = doc gia tu dang ky tren web). Chi GetById tra.</summary>
        public int NguoiLap { get; set; }
        public string TenNguoiLap { get; set; }
    }
}
