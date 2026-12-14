using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot DAU TAI LIEU - ban ghi thu muc, khong phai cuon sach vat ly.
    ///
    /// Phan biet ro: mot TaiLieuModel co nhieu BanSaoModel. Nguoi doc tim
    /// theo dau tai lieu, con viec muon tra thi lam tren tung ban sao.
    ///
    /// SoBanSao la BO DEM GHI SAN (dem ban sao con dung duoc), do trigger
    /// giu cho khop va sp_ThongKe_KiemTraBoDem doi soat.
    /// SoTrenKe thi KHONG luu - no suy ra tu so su kien moi lan doc.
    /// </summary>
    public class TaiLieuModel
    {
        public int MaTaiLieu { get; set; }
        public string MaISBN { get; set; }
        public string TieuDe { get; set; }
        public string TacGia { get; set; }
        public string NhaXuatBan { get; set; }
        public int? NamXuatBan { get; set; }
        public int MaLoai { get; set; }
        public int? MaChuDe { get; set; }
        public string TomTat { get; set; }
        public string AnhBia { get; set; }
        public bool KichHoat { get; set; }
        public DateTime NgayTao { get; set; }
        /// <summary>BO DEM GHI SAN - dem ban sao con dung duoc.</summary>
        public int SoBanSao { get; set; }
        public string TenLoai { get; set; }
        public int SoNgayMuon { get; set; }
        public int SoLanGiaHan { get; set; }
        public bool ChoMuonVeNha { get; set; }
        public string TenChuDe { get; set; }
        public string DuongDanChuDe { get; set; }
        /// <summary>So ban sao dang tren ke. Suy ra, khong luu.</summary>
        public int SoTrenKe { get; set; }
    }
}
