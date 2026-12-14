using System;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.Pages
{
    /// <summary>
    /// Doi mat khau cua chinh nguoi dang dang nhap.
    ///
    /// BAT BUOC NHAP MAT KHAU HIEN TAI. Khong co buoc do thi bat cu ai ngoi
    /// vao mot may con dang mo phien cua nguoi khac cung doi duoc mat khau va
    /// chiem han tai khoan - phep kiem nay nam trong UserBLL.DoiMatKhau.
    ///
    /// Ma tai khoan lay tu phien, khong tu bieu mau.
    /// </summary>
    public partial class DoiMatKhau : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;
        }

        protected void btnDoi_Click(object sender, EventArgs e)
        {
            Page.Validate("vgDoiMK");
            if (!Page.IsValid) return;

            string thongBao;
            int kq = UserBLL.DoiMatKhau(AuthGuard.CurrentUserId,
                                        txtCu.Text, txtMoi.Text, out thongBao);

            if (kq <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                return;
            }

            // XOA SACH BA O NHAP sau khi doi thanh cong.
            //
            // Khong xoa thi mat khau moi con nam trong ViewState cua trang, va
            // trang do co the bi giu lai trong bo nho dem cua trinh duyet hoac
            // hien lai khi bam Lui.
            txtCu.Text = string.Empty;
            txtMoi.Text = string.Empty;
            txtNhacLai.Text = string.Empty;

            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao)
                + " Lần đăng nhập sau hãy dùng mật khẩu mới.";
        }
    }
}
