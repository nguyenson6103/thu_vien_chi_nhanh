using System;
using System.Web;

namespace WebApp
{
    /// <summary>
    /// Ghi moi loi CHUA BAT ra tep log (xem Helpers/LogHelper). customErrors da
    /// chuyen nguoi dung sang trang loi than thien, nhung neu khong ghi lai o day
    /// thi nguoi van hanh khong bao gio biet trang nao vua sap.
    /// </summary>
    public class Global : HttpApplication
    {
        protected void Application_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();
            if (ex == null) return;

            // 404 (go sai duong dan) khong phai loi he thong, khong ghi cho do nhieu.
            HttpException he = ex as HttpException;
            if (he != null && he.GetHttpCode() == 404) return;

            WebApp.Helpers.LogHelper.Loi(ex);
        }
    }
}
