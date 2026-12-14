using System;

namespace WebApp.Models
{
    /// <summary>
    /// MOT CHO LECH giua bo dem ghi san va du lieu goc.
    ///
    /// Danh sach nay RONG la trang thai binh thuong. Co dong nghia la mot
    /// trigger da bo sot mot duong ghi - va do la loai loi khong bao gio tu
    /// bao: khong ngoai le, khong dong nao trong nhat ky, chi la hai con so
    /// khac nhau o hai man hinh.
    /// </summary>
    public class BoDemLechModel
    {
        public string BoDem { get; set; }
        public int Ma { get; set; }
        public string Ten { get; set; }
        /// <summary>Con so bo dem dang luu trong bang.</summary>
        public int GiaTriLuu { get; set; }
        /// <summary>Con so dem lai duoc tu du lieu goc.</summary>
        public int GiaTriDung { get; set; }
    }
}
