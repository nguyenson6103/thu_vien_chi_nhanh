using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot ban sao dang qua han chua tra, kem thong tin lien lac cua doc gia.
    /// Dinh nghia "qua han" chi co MOT ban - trong khung nhin vw_SachQuaHan.
    /// </summary>
    public class QuaHanModel
    {
        public int MaChiTiet { get; set; }
        public int MaPhieu { get; set; }
        public int MaBanSao { get; set; }
        public DateTime NgayHenTra { get; set; }
        public int SoNgayTre { get; set; }
        public int MaThe { get; set; }
        public int ChiNhanhMuon { get; set; }
        public string SoThe { get; set; }
        public string TenDocGia { get; set; }
        public string Email { get; set; }
        public string DienThoai { get; set; }
        public string TieuDe { get; set; }
        public string MaVach { get; set; }
    }
}
