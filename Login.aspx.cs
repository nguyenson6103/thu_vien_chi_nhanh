using System;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp
{
    public partial class Login : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Da dang nhap roi thi khong o lai man hinh nay.
            if (!IsPostBack && AuthGuard.IsLoggedIn)
            {
                AuthGuard.ChuyenHuong(DiaChiVe());
                return;
            }
        }

        protected void btnVao_Click(object sender, EventArgs e)
        {
            Page.Validate("vgVao");
            if (!Page.IsValid) return;

            string thongBao;
            UserModel u = UserBLL.DangNhap(txtTen.Text, txtMatKhau.Text, out thongBao);

            if (u == null)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                return;
            }

            AuthGuard.SignIn(u.UserID, u.Username, u.HoTen, u.VaiTro,
                             u.MaChiNhanh, u.TenChiNhanh, u.MaThe, u.SoThe,
                             chkGhiNho.Checked);

            AuthGuard.ChuyenHuong(DiaChiVe());
        }

        /// <summary>
        /// Dia chi quay ve sau khi dang nhap.
        ///
        /// CHI NHAN DUONG DAN NOI BO. Tham so ?ve= den tu dia chi nen nguoi
        /// gui tu dat duoc; nhan ca dia chi tuyet doi la mo ra mot lo hong
        /// CHUYEN HUONG MO: ke tan cong gui mot dia chi dang
        /// /Login.aspx?ve=https://trang-gia/ - nguoi dung thay ten mien that
        /// cua thu vien, dang nhap that, roi bi do sang mot trang khac. Ho
        /// khong co ly do gi de nghi ngo.
        ///
        /// Phep kiem: phai bat dau bang mot dau gach cheo, va KHONG duoc bat
        /// dau bang hai dau gach cheo ("//trang-khac" la mot dia chi tuyet
        /// doi hop le voi trinh duyet, chi khac la giu nguyen giao thuc).
        ///
        /// Neu khong co ?ve= thi dua ve DUNG NOI nguoi do lam viec: thu thu
        /// va quan tri vien vao khu nghiep vu, doc gia ve trang chu.
        /// </summary>
        private string DiaChiVe()
        {
            string ve = Request.QueryString["ve"];

            if (!string.IsNullOrEmpty(ve)
                && ve[0] == '/'
                && (ve.Length == 1 || (ve[1] != '/' && ve[1] != '\\'))
                && ve.IndexOfAny(new char[] { '\t', '\r', '\n' }) < 0)
            {
                return ve;
            }

            return AuthGuard.IsThuThuTroLen ? "~/Admin/Default.aspx" : "~/Default.aspx";
        }
    }
}
