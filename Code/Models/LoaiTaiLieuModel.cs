using System;

namespace WebApp.Models
{
    /// <summary>
    /// Loai tai lieu, KEM QUY TAC MUON RIENG cua loai do.
    ///
    /// De bai noi ro "dau sach, bao, tap chi", va ba loai nay muon khac nhau:
    /// bao thuong chi doc tai cho. Vi vay so ngay muon va so lan gia han la
    /// THUOC TINH CUA LOAI, khong phai mot con so cam trong ma.
    ///
    /// ChoMuonVeNha = false thi SoNgayMuon PHAI bang 0 - hai cot khong duoc
    /// noi hai chuyen khac nhau (rang buoc CK_tblLoai_HopLe).
    /// </summary>
    public class LoaiTaiLieuModel
    {
        public int MaLoai { get; set; }
        public string TenLoai { get; set; }
        public int SoNgayMuon { get; set; }
        public int SoLanGiaHan { get; set; }
        public bool ChoMuonVeNha { get; set; }
        public bool KichHoat { get; set; }
    }
}
