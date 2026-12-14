using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot luot dat truoc mot DAU TAI LIEU (khong phai mot ban sao cu the).
    ///
    /// ChiNhanhLay la noi doc gia muon den nhan - mot bieu hien nua cua tinh
    /// phan tan: sach co the dang o chi nhanh khac va phai luan chuyen ve
    /// truoc khi giao.
    ///
    /// TrangThai: 1 dang cho - 2 da co sach - 3 da thanh phieu muon
    ///          - 4 het hieu luc - 5 doc gia huy.
    /// </summary>
    public class DatTruocModel
    {
        public int MaDatTruoc { get; set; }
        public int MaTaiLieu { get; set; }
        public int MaThe { get; set; }
        public int ChiNhanhLay { get; set; }
        public DateTime NgayDat { get; set; }
        public DateTime NgayHetHieuLuc { get; set; }
        public byte TrangThai { get; set; }
        public int MaPhieu { get; set; }
        public string TieuDe { get; set; }
        public string TacGia { get; set; }
        public string AnhBia { get; set; }
        public string TenChiNhanhLay { get; set; }
        public string SoPhieu { get; set; }
        public int ViTri { get; set; }
        public int SoTrenKeChiNhanhLay { get; set; }
        public string SoThe { get; set; }
        public string TenDocGia { get; set; }
        public string Email { get; set; }
        public string DienThoai { get; set; }
    }
}
