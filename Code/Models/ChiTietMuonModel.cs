using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot ban sao trong mot phieu muon.
    ///
    /// ChiNhanhTra la CHO THE HIEN NGHIEP VU TRUNG TAM cua de bai: no co the
    /// khac ChiNhanhMuon cua phieu. Cot nay rong khi chua tra - va do la
    /// nullable that su, khong phai thieu sot: nhet 0 vao day la khai bao
    /// chi nhanh so 0.
    ///
    /// TrangThai: 1 dang muon - 2 da tra - 3 bao mat.
    /// </summary>
    public class ChiTietMuonModel
    {
        public int MaChiTiet { get; set; }
        public int MaPhieu { get; set; }
        public int MaBanSao { get; set; }
        public DateTime NgayHenTra { get; set; }
        public int SoLanGiaHan { get; set; }
        public DateTime? NgayTra { get; set; }
        /// <summary>Noi DA nhan tra - co the khac ChiNhanhMuon. Rong khi chua tra.</summary>
        public int? ChiNhanhTra { get; set; }
        public byte TrangThai { get; set; }
        public string MaVach { get; set; }
        public int MaTaiLieu { get; set; }
        public string TieuDe { get; set; }
        public string TacGia { get; set; }
        public string TenLoai { get; set; }
        public int GiaHanToiDa { get; set; }
        public string TenChiNhanhGoc { get; set; }
        public string TenChiNhanhTra { get; set; }
        /// <summary>Chi nhanh cuon sach DANG O. Suy ra tu su kien moi nhat.</summary>
        public int MaChiNhanhHienTai { get; set; }
        public byte TrangThaiBanSao { get; set; }
        public string TenChiNhanhHienTai { get; set; }
        public int SoNgayTre { get; set; }
        public decimal PhiTre { get; set; }
        public bool DaThuPhi { get; set; }
    }
}
