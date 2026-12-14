using System;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Ho so cua chinh nguoi dang dang nhap.
    ///
    /// KHONG NHAN MA TAI KHOAN TU DIA CHI. Ma lay tu phien
    /// (AuthGuard.CurrentUserId), nen khong co gi de sua ma xem hay sua duoc
    /// ho so nguoi khac. Viec sua ho so nguoi khac la viec cua quan tri vien
    /// va nam trong Admin/QLNguoiDung.aspx.
    /// </summary>
    public partial class HoSo : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;
            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            UserModel u = UserBLL.GetById(AuthGuard.CurrentUserId);
            if (u == null)
            {
                // Tai khoan bi xoa trong luc phien con song.
                AuthGuard.SignOut();
                AuthGuard.ChuyenHuong("~/Login.aspx");
                return;
            }

            ltUsername.Text = Server.HtmlEncode(u.Username);
            ltVaiTro.Text = HienThi.TenVaiTro(u.VaiTro);

            txtHoTen.Text = u.HoTen;
            txtEmail.Text = u.Email;
            txtDienThoai.Text = u.DienThoai;
            txtDiaChi.Text = u.DiaChi;
            txtNgaySinh.Text = u.NgaySinh == null
                ? string.Empty : u.NgaySinh.Value.ToString("dd/MM/yyyy");

            if (u.MaThe > 0)
            {
                pnlThongTinThe.Visible = true;
                ltSoThe.Text = Server.HtmlEncode(u.SoThe);
            }

            if (u.MaChiNhanh > 0 && u.TenChiNhanh.Length > 0)
            {
                pnlThongTinChiNhanh.Visible = true;
                ltChiNhanh.Text = Server.HtmlEncode(u.TenChiNhanh);
            }
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            Page.Validate("vgHoSo");
            if (!Page.IsValid) return;

            DateTime? ngaySinh = ValidationHelper.Ngay(txtNgaySinh.Text);
            if (txtNgaySinh.Text.Trim().Length > 0 && ngaySinh == null)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Ngày sinh không đúng dạng ngày/tháng/năm.";
                return;
            }

            string thongBao;
            int kq = UserBLL.SuaHoSo(AuthGuard.CurrentUserId, txtHoTen.Text,
                                     txtEmail.Text, txtDienThoai.Text,
                                     txtDiaChi.Text, ngaySinh, out thongBao);

            if (kq <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                return;
            }

            // Cap nhat lai HO TEN trong phien: no hien tren dau trang o moi
            // trang, nen khong doi ngay thi nguoi dung vua luu xong van thay
            // ten cu va tuong viec luu khong co tac dung.
            UserModel u = UserBLL.GetById(AuthGuard.CurrentUserId);
            if (u != null)
            {
                AuthGuard.SignIn(u.UserID, u.Username, u.HoTen, u.VaiTro,
                                 u.MaChiNhanh, u.TenChiNhanh, u.MaThe, u.SoThe);
            }

            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
            Nap();
        }
    }
}
