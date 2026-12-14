using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Danh ba cac chi nhanh. KHONG doi hoi dang nhap.
    ///
    /// Dung GetTongQuan chu khong dung GetAll: trang nay can bon con so cua
    /// tung chi nhanh, va bon con so do suy ra tu so su kien nen phai lay
    /// bang thu tuc co tinh toan. Dung GetAll roi tu dem o C# se sinh ra mot
    /// ban thu hai cua phep dem - va hai ban thi som muon lech.
    /// </summary>
    public partial class DanhSachChiNhanh : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            List<ChiNhanhModel> ds = ChiNhanhBLL.GetTongQuan();

            // Chi hien chi nhanh DANG HOAT DONG cho nguoi doc: mot chi nhanh
            // da ngung hoat dong van con trong CSDL de giu lich su, nhung dua
            // vao danh ba se lam nguoi doc den mot noi da dong cua.
            List<ChiNhanhModel> hien = new List<ChiNhanhModel>();
            foreach (ChiNhanhModel c in ds)
            {
                if (c.KichHoat) hien.Add(c);
            }

            rptChiNhanh.DataSource = hien;
            rptChiNhanh.DataBind();

            pnlTrong.Visible = hien.Count == 0;
            ltTongSo.Text = hien.Count + " chi nhánh đang hoạt động";
        }
    }
}
