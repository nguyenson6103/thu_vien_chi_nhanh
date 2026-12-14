using System;
using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Kiem tra du lieu O PHIA SERVER va chong XSS khi hien thi lai.
    /// Validation control chi chay o client - tat JavaScript la qua duoc.
    /// </summary>
    public static class ValidationHelper
    {
        public static bool IsValidEmail(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s, @"^[^@\s]+@[^@\s]+\.[^@\s]+$");
        }

        public static bool IsValidPhone(string s)
        {
            return !string.IsNullOrWhiteSpace(s) && Regex.IsMatch(s, @"^0\d{9}$");
        }

        public static bool IsValidUsername(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s, @"^[a-zA-Z0-9_]{3,50}$");
        }

        /// <summary>Mat khau toi thieu 6 ky tu, co ca chu va so.</summary>
        public static bool IsStrongPassword(string s)
        {
            return !string.IsNullOrEmpty(s) && s.Length >= 6
                && Regex.IsMatch(s, @"[a-zA-Z]") && Regex.IsMatch(s, @"\d");
        }

        /// <summary>
        /// Ma so chi nhanh: 2 den 10 ky tu, CHI chu in hoa va so.
        ///
        /// Bieu thuc dung [A-Z0-9] chu khong dung tuy chon
        /// RegexOptions.IgnoreCase, va do la co y. Ma so nay in tren the doc
        /// gia va la tien to cua ma vach tung ban sao, nen 'hn01' va 'HN01'
        /// phai la MOT gia tri duy nhat - neu khong thi hai chi nhanh se cung
        /// sinh ra ma vach "HN01.00001".
        ///
        /// Rang buoc CK_tblChiNhanh_MaSo o CSDL chan lop cuoi, va no PHAI kem
        /// COLLATE Latin1_General_BIN2: doi chieu mac dinh cua SQL Server
        /// khong phan biet hoa thuong, nen '[^A-Z0-9]' mot minh van cho chu
        /// thuong di qua.
        /// </summary>
        public static bool IsValidMaSoChiNhanh(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s.Trim(), @"^[A-Z0-9]{2,10}$");
        }

        /// <summary>
        /// Ma vach ban sao: chu in hoa, so, dau cham va gach ngang, it nhat
        /// 4 ky tu. Quy uoc dat ten trong du lieu mau la
        /// "&lt;ma chi nhanh&gt;.&lt;5 chu so&gt;", vi du HN01.00007.
        /// </summary>
        public static bool IsValidMaVach(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s.Trim(), @"^[A-Z0-9.\-]{4,30}$");
        }

        /// <summary>
        /// Nam xuat ban hop le. Chan ca so am va nam tuong lai xa - mot loi
        /// go phim thanh "20211" se lam moi bang sap theo nam tro nen vo
        /// nghia ma khong bao loi gi.
        /// </summary>
        public static bool IsValidNamXuatBan(int? nam)
        {
            return nam == null || (nam.Value >= 1400 && nam.Value <= 2200);
        }

        /// <summary>Duong dan hop le: chu thuong khong dau, so, dau gach ngang.</summary>
        public static bool IsValidDuongDan(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s.Trim(), @"^[a-z0-9]+(-[a-z0-9]+)*$");
        }

        /// <summary>Cat khoang trang va HTML-encode. Dung khi hien thi lai du lieu nguoi dung nhap.</summary>
        public static string Clean(string s)
        {
            return string.IsNullOrEmpty(s) ? string.Empty : HttpUtility.HtmlEncode(s.Trim());
        }

        /// <summary>
        /// Doi ten chu de tieng Viet thanh duong dan khong dau, vi du
        /// "Khoa học – Kỹ thuật" -> "khoa-hoc-ky-thuat".
        ///
        /// PHAI LAM O C# CHU KHONG LAM O SQL: T-SQL khong co phep phan ra
        /// NFD de tach dau thanh khoi chu cai. Doi lai, viec BAO DAM DUONG
        /// DAN DUY NHAT lai lam o CSDL (sp_ChuDe_Luu), trong cung giao dich
        /// voi lenh ghi - lam o day se de lai mot khe thoi gian giua luc kiem
        /// va luc ghi.
        ///
        /// Cach lam: dua chuoi ve dang phan ra NFD roi bo moi dau thanh.
        /// Trong Unicode dang NFD, chu "á" duoc tach thanh "a" cong voi mot
        /// ky tu dau rieng thuoc loai NonSpacingMark, nen chi can loai bo
        /// nhung ky tu loai do la con lai chu khong dau.
        ///
        /// Chu "đ" va "Đ" PHAI doi tay truoc: chung khong phai "d" cong dau
        /// ma la mot ky tu rieng trong bang ma, nen phep phan ra NFD khong
        /// tach ra duoc.
        /// </summary>
        public static string TaoDuongDan(string s)
        {
            if (string.IsNullOrWhiteSpace(s)) return string.Empty;

            string t = s.Trim().ToLowerInvariant()
                        .Replace("đ", "d").Replace("Đ", "d");

            t = t.Normalize(NormalizationForm.FormD);

            var sb = new StringBuilder(t.Length);
            foreach (char c in t)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(c)
                    == UnicodeCategory.NonSpacingMark) continue;

                if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) sb.Append(c);
                else sb.Append('-');
            }

            return Regex.Replace(sb.ToString(), "-{2,}", "-").Trim('-');
        }

        /// <summary>Chi cat khoang trang, dung khi ghi xuong CSDL.</summary>
        public static string Trim(string s)
        {
            return string.IsNullOrEmpty(s) ? string.Empty : s.Trim();
        }

        /// <summary>
        /// Cat chuoi ve do dai toi da cua cot trong CSDL.
        ///
        /// Khong de ADO.NET tu cat: no KHONG cat, no nem loi "String or
        /// binary data would be truncated" - mot cau tieng Anh khong noi cho
        /// nguoi dung biet o nao qua dai. Cac trang deu dat MaxLength tren
        /// o nhap, nhung MaxLength chi rang buoc o trinh duyet.
        /// </summary>
        public static string CatBot(string s, int toiDa)
        {
            if (string.IsNullOrEmpty(s)) return string.Empty;
            s = s.Trim();
            return s.Length <= toiDa ? s : s.Substring(0, toiDa);
        }

        /// <summary>
        /// Doc mot so nguyen tu chuoi tren dia chi hoac tu o an, tra ve
        /// <paramref name="macDinh"/> khi khong doc duoc.
        ///
        /// Moi tham so tren dia chi la mot chuoi NGUOI GUI TU DAT: no co the
        /// rong, co the la chu, co the la mot so lon hon int. Dung
        /// Convert.ToInt32 o day se nem loi va lam trang tra ve 500 chi vi
        /// ai do sua thanh dia chi.
        /// </summary>
        public static int SoNguyen(string s, int macDinh)
        {
            int n;
            return int.TryParse((s ?? string.Empty).Trim(), out n) ? n : macDinh;
        }

        /// <summary>
        /// Doc mot ngay tu chuoi theo dung dinh dang dd/MM/yyyy cua nguoi Viet.
        ///
        /// PHAI chi ro dinh dang va CultureInfo.InvariantCulture: de
        /// DateTime.TryParse tu doan thi "03/09/2026" se thanh ngay 9 thang 3
        /// tren mot may chu dat vung My, va ngay 3 thang 9 tren mot may chu
        /// dat vung Viet Nam. Hai ket qua deu HOP LE nen khong co loi nao,
        /// chi la du lieu sai.
        /// </summary>
        public static DateTime? Ngay(string s)
        {
            DateTime d;
            if (DateTime.TryParseExact((s ?? string.Empty).Trim(),
                    new[] { "dd/MM/yyyy", "d/M/yyyy", "yyyy-MM-dd" },
                    CultureInfo.InvariantCulture, DateTimeStyles.None, out d))
                return d;
            return null;
        }
    }
}
