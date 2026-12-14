using System;
using WebApp.Helpers;

namespace WebApp
{
    /// <summary>
    /// Dang xuat.
    ///
    /// KHONG CO GIAO DIEN: trang nay chi xoa phien roi chuyen huong. Mot
    /// trang "ban da dang xuat" chi bat nguoi dung bam them mot lan.
    ///
    /// AuthGuard.SignOut() lam ba viec, va thieu bat cu viec nao cung de lai
    /// mot nua phien: xoa ve xac thuc Forms, xoa noi dung Session, va bo
    /// chinh Session do. Chi goi Session.Clear() thi ve xac thuc van con, va
    /// lan mo trang sau BasePage se dung lai phien tu ve - nguoi dung bam
    /// "Thoat" xong lai thay minh dang dang nhap.
    /// </summary>
    public partial class Logout : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthGuard.SignOut();
            AuthGuard.ChuyenHuong("~/Default.aspx");
        }
    }
}
