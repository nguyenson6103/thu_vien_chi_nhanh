using System;
using WebApp.Helpers;

namespace WebApp
{
    /// <summary>
    /// Trang loi dung chung.
    ///
    /// TRA VE DUNG MA HTTP TUONG UNG, khong tra ve 200.
    ///
    /// Vi sao quan trong: mot trang loi tra ve 200 noi voi moi thu doc no -
    /// trinh duyet, bo nho dem, may chu proxy, cong cu kiem thu - rang yeu
    /// cau da THANH CONG. Bo kiem tu dong cua de tai nay doc ma HTTP de xac
    /// nhan viec chan quyen co that su xay ra; neu trang nay tra ve 200 thi
    /// moi phep kiem "doc gia khong vao duoc khu nghiep vu" deu dat trong
    /// khi khong chan duoc gi.
    /// </summary>
    public partial class Error : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string ma = ValidationHelper.Trim(Request.QueryString["code"]);

            switch (ma)
            {
                case "403":
                    Dat(403, "403", "Không có quyền truy cập",
                        "Tài khoản của bạn không được phép mở trang này. "
                        + "Nếu bạn là thủ thư, hãy kiểm tra lại chi nhánh mình phụ trách.");
                    lnkDangNhap.Visible = !AuthGuard.IsLoggedIn;
                    break;

                case "404":
                    Dat(404, "404", "Không tìm thấy trang",
                        "Địa chỉ bạn mở không tồn tại, hoặc tài liệu đã được rút khỏi danh mục.");
                    break;

                default:
                    // Khong ro thi coi la 404: an toan hon la tra ve 200 va
                    // noi rang moi thu binh thuong.
                    Dat(404, "404", "Không tìm thấy trang",
                        "Địa chỉ bạn mở không tồn tại.");
                    break;
            }
        }

        private void Dat(int maHttp, string maHien, string tieuDe, string moTa)
        {
            // TrySkipIisCustomErrors = true la BAT BUOC: khong co no thi IIS
            // thay ma 403/404 se thay noi dung trang nay bang trang loi mac
            // dinh cua chinh IIS, va cau giai thich bang tieng Viet bien mat.
            Response.StatusCode = maHttp;
            Response.TrySkipIisCustomErrors = true;

            ltMa.Text = maHien;
            ltTieuDe.Text = Server.HtmlEncode(tieuDe);
            ltMoTa.Text = Server.HtmlEncode(moTa);
            ltTieuDeTrang.Text = Server.HtmlEncode(maHien + " – " + tieuDe);
        }
    }
}
