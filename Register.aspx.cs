using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp
{
    public partial class Register : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (AuthGuard.IsLoggedIn)
                {
                    AuthGuard.ChuyenHuong("~/Default.aspx");
                    return;
                }
                NapChiNhanh();
            }
        }

        /// <summary>
        /// Chi nap chi nhanh DANG HOAT DONG.
        ///
        /// Cho chon mot chi nhanh da ngung hoat dong se tao ra mot the khong
        /// ai cap duoc, va thu tuc o CSDL se tu choi voi mot cau ma nguoi dung
        /// khong hieu vi sao - ho vua chon dung tu danh sach ma trang dua ra.
        /// </summary>
        private void NapChiNhanh()
        {
            List<ChiNhanhModel> ds = ChiNhanhBLL.GetAll(true);

            ddlChiNhanh.Items.Clear();
            foreach (ChiNhanhModel c in ds)
            {
                ddlChiNhanh.Items.Add(new ListItem(
                    c.MaSo + " – " + c.TenChiNhanh, c.MaChiNhanh.ToString()));
            }

            if (ds.Count == 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Hệ thống chưa có chi nhánh nào đang hoạt động. "
                           + "Vui lòng liên hệ thủ thư.";
                btnTao.Enabled = false;
            }
        }

        protected void btnTao_Click(object sender, EventArgs e)
        {
            Page.Validate("vgDangKy");
            if (!Page.IsValid) return;

            int maChiNhanh = ValidationHelper.SoNguyen(ddlChiNhanh.SelectedValue, 0);

            // Ngay sinh doc theo DUNG dinh dang dd/MM/yyyy. De TryParse tu
            // doan thi "03/09/2026" se thanh ngay 9 thang 3 tren mot may chu
            // dat vung My - hai ket qua deu hop le nen khong co loi nao,
            // chi la du lieu sai.
            DateTime? ngaySinh = ValidationHelper.Ngay(txtNgaySinh.Text);

            if (txtNgaySinh.Text.Trim().Length > 0 && ngaySinh == null)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Ngày sinh không đúng dạng ngày/tháng/năm.";
                return;
            }

            string thongBao;
            int ma = UserBLL.DangKy(txtTen.Text, txtMatKhau.Text, txtHoTen.Text,
                                    txtEmail.Text, txtDienThoai.Text, txtDiaChi.Text,
                                    ngaySinh, maChiNhanh, out thongBao);

            if (ma <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                return;
            }

            // Dang nhap luon cho nguoi vua dang ky: bat ho go lai ten va mat
            // khau ngay sau khi vua go xong la mot buoc thua.
            UserModel u = UserBLL.GetById(ma);
            if (u != null)
            {
                AuthGuard.SignIn(u.UserID, u.Username, u.HoTen, u.VaiTro,
                                 u.MaChiNhanh, u.TenChiNhanh, u.MaThe, u.SoThe);
            }

            AuthGuard.ChuyenHuong("~/Pages/TheCuaToi.aspx?moi=1");
        }
    }
}
