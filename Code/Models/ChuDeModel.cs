using System;

namespace WebApp.Models
{
    /// <summary>
    /// Chu de / linh vuc cua tai lieu. DuongDan la dang khong dau dung tren
    /// dia chi trang tra cuu.
    /// </summary>
    public class ChuDeModel
    {
        public int MaChuDe { get; set; }
        public string TenChuDe { get; set; }
        public string DuongDan { get; set; }
        public int ThuTu { get; set; }
        public bool KichHoat { get; set; }
        public int SoTaiLieu { get; set; }
    }
}
