using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot dong tong quan toan he thong cho man hinh Bao cao.
    /// </summary>
    public class ThongKeModel
    {
        public int SoChiNhanh { get; set; }
        public int SoTaiLieu { get; set; }
        /// <summary>BO DEM GHI SAN - dem ban sao con dung duoc.</summary>
        public int SoBanSao { get; set; }
        /// <summary>So ban sao dang tren ke. Suy ra, khong luu.</summary>
        public int SoTrenKe { get; set; }
        /// <summary>So quyen the nay dang giu. Suy ra tu fn_SoSachDangMuon.</summary>
        public int SoDangMuon { get; set; }
        public int SoDangLuanChuyen { get; set; }
        public int SoTheDangDung { get; set; }
        public int SoThuThu { get; set; }
        public int SoPhieuDangMuon { get; set; }
        public int SoQuaHan { get; set; }
        public int SoDatTruoc { get; set; }
        public int SoLuanChuyenDangChay { get; set; }
        public decimal PhiChuaThu { get; set; }
    }
}
