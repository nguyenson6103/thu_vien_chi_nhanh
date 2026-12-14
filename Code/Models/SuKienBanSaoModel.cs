using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot dong trong SO SU KIEN CHI-THEM cua mot ban sao.
    ///
    /// LoaiSuKien: 1 nhap kho - 2 cho muon - 3 nhan tra - 4 gui luan chuyen
    ///           - 5 nhan luan chuyen - 6 bao mat - 7 thanh ly.
    ///
    /// Bang nay khong bao gio bi sua hay xoa (trigger
    /// trg_SuKienBanSao_ChiThem chan ca hai lenh o muc CSDL), nen day la
    /// nguon duy nhat tra loi duoc "cuon sach nay da di nhung dau".
    /// </summary>
    public class SuKienBanSaoModel
    {
        public long MaSuKien { get; set; }
        public byte LoaiSuKien { get; set; }
        public DateTime ThoiDiem { get; set; }
        public int MaChiNhanh { get; set; }
        public string TenChiNhanh { get; set; }
        public string MaSoChiNhanh { get; set; }
        public string GhiChu { get; set; }
        public string NguoiGhiTen { get; set; }
        public int MaChiTiet { get; set; }
        public int MaLuanChuyen { get; set; }
        public string SoPhieu { get; set; }
        public string TenDocGia { get; set; }
    }
}
