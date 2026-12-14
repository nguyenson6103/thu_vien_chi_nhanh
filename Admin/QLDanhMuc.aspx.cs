using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Hai danh muc dung chung mot trang - CHI QUAN TRI VIEN.
    ///
    /// GOP MOT TRANG VI HAI DANH MUC NAY LUON DUOC SUA CUNG LUC: them mot
    /// loai tai lieu moi thi thuong cung phai them chu de tuong ung. Tach ra
    /// hai trang chi lam nguoi dung phai di lai.
    ///
    /// Nhung hai danh muc KHONG cung trong luong: loai tai lieu quyet dinh
    /// luat cho muon (so ngay, so lan gia han, cho muon ve nha - ba cot ma
    /// sp_PhieuMuon_LapPhieu doc truc tiep), con chu de chi de tra cuu.
    /// </summary>
    public partial class QLDanhMuc : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack) NapCa();
        }

        private void NapCa()
        {
            NapLoai();
            NapChuDe();
        }

        /// <summary>
        /// Lay ca loai da ngung dung (chiKichHoat = false): man hinh quan tri
        /// phai thay het, khong thi mot loai bi tat se bien mat va khong ai
        /// bat lai duoc.
        /// </summary>
        private void NapLoai()
        {
            List<LoaiTaiLieuModel> ds = LoaiTaiLieuBLL.GetAll(false);
            gvLoai.DataSource = ds;
            gvLoai.DataBind();
        }

        private void NapChuDe()
        {
            List<ChuDeModel> ds = ChuDeBLL.GetAll(false);
            gvChuDe.DataSource = ds;
            gvChuDe.DataBind();
        }

        // ------------------------------------------------------ loai tai lieu

        protected void btnThemLoai_Click(object sender, EventArgs e)
        {
            MoFormLoai(0);
        }

        private void MoFormLoai(int ma)
        {
            pnlFormLoai.Visible = true;
            pnlFormChuDe.Visible = false;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;

            if (ma <= 0)
            {
                hdnMaLoai.Value = "0";
                txtTenLoai.Text = string.Empty;
                txtSoNgay.Text = "14";
                txtSoLan.Text = "1";
                chkVeNha.Checked = true;
                chkLoaiKichHoat.Checked = true;
                return;
            }

            LoaiTaiLieuModel l = LoaiTaiLieuBLL.GetById(ma);
            if (l == null)
            {
                pnlFormLoai.Visible = false;
                Loi("Không tìm thấy loại tài liệu.");
                return;
            }

            hdnMaLoai.Value = l.MaLoai.ToString();
            txtTenLoai.Text = l.TenLoai;
            txtSoNgay.Text = l.SoNgayMuon.ToString();
            txtSoLan.Text = l.SoLanGiaHan.ToString();
            chkVeNha.Checked = l.ChoMuonVeNha;
            chkLoaiKichHoat.Checked = l.KichHoat;
        }

        protected void btnBoLoai_Click(object sender, EventArgs e)
        {
            pnlFormLoai.Visible = false;
        }

        protected void btnLuuLoai_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string thongBao;
            int kq = LoaiTaiLieuBLL.Luu(
                ValidationHelper.SoNguyen(hdnMaLoai.Value, 0),
                txtTenLoai.Text,
                ValidationHelper.SoNguyen(txtSoNgay.Text, 0),
                ValidationHelper.SoNguyen(txtSoLan.Text, 0),
                chkVeNha.Checked, chkLoaiKichHoat.Checked, out thongBao);

            if (kq <= 0)
            {
                Loi(thongBao);
                return;
            }

            pnlFormLoai.Visible = false;
            Ok(thongBao);
            NapCa();
        }

        protected void gvLoai_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            if (e.CommandName == "Sua")
            {
                MoFormLoai(ma);
                return;
            }

            if (e.CommandName != "Xoa") return;

            string thongBao;
            int kq = LoaiTaiLieuBLL.Xoa(ma, out thongBao);

            if (kq > 0) Ok(thongBao);
            else Loi(thongBao);

            pnlFormLoai.Visible = false;
            NapCa();
        }

        // -------------------------------------------------------------- chu de

        protected void btnThemChuDe_Click(object sender, EventArgs e)
        {
            MoFormChuDe(0);
        }

        private void MoFormChuDe(int ma)
        {
            pnlFormChuDe.Visible = true;
            pnlFormLoai.Visible = false;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;

            if (ma <= 0)
            {
                hdnMaChuDe.Value = "0";
                txtTenChuDe.Text = string.Empty;
                txtDuongDan.Text = string.Empty;
                txtThuTu.Text = "0";
                chkChuDeKichHoat.Checked = true;
                return;
            }

            ChuDeModel c = ChuDeBLL.GetById(ma);
            if (c == null)
            {
                pnlFormChuDe.Visible = false;
                Loi("Không tìm thấy chủ đề.");
                return;
            }

            hdnMaChuDe.Value = c.MaChuDe.ToString();
            txtTenChuDe.Text = c.TenChuDe;
            txtDuongDan.Text = c.DuongDan;
            txtThuTu.Text = c.ThuTu.ToString();
            chkChuDeKichHoat.Checked = c.KichHoat;
        }

        protected void btnBoChuDe_Click(object sender, EventArgs e)
        {
            pnlFormChuDe.Visible = false;
        }

        protected void btnLuuChuDe_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string thongBao;
            int kq = ChuDeBLL.Luu(
                ValidationHelper.SoNguyen(hdnMaChuDe.Value, 0),
                txtTenChuDe.Text, txtDuongDan.Text,
                ValidationHelper.SoNguyen(txtThuTu.Text, 0),
                chkChuDeKichHoat.Checked, out thongBao);

            if (kq <= 0)
            {
                Loi(thongBao);
                return;
            }

            pnlFormChuDe.Visible = false;
            Ok(thongBao);
            NapCa();
        }

        protected void gvChuDe_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            if (e.CommandName == "Sua")
            {
                MoFormChuDe(ma);
                return;
            }

            if (e.CommandName != "Xoa") return;

            string thongBao;
            int kq = ChuDeBLL.Xoa(ma, out thongBao);

            if (kq > 0) Ok(thongBao);
            else Loi(thongBao);

            pnlFormChuDe.Visible = false;
            NapCa();
        }

        private void Ok(string thongBao)
        {
            pnlLoi.Visible = false;
            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
        }

        private void Loi(string thongBao)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = true;
            ltLoi.Text = Server.HtmlEncode(thongBao);
        }
    }
}
