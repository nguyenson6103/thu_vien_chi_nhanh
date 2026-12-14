using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot tham so cau hinh. Moi con so nghiep vu cua he thong nam o day:
    /// han muc muon, so ngay hieu luc the, muc phi tre, so ngay giu sach cho
    /// nguoi dat truoc.
    /// </summary>
    public class QuyDinhModel
    {
        public string Khoa { get; set; }
        public int GiaTri { get; set; }
        public string MoTa { get; set; }
    }
}
