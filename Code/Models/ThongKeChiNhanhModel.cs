using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot dong thong ke theo chi nhanh.
    ///
    /// SoNhanTraHo la con so dang chu y nhat: so lan chi nhanh nay nhan tra
    /// mot cuon THUOC CHI NHANH KHAC. No do truc tiep muc do "phan tan" cua
    /// he thong - bang 0 o moi chi nhanh nghia la chuc nang chinh cua de bai
    /// chua he duoc dung den.
    /// </summary>
    public class ThongKeChiNhanhModel
    {
        public int MaChiNhanh { get; set; }
        public string MaSo { get; set; }
        public string TenChiNhanh { get; set; }
        /// <summary>So ban sao dang tren ke. Suy ra, khong luu.</summary>
        public int SoTrenKe { get; set; }
        /// <summary>So quyen the nay dang giu. Suy ra tu fn_SoSachDangMuon.</summary>
        public int SoDangMuon { get; set; }
        public int SoPhieu { get; set; }
        public int SoQuaHan { get; set; }
        /// <summary>So lan nhan tra ho chi nhanh khac - do muc do phan tan.</summary>
        public int SoNhanTraHo { get; set; }
    }
}
