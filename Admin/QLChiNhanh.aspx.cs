using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly chi nhanh - CHI QUAN TRI VIEN.
    ///
    /// Khong mo cho thu thu: mot thu thu sua duoc danh sach chi nhanh la sua
    /// duoc pham vi quyen cua chinh minh. Toan bo phep chan pham vi trong he
    /// thong nay dua tren tblUser.MaChiNhanh tro tro toi mot dong o day.
    /// </summary>
    public partial class QLChiNhanh : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack) Nap();
        }

        /// <summary>
        /// Dung GetTongQuan chu khong GetAll: bang nay can bon con so dem
        /// (tren ke, dang muon, thu thu, the da cap) de quan tri vien thay
        /// duoc chi nhanh nao dang that su hoat dong. GetAll khong co chung.
        /// </summary>
        private void Nap()
        {
            List<ChiNhanhModel> ds = ChiNhanhBLL.GetTongQuan();
            gvChiNhanh.DataSource = ds;
            gvChiNhanh.DataBind();

            // The tong quan dau trang: cung danh sach, chi la cach trinh bay khac.
            rptTongQuan.DataSource = ds;
            rptTongQuan.DataBind();

            ltTongSo.Text = ds.Count + " chi nhánh";
        }

        protected void btnThem_Click(object sender, EventArgs e)
        {
            MoForm(0);
        }

        private void MoForm(int ma)
        {
            pnlForm.Visible = true;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;

            if (ma <= 0)
            {
                ltTieuDeForm.Text = "Thêm chi nhánh";
                hdnMa.Value = "0";
                txtMaSo.Text = string.Empty;
                txtMaSo.Enabled = true;
                txtTen.Text = string.Empty;
                txtDiaChi.Text = string.Empty;
                txtDienThoai.Text = string.Empty;
                txtGio.Text = string.Empty;
                chkKichHoat.Checked = true;
                return;
            }

            ChiNhanhModel c = ChiNhanhBLL.GetById(ma);
            if (c == null)
            {
                pnlForm.Visible = false;
                Loi("Không tìm thấy chi nhánh — có thể vừa bị xoá.");
                return;
            }

            ltTieuDeForm.Text = "Sửa: " + Server.HtmlEncode(c.TenChiNhanh);
            hdnMa.Value = c.MaChiNhanh.ToString();
            txtMaSo.Text = c.MaSo;

            // KHOA O MA SO KHI SUA.
            //
            // ChiNhanhBLL.Luu bo qua ma so trong nhanh sua, nen de o nhap mo
            // se cho nguoi dung go mot ma so moi, bam luu, thay bao "da luu"
            // va tin rang ma so da doi - trong khi khong co gi doi ca. Khoa o
            // lai la cach duy nhat noi that.
            txtMaSo.Enabled = false;

            txtTen.Text = c.TenChiNhanh;
            txtDiaChi.Text = c.DiaChi;
            txtDienThoai.Text = c.DienThoai;
            txtGio.Text = c.GioMoCua;
            chkKichHoat.Checked = c.KichHoat;
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            pnlForm.Visible = false;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int ma = ValidationHelper.SoNguyen(hdnMa.Value, 0);

            string thongBao;
            int kq = ChiNhanhBLL.Luu(ma, txtMaSo.Text, txtTen.Text, txtDiaChi.Text,
                                     txtDienThoai.Text, txtGio.Text,
                                     chkKichHoat.Checked, out thongBao);

            if (kq <= 0)
            {
                Loi(thongBao);
                return;
            }

            pnlForm.Visible = false;
            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
            Nap();
        }

        protected void gvChiNhanh_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            if (e.CommandName == "Sua")
            {
                MoForm(ma);
                return;
            }

            if (e.CommandName != "Xoa") return;

            string thongBao;
            int kq = ChiNhanhBLL.Xoa(ma, out thongBao);

            if (kq > 0)
            {
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else Loi(thongBao);

            pnlForm.Visible = false;
            Nap();
        }

        private void Loi(string thongBao)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = true;
            ltLoi.Text = Server.HtmlEncode(thongBao);
        }
    }
}
