using System;
using System.Web;
using System.Web.UI;
using WebApp.Helpers;

namespace WebApp.MasterPages
{
    /// <summary>
    /// Layout cho khu cong khai va khu doc gia.
    ///
    /// KHONG dat ViewStateUserKey o day: no la thuoc tinh cua
    /// System.Web.UI.Page, khong co trong System.Web.UI.MasterPage. Viec do
    /// nam trong BasePage - xem chu thich cua lop do.
    /// </summary>
    public partial class Site : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            HienMenuTheoQuyen();
            GiuTuKhoaDaTim();
        }

        /// <summary>
        /// An hien menu theo vai tro.
        ///
        /// DAY CHI LA VIEC TRINH BAY, KHONG PHAI PHEP CHAN.
        /// An mot muc menu khong ngan duoc ai go thang dia chi vao thanh
        /// dia chi. Viec chan that su do AuthGuard lam o dau Page_Load cua
        /// tung trang, va phep kiem pham vi chi nhanh thi lam trong tung
        /// nhanh ghi cua tang BLL.
        ///
        /// Neu chi dua vao viec an menu thi mot doc gia go
        /// /Admin/QLTheDocGia.aspx se doc duoc ho ten, email va so dien
        /// thoai cua moi doc gia trong he thong.
        /// </summary>
        private void HienMenuTheoQuyen()
        {
            bool daVao = AuthGuard.IsLoggedIn;

            phChuaDangNhap.Visible = !daVao;
            phDaDangNhap.Visible = daVao;

            if (!daVao) return;

            // Doc gia thay menu the va phieu cua chinh minh. Thu thu va quan
            // tri vien khong co the nen khong thay - nhung ho thay loi vao
            // khu nghiep vu.
            phDocGia.Visible = AuthGuard.CurrentMaThe > 0;
            phNghiepVu.Visible = AuthGuard.IsThuThuTroLen;

            string hoTen = AuthGuard.CurrentFullName;
            if (hoTen.Length == 0) hoTen = AuthGuard.CurrentUserName;

            ltHoTen.Text = Server.HtmlEncode(hoTen);
            ltChuCai.Text = Server.HtmlEncode(ChuCaiDau(hoTen));

            // Thu thu: hien ro DANG LAM VIEC O CHI NHANH NAO.
            //
            // Trong mot he thong phan tan, cau hoi do quyet dinh moi thao tac
            // nghiep vu tiep theo: lap phieu tai dau, nhan tra cho ai, dieu
            // sach di dau. De nguoi dung tu doan la nguon cua nhung thao tac
            // sai ma he thong khong the phat hien.
            if (AuthGuard.IsThuThu && AuthGuard.CurrentChiNhanhTen.Length > 0)
            {
                ltNhanChiNhanh.Text = "<span class=\"nhan-chinhanh\">"
                    + Server.HtmlEncode(AuthGuard.CurrentChiNhanhTen) + "</span>";
            }
            else if (AuthGuard.IsAdmin)
            {
                ltNhanChiNhanh.Text = "<span class=\"nhan-chinhanh\">Toàn hệ thống</span>";
            }
        }

        /// <summary>
        /// Giu lai tu khoa tren o tim sau khi da tim, de nguoi dung sua lai
        /// duoc thay vi phai go tu dau.
        /// </summary>
        private void GiuTuKhoaDaTim()
        {
            if (IsPostBack) return;
            string q = Request.QueryString["q"];
            if (!string.IsNullOrEmpty(q)) txtTim.Text = q;
        }

        /// <summary>
        /// Bam Tim: chuyen sang trang tra cuu voi tu khoa tren dia chi.
        ///
        /// Dat tu khoa tren DIA CHI chu khong giu trong ViewState de nguoi
        /// dung chia se hoac luu lai duoc mot ket qua tra cuu - va de nut Lui
        /// cua trinh duyet hoat dong dung.
        /// </summary>
        protected void btnTim_Click(object sender, EventArgs e)
        {
            string q = ValidationHelper.CatBot(txtTim.Text, 200);
            Response.Redirect("~/Pages/TraCuu.aspx?q=" + HttpUtility.UrlEncode(q));
        }

        /// <summary>Chu cai dau cua ho ten, dung cho hinh tron dai dien.</summary>
        private static string ChuCaiDau(string ten)
        {
            ten = (ten ?? string.Empty).Trim();
            if (ten.Length == 0) return "?";
            return ten.Substring(0, 1).ToUpperInvariant();
        }

        /// <summary>Duong dan mot tep CSS cua du an kem so phien ban (chong cache cu).</summary>
        protected string Css(string ten)
        {
            string ao = "~/Static/css/" + ten + ".css";
            return ResolveUrl(ao) + "?v=" + VersionHelper.Ver(ao);
        }
    }
}
