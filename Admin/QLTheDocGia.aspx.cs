using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly the doc gia.
    ///
    /// KHOA THE KHONG KEO SACH VE. Doi trang thai the sang "tam khoa" chi
    /// ngan lan muon TIEP THEO; nhung cuon dang o ngoai van phai tra nhu
    /// thuong, va man hinh nay noi ro dieu do trong loi xac nhan. Lam nguoc
    /// lai - khoa the roi coi nhu sach da xong - la cach de mat sach ma so
    /// lieu van sach se.
    /// </summary>
    public partial class QLTheDocGia : BasePage
    {
        private const int CO_TRANG = 20;

        /// <summary>Trang thai the: 1 dang dung - 2 tam khoa - 3 het han.</summary>
        private const byte DangDung = 1;
        private const byte TamKhoa = 2;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack)
            {
                NapOChon();
                DocLocTuDiaChi();
                Nap();
            }
        }

        private void NapOChon()
        {
            ddlChiNhanh.Items.Clear();
            ddlChiNhanh.Items.Add(new ListItem("— Mọi chi nhánh —", "0"));
            foreach (ChiNhanhModel c in ChiNhanhBLL.GetAll(false))
                ddlChiNhanh.Items.Add(new ListItem(c.MaSo + " – " + c.TenChiNhanh,
                                                   c.MaChiNhanh.ToString()));

            if (AuthGuard.IsThuThu)
            {
                ListItem it = ddlChiNhanh.Items.FindByValue(
                    AuthGuard.CurrentChiNhanhId.ToString());
                if (it != null) ddlChiNhanh.SelectedValue = it.Value;
            }
        }

        private void DocLocTuDiaChi()
        {
            txtTuKhoa.Text = ValidationHelper.Trim(Request.QueryString["q"]);
            ChonNeuCo(ddlTrangThai, Request.QueryString["tt"]);
            ChonNeuCo(ddlChiNhanh, Request.QueryString["cn"]);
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

            byte? tt = null;
            int n = ValidationHelper.SoNguyen(ddlTrangThai.SelectedValue, 0);
            if (n > 0) tt = (byte)n;

            int cn = ValidationHelper.SoNguyen(ddlChiNhanh.SelectedValue, 0);

            int tongSo;
            List<TheDocGiaModel> ds = TheDocGiaBLL.GetPaged(
                txtTuKhoa.Text, cn > 0 ? (int?)cn : null, tt, trang,
                CO_TRANG, out tongSo);

            // sp_TheDocGia_GetPaged khong tra cot TaiKhoanMo (u.KichHoat), nen
            // TaiKhoanMo luon = false va moi dong deu hien "Tai khoan bi khoa".
            // Doc trang thai tai khoan qua UserBLL (chi doc, khong doi DB).
            foreach (TheDocGiaModel t in ds)
            {
                UserModel u = UserBLL.GetById(t.UserID);
                t.TaiKhoanMo = u != null && u.KichHoat;
            }

            gvThe.DataSource = ds;
            gvThe.DataBind();

            ltTongSo.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG, ds.Count);
            pnlTrong.Visible = ds.Count == 0;
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, DuongLoc());
        }

        private string DuongLoc()
        {
            string d = "QLTheDocGia.aspx?";
            string q = ValidationHelper.Trim(txtTuKhoa.Text);

            if (q.Length > 0) d += "q=" + Server.UrlEncode(q) + "&";
            if (ddlTrangThai.SelectedValue != "0") d += "tt=" + ddlTrangThai.SelectedValue + "&";
            if (ddlChiNhanh.SelectedValue != "0") d += "cn=" + ddlChiNhanh.SelectedValue + "&";

            return d;
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            AuthGuard.ChuyenHuong("~/Admin/" + DuongLoc() + "trang=1");
        }

        protected void gvThe_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            string thongBao;
            int kq;

            switch (e.CommandName)
            {
                case "GiaHan":
                    // soThang = null: dung so thang trong tham so he thong
                    // (THE_SO_THANG), khong cam con so trong ma.
                    kq = TheDocGiaBLL.GiaHanThe(ma, null, out thongBao);
                    break;
                case "Khoa":
                    kq = TheDocGiaBLL.DoiTrangThai(ma, TamKhoa,
                        "Thủ thư tạm khoá tại quầy", out thongBao);
                    break;
                case "Mo":
                    kq = TheDocGiaBLL.DoiTrangThai(ma, DangDung,
                        "Thủ thư mở lại tại quầy", out thongBao);
                    break;
                default:
                    return;
            }

            pnlOk.Visible = kq > 0;
            pnlLoi.Visible = kq <= 0;
            if (kq > 0) ltOk.Text = Server.HtmlEncode(thongBao);
            else ltLoi.Text = Server.HtmlEncode(thongBao);

            Nap();
        }

        /// <summary>
        /// Nguoi dang dang nhap co xu ly duoc the nay khong.
        ///
        /// Quan tri vien khong thuoc chi nhanh nao nen LaThuThuCuaChiNhanh tra
        /// ve dung cho ho o moi chi nhanh - xem chu thich cua AuthGuard.
        /// </summary>
        protected bool SuaDuoc(object maChiNhanhCap)
        {
            if (maChiNhanhCap == null || maChiNhanhCap == DBNull.Value) return false;
            return AuthGuard.LaThuThuCuaChiNhanh(Convert.ToInt32(maChiNhanhCap));
        }

        protected string DuongLapPhieu(object soThe)
        {
            string s = soThe == null || soThe == DBNull.Value
                ? string.Empty : Convert.ToString(soThe);
            return "~/Admin/LapPhieu.aspx?the=" + Server.UrlEncode(s);
        }

        /// <summary>
        /// Nhan "tai khoan bi khoa".
        ///
        /// Day la ly do thu hai lam mot the khong dung duoc, va no KHONG nam
        /// trong cot TrangThai cua the. Thieu nhan nay thi thu thu thay
        /// "Đang dùng · Không dùng được" ma khong hieu tai sao.
        /// </summary>
        protected string NhanTaiKhoanKhoa(object taiKhoanMo)
        {
            bool mo = taiKhoanMo != null && taiKhoanMo != DBNull.Value
                      && Convert.ToBoolean(taiKhoanMo);
            if (mo) return string.Empty;

            return "<div class=\"nho\"><span class=\"nhan nhan-do\">"
                + "Tài khoản bị khoá</span></div>";
        }
    }
}
