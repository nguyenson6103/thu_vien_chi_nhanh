using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot dong "dau tai lieu nay dang co bao nhieu ban o chi nhanh nao".
    ///
    /// Day la ket qua the hien ro nhat tinh PHAN TAN cua de bai: cung mot
    /// dau sach, moi chi nhanh mot con so khac nhau, va ca ba con so
    /// (tren ke / dang cho muon / dang luan chuyen) deu suy ra tu so su kien.
    /// </summary>
    public class TonKhoChiNhanhModel
    {
        public int MaChiNhanh { get; set; }
        public string MaSo { get; set; }
        public string TenChiNhanh { get; set; }
        public string DiaChi { get; set; }
        public string GioMoCua { get; set; }
        /// <summary>So ban sao dang tren ke. Suy ra, khong luu.</summary>
        public int SoTrenKe { get; set; }
        /// <summary>So quyen the nay dang giu. Suy ra tu fn_SoSachDangMuon.</summary>
        public int SoDangMuon { get; set; }
        public int SoDangLuanChuyen { get; set; }
    }
}
