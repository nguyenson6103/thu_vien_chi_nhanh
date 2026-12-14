using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Danh sach phieu muon.
    ///
    /// LOC GIU TRONG DIA CHI, khong giu trong ViewState. Nho vay mot man hinh
    /// da loc san chia se duoc bang cach dan duong dan - thu thu goi dien cho
    /// chi nhanh khac va doc duoc duong dan qua dien thoai. Bam F5 cung khong
    /// mat dieu kien loc.
    /// </summary>
    public partial class QLPhieuMuon : BasePage
    {
        private const int CO_TRANG = 20;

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

        /// <summary>
        /// O chon chi nhanh hien voi CA HAI vai tro. Thu thu duoc chon san chi
        /// nhanh cua minh - do la truong hop thuong dung nhat - nhung van doi
        /// duoc, vi mot phieu lap o chi nhanh khac co the duoc tra tai quay
        /// cua ho.
        /// </summary>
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
            chkQuaHan.Checked = Request.QueryString["qh"] == "1";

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
            List<PhieuMuonModel> ds = PhieuMuonBLL.GetPaged(
                txtTuKhoa.Text, cn > 0 ? (int?)cn : null, tt, chkQuaHan.Checked,
                trang, CO_TRANG, out tongSo);

            gvPhieu.DataSource = ds;
            gvPhieu.DataBind();

            ltTongSo.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG, ds.Count);
            pnlTrong.Visible = ds.Count == 0;
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, DuongLoc());
        }

        /// <summary>
        /// Duong dan mang theo dieu kien loc, de cac nut so trang khong lam
        /// mat loc. Chuoi luon ket thuc bang dau '&' vi PhanTrang.Sinh noi
        /// them "trang=N" vao sau.
        /// </summary>
        private string DuongLoc()
        {
            string d = "QLPhieuMuon.aspx?";
            string q = ValidationHelper.Trim(txtTuKhoa.Text);

            if (q.Length > 0) d += "q=" + Server.UrlEncode(q) + "&";
            if (ddlTrangThai.SelectedValue != "0") d += "tt=" + ddlTrangThai.SelectedValue + "&";
            if (ddlChiNhanh.SelectedValue != "0") d += "cn=" + ddlChiNhanh.SelectedValue + "&";
            if (chkQuaHan.Checked) d += "qh=1&";

            return d;
        }

        /// <summary>
        /// Bam "Tim" thi CHUYEN HUONG sang chinh duong dan da loc, khong nap
        /// tai cho.
        ///
        /// Lam vay de dieu kien loc luon nam trong dia chi - neu nap tai cho
        /// thi dia chi giu nguyen dieu kien cu, va nguoi dung chia se mot
        /// duong dan khong dung cai ho dang xem.
        /// </summary>
        protected void btnTim_Click(object sender, EventArgs e)
        {
            AuthGuard.ChuyenHuong("~/Admin/" + DuongLoc() + "trang=1");
        }

        /// <summary>Nhan "qua han" - chi hien khi co, de khong lam nhieu bang.</summary>
        protected string NhanQuaHan(object coQuaHan)
        {
            if (coQuaHan == null || coQuaHan == DBNull.Value
                || !Convert.ToBoolean(coQuaHan))
                return string.Empty;

            return "<span class=\"nhan nhan-do\">Có sách quá hạn</span>";
        }
    }
}
