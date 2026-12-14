using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot chi nhanh thu vien.
    ///
    /// Bon con so SoTrenKe / SoDangMuon / SoThuThu / SoTheCap chi co gia tri
    /// khi doc qua sp_ChiNhanh_GetTongQuan; doc qua sp_ChiNhanh_GetAll thi
    /// chung bang 0. Chung KHONG phai cot luu trong bang - SoTrenKe va
    /// SoDangMuon duoc suy ra tu so su kien qua fn_ViTriBanSao.
    /// </summary>
    public class ChiNhanhModel
    {
        public int MaChiNhanh { get; set; }
        public string MaSo { get; set; }
        public string TenChiNhanh { get; set; }
        public string DiaChi { get; set; }
        public string DienThoai { get; set; }
        public string GioMoCua { get; set; }
        public bool KichHoat { get; set; }
        /// <summary>So ban sao dang tren ke. Suy ra, khong luu.</summary>
        public int SoTrenKe { get; set; }
        /// <summary>So quyen the nay dang giu. Suy ra tu fn_SoSachDangMuon.</summary>
        public int SoDangMuon { get; set; }
        public int SoThuThu { get; set; }
        public int SoTheCap { get; set; }
        public DateTime NgayTao { get; set; }
    }
}
