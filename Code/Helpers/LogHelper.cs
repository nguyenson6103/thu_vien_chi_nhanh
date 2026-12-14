using System;
using System.IO;
using System.Text;
using System.Web;
using System.Web.Hosting;

namespace WebApp.Helpers
{
    /// <summary>
    /// Ghi LOI THAT ra tep, thay cho Debug.WriteLine.
    ///
    /// Debug.WriteLine chi hien trong cua so Output cua Visual Studio luc dang
    /// debug; khi chay that (IIS) no khong ghi di dau ca, nen moi loi bi nuot
    /// trong khoi catch deu mat dau vet. Lop nay ghi vao
    /// ~/App_Data/Logs/yyyy-MM-dd.log (IIS khong phuc vu thu muc App_Data ra
    /// ngoai, nguoi dung khong tai duoc).
    ///
    /// Ghi: thoi gian, phuong thuc + DUONG DAN (khong ghi chuoi truy van va
    /// khong ghi noi dung bieu mau - co the chua mat khau/token), dia chi IP,
    /// va toan bo ngoai le kem ngoai le long ben trong.
    ///
    /// Khong bao gio nem ngoai le ra ngoai: ghi log hong thi bo qua, khong lam
    /// hong yeu cau dang xu ly. Moi tep ngay toi da 5 MB (de tranh day o dia),
    /// tep cu hon 30 ngay tu xoa. Ung dung can quyen ghi vao App_Data (tai
    /// khoan Application Pool); neu khong ghi duoc thi chi con Debug.
    /// </summary>
    public static class LogHelper
    {
        private const long DUNG_LUONG_TOI_DA = 5L * 1024 * 1024;
        private const int GIU_SO_NGAY = 30;

        private static readonly object khoa = new object();
        private static string ngayDaDon = string.Empty;

        /// <summary>Ghi mot ngoai le.</summary>
        public static void Loi(Exception ex)
        {
            Ghi("LOI", null, ex);
        }

        /// <summary>Ghi mot ngoai le kem ghi chu ngu canh (dang lam gi).</summary>
        public static void Loi(string nguCanh, Exception ex)
        {
            Ghi("LOI", nguCanh, ex);
        }

        private static void Ghi(string muc, string nguCanh, Exception ex)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine(ex);

                string thuMuc = HostingEnvironment.MapPath("~/App_Data/Logs");
                if (string.IsNullOrEmpty(thuMuc)) return;

                var sb = new StringBuilder();
                sb.Append('[').Append(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss")).Append("] ")
                  .Append(muc);

                string yeuCau = MoTaYeuCau();
                if (yeuCau.Length > 0) sb.Append(' ').Append(yeuCau);
                if (!string.IsNullOrEmpty(nguCanh)) sb.Append(" | ").Append(LamSach(nguCanh));
                sb.AppendLine();

                if (ex != null)
                {
                    // Thut dau dong cac dong tiep theo, de mot thong diep co xuong
                    // dong khong gia mao duoc mot muc log moi.
                    sb.Append("    ").AppendLine(ex.ToString().Replace("\r\n", "\n").Replace("\n", "\n    "));
                }
                sb.AppendLine("----");

                lock (khoa)
                {
                    Directory.CreateDirectory(thuMuc);

                    string tep = Path.Combine(thuMuc, DateTime.Now.ToString("yyyy-MM-dd") + ".log");
                    DonTepCu(thuMuc);

                    var fi = new FileInfo(tep);
                    if (fi.Exists && fi.Length > DUNG_LUONG_TOI_DA) return;

                    File.AppendAllText(tep, sb.ToString(), Encoding.UTF8);
                }
            }
            catch
            {
                // Ghi log khong duoc phep lam hong yeu cau.
            }
        }

        /// <summary>"GET /Pages/X.aspx IP=1.2.3.4" - khong co query string, khong co form.</summary>
        private static string MoTaYeuCau()
        {
            try
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.Request == null) return string.Empty;

                return ctx.Request.HttpMethod + " " + LamSach(ctx.Request.Url.AbsolutePath)
                       + " IP=" + LamSach(ctx.Request.UserHostAddress);
            }
            catch
            {
                // Request khong dung duoc (vi du luc Application_Start).
                return string.Empty;
            }
        }

        private static string LamSach(string s)
        {
            return string.IsNullOrEmpty(s) ? string.Empty : s.Replace('\r', ' ').Replace('\n', ' ');
        }

        /// <summary>Xoa tep log cu hon GIU_SO_NGAY, moi ngay don mot lan.</summary>
        private static void DonTepCu(string thuMuc)
        {
            string homNay = DateTime.Now.ToString("yyyy-MM-dd");
            if (ngayDaDon == homNay) return;
            ngayDaDon = homNay;

            foreach (string f in Directory.GetFiles(thuMuc, "*.log"))
            {
                if (File.GetLastWriteTime(f) < DateTime.Now.AddDays(-GIU_SO_NGAY))
                {
                    try { File.Delete(f); }
                    catch { }
                }
            }
        }
    }
}
