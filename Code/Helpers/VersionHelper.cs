using System;
using System.IO;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Chong cache cu cho file CSS/JS tinh. Trinh duyet thuong cache file
    /// .css/.js kha lau; neu sua xong ma khong doi URL thi nguoi dung van
    /// thay giao dien CU cho den khi tu bam Ctrl+F5. Gan "?v=thoi-gian-sua-
    /// file-lan-cuoi" vao sau URL buoc trinh duyet phai tai lai khi file
    /// thuc su thay doi, va KHONG can doi gi khi file khong doi (van dung
    /// duoc cache binh thuong).
    /// </summary>
    public static class VersionHelper
    {
        public static string Ver(string duongDanAo)
        {
            try
            {
                string path = HttpContext.Current.Server.MapPath(duongDanAo);
                DateTime sua = File.GetLastWriteTimeUtc(path);
                return sua.ToString("yyyyMMddHHmmss");
            }
            catch (Exception ex)
            {
                LogHelper.Loi(ex);
                return "1";
            }
        }
    }
}
