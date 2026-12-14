using System;
using System.Collections.Generic;
using System.Web;
using WebApp.DAL;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Tham so cau hinh he thong.
    ///
    /// MOI CON SO NGHIEP VU cua de tai nam o day, khong cam trong ma: han
    /// muc muon, so thang hieu luc the, muc phi tre, muc phi lam mat, so ngay
    /// giu sach cho nguoi dat truoc, so ngay mot luot dat truoc con hieu luc,
    /// so tai lieu moi trang tra cuu.
    ///
    /// Nho vay nguoi cham bai doi duoc chung tu man hinh quan tri de thu mot
    /// tinh huong, ma khong phai bien dich lai du an.
    /// </summary>
    public static class QuyDinhBLL
    {
        public const string MuonToiDa = "MUON_TOI_DA";
        public const string TheSoThang = "THE_SO_THANG";
        public const string PhiTreMoiNgay = "PHI_TRE_MOI_NGAY";
        public const string PhiMatMoiQuyen = "PHI_MAT_MOI_QUYEN";
        public const string DatGiuNgay = "DAT_GIU_NGAY";
        public const string DatHieuLucNgay = "DAT_HIEU_LUC_NGAY";
        public const string TrangCo = "TRANG_CO";

        private const string KHOA_CACHE = "_quydinh_cache";

        public static List<QuyDinhModel> GetAll()
        {
            return QuyDinhDAL.GetAll();
        }

        /// <summary>
        /// Doc mot tham so, co dem trong Cache cua ung dung.
        ///
        /// Vi sao dem: TRANG_CO duoc doc o MOI lan mo trang tra cuu, va
        /// MUON_TOI_DA duoc doc trong moi luot lap phieu. Khong dem thi moi
        /// lan tai trang la mot luot goi CSDL chi de lay mot con so khong doi.
        ///
        /// Cache bi XOA moi khi co ai sua tham so (xem ham Sua), nen no khong
        /// bao gio tra ve gia tri cu - day la diem quan trong: mot bo dem
        /// khong biet cach tu lam moi se lam man hinh quan tri "luu duoc ma
        /// khong co tac dung", va do la loai loi khong bao gi.
        /// </summary>
        public static int Lay(string khoa, int macDinh)
        {
            HttpContext ctx = HttpContext.Current;

            if (ctx != null && ctx.Cache != null)
            {
                object o = ctx.Cache[KHOA_CACHE + khoa];
                if (o != null) return Convert.ToInt32(o);
            }

            int giaTri = QuyDinhDAL.Lay(khoa, macDinh);

            if (ctx != null && ctx.Cache != null)
            {
                ctx.Cache.Insert(KHOA_CACHE + khoa, giaTri, null,
                                 DateTime.Now.AddMinutes(10),
                                 System.Web.Caching.Cache.NoSlidingExpiration);
            }

            return giaTri;
        }

        public static int Sua(string khoa, int giaTri, out string thongBao)
        {
            if (!Helpers.AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị sửa được tham số hệ thống.";
                return 0;
            }

            if (giaTri < 0)
            {
                thongBao = "Giá trị không được là số âm.";
                return 0;
            }

            int kq = QuyDinhDAL.Sua(khoa, giaTri, out thongBao);

            // Xoa dem NGAY sau khi ghi thanh cong, khong doi het han.
            if (kq > 0)
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx != null && ctx.Cache != null)
                    ctx.Cache.Remove(KHOA_CACHE + khoa);
            }

            return kq;
        }
    }
}
