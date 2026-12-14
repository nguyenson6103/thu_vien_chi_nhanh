using System.Collections.Generic;
using System.Web.Script.Serialization;

namespace WebApp.Helpers
{
    /// <summary>
    /// Doi doi tuong C# thanh chuoi JSON cho hai handler .ashx: goi y khi go
    /// va API tra tu cong khai.
    ///
    /// DUNG JavaScriptSerializer CUA CHINH .NET FRAMEWORK, khong nap thu vien
    /// ngoai. Lop nay nam trong System.Web.Extensions.dll - mot phan cua
    /// .NET Framework 4.8, co san tren moi may co IIS, khong phai tai ve va
    /// khong phai chep DLL nao vao thu muc bin. Bai nop chi gom ma nguon nen
    /// them mot goi NuGet la them mot buoc phai lam truoc khi chay duoc.
    ///
    /// KHONG TU NOI CHUOI JSON BANG TAY. Mot dau nhay kep hoac mot dau gach
    /// nguoc trong nghia cua tu se lam vo ca chuoi JSON, va phia goi nhan
    /// duoc mot loi phan tich cu phap chu khong phai du lieu - ma loi do chi
    /// xuat hien voi dung nhung tu co ky tu do.
    /// </summary>
    public static class JsonHelper
    {
        private static readonly JavaScriptSerializer Bo = TaoBo();

        private static JavaScriptSerializer TaoBo()
        {
            JavaScriptSerializer js = new JavaScriptSerializer();

            // Mac dinh la 2 MB. Ket qua tra cuu mot tu khong bao gio toi muc
            // do, nhung dat ro rang thi khong phai doan.
            js.MaxJsonLength = 4 * 1024 * 1024;
            return js;
        }

        public static string Chuoi(object o)
        {
            return Bo.Serialize(o);
        }

        /// <summary>
        /// Phong bi loi dung chung cho ca hai handler.
        ///
        /// Phia goi luon nhan duoc cung mot hinh dang du lieu du thanh cong
        /// hay that bai, nen doan ma phia trinh duyet chi phai viet mot cach
        /// doc ket qua. Ma HTTP van la thu quyet dinh (200, 401, 429) - o day
        /// chi la loi giai thich kem theo.
        /// </summary>
        public static string Loi(string thongBao)
        {
            Dictionary<string, object> d = new Dictionary<string, object>();
            d["thanhCong"] = false;
            d["thongBao"] = thongBao ?? string.Empty;
            d["duLieu"] = null;
            return Chuoi(d);
        }

        public static string ThanhCong(object duLieu)
        {
            Dictionary<string, object> d = new Dictionary<string, object>();
            d["thanhCong"] = true;
            d["thongBao"] = string.Empty;
            d["duLieu"] = duLieu;
            return Chuoi(d);
        }
    }
}
