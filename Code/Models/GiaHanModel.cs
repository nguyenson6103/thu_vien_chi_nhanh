using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot lan gia han. Ghi lai TUNG LAN chu khong chi dem so lan: khi co
    /// tranh chap ve ngay hen tra thi phai tra loi duoc "ai gia han, luc
    /// nao, tu ngay nao sang ngay nao".
    /// </summary>
    public class GiaHanModel
    {
        public int MaGiaHan { get; set; }
        public int MaChiTiet { get; set; }
        public DateTime NgayGiaHan { get; set; }
        public DateTime HenTraCu { get; set; }
        public DateTime HenTraMoi { get; set; }
        public string NguoiGiaHanTen { get; set; }
    }
}
