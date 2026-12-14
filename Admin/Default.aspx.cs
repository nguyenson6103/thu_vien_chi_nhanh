using System;
using System.Collections.Generic;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Bang dieu khien khu nghiep vu.
    ///
    /// MOI DANH SACH TREN TRANG NAY DUOC LOC THEO CHI NHANH CUA THU THU.
    ///
    /// Vi sao: thu thu Da Nang khong lam gi duoc voi mot cuon sach dang qua
    /// han o Ha Noi. Hien ca he thong cho ho chi lam danh sach viec dai ra va
    /// khien nhung dong THUC SU cua ho bi lan mat. Quan tri vien thi thay
    /// toan he thong - ho la nguoi dieu phoi.
    ///
    /// Day la viec TRINH BAY. Phep chan that su nam trong tang BLL: moi lenh
    /// ghi deu goi AuthGuard.LaThuThuCuaChiNhanh truoc khi lam gi.
    /// </summary>
    public partial class _Default : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Chan ngay dong dau, VA PHAI CO return.
            //
            // Bo chu return thi Page_Load chay tiep sau khi da phat lenh
            // chuyen huong, va moi lenh doc du lieu ben duoi VAN THUC HIEN -
            // than phan hoi se chua ca danh sach ho ten va so dien thoai cua
            // doc gia.
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            // Admin: null = khong loc, thay toan he thong.
            // Thu thu: chi nhanh cua chinh ho.
            int? loc = AuthGuard.IsAdmin ? (int?)null : AuthGuard.CurrentChiNhanhId;

            ltPhamVi.Text = AuthGuard.IsAdmin
                ? "Phạm vi: toàn hệ thống"
                : "Phạm vi: " + Server.HtmlEncode(AuthGuard.CurrentChiNhanhTen);

            NapQuaHan(loc);
            NapLuanChuyen(loc);
            NapDatTruoc(loc);
            NapTongQuan();
            NapDoiSoat();
        }

        private void NapQuaHan(int? loc)
        {
            List<QuaHanModel> ds = ThongKeBLL.QuaHan(loc);

            ltQuaHan.Text = HienThi.So(ds.Count);
            pnlKhongQuaHan.Visible = ds.Count == 0;

            // Chi hien 8 dong dau tren bang dieu khien; xem het thi bam sang
            // man hinh phieu muon.
            gvQuaHan.DataSource = ds.Count > 8 ? ds.GetRange(0, 8) : ds;
            gvQuaHan.DataBind();
        }

        private void NapLuanChuyen(int? loc)
        {
            int tongSo;

            // Hai truy van rieng cho hai trang thai, vi hai o so lieu tro toi
            // hai man hinh khac nhau: "cho gui" la viec cua chi nhanh dang
            // giu sach, "dang tren duong" la viec cua chi nhanh dich.
            List<LuanChuyenModel> choGui = LuanChuyenBLL.GetPaged(
                loc, LuanChuyenBLL.ChoGui, 1, 200, out tongSo);
            ltChoGui.Text = HienThi.So(tongSo);

            List<LuanChuyenModel> dangDi = LuanChuyenBLL.GetPaged(
                loc, LuanChuyenBLL.DangDi, 1, 200, out tongSo);
            ltDangDi.Text = HienThi.So(tongSo);

            var dang = new List<LuanChuyenModel>();
            dang.AddRange(choGui);
            dang.AddRange(dangDi);

            gvLuanChuyen.DataSource = dang.Count > 8 ? dang.GetRange(0, 8) : dang;
            gvLuanChuyen.DataBind();
            pnlKhongLuanChuyen.Visible = dang.Count == 0;
        }

        private void NapDatTruoc(int? loc)
        {
            int tongSo;

            // Truoc khi dem, CAP NHAT nhung luot dat truoc da co sach.
            //
            // De tai nay khong co tien trinh chay nen, nen viec do lam khi co
            // nguoi mo man hinh. Do la mot han che duoc ghi ro trong bao cao,
            // khong phai mot cai nhin sot: neu khong cap nhat o day thi luot
            // dat truoc se mai o trang thai "dang cho" du sach da ve toi ke.
            string tb;
            DatTruocBLL.CapNhatSanSang(loc, out tb);

            DatTruocBLL.GetPaged(loc, 2, 1, 200, out tongSo);
            ltDatSanSang.Text = HienThi.So(tongSo);
        }

        private void NapTongQuan()
        {
            ThongKeModel tk = ThongKeBLL.TongQuan();
            if (tk == null) return;

            ltSoChiNhanh.Text = HienThi.So(tk.SoChiNhanh);
            ltSoTaiLieu.Text = HienThi.So(tk.SoTaiLieu);
            ltSoBanSao.Text = HienThi.So(tk.SoBanSao);
            ltSoTrenKe.Text = HienThi.So(tk.SoTrenKe);
            ltSoDangMuon.Text = HienThi.So(tk.SoDangMuon);
            ltSoThe.Text = HienThi.So(tk.SoTheDangDung);
            ltPhiChuaThu.Text = HienThi.SoTien(tk.PhiChuaThu);
        }

        private void NapDoiSoat()
        {
            List<BoDemLechModel> lech = ThongKeBLL.KiemTraBoDem();

            pnlKhopHet.Visible = lech.Count == 0;
            rptLech.DataSource = lech;
            rptLech.DataBind();
        }
    }
}
