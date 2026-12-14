using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Nhat ky di chuyen cua mot ban sao - man hinh chi doc.
    ///
    /// KHONG CO NUT SUA, VA DO LA CO Y. So su kien tblSuKienBanSao la chi-them;
    /// trigger trg_SuKienBanSao_ChiThem chan ca UPDATE va DELETE. Dat mot nut
    /// sua o day nghia la dat mot nut chac chan bao loi.
    /// </summary>
    public partial class NhatKyBanSao : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            int ma = ValidationHelper.SoNguyen(Request.QueryString["id"], 0);
            BanSaoModel b = BanSaoBLL.GetById(ma);

            if (b == null)
            {
                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return;
            }

            ltTieuDeTrang.Text = "Nhật ký " + Server.HtmlEncode(b.MaVach);
            ltMaVach.Text = Server.HtmlEncode(b.MaVach);
            ltMaVachDuong.Text = Server.HtmlEncode(b.MaVach);
            ltNhanTrangThai.Text = HienThi.NhanTrangThaiBanSao(b.TrangThai);

            ltTieuDe.Text = "<a href=\""
                + HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx?id=" + b.MaTaiLieu)
                + "\">" + Server.HtmlEncode(b.TieuDe) + "</a>"
                + "<div class=\"nho mo\">" + Server.HtmlEncode(b.TacGia) + "</div>";
            ltLoai.Text = Server.HtmlEncode(b.TenLoai);
            ltTinhTrang.Text = HienThi.HoacGach(b.TinhTrang);

            ltChiNhanhGoc.Text = Server.HtmlEncode(b.TenChiNhanhGoc);
            ltChiNhanhHienTai.Text = Server.HtmlEncode(b.TenChiNhanhHienTai);
            ltNgayNhap.Text = HienThi.Ngay(b.NgayNhap);

            // Cuon sach dang khong o nha: noi ro, vi day la tinh huong trung
            // tam cua de bai va nguoi doc man hinh can thay ngay.
            if (b.MaChiNhanhHienTai != b.MaChiNhanhGoc)
            {
                pnlXaNha.Visible = true;
                ltXaNha.Text = "Cuốn này thuộc <strong>"
                    + Server.HtmlEncode(b.TenChiNhanhGoc)
                    + "</strong> nhưng hiện đang ở <strong>"
                    + Server.HtmlEncode(b.TenChiNhanhHienTai)
                    + "</strong>. Xem <a href=\""
                    + HienThi.Duong("~/Admin/QLLuanChuyen.aspx")
                    + "\">màn hình luân chuyển</a> để biết đã có lệnh đưa "
                    + "sách về hay chưa.";
            }

            List<SuKienBanSaoModel> ds = BanSaoBLL.NhatKy(b.MaBanSao);
            rptSuKien.DataSource = ds;
            rptSuKien.DataBind();

            pnlTrong.Visible = ds.Count == 0;
            ltSoSuKien.Text = ds.Count + " sự kiện";
        }

        /// <summary>Nguoi ghi su kien; rong khi su kien do he thong tu sinh.</summary>
        protected string NguoiGhi(object ten)
        {
            string s = ten == null || ten == DBNull.Value
                ? string.Empty : Convert.ToString(ten).Trim();

            return s.Length == 0 ? string.Empty : "· " + Server.HtmlEncode(s);
        }

        /// <summary>
        /// Dong "thuoc phieu nao, cua ai" - chi hien voi su kien co phieu
        /// (cho muon, nhan tra). Su kien luan chuyen khong co phieu.
        /// </summary>
        protected string DongPhieu(object soPhieu, object tenDocGia)
        {
            string sp = soPhieu == null || soPhieu == DBNull.Value
                ? string.Empty : Convert.ToString(soPhieu).Trim();
            if (sp.Length == 0) return string.Empty;

            return "<div class=\"dtg-moc\">Phiếu <span class=\"ma-vach\">"
                + Server.HtmlEncode(sp) + "</span> · "
                + Server.HtmlEncode(Convert.ToString(tenDocGia)) + "</div>";
        }

        protected string DongGhiChu(object ghiChu)
        {
            string s = ghiChu == null || ghiChu == DBNull.Value
                ? string.Empty : Convert.ToString(ghiChu).Trim();
            if (s.Length == 0) return string.Empty;

            return "<div class=\"dtg-moc\">“" + Server.HtmlEncode(s) + "”</div>";
        }
    }
}
