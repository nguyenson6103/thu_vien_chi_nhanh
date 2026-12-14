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
        // Con so cho bieu do tinh trang ban sao. CHI LA TRINH BAY: lay tu
        // cung mot ThongKeModel ma trang von da doc, khong them truy van.
        protected int SoTrenKe, SoDangMuonBS, SoLuanChuyenBS, SoKhacBS;
        protected string DuLieuBanSaoJson = "null";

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
            NapTongQuan(loc);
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

            List<DatTruocModel> ds = DatTruocBLL.GetPaged(loc, 2, 1, 200, out tongSo);
            ltDatSanSang.Text = HienThi.So(tongSo);

            // Hien lai chinh danh sach vua doc (6 dong dau) - chi trinh bay.
            rptDatTruoc.DataSource = ds.Count > 6 ? ds.GetRange(0, 6) : ds;
            rptDatTruoc.DataBind();
            rptDatTruoc.Visible = ds.Count > 0;
            pnlKhongDatTruoc.Visible = ds.Count == 0;
        }

        // Nhan cua khung so lieu: toan he thong (admin) hay chi nhanh (thu thu).
        protected string TieuDeKho = "Toàn hệ thống";
        protected string MoTaKho = "Tình trạng bản sao ở mọi chi nhánh.";
        protected string NhanOSoDau = "chi nhánh";

        private void NapTongQuan(int? loc)
        {
            // Thu thu: so lieu chi nhanh cua ho (sp_ThongKe_TongQuan @MaChiNhanh).
            ThongKeModel tk = ThongKeBLL.TongQuan(loc);
            if (tk == null) return;

            if (loc.HasValue)
            {
                TieuDeKho = "Kho tại chi nhánh";
                MoTaKho = "Bản sao đang nằm tại " + Server.HtmlEncode(AuthGuard.CurrentChiNhanhTen) + ".";
                NhanOSoDau = "thủ thư";
                ltSoChiNhanh.Text = HienThi.So(tk.SoThuThu);
            }
            else
            {
                ltSoChiNhanh.Text = HienThi.So(tk.SoChiNhanh);
            }
            ltSoTaiLieu.Text = HienThi.So(tk.SoTaiLieu);
            ltSoBanSao.Text = HienThi.So(tk.SoBanSao);
            ltSoTrenKe.Text = HienThi.So(tk.SoTrenKe);
            ltSoDangMuon.Text = HienThi.So(tk.SoDangMuon);
            ltSoThe.Text = HienThi.So(tk.SoTheDangDung);
            ltPhiChuaThu.Text = HienThi.SoTien(tk.PhiChuaThu);

            // Bieu do: tren ke / dang cho muon / dang luan chuyen / con lai
            // (chua nhap kho, da mat, da thanh ly) - cung tu sp_ThongKe_TongQuan.
            SoTrenKe = tk.SoTrenKe;
            SoDangMuonBS = tk.SoDangMuon;
            SoLuanChuyenBS = tk.SoDangLuanChuyen;
            SoKhacBS = Math.Max(0, tk.SoBanSao - tk.SoTrenKe - tk.SoDangMuon - tk.SoDangLuanChuyen);

            var duLieu = new List<object>
            {
                new { name = "Trên kệ", value = SoTrenKe },
                new { name = "Đang cho mượn", value = SoDangMuonBS },
                new { name = "Đang luân chuyển", value = SoLuanChuyenBS },
                new { name = "Khác", value = SoKhacBS }
            };
            DuLieuBanSaoJson = JsonHelper.Chuoi(duLieu).Replace("</", "<\\/");
        }

        private void NapDoiSoat()
        {
            List<BoDemLechModel> lech = ThongKeBLL.KiemTraBoDem();

            pnlKhopHet.Visible = lech.Count == 0;
            rptLech.DataSource = lech;
            rptLech.DataBind();

            // Repeater van ve HeaderTemplate ("Co cho lech") khi danh sach
            // rong - an han di khi khong co cho lech nao.
            rptLech.Visible = lech.Count > 0;
        }
    }
}
