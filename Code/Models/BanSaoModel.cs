using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot BAN SAO VAT LY - mot cuon cu the, co ma vach rieng.
    ///
    /// HAI CHI NHANH, HAI Y NGHIA KHAC NHAU:
    ///   MaChiNhanhGoc      - noi cuon nay THUOC VE. Khong doi khi sach di
    ///                        luan chuyen; day la dia chi nha.
    ///   MaChiNhanhHienTai  - noi cuon nay DANG O. Suy ra tu su kien moi
    ///                        nhat trong tblSuKienBanSao.
    ///
    /// Hai gia tri nay KHAC NHAU chinh la luc de bai xay ra: doc gia muon o
    /// chi nhanh nay, tra o chi nhanh khac.
    ///
    /// TrangThai: 0 chua nhap kho - 1 tren ke - 2 dang cho muon
    ///          - 3 dang luan chuyen - 4 da mat - 5 da thanh ly.
    /// Ca TrangThai, ChoMuonDuoc va ConDungDuoc deu KHONG phai cot luu:
    /// chung do fn_ViTriBanSao suy ra, nen khong the lech voi nhat ky.
    /// </summary>
    public class BanSaoModel
    {
        public int MaBanSao { get; set; }
        public string MaVach { get; set; }
        public int MaTaiLieu { get; set; }
        /// <summary>Chi nhanh cuon sach THUOC VE. Khong doi khi luan chuyen.</summary>
        public int MaChiNhanhGoc { get; set; }
        /// <summary>Chi nhanh cuon sach DANG O. Suy ra tu su kien moi nhat.</summary>
        public int MaChiNhanhHienTai { get; set; }
        public byte TrangThai { get; set; }
        /// <summary>Dang tren ke, cho muon duoc. Suy ra, khong luu.</summary>
        public bool ChoMuonDuoc { get; set; }
        /// <summary>Chua mat va chua thanh ly. Suy ra, khong luu.</summary>
        public bool ConDungDuoc { get; set; }
        public DateTime? ThoiDiemCuoi { get; set; }
        public string TieuDe { get; set; }
        public string TacGia { get; set; }
        public int MaLoai { get; set; }
        public string TenLoai { get; set; }
        public string TenChiNhanhGoc { get; set; }
        public string TenChiNhanhHienTai { get; set; }
        public DateTime NgayNhap { get; set; }
        public string TinhTrang { get; set; }
    }
}
