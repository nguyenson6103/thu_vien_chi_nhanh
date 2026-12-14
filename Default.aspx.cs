using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp
{
    /// <summary>
    /// Trang chu.
    ///
    /// KHONG DOI HOI DANG NHAP. De bai xep "Tim kiem thong tin" vao nhom
    /// nguoi doc, va viec tra cuu danh muc khong doi hoi the doc gia: nguoi
    /// ta tra cuu truoc, roi moi den thu vien lam the.
    ///
    /// Lop ke thua ten la _Default vi "Default" la tu khoa cua C#.
    /// </summary>
    public partial class _Default : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            NapSoLieu();
            NapTaiLieuMoi();
            NapPhuTro();
        }

        /// <summary>
        /// Bon o so lieu tren dau trang.
        ///
        /// Ca bon con so lay tu MOT lan goi sp_ThongKe_TongQuan, khong goi
        /// bon lan: bon truy van rieng se cho bon anh chup o bon thoi diem
        /// khac nhau, va tong cua chung co the khong khop nhau.
        /// </summary>
        private void NapSoLieu()
        {
            ThongKeModel tk = ThongKeBLL.TongQuan();
            if (tk == null) return;

            ltSoTaiLieu.Text = HienThi.So(tk.SoTaiLieu);
            ltSoTrenKe.Text = HienThi.So(tk.SoTrenKe);
            ltSoDangMuon.Text = HienThi.So(tk.SoDangMuon);
            ltSoLuanChuyen.Text = HienThi.So(tk.SoDangLuanChuyen);
            ltSoChiNhanh.Text = HienThi.So(tk.SoChiNhanh);
        }

        /// <summary>
        /// Tai lieu moi nhap.
        ///
        /// Truyen maChiNhanh = null (khong loc theo chi nhanh) va
        /// chiConTrenKe = false: trang chu hien ca nhung dau dang duoc muon
        /// het, vi nguoi doc van muon biet thu vien CO tai lieu do - va co
        /// the dat truoc.
        /// </summary>
        private void NapTaiLieuMoi()
        {
            int tongSo;
            List<TaiLieuModel> ds = TaiLieuBLL.TraCuu(null, null, null, null,
                                                      false, 1, 8, out tongSo);

            rptMoi.DataSource = ds;
            rptMoi.DataBind();
            pnlChuaCo.Visible = ds.Count == 0;

            gvMuonNhieu.DataSource = ThongKeBLL.SachMuonNhieu(6);
            gvMuonNhieu.DataBind();
        }

        private void NapPhuTro()
        {
            rptChiNhanh.DataSource = ChiNhanhBLL.GetTongQuan();
            rptChiNhanh.DataBind();

            rptChuDe.DataSource = ChuDeBLL.GetAll(true);
            rptChuDe.DataBind();
        }

        /// <summary>
        /// O tim lon tren hero: giong het o tim tren header (Site.master) -
        /// chuyen sang trang tra cuu voi tu khoa tren dia chi.
        /// </summary>
        protected void btnTimLon_Click(object sender, EventArgs e)
        {
            string q = ValidationHelper.CatBot(txtTimLon.Text, 200);
            Response.Redirect("~/Pages/TraCuu.aspx?q=" + System.Web.HttpUtility.UrlEncode(q));
        }

        private static readonly string[] ICON_CHU_DE =
        {
            "ph-desktop", "ph-chart-line-up", "ph-book-open-text", "ph-flask",
            "ph-globe-hemisphere-west", "ph-scales", "ph-palette", "ph-heartbeat"
        };

        /// <summary>Icon trang tri cho the chu de - xoay vong theo thu tu, khong mang nghia du lieu.</summary>
        protected string IconChuDe(int i)
        {
            return ICON_CHU_DE[i % ICON_CHU_DE.Length];
        }
    }
}
