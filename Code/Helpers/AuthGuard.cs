using System;
using System.Web;
using System.Web.Security;

namespace WebApp.Helpers
{
    /// <summary>
    /// Kiem tra dang nhap va phan quyen O PHIA SERVER.
    /// Chi an menu la KHONG du - nguoi dung go thang URL van vao duoc.
    /// Chi an nut cung KHONG du - van gui duoc postback.
    /// Goi o dau Page_Load cua moi trang can bao ve.
    ///
    /// BA VAI TRO:
    ///   Admin  - quan tri toan he thong: chi nhanh, tai khoan, loai tai lieu,
    ///            chu de, tham so, bao cao. Lam duoc moi viec cua ThuThu, va
    ///            lam duoc o MOI chi nhanh
    ///   ThuThu - nghiep vu tai quay: lap phieu, nhan tra, luan chuyen, the
    ///            doc gia. CHI TAI CHI NHANH CUA MINH
    ///   DocGia - tra cuu, dang ky muon, gia han, dat truoc, xem phieu cua
    ///            chinh minh
    ///
    /// ------------------------------------------------------------------
    /// VAI TRO KHONG PHAI LOP BAO VE DUY NHAT TRONG DE TAI NAY.
    ///
    /// Day la mot HE THONG THU VIEN PHAN TAN: nhieu chi nhanh, moi chi nhanh
    /// mot thu thu. Hai thu thu CUNG VAI TRO 'ThuThu' nhung khong duoc lam
    /// thay nhau: thu thu Da Nang khong duoc cho muon mot cuon dang nam o
    /// Ha Noi, khong duoc nhan tra ho, khong duoc xem hang doi dat truoc cua
    /// chi nhanh khac.
    ///
    /// Nghia la ngoai vai tro con mot chieu thu hai: PHAM VI CHI NHANH. Phep
    /// kiem do la RequireThuThuCuaChiNhanh(), va no phai chay TRONG TUNG
    /// NHANH GHI, khong phai chi mot lan o dau Page_Load - vi ma chi nhanh
    /// thuong den tu mot o chon hoac mot tham so tren dia chi, ca hai deu
    /// sua duoc.
    ///
    /// Lop chan cuoi cung nam o CSDL: ham fn_ThuThuCuaChiNhanh(@userId,
    /// @maChiNhanh) va dieu kien so 5 cua sp_PhieuMuon_LapPhieu ("ban sao
    /// phai dang tren ke TAI DUNG chi nhanh lam thu tuc").
    /// ------------------------------------------------------------------
    ///
    /// KHACH CHUA DANG NHAP TRA CUU DUOC danh muc va xem duoc tai lieu dang
    /// co o chi nhanh nao - de bai yeu cau ro "Tim kiem thong tin" o nhom
    /// nguoi doc, va viec tra cuu khong doi hoi the.
    /// </summary>
    public static class AuthGuard
    {
        public const string RoleAdmin = "Admin";
        public const string RoleThuThu = "ThuThu";
        public const string RoleDocGia = "DocGia";

        public static bool IsLoggedIn
        {
            get { return CurrentUserId > 0; }
        }

        /// <summary>
        /// Ma nguoi dang dang nhap, hoac 0 khi la khach.
        ///
        /// SO 0 LA MA QUY UOC CHO KHACH trong toan he thong: no duoc truyen
        /// thang xuong cac ham o CSDL. Rang buoc CK_tblUser_MaDuong
        /// (UserID > 0) bao dam khong tai khoan nao mang ma 0, nen khong ai
        /// trung voi khach.
        /// </summary>
        public static int CurrentUserId
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.Session == null) return 0;
                object o = ctx.Session["UserID"];
                if (o == null || !TheXacThucHopLe()) return 0;
                return Convert.ToInt32(o);
            }
        }

        public static string CurrentUserName
        {
            get { return Lay("Username"); }
        }

        public static string CurrentFullName
        {
            get { return Lay("HoTen"); }
        }

        public static string CurrentRole
        {
            get { return Lay("VaiTro"); }
        }

        /// <summary>
        /// Chi nhanh cua thu thu dang dang nhap, 0 neu khong phai thu thu.
        ///
        /// Doc gia va quan tri vien KHONG thuoc chi nhanh nao: quan tri vien
        /// lam duoc o moi chi nhanh, con doc gia thi giao dich o dau cung
        /// duoc - do chinh la yeu cau cua de bai.
        /// </summary>
        public static int CurrentChiNhanhId
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.Session == null) return 0;
                object o = ctx.Session["MaChiNhanh"];
                return o == null ? 0 : Convert.ToInt32(o);
            }
        }

        public static string CurrentChiNhanhTen
        {
            get { return Lay("TenChiNhanh"); }
        }

        /// <summary>Ma the doc gia cua nguoi dang dang nhap, 0 neu khong co the.</summary>
        public static int CurrentMaThe
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.Session == null) return 0;
                object o = ctx.Session["MaThe"];
                return o == null ? 0 : Convert.ToInt32(o);
            }
        }

        public static string CurrentSoThe
        {
            get { return Lay("SoThe"); }
        }

        private static string Lay(string khoa)
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null) return string.Empty;
            object o = ctx.Session[khoa];
            return o == null ? string.Empty : Convert.ToString(o);
        }

        public static bool IsAdmin
        {
            get { return LaVaiTro(RoleAdmin); }
        }

        public static bool IsThuThu
        {
            get { return LaVaiTro(RoleThuThu); }
        }

        public static bool IsDocGia
        {
            get { return LaVaiTro(RoleDocGia); }
        }

        /// <summary>
        /// Admin VA ThuThu deu vao duoc khu nghiep vu.
        ///
        /// Admin KHONG phai mot vai tro tach biet o day: quan tri vien lam
        /// duoc moi viec cua thu thu, nen moi phep hoi "co duoc lap phieu
        /// khong" phai di qua thuoc tinh nay chu khong hoi rieng IsThuThu -
        /// neu khong thi admin bi chan khoi chinh phan minh quan tri.
        /// </summary>
        public static bool IsThuThuTroLen
        {
            get { return IsAdmin || IsThuThu; }
        }

        private static bool LaVaiTro(string vaiTro)
        {
            return string.Equals(CurrentRole, vaiTro, StringComparison.OrdinalIgnoreCase);
        }

        public static void SignIn(int userId, string username, string hoTen,
                                  string vaiTro, int maChiNhanh, string tenChiNhanh,
                                  int maThe, string soThe)
        {
            SignIn(userId, username, hoTen, vaiTro, maChiNhanh, tenChiNhanh,
                   maThe, soThe, false);
        }

        /// <summary>
        /// Ghi phien dang nhap.
        /// <paramref name="ghiNho"/> = true thi phat them ve xac thuc Forms co
        /// thoi han dai, de lan sau mo trinh duyet van con dang nhap.
        ///
        /// VE CHI CHUA TEN DANG NHAP. Vai tro, chi nhanh va ma the doc lai tu
        /// CSDL moi lan khoi phuc phien, nen khong the nang quyen hay doi chi
        /// nhanh bang cach sua cookie, va admin chuyen mot thu thu sang chi
        /// nhanh khac la co hieu luc ngay.
        /// </summary>
        public static void SignIn(int userId, string username, string hoTen,
                                  string vaiTro, int maChiNhanh, string tenChiNhanh,
                                  int maThe, string soThe, bool ghiNho)
        {
            HttpContext ctx = HttpContext.Current;
            PhatTheXacThuc(ctx);
            ctx.Session["UserID"] = userId;
            ctx.Session["Username"] = username;
            ctx.Session["HoTen"] = hoTen;
            ctx.Session["VaiTro"] = vaiTro;
            ctx.Session["MaChiNhanh"] = maChiNhanh;
            ctx.Session["TenChiNhanh"] = tenChiNhanh ?? string.Empty;
            ctx.Session["MaThe"] = maThe;
            ctx.Session["SoThe"] = soThe ?? string.Empty;

            if (ghiNho) FormsAuthentication.SetAuthCookie(username, true);
        }

        /// <summary>Ten tai khoan ghi trong ve xac thuc, rong neu khong co ve.</summary>
        public static string TenTrongVe
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.User == null || ctx.User.Identity == null)
                    return string.Empty;
                return ctx.User.Identity.IsAuthenticated ? ctx.User.Identity.Name : string.Empty;
            }
        }

        /* ------------------------------------------------------------------
           CHONG SESSION FIXATION
           ------------------------------------------------------------------
           ASP.NET khong doi SessionID khi dang nhap. Ke tan cong dat san mot
           SessionID cho nan nhan (qua lien ket/cookie), cho nan nhan dang
           nhap, roi dung chinh SessionID do de vao tai khoan.

           Thay vi doi SessionID (khong lam on dinh duoc voi Session InProc),
           moi lan dang nhap phat mot TOKEN NGAU NHIEN, cat vao Session va
           vao mot cookie HttpOnly rieng. Phien chi duoc coi la da dang nhap
           khi cookie khop voi token trong Session. Ke tan cong biet SessionID
           nhung khong co cookie token (chi noi nan nhan nhan sau khi dang
           nhap) nen khong dung duoc phien do.
           ------------------------------------------------------------------ */

        private const string TenCookieXacThuc = "auth_tok";
        private const string KhoaSessionXacThuc = "__AuthTok";
        private const string KhoaItemTokenMoi = "__AuthTokMoi";

        private static void PhatTheXacThuc(HttpContext ctx)
        {
            var raw = new byte[32];
            using (var rng = new System.Security.Cryptography.RNGCryptoServiceProvider())
            {
                rng.GetBytes(raw);
            }
            string tok = BitConverter.ToString(raw).Replace("-", string.Empty);

            ctx.Session[KhoaSessionXacThuc] = tok;
            ctx.Items[KhoaItemTokenMoi] = tok;   // chinh yeu cau nay chua doc duoc cookie vua phat

            var ck = new HttpCookie(TenCookieXacThuc, tok);
            ck.HttpOnly = true;
            ck.Path = "/";
            ck.Secure = ctx.Request.IsSecureConnection;
            ctx.Response.Cookies.Add(ck);
        }

        private static bool TheXacThucHopLe()
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null) return false;

            string tokSession = ctx.Session[KhoaSessionXacThuc] as string;
            if (string.IsNullOrEmpty(tokSession)) return false;

            string moi = ctx.Items[KhoaItemTokenMoi] as string;
            if (moi != null) return moi == tokSession;

            HttpCookie ck = ctx.Request.Cookies[TenCookieXacThuc];
            if (ck == null || string.IsNullOrEmpty(ck.Value)) return false;

            return SoSanhHangSo(ck.Value, tokSession);
        }

        /// <summary>So sanh khong ro ri thoi gian (khong thoat som o ky tu khac dau tien).</summary>
        private static bool SoSanhHangSo(string a, string b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;
            int khac = 0;
            for (int i = 0; i < a.Length; i++) khac |= a[i] ^ b[i];
            return khac == 0;
        }

        private static void XoaCookieXacThuc(HttpContext ctx)
        {
            var ck = new HttpCookie(TenCookieXacThuc, string.Empty);
            ck.Expires = DateTime.Now.AddYears(-1);
            ck.HttpOnly = true;
            ck.Path = "/";
            ctx.Response.Cookies.Add(ck);
        }

        public static void SignOut()
        {
            FormsAuthentication.SignOut();
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
            XoaCookieXacThuc(HttpContext.Current);
        }

        /// <summary>
        /// Bat buoc da dang nhap.
        /// </summary>
        /// <returns>
        /// true khi duoc phep di tiep. false khi da chuyen huong - luc do
        /// trang PHAI return ngay.
        /// </returns>
        public static bool RequireLogin()
        {
            if (IsLoggedIn) return true;

            // Nho lai dia chi dang muon toi de sau khi dang nhap quay lai
            // dung cho, thay vi luon do ve trang chu.
            HttpContext ctx = HttpContext.Current;
            string ve = ctx.Request.Url.PathAndQuery;
            ChuyenHuong("~/Login.aspx?ve=" + HttpUtility.UrlEncode(ve));
            return false;
        }

        /// <summary>
        /// Bat buoc thuoc mot trong cac vai tro truyen vao.
        /// </summary>
        /// <returns>
        /// true khi duoc phep di tiep. false khi da chuyen huong - luc do
        /// trang PHAI return ngay.
        ///
        /// MOI CHO GOI PHAI VIET "if (!AuthGuard.RequireRole(...)) return;".
        /// Bo chu return di thi Page_Load van chay tiep sau khi da phat lenh
        /// chuyen huong, va mot nhanh GHI o phia duoi VAN THUC HIEN - do la
        /// vuot quyen chu khong con la lo thong tin nua.
        /// </returns>
        public static bool RequireRole(params string[] roles)
        {
            if (!RequireLogin()) return false;

            string hienTai = CurrentRole;
            foreach (string r in roles)
            {
                if (string.Equals(hienTai, r, StringComparison.OrdinalIgnoreCase))
                    return true;
            }

            ChuyenHuong("~/Error.aspx?code=403");
            return false;
        }

        /// <summary>
        /// PHEP KIEM QUAN TRONG NHAT CUA DE TAI: thu thu chi tac nghiep duoc
        /// tai CHI NHANH CUA MINH.
        ///
        /// Vi sao tach rieng khoi RequireRole: RequireRole(RoleThuThu) tra ve
        /// true cho MOI thu thu, ke ca thu thu cua mot chi nhanh khac. Trong
        /// mot he thong mot chi nhanh thi the la du; trong mot he thong phan
        /// tan thi khong.
        ///
        /// PHAI GOI TRONG TUNG NHANH GHI, khong phai chi mot lan o Page_Load.
        /// Ma chi nhanh gan nhu luon den tu mot o chon (DropDownList) hoac
        /// mot tham so tren dia chi - ca hai deu la GIA TRI DI KEM YEU CAU
        /// HTTP, khong phai thu may chu tu sinh ra. An o chon di chi lam no
        /// bien mat khoi trang; yeu cau viet tay thi khong di qua trang nao.
        ///
        /// Admin di qua duoc o moi chi nhanh - ho can dieu phoi toan he thong.
        /// </summary>
        /// <param name="maChiNhanh">Chi nhanh dang thao tac.</param>
        public static bool RequireThuThuCuaChiNhanh(int maChiNhanh)
        {
            if (!RequireLogin()) return false;
            if (IsAdmin) return true;
            if (IsThuThu && maChiNhanh > 0 && maChiNhanh == CurrentChiNhanhId)
                return true;

            ChuyenHuong("~/Error.aspx?code=403");
            return false;
        }

        /// <summary>
        /// Dang thu thu cua chi nhanh do khong - KHONG chuyen huong.
        ///
        /// Dung o cho ve giao dien (an/hien nut, chon gia tri mac dinh cho o
        /// chon). Viec CHAN phai dung RequireThuThuCuaChiNhanh.
        /// </summary>
        public static bool LaThuThuCuaChiNhanh(int maChiNhanh)
        {
            if (IsAdmin) return true;
            return IsThuThu && maChiNhanh > 0 && maChiNhanh == CurrentChiNhanhId;
        }

        /// <summary>
        /// Bat buoc la CHU SO HUU cua thu dang thao tac - dung cho doc gia.
        ///
        /// Vi du: doc gia mo /Pages/PhieuCuaToi.aspx?id=7 va doi con so 7.
        /// Phieu do phai thuoc dung THE cua ho.
        ///
        /// Thu thu va quan tri vien di qua duoc: ho can xem phieu cua doc gia
        /// de lam nghiep vu.
        /// </summary>
        /// <param name="maTheSoHuu">Ma the so huu, lay tu CSDL.</param>
        public static bool RequireChuThe(int maTheSoHuu)
        {
            if (!RequireLogin()) return false;
            if (maTheSoHuu > 0 && maTheSoHuu == CurrentMaThe) return true;
            if (IsThuThuTroLen) return true;

            ChuyenHuong("~/Error.aspx?code=403");
            return false;
        }

        /// <summary>
        /// Chuyen huong VA CHAN THAN PHAN HOI.
        ///
        /// SuppressContent = true la dong quan trong nhat trong lop nay.
        ///
        /// Response.Redirect(url, false) chi dat ma 302 va tieu de Location;
        /// no KHONG dung trang lai. CompleteRequest() cung khong: no bo cac
        /// su kien con lai cua duong ong ASP.NET, nhung trang dang chay van
        /// chay het Page_Load roi ket xuat binh thuong.
        ///
        /// Hau qua neu thieu dong nay: mot yeu cau CHUA DANG NHAP toi
        /// /Admin/QLTheDocGia.aspx nhan ve ma 302 - nhung THAN PHAN HOI chua
        /// ca danh sach ho ten, email va so dien thoai cua doc gia. Trinh
        /// duyet di theo Location nen nguoi dung khong thay gi, va loi trong
        /// y nhu da duoc chan. Nhung curl, may chu proxy hay bo nho dem deu
        /// doc duoc.
        ///
        /// Khong dung Response.Redirect(url, true): cach do nem
        /// ThreadAbortException o giua Page_Load, va moi khoi try/catch tren
        /// duong di phai biet ma tha no ra.
        /// </summary>
        public static void ChuyenHuong(string url)
        {
            HttpContext ctx = HttpContext.Current;

            // Danh dau "yeu cau nay da bi chan va chuyen huong". CompleteRequest
            // KHONG dung vong doi trang: sau khi Page_Load return, ASP.NET van
            // chay tiep cac su kien postback (Button.Click, RowCommand...).
            // Neu khong co co nay, mot POST tu tay toi trang quan tri se chay
            // duoc handler ghi du lieu du nguoi gui khong co quyen.
            // BasePage doc co nay va bo qua toan bo su kien postback.
            ctx.Items[CoDaChuyenHuong] = true;

            ctx.Response.Clear();
            ctx.Response.Redirect(url, false);
            ctx.Response.SuppressContent = true;
            ctx.ApplicationInstance.CompleteRequest();
        }

        private const string CoDaChuyenHuong = "__AuthGuard_DaChuyenHuong";

        /// <summary>
        /// true khi yeu cau hien tai da bi AuthGuard chan va chuyen huong.
        /// Moi handler ghi du lieu phai coi day la "khong duoc lam gi nua".
        /// </summary>
        public static bool DaChuyenHuong
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                return ctx != null && ctx.Items[CoDaChuyenHuong] != null;
            }
        }
    }

    /// <summary>
    /// Gioi han so lan dang nhap sai - chong do mat khau (brute force).
    ///
    /// Dem theo hai khoa:
    ///   - (dia chi IP, ten dang nhap): sai 5 lan trong 15 phut thi khoa cap
    ///     nay 15 phut. Gan IP vao khoa de ke tan cong khong khoa duoc tai
    ///     khoan cua nguoi khac chi bang cach co tinh go sai ten ho.
    ///   - rieng dia chi IP: sai 30 lan trong 15 phut thi khoa IP do 15 phut,
    ///     chan kieu thu nhieu ten dang nhap tu mot may.
    /// Dang nhap dung thi xoa bo dem cua cap (IP, ten dang nhap).
    ///
    /// Luu trong bo nho tien trinh: khong can doi CSDL, nhung se mat khi
    /// ung dung khoi dong lai va khong chia se giua nhieu may chu. Du cho
    /// muc bai tap; he thong that nen dat bo dem o CSDL hoac Redis.
    /// Chi dung UserHostAddress, KHONG tin X-Forwarded-For (nguoi gui tu
    /// dat duoc tieu de nay nen se tranh duoc khoa).
    /// </summary>
    public static class DangNhapThrottle
    {
        private const int SoLanToiDaMoiTaiKhoan = 5;
        private const int SoLanToiDaMoiIP = 30;
        private static readonly TimeSpan CuaSo = TimeSpan.FromMinutes(15);

        private sealed class Dem
        {
            public int SoLan;
            public DateTime Dau;
            public DateTime KhoaDen;
        }

        private static readonly object khoa = new object();
        private static readonly System.Collections.Generic.Dictionary<string, Dem> ds =
            new System.Collections.Generic.Dictionary<string, Dem>();

        private static string Ip()
        {
            HttpContext ctx = HttpContext.Current;
            string ip = (ctx != null && ctx.Request != null) ? ctx.Request.UserHostAddress : null;
            return string.IsNullOrEmpty(ip) ? "?" : ip;
        }

        private static string KeyTaiKhoan(string ip, string username)
        {
            string u = (username ?? string.Empty).Trim().ToLowerInvariant();
            if (u.Length > 100) u = u.Substring(0, 100);
            return "tk|" + ip + "|" + u;
        }

        private static string KeyIp(string ip)
        {
            return "ip|" + ip;
        }

        /// <summary>true neu (IP, ten dang nhap) hoac IP nay dang bi khoa.</summary>
        public static bool BiKhoa(string username, out string thongBao)
        {
            thongBao = string.Empty;
            string ip = Ip();
            DateTime now = DateTime.UtcNow;

            lock (khoa)
            {
                DonRac(now);

                foreach (string k in new[] { KeyTaiKhoan(ip, username), KeyIp(ip) })
                {
                    Dem d;
                    if (ds.TryGetValue(k, out d) && d.KhoaDen > now)
                    {
                        int phut = (int)Math.Ceiling((d.KhoaDen - now).TotalMinutes);
                        thongBao = "Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau "
                                   + phut + " phút.";
                        return true;
                    }
                }
            }

            return false;
        }

        public static void GhiThatBai(string username)
        {
            string ip = Ip();
            DateTime now = DateTime.UtcNow;

            lock (khoa)
            {
                Tang(KeyTaiKhoan(ip, username), SoLanToiDaMoiTaiKhoan, now);
                Tang(KeyIp(ip), SoLanToiDaMoiIP, now);
            }
        }

        public static void GhiThanhCong(string username)
        {
            lock (khoa)
            {
                ds.Remove(KeyTaiKhoan(Ip(), username));
            }
        }

        private static void Tang(string key, int toiDa, DateTime now)
        {
            Dem d;
            if (!ds.TryGetValue(key, out d) || now - d.Dau > CuaSo)
            {
                d = new Dem { Dau = now };
                ds[key] = d;
            }

            d.SoLan++;
            if (d.SoLan >= toiDa) d.KhoaDen = now + CuaSo;
        }

        /// <summary>Xoa muc da het han khi bang qua lon, tranh phinh bo nho.</summary>
        private static void DonRac(DateTime now)
        {
            if (ds.Count < 5000) return;

            var het = new System.Collections.Generic.List<string>();
            foreach (var kv in ds)
            {
                if (now - kv.Value.Dau > CuaSo && kv.Value.KhoaDen <= now) het.Add(kv.Key);
            }
            foreach (string k in het) ds.Remove(k);
        }
    }
}
