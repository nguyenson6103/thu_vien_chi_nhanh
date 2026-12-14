using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly tai khoan - CHI QUAN TRI VIEN.
    ///
    /// MAN HINH NAY KHONG SUA HO SO NGUOI KHAC. Ho ten, email, dien thoai la
    /// cua nguoi dung; ho tu sua o trang Ho so. O day chi doi nhung thu thuoc
    /// ve quyen han: vai tro, chi nhanh, cho phep dang nhap, dat lai mat khau.
    ///
    /// Ba nut Khoa / Mo lai / Xoa deu bi AN VOI CHINH TAI KHOAN DANG DANG
    /// NHAP. Phep chan that nam trong stored procedure (sp_User_Delete va
    /// sp_User_DoiTrangThai deu kiem @UserID = @NguoiThucHien) - viec an nut
    /// chi de khong bay ra mot nut chac chan bao loi.
    /// </summary>
    public partial class QLNguoiDung : BasePage
    {
        private const int CO_TRANG = 20;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack)
            {
                NapOChon();
                DocLocTuDiaChi();
                Nap();
            }
        }

        private void NapOChon()
        {
            ddlLocChiNhanh.Items.Clear();
            ddlLocChiNhanh.Items.Add(new ListItem("— Mọi chi nhánh —", "0"));
            ddlChiNhanh.Items.Clear();

            foreach (ChiNhanhModel c in ChiNhanhBLL.GetAll(false))
            {
                string nhan = c.MaSo + " – " + c.TenChiNhanh;
                ddlLocChiNhanh.Items.Add(new ListItem(nhan, c.MaChiNhanh.ToString()));

                // O bieu mau chi lay chi nhanh CON HOAT DONG: gan mot thu thu
                // moi vao chi nhanh da dong la tao mot tai khoan khong lam
                // duoc gi.
                if (c.KichHoat)
                    ddlChiNhanh.Items.Add(new ListItem(nhan, c.MaChiNhanh.ToString()));
            }
        }

        private void DocLocTuDiaChi()
        {
            txtTuKhoa.Text = ValidationHelper.Trim(Request.QueryString["q"]);
            ChonNeuCo(ddlLocVaiTro, Request.QueryString["vt"]);
            ChonNeuCo(ddlLocChiNhanh, Request.QueryString["cn"]);
        }

        private static void ChonNeuCo(DropDownList o, string giaTri)
        {
            if (string.IsNullOrEmpty(giaTri)) return;
            ListItem it = o.Items.FindByValue(giaTri.Trim());
            if (it != null) o.SelectedValue = it.Value;
        }

        private void Nap()
        {
            int trang = PhanTrang.DocTrang(Request);
            int cn = ValidationHelper.SoNguyen(ddlLocChiNhanh.SelectedValue, 0);

            string vt = ddlLocVaiTro.SelectedValue;
            if (vt.Length == 0) vt = null;

            int tongSo;
            List<UserModel> ds = UserBLL.GetPaged(txtTuKhoa.Text, vt,
                                                  cn > 0 ? (int?)cn : null,
                                                  trang, CO_TRANG, out tongSo);
            gvUser.DataSource = ds;
            gvUser.DataBind();

            ltTongSo.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG, ds.Count);
            pnlTrong.Visible = ds.Count == 0;
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, DuongLoc());
        }

        private string DuongLoc()
        {
            string d = "QLNguoiDung.aspx?";
            string q = ValidationHelper.Trim(txtTuKhoa.Text);

            if (q.Length > 0) d += "q=" + Server.UrlEncode(q) + "&";
            if (ddlLocVaiTro.SelectedValue.Length > 0)
                d += "vt=" + ddlLocVaiTro.SelectedValue + "&";
            if (ddlLocChiNhanh.SelectedValue != "0")
                d += "cn=" + ddlLocChiNhanh.SelectedValue + "&";

            return d;
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            AuthGuard.ChuyenHuong("~/Admin/" + DuongLoc() + "trang=1");
        }

        // ---------------------------------------------------------- them moi

        protected void btnThem_Click(object sender, EventArgs e)
        {
            pnlForm.Visible = true;
            pnlDatLai.Visible = false;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;

            txtTen.Text = string.Empty;
            txtMatKhau.Text = string.Empty;
            txtHoTen.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtDienThoai.Text = string.Empty;
            ddlVaiTro.SelectedValue = AuthGuard.RoleThuThu;
            chkKichHoat.Checked = true;
            CapNhatOChiNhanh();
        }

        /// <summary>
        /// O chon chi nhanh CHI HIEN VOI VAI TRO THU THU.
        ///
        /// Quan tri vien va doc gia khong thuoc chi nhanh nao - UserBLL.Them
        /// bo qua con so do voi hai vai tro nay. De o chon hien ra thi nguoi
        /// dung chon mot chi nhanh, bam tao, va tin rang tai khoan do gan voi
        /// chi nhanh da chon; thuc te khong co gi duoc gan.
        /// </summary>
        private void CapNhatOChiNhanh()
        {
            pnlFormChiNhanh.Visible = ddlVaiTro.SelectedValue == AuthGuard.RoleThuThu;
        }

        protected void ddlVaiTro_Changed(object sender, EventArgs e)
        {
            CapNhatOChiNhanh();
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            pnlForm.Visible = false;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int cn = ValidationHelper.SoNguyen(ddlChiNhanh.SelectedValue, 0);

            string thongBao;
            int kq = UserBLL.Them(txtTen.Text, txtMatKhau.Text, txtHoTen.Text,
                                  txtEmail.Text, txtDienThoai.Text,
                                  ddlVaiTro.SelectedValue,
                                  cn > 0 ? (int?)cn : null,
                                  chkKichHoat.Checked, out thongBao);

            if (kq <= 0)
            {
                Loi(thongBao);
                return;
            }

            // Khong giu lai mat khau trong o nhap sau khi tao xong: o do se
            // di theo ViewState cua trang va hien ra trong ma nguon HTML.
            txtMatKhau.Text = string.Empty;

            pnlForm.Visible = false;
            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
            Nap();
        }

        // ------------------------------------------------- dat lai mat khau

        private void MoDatLai(int userId)
        {
            UserModel u = UserBLL.GetById(userId);
            if (u == null)
            {
                Loi("Không tìm thấy tài khoản.");
                return;
            }

            pnlForm.Visible = false;
            pnlDatLai.Visible = true;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;

            hdnMaDatLai.Value = u.UserID.ToString();
            ltTenDatLai.Text = Server.HtmlEncode(u.Username);
            txtMkMoi.Text = string.Empty;
        }

        protected void btnDatLaiBo_Click(object sender, EventArgs e)
        {
            pnlDatLai.Visible = false;
        }

        protected void btnDatLaiLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int ma = ValidationHelper.SoNguyen(hdnMaDatLai.Value, 0);
            if (ma <= 0)
            {
                Loi("Chưa chọn tài khoản nào.");
                return;
            }

            string thongBao;
            int kq = UserBLL.DatLaiMatKhau(ma, txtMkMoi.Text, out thongBao);

            txtMkMoi.Text = string.Empty;

            if (kq <= 0)
            {
                Loi(thongBao);
                return;
            }

            pnlDatLai.Visible = false;
            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao)
                + " Hãy nhắc người dùng tự đổi lại mật khẩu sau khi đăng nhập.";
            Nap();
        }

        // ------------------------------------------------------- lenh tren dong

        protected void gvUser_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            if (e.CommandName == "DatLai")
            {
                MoDatLai(ma);
                return;
            }

            string thongBao;
            int kq;

            switch (e.CommandName)
            {
                case "Khoa":
                    kq = UserBLL.DoiTrangThai(ma, false, AuthGuard.CurrentUserId,
                                              out thongBao);
                    break;
                case "Mo":
                    kq = UserBLL.DoiTrangThai(ma, true, AuthGuard.CurrentUserId,
                                              out thongBao);
                    break;
                case "Xoa":
                    kq = UserBLL.Xoa(ma, AuthGuard.CurrentUserId, out thongBao);
                    break;
                default:
                    return;
            }

            if (kq > 0)
            {
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else Loi(thongBao);

            Nap();
        }

        private void Loi(string thongBao)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = true;
            ltLoi.Text = Server.HtmlEncode(thongBao);
        }

        /// <summary>Dong nay khong phai tai khoan dang dang nhap.</summary>
        protected bool KhongPhaiToi(object userId)
        {
            if (userId == null || userId == DBNull.Value) return false;
            return Convert.ToInt32(userId) != AuthGuard.CurrentUserId;
        }

        /// <summary>
        /// So the doc gia, hoac dau gach khi tai khoan khong co the.
        ///
        /// Thu thu va quan tri vien khong co the doc gia, va do la binh thuong
        /// - khong phai du lieu thieu.
        /// </summary>
        protected string NhanThe(object maThe, object soThe)
        {
            int m = maThe == null || maThe == DBNull.Value ? 0 : Convert.ToInt32(maThe);
            if (m <= 0) return "<span class=\"mo\">—</span>";

            return "<a class=\"ma-vach\" href=\""
                + HienThi.Duong("~/Admin/QLTheDocGia.aspx?q="
                                + HttpUtility.UrlEncode(Convert.ToString(soThe)))
                + "\">" + Server.HtmlEncode(Convert.ToString(soThe)) + "</a>";
        }
    }
}
