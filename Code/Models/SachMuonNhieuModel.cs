using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot dong trong bang tai lieu duoc muon nhieu nhat.
    /// </summary>
    public class SachMuonNhieuModel
    {
        public int MaTaiLieu { get; set; }
        public string TieuDe { get; set; }
        public string TacGia { get; set; }
        public string TenLoai { get; set; }
        /// <summary>BO DEM GHI SAN - dem ban sao con dung duoc.</summary>
        public int SoBanSao { get; set; }
        public int SoLanMuon { get; set; }
    }
}
