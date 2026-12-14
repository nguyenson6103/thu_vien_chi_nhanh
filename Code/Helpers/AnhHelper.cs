using System;
using System.IO;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Nhan mot tep anh nguoi dung tai len va cat giu no.
    ///
    /// ==================================================================
    /// BON PHEP KIEM, VA KHONG PHEP NAO THUA
    /// ==================================================================
    ///
    ///   1. PHAN MO RONG. Chi .jpg, .jpeg, .png, .gif. De lot mot ".aspx"
    ///      xuong thu muc web la trao cho nguoi tai len quyen chay ma tren
    ///      may chu.
    ///   2. DUNG LUONG. Toi da 2 MB. Web.config da dat maxRequestLength,
    ///      nhung do la muc chan cua ca yeu cau; phep kiem o day cho ra mot
    ///      cau tieng Viet thay vi mot trang loi cua IIS.
    ///   3. BYTE DAU TEP ("magic bytes"). Phan mo rong CHI LA MOT CAI TEN -
    ///      doi ten mot tep .aspx thanh .jpg mat mot giay. Bon dinh dang tren
    ///      deu co day byte dau co dinh, va day la thu duy nhat noi len tep
    ///      do THAT SU la gi.
    ///   4. TEN TEP DO MAY CHU DAT. Ten goc bi bo han. Mot ten nhu
    ///      "..\\..\\Web.config" se ghi de mot tep khac; mot ten co hai phan
    ///      mo rong ("anh.jpg.aspx") se lot qua phep kiem 1 neu ta cat sai
    ///      cho. Sinh ten moi thi khong con gi de lam sai.
    ///
    /// Thu muc luu: Static/images/tai-len/. No nam trong ung dung nen anh
    /// hien duoc ngay bang mot the img thong thuong, khong can handler doc
    /// tep - va vi khong tep nao trong do co phan mo rong chay duoc, no
    /// khong mo them duong nao.
    /// </summary>
    public static class AnhHelper
    {
        private const int TOI_DA_BYTE = 2 * 1024 * 1024;
        private const string THU_MUC = "~/Static/images/tai-len/";

        /// <summary>
        /// Luu mot anh. Tra ve duong dan kieu "~/Static/images/tai-len/x.jpg"
        /// de ghi xuong CSDL, hoac null khi that bai.
        /// </summary>
        /// <param name="tienTo">
        /// Doan dau cua ten tep de nguoi doc thu muc biet anh thuoc ve dau,
        /// vi du "hs12" hay "bia34". Chi chu va so.
        /// </param>
        public static string Luu(HttpPostedFile tep, string tienTo, out string thongBao)
        {
            thongBao = string.Empty;

            if (tep == null || tep.ContentLength == 0)
            {
                thongBao = "Chưa chọn tệp ảnh.";
                return null;
            }

            // (2) dung luong
            if (tep.ContentLength > TOI_DA_BYTE)
            {
                thongBao = "Ảnh quá lớn (giới hạn 2 MB).";
                return null;
            }

            // (1) phan mo rong
            string duoi = Path.GetExtension(tep.FileName ?? string.Empty).ToLowerInvariant();
            if (duoi != ".jpg" && duoi != ".jpeg" && duoi != ".png" && duoi != ".gif")
            {
                thongBao = "Chỉ nhận ảnh .jpg, .png hoặc .gif.";
                return null;
            }

            // (3) byte dau tep
            byte[] dau = new byte[12];
            int doc;
            try
            {
                tep.InputStream.Position = 0;
                doc = tep.InputStream.Read(dau, 0, dau.Length);
                tep.InputStream.Position = 0;
            }
            catch (Exception ex)
            {
                WebApp.Helpers.LogHelper.Loi("Doc tep tai len", ex);
                thongBao = "Không đọc được tệp vừa tải lên.";
                return null;
            }

            string that = NhanDang(dau, doc);
            if (that == null)
            {
                thongBao = "Tệp này không phải ảnh thật. "
                         + "Đổi tên một tệp khác thành .jpg không làm nó thành ảnh.";
                return null;
            }

            // Phan mo rong PHAI khop voi noi dung that. Mot tep PNG mang ten
            // .jpg khong nguy hiem, nhung no la dau hieu ai do dang thu, va
            // nhan dung duoi cung giup trinh duyet doan dung kieu.
            if (that == ".jpg" && duoi == ".jpeg") duoi = ".jpg";
            if (that != duoi)
            {
                thongBao = "Phần mở rộng của tệp không khớp với nội dung bên trong.";
                return null;
            }

            // (4) ten do may chu dat
            string ten = LamSachTienTo(tienTo) + "-"
                       + DateTime.Now.ToString("yyyyMMddHHmmss") + "-"
                       + Guid.NewGuid().ToString("N").Substring(0, 8) + duoi;

            try
            {
                string thuMuc = HttpContext.Current.Server.MapPath(THU_MUC);
                if (!Directory.Exists(thuMuc)) Directory.CreateDirectory(thuMuc);
                tep.SaveAs(Path.Combine(thuMuc, ten));
            }
            catch (Exception ex)
            {
                // Khong dua thong bao goc ra man hinh: no chua duong dan that
                // tren o dia may chu. Nhung PHAI ghi log: loi o day la loi van hanh
                // (khong co quyen ghi, day o dia) ma nguoi dung chi thay cau chung chung.
                WebApp.Helpers.LogHelper.Loi("Luu anh tai len", ex);
                thongBao = "Không lưu được ảnh. Vui lòng thử lại.";
                return null;
            }

            thongBao = "Đã tải ảnh lên.";
            return THU_MUC + ten;
        }

        /// <summary>
        /// Doc day byte dau tep de biet no THAT SU la dinh dang gi.
        /// Tra ve phan mo rong dung, hoac null neu khong nhan ra.
        /// </summary>
        private static string NhanDang(byte[] b, int soByte)
        {
            if (soByte < 4) return null;

            // JPEG: FF D8 FF
            if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return ".jpg";

            // PNG: 89 50 4E 47 0D 0A 1A 0A
            if (soByte >= 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47
                && b[4] == 0x0D && b[5] == 0x0A && b[6] == 0x1A && b[7] == 0x0A) return ".png";

            // GIF: "GIF87a" hoac "GIF89a"
            if (soByte >= 6 && b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46
                && b[3] == 0x38 && (b[4] == 0x37 || b[4] == 0x39) && b[5] == 0x61)
                return ".gif";

            return null;
        }

        private static string LamSachTienTo(string s)
        {
            if (string.IsNullOrEmpty(s)) return "anh";
            var sb = new System.Text.StringBuilder(s.Length);
            foreach (char c in s)
                if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) sb.Append(c);
            return sb.Length == 0 ? "anh" : sb.ToString();
        }

        /// <summary>
        /// Xoa mot anh cu khi nguoi dung thay bang anh khac.
        ///
        /// CHI XOA TEP NAM TRONG DUNG THU MUC TAI LEN. Duong dan doc tu CSDL,
        /// va neu ai do sua duoc mot dong o do thanh "~/Web.config" thi ham
        /// nay se xoa mat tep cau hinh. Doi chieu duong dan that voi thu muc
        /// that truoc khi xoa la phep kiem duy nhat chan duoc dieu do.
        /// </summary>
        public static void XoaNeuCu(string duongDan)
        {
            if (string.IsNullOrWhiteSpace(duongDan)) return;
            if (!duongDan.StartsWith(THU_MUC, StringComparison.OrdinalIgnoreCase)) return;

            try
            {
                string thuMuc = HttpContext.Current.Server.MapPath(THU_MUC);
                string tep = HttpContext.Current.Server.MapPath(duongDan);

                string a = Path.GetFullPath(thuMuc).TrimEnd(Path.DirectorySeparatorChar);
                string b = Path.GetFullPath(tep);
                if (!b.StartsWith(a + Path.DirectorySeparatorChar,
                                  StringComparison.OrdinalIgnoreCase)) return;

                if (File.Exists(b)) File.Delete(b);
            }
            catch (Exception ex)
            {
                // Xoa duoc hay khong khong lam hong thao tac chinh.
                WebApp.Helpers.LogHelper.Loi(ex);
            }
        }

        /// <summary>
        /// Duong dan de dat vao thuoc tinh src. Tra ve chuoi rong khi chua co
        /// anh - de trang tu quyet dinh hien chu cai dau thay vi mot the img
        /// hong.
        /// </summary>
        public static string Duong(string duongDan)
        {
            if (string.IsNullOrWhiteSpace(duongDan)) return string.Empty;
            if (!duongDan.StartsWith("~/")) return string.Empty;
            return VirtualPathUtility.ToAbsolute(duongDan);
        }
    }
}
