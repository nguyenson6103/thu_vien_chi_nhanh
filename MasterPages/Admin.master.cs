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
    }
}
