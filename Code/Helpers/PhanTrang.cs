using System;
using System.Text;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Sinh day so trang cho nhung danh sach PHAN TRANG DUOI CSDL.
    ///
    /// Moi trang o day chi cam mot trang du lieu trong tay - thu tuc da lam
    /// phep OFFSET/FETCH roi - nen khong dung duoc phan trang san cua
    /// GridView: no cho rang minh dang giu ca tap du lieu.
    ///
    /// Day so la LIEN KET THUONG (the a voi dia chi), khong phai postback.
    /// Nho vay moi trang co mot dia chi rieng: chia se duoc, mo tab moi duoc,
    /// va nut Lui cua trinh duyet chay dung. Mot danh sach phan trang bang
    /// postback thi bam Lui se ra hop thoai "gui lai bieu mau".
    /// </summary>
    public static class PhanTrang
    {
        /// <summary>So nut so hien hai ben trang dang xem.</summary>
        private const int BEN_CANH = 2;

        /// <summary>
        /// <paramref name="duongCoSan"/> la dia chi da co san cac tham so
        /// khac, KHONG co tham so trang, va da co dau ? hoac &amp; o cuoi.
        /// Vi du: "DanhSachTu.aspx?td=anh-viet&amp;chu=b&amp;".
        /// </summary>
        public static string Sinh(int trang, int tongSo, int coTrang,
                                  string duongCoSan)
        {
            if (coTrang < 1) coTrang = 30;
            int soTrang = (tongSo + coTrang - 1) / coTrang;

            // Mot trang thi khong can day so. Hien mot nut "1" don doc chi
            // lam nguoi doc tuong con trang khac de bam.
            if (soTrang <= 1) return string.Empty;

            if (trang < 1) trang = 1;
            if (trang > soTrang) trang = soTrang;

            StringBuilder sb = new StringBuilder();

            if (trang > 1) sb.Append(Nut(duongCoSan, trang - 1, "‹ Trước", false));

            int dau = Math.Max(1, trang - BEN_CANH);
            int cuoi = Math.Min(soTrang, trang + BEN_CANH);

            if (dau > 1)
            {
                sb.Append(Nut(duongCoSan, 1, "1", false));
                if (dau > 2) sb.Append("<span class=\"tong\">…</span>");
            }

            for (int i = dau; i <= cuoi; i++)
                sb.Append(Nut(duongCoSan, i, i.ToString(), i == trang));

            if (cuoi < soTrang)
            {
                if (cuoi < soTrang - 1) sb.Append("<span class=\"tong\">…</span>");
                sb.Append(Nut(duongCoSan, soTrang, soTrang.ToString(), false));
            }

            if (trang < soTrang)
                sb.Append(Nut(duongCoSan, trang + 1, "Sau ›", false));

            return sb.ToString();
        }

        private static string Nut(string duong, int trang, string chu, bool dangO)
        {
            return "<a class=\"btn btn-nho" + (dangO ? " dang-o" : "")
                 + "\" href=\""
                 + HttpUtility.HtmlAttributeEncode(duong + "trang=" + trang)
                 + "\">" + HttpUtility.HtmlEncode(chu) + "</a>";
        }

        /// <summary>
        /// Cau "Hien 31-60 trong tong so 148".
        ///
        /// Con so nay khong chi de trang tri: no la cach duy nhat de nguoi
        /// dung biet danh sach RONG that hay chi la trang nay rong. Mot bang
        /// trong khong kem con so nao trong y het nhu mot trang bi hong.
        /// </summary>
        public static string TomTat(int trang, int tongSo, int coTrang, int soDong)
        {
            if (tongSo == 0) return "Không có kết quả nào.";
            if (coTrang < 1) coTrang = 30;

            int tu = (trang - 1) * coTrang + 1;
            int den = tu + soDong - 1;

            if (soDong == 0) return "Trang này không có dòng nào (tổng "
                                  + HienThi.So(tongSo) + ").";

            return "Hiển thị " + tu + "–" + den + " trong tổng số "
                 + HienThi.So(tongSo) + ".";
        }

        /// <summary>
        /// Doc so trang tu chuoi truy van. Gia tri hong hoac am deu ve 1 -
        /// chuoi nay den tu dia chi nen khong duoc tin.
        /// </summary>
        public static int DocTrang(HttpRequest yeuCau)
        {
            int t;
            if (!int.TryParse(yeuCau.QueryString["trang"], out t) || t < 1)
                return 1;

            // Chan tren de mot dia chi "?trang=999999999" khong bat CSDL
            // nhay qua mot khoang khong lo roi tra ve rong.
            return t > 100000 ? 1 : t;
        }
    }
}
