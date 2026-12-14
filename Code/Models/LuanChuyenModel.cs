using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot lenh luan chuyen mot ban sao giua hai chi nhanh.
    ///
    /// Sinh ra theo hai duong: TU DONG khi mot cuon duoc tra o chi nhanh
    /// khac chi nhanh goc (sp_PhieuMuon_NhanTra tao), hoac do thu thu tu tao
    /// de dieu sach dap ung mot luot dat truoc.
    ///
    /// TrangThai: 1 cho gui - 2 dang tren duong - 3 da nhan - 4 da huy.
    /// </summary>
    public class LuanChuyenModel
    {
        public int MaLuanChuyen { get; set; }
        public int MaBanSao { get; set; }
        public int ChiNhanhTu { get; set; }
        public int ChiNhanhDen { get; set; }
        public DateTime NgayTao { get; set; }
        public DateTime? NgayGui { get; set; }
        public DateTime? NgayNhan { get; set; }
        public byte TrangThai { get; set; }
        public string GhiChu { get; set; }
        public string MaVach { get; set; }
        public string TieuDe { get; set; }
        public string TenChiNhanhTu { get; set; }
        public string TenChiNhanhDen { get; set; }
        public string NguoiTaoTen { get; set; }
        public int SoNgay { get; set; }
    }
}
