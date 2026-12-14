using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Bien muc tai lieu.
    ///
    /// TAI LIEU KHONG THUOC CHI NHANH NAO. Mot dong tai lieu la mot dau sach;
    /// so quyen tung chi nhanh dang giu nam o bang ban sao. Vi vay man hinh
    /// nay khong co phep chan theo chi nhanh - khong co chi nhanh de chan -
    /// va thu thu moi noi deu sua duoc chung mot dong bien muc.
    /// </summary>
    public partial class QLTaiLieu : BasePage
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
        /// Nap ca bon o chon mot lan.
        ///
        /// O LOC dung "chi kich hoat = false": mot loai da ngung dung van con
        /// tai lieu cu gan vao no, va khong loc duoc thi nhung tai lieu do
        /// khong tim thay bang o loc nao.
        /// O BIEU MAU dung "chi kich hoat = true": khong nen gan tai lieu moi
        /// vao mot loai da ngung dung.
        /// </summary>
        private void NapOChon()
        {
            ddlLocLoai.Items.Clear();
            ddlLocLoai.Items.Add(new ListItem("— Mọi loại —", "0"));
            ddlLoai.Items.Clear();

            foreach (LoaiTaiLieuModel l in LoaiTaiLieuBLL.GetAll(false))
            {
                ddlLocLoai.Items.Add(new ListItem(l.TenLoai, l.MaLoai.ToString()));
                if (l.KichHoat)
                    ddlLoai.Items.Add(new ListItem(l.TenLoai, l.MaLoai.ToString()));
            }

            ddlLocChuDe.Items.Clear();
            ddlLocChuDe.Items.Add(new ListItem("— Mọi chủ đề —", "0"));
            ddlChuDe.Items.Clear();
            ddlChuDe.Items.Add(new ListItem("— Không xếp chủ đề —", "0"));

            foreach (ChuDeModel c in ChuDeBLL.GetAll(false))
            {
                ddlLocChuDe.Items.Add(new ListItem(c.TenChuDe, c.MaChuDe.ToString()));
                if (c.KichHoat)
                    ddlChuDe.Items.Add(new ListItem(c.TenChuDe, c.MaChuDe.ToString()));
            }
        }

        private void DocLocTuDiaChi()
        {
            txtTuKhoa.Text = ValidationHelper.Trim(Request.QueryString["q"]);
            ChonNeuCo(ddlLocLoai, Request.QueryString["loai"]);
            ChonNeuCo(ddlLocChuDe, Request.QueryString["cd"]);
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

            int loai = ValidationHelper.SoNguyen(ddlLocLoai.SelectedValue, 0);
            int chuDe = ValidationHelper.SoNguyen(ddlLocChuDe.SelectedValue, 0);

            int tongSo;
            List<TaiLieuModel> ds = TaiLieuBLL.GetPaged(
                txtTuKhoa.Text, loai > 0 ? (int?)loai : null,
                chuDe > 0 ? (int?)chuDe : null, trang, CO_TRANG, out tongSo);

            gvTaiLieu.DataSource = ds;
            gvTaiLieu.DataBind();

            ltTongSo.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG, ds.Count);
            pnlTrong.Visible = ds.Count == 0;
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, DuongLoc());
        }

        private string DuongLoc()
        {
            string d = "QLTaiLieu.aspx?";
            string q = ValidationHelper.Trim(txtTuKhoa.Text);

            if (q.Length > 0) d += "q=" + Server.UrlEncode(q) + "&";
            if (ddlLocLoai.SelectedValue != "0") d += "loai=" + ddlLocLoai.SelectedValue + "&";
            if (ddlLocChuDe.SelectedValue != "0") d += "cd=" + ddlLocChuDe.SelectedValue + "&";

            return d;
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            AuthGuard.ChuyenHuong("~/Admin/" + DuongLoc() + "trang=1");
        }

        // ------------------------------------------------------------- bieu mau

        protected void btnThem_Click(object sender, EventArgs e)
        {
            MoForm(0);
        }

        /// <summary>
        /// Mo bieu mau. maTaiLieu = 0 la them moi.
        ///
        /// Doc lai tu CSDL chu khong lay tu dong GridView: dong tren luoi la
        /// mot ban chup luc nap trang, va giua luc nap va luc bam Sua co the
        /// da co nguoi khac sua dong do.
        /// </summary>
        private void MoForm(int maTaiLieu)
        {
            pnlForm.Visible = true;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;
            ltBiaHienTai.Text = string.Empty;

            if (maTaiLieu <= 0)
            {
                ltTieuDeForm.Text = "Thêm tài liệu";
                hdnMa.Value = "0";
                txtTieuDe.Text = string.Empty;
                txtTacGia.Text = string.Empty;
                txtISBN.Text = string.Empty;
                txtNXB.Text = string.Empty;
                txtNam.Text = string.Empty;
                txtTomTat.Text = string.Empty;
                chkKichHoat.Checked = true;
                if (ddlLoai.Items.Count > 0) ddlLoai.SelectedIndex = 0;
                ddlChuDe.SelectedValue = "0";
                return;
            }

            TaiLieuModel t = TaiLieuBLL.GetById(maTaiLieu);
            if (t == null)
            {
                pnlForm.Visible = false;
                pnlLoi.Visible = true;
                ltLoi.Text = "Không tìm thấy tài liệu — có thể vừa bị xoá.";
                return;
            }

            ltTieuDeForm.Text = "Sửa: " + Server.HtmlEncode(t.TieuDe);
            hdnMa.Value = t.MaTaiLieu.ToString();
            txtTieuDe.Text = t.TieuDe;
            txtTacGia.Text = t.TacGia;
            txtISBN.Text = t.MaISBN;
            txtNXB.Text = t.NhaXuatBan;
            txtNam.Text = t.NamXuatBan == null ? string.Empty
                                               : t.NamXuatBan.Value.ToString();
            txtTomTat.Text = t.TomTat;
            chkKichHoat.Checked = t.KichHoat;

            ChonNeuCo(ddlLoai, t.MaLoai.ToString());
            ddlChuDe.SelectedValue = t.MaChuDe == null ? "0"
                                                       : t.MaChuDe.Value.ToString();

            // Anh bia dang co: hien de nguoi dung biet KHONG chon tep moi thi
            // anh cu duoc giu, chu khong bi xoa.
            string duong = AnhHelper.Duong(t.AnhBia);
            if (duong.Length > 0)
                ltBiaHienTai.Text = "<div class=\"tl-anh-cu\">"
                    + HienThi.Bia(t.AnhBia, t.TieuDe, t.TacGia, t.TenLoai, t.MaTaiLieu)
                    + "<div class=\"nho mo\">Ảnh hiện tại: <a href=\""
                    + Server.HtmlEncode(duong) + "\" target=\"_blank\">xem</a>"
                    + " — không chọn tệp mới thì ảnh này được giữ nguyên.</div></div>";
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            pnlForm.Visible = false;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int ma = ValidationHelper.SoNguyen(hdnMa.Value, 0);

            // Nam xuat ban: o trong la KHONG BIET, khong phai nam 0.
            int? nam = null;
            string sNam = ValidationHelper.Trim(txtNam.Text);
            if (sNam.Length > 0)
            {
                int n = ValidationHelper.SoNguyen(sNam, 0);
                if (n <= 0)
                {
                    Loi("Năm xuất bản phải là một số.");
                    return;
                }
                nam = n;
            }

            // Anh bia: giu anh cu khi khong chon tep moi.
            TaiLieuModel cu = ma > 0 ? TaiLieuBLL.GetById(ma) : null;
            string anhBia = cu == null ? null : cu.AnhBia;

            if (fuBia.HasFile)
            {
                string tbAnh;
                string moi = AnhHelper.Luu(fuBia.PostedFile, "bia", out tbAnh);
                if (moi == null)
                {
                    Loi(tbAnh);
                    return;
                }
                anhBia = moi;
            }

            int chuDe = ValidationHelper.SoNguyen(ddlChuDe.SelectedValue, 0);

            string thongBao;
            int kq = TaiLieuBLL.Luu(ma, txtISBN.Text, txtTieuDe.Text, txtTacGia.Text,
                                    txtNXB.Text, nam,
                                    ValidationHelper.SoNguyen(ddlLoai.SelectedValue, 0),
                                    chuDe > 0 ? (int?)chuDe : null,
                                    txtTomTat.Text, anhBia, chkKichHoat.Checked,
                                    out thongBao);

            if (kq <= 0)
            {
                // Anh moi vua tai len nhung ban ghi khong luu duoc: bo tep di,
                // khong de lai rac trong thu muc tai len.
                if (fuBia.HasFile && anhBia != null
                    && (cu == null || anhBia != cu.AnhBia))
                    AnhHelper.XoaNeuCu(anhBia);

                Loi(thongBao);
                MoForm(ma);
                return;
            }

            // Luu duoc VA da thay anh: gio moi xoa anh cu.
            if (fuBia.HasFile && cu != null && cu.AnhBia != anhBia)
                AnhHelper.XoaNeuCu(cu.AnhBia);

            pnlForm.Visible = false;
            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
            Nap();
        }

        private void Loi(string thongBao)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = true;
            ltLoi.Text = Server.HtmlEncode(thongBao);
        }

        protected void gvTaiLieu_RowCommand(object sender, GridViewCommandEventArgs e)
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
            int kq = TaiLieuBLL.Xoa(ma, out thongBao);

            if (kq > 0)
            {
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else Loi(thongBao);

            pnlForm.Visible = false;
            Nap();
        }
    }
}
