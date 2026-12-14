using System;
using System.Web.UI;
using WebApp.Helpers;

namespace WebApp.MasterPages
{
    /// <summary>
    /// Layout cho khu nghiep vu (thu thu va quan tri vien).
    ///
    /// LAYOUT NAY KHONG CHAN AI. Moi trang trong Admin/ phai tu goi
    /// AuthGuard.RequireRole(...) o dau Page_Load va PHAI viet chu return
    /// ngay sau do.
    ///
    /// Vi sao khong chan o day cho gon: master page chay SAU Page_Load cua
    /// trang trong vong doi cua Web Forms. Chan o master page nghia la
    /// Page_Load cua trang - ke ca nhanh ghi trong no - da chay xong roi moi
    /// den luot phep kiem. Do la vuot quyen chu khong con la lo thong tin.
    /// </summary>
    public partial class Admin : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Chi trinh bay menu theo vai tro. Viec chan do tung trang lo.
            phThuThu.Visible = AuthGuard.IsThuThuTroLen;
            phAdmin.Visible = AuthGuard.IsAdmin;
            phAdminCN.Visible = AuthGuard.IsAdmin;

            string hoTen = AuthGuard.CurrentFullName;
            if (hoTen.Length == 0) hoTen = AuthGuard.CurrentUserName;

            ltChuCai.Text = Server.HtmlEncode(
                hoTen.Length > 0 ? hoTen.Substring(0, 1).ToUpperInvariant() : "?");

            if (AuthGuard.IsAdmin)
            {
                ltNhanChiNhanh.Text = "<span class=\"nhan-chinhanh\">Toàn hệ thống</span>";
                ltVaiTro.Text = Server.HtmlEncode(hoTen) + " · Quản trị viên";
            }
            else if (AuthGuard.IsThuThu)
            {
                // Ten chi nhanh hien thuong xuyen tren dau trang la co y:
                // moi thao tac nghiep vu cua thu thu deu gan voi chi nhanh
                // nay, va he thong se tu choi neu ho cham vao viec cua chi
                // nhanh khac. De ho nhin thay truoc thi thong bao tu choi
                // do khong con la mot dieu bat ngo.
                ltNhanChiNhanh.Text = "<span class=\"nhan-chinhanh\">"
                    + Server.HtmlEncode(AuthGuard.CurrentChiNhanhTen) + "</span>";
                ltVaiTro.Text = Server.HtmlEncode(hoTen) + " · Thủ thư "
                    + Server.HtmlEncode(AuthGuard.CurrentChiNhanhTen);
            }
        }

        /// <summary>Duong dan mot tep CSS cua du an kem so phien ban (chong cache cu).</summary>
        protected string Css(string ten)
        {
            string ao = "~/Static/css/" + ten + ".css";
            return ResolveUrl(ao) + "?v=" + VersionHelper.Ver(ao);
        }

        /// <summary>
        /// Breadcrumb tren thanh tren: lay chu trong TieuDeTrang cua trang con.
        /// Lam o PreRender vi luc do trang con da dien xong Literal tieu de
        /// (mot so trang dat ltTieuDeTrang trong Page_Load).
        /// </summary>
        protected void Page_PreRender(object sender, EventArgs e)
        {
            var sb = new System.Text.StringBuilder();
            foreach (Control c in TieuDeTrang.Controls) GomChu(c, sb);
            string tieuDe = System.Text.RegularExpressions.Regex.Replace(sb.ToString(), @"\s+", " ").Trim();
            ltTrangHienTai.Text = Server.HtmlEncode(System.Web.HttpUtility.HtmlDecode(tieuDe));
        }

        private static void GomChu(Control c, System.Text.StringBuilder sb)
        {
            var lc = c as LiteralControl;
            if (lc != null) { sb.Append(lc.Text); return; }
            var lt = c as System.Web.UI.WebControls.Literal;
            if (lt != null) { sb.Append(lt.Text); return; }
            foreach (Control con in c.Controls) GomChu(con, sb);
        }
    }
}
