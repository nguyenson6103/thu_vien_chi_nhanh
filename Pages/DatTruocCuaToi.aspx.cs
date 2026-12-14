using System;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.Pages
{
    /// <summary>
    /// Cac luot dat truoc cua chinh nguoi dang dang nhap.
    /// </summary>
    public partial class DatTruocCuaToi : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;

            if (AuthGuard.CurrentMaThe <= 0)
            {
                AuthGuard.ChuyenHuong(AuthGuard.IsThuThuTroLen
                    ? "~/Admin/QLDatTruoc.aspx" : "~/Error.aspx?code=404");
                return;
            }

            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            var ds = DatTruocBLL.GetTheoThe(AuthGuard.CurrentMaThe);
            rptDatTruoc.DataSource = ds;
            rptDatTruoc.DataBind();
            pnlTrong.Visible = ds.Count == 0;
            // Trinh bay: an dau bang khi khong co luot dat nao.
            rptDatTruoc.Visible = ds.Count > 0;
        }

        /// <summary>
        /// Cau goi y duoi nhan trang thai.
        ///
        /// Voi luot DANG CHO, cho nguoi doc biet chi nhanh ho chon hien co
        /// bao nhieu ban tren ke: con so 0 giai thich vi sao ho van dang phai
        /// cho, va con so > 0 cho biet thu thu sap chuyen luot dat sang "da
        /// co sach". Khong co cau nay thi trang thai "Đang chờ" khong noi
        /// duoc gi ve viec con phai cho bao lau.
        /// </summary>
        protected string GoiYSanSang(object trangThai, object soTrenKe)
        {
            if (trangThai == null || trangThai == DBNull.Value) return string.Empty;

            int tt = Convert.ToInt32(trangThai);
            int so = soTrenKe == null || soTrenKe == DBNull.Value
                     ? 0 : Convert.ToInt32(soTrenKe);

            if (tt == 1)
            {
                return so > 0
                    ? "chi nhánh đang có " + so + " bản trên kệ"
                    : "chi nhánh chưa có bản nào trên kệ";
            }

            if (tt == 2) return "hãy mang thẻ đến nhận";
            return string.Empty;
        }

        protected void rptDatTruoc_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Huy") return;

            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);

            // docGiaTuHuy = true: DatTruocBLL truyen ma the cua chinh nguoi
            // dang dang nhap xuong thu tuc, va thu tuc kiem luot dat co phai
            // cua the do khong. Ma tren nut la gia tri di kem yeu cau HTTP
            // nen khong tin duoc.
            string thongBao;
            int kq = DatTruocBLL.Huy(ma, true, out thongBao);

            if (kq > 0)
            {
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
            }

            Nap();
        }
    }
}
