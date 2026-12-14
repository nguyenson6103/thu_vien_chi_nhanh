using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Chi tiet mot chi nhanh. KHONG doi hoi dang nhap.
    ///
    /// Bang "sach cua chi nhanh khac dang o day" la phan dang chu y: no chi
    /// co dong khi nghiep vu trung tam cua de bai da thuc su xay ra - mot
    /// cuon duoc tra o chi nhanh khac chi nhanh goc va dang cho chuyen ve.
    /// </summary>
    public partial class ChiTietChiNhanh : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            int ma = ValidationHelper.SoNguyen(Request.QueryString["id"], 0);
            ChiNhanhModel cn = ChiNhanhBLL.GetById(ma);

            if (cn == null)
            {
                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return;
            }

            ltTieuDeTrang.Text = Server.HtmlEncode(cn.TenChiNhanh);
            ltDuongDanTen.Text = Server.HtmlEncode(cn.TenChiNhanh);
            ltMaSo.Text = Server.HtmlEncode(cn.MaSo);
            ltTen.Text = Server.HtmlEncode(cn.TenChiNhanh);
            ltDiaChi.Text = Server.HtmlEncode(cn.DiaChi);
            ltDienThoai.Text = HienThi.HoacGach(cn.DienThoai);
            ltGioMoCua.Text = HienThi.HoacGach(cn.GioMoCua);
            ltTrangThai.Text = cn.KichHoat
                ? "<span class=\"nhan nhan-xanh\">Đang hoạt động</span>"
                : "<span class=\"nhan nhan-do\">Đang ngừng hoạt động</span>";

            lnkTaiLieuTaiDay.NavigateUrl =
                "~/Pages/TraCuu.aspx?cn=" + cn.MaChiNhanh + "&conke=1";

            NapSoLieu(cn.MaChiNhanh);
            NapSachCuaChiNhanhKhac(cn.MaChiNhanh);
        }

        /// <summary>
        /// Bon con so cua chi nhanh.
        ///
        /// Doc tu sp_ChiNhanh_GetTongQuan roi loc lay dung chi nhanh nay, thay
        /// vi viet mot thu tuc rieng: bon con so o day phai TRUNG KHIT voi bon
        /// con so tren trang danh ba, va cach chac chan nhat de chung trung
        /// nhau la doc cung mot nguon.
        /// </summary>
        private void NapSoLieu(int maChiNhanh)
        {
            foreach (ChiNhanhModel c in ChiNhanhBLL.GetTongQuan())
            {
                if (c.MaChiNhanh != maChiNhanh) continue;

                ltSoTrenKe.Text = HienThi.So(c.SoTrenKe);
                ltSoDangMuon.Text = HienThi.So(c.SoDangMuon);
                ltSoTheCap.Text = HienThi.So(c.SoTheCap);
                ltSoThuThu.Text = HienThi.So(c.SoThuThu);
                return;
            }
        }

        /// <summary>
        /// Ban sao dang NAM VAT LY tai chi nhanh nay nhung THUOC chi nhanh khac.
        ///
        /// Loc o C# chu khong viet thu tuc rieng: sp_BanSao_GetPaged da tra ve
        /// ca MaChiNhanhGoc va MaChiNhanhHienTai, nen phep so sanh hai cot do
        /// la mot dong dieu kien - khong dang mot thu tuc moi. So ban sao cua
        /// mot chi nhanh luon nho nen doc mot trang lon la du.
        /// </summary>
        private void NapSachCuaChiNhanhKhac(int maChiNhanh)
        {
            int tongSo;
            List<BanSaoModel> ds = BanSaoBLL.GetPaged(null, maChiNhanh, null,
                                                      1, 500, out tongSo);

            var khach = new List<BanSaoModel>();
            foreach (BanSaoModel b in ds)
            {
                if (b.MaChiNhanhGoc != maChiNhanh) khach.Add(b);
            }

            gvKhachO.DataSource = khach;
            gvKhachO.DataBind();
            pnlKhongCoKhach.Visible = khach.Count == 0;
        }
    }
}
