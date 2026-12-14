using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Bao cao va doi soat.
    ///
    /// ------------------------------------------------------------------
    /// VI SAO THU THU CUNG VAO DUOC TRANG NAY, DU MENU CHI HIEN VOI ADMIN
    ///
    /// Man hinh nhan tra co mot duong dan tro thang xuong day: khi mot ban
    /// sao bao "dang cho muon" nhung khong tim thay dong chi tiet muon nao
    /// dang mo, NhanTra.aspx bao loi va chi sang phan "doi soat bo dem" o
    /// trang nay. Nguoi gap tinh huong do la thu thu dang dung o quay, chu
    /// khong phai quan tri vien.
    ///
    /// Chan theo vai tro Admin o day se bien mot duong dan huu ich thanh
    /// mot trang 403 - va thu thu khong con cach nao biet cho lech nam o
    /// dau. Bao cao la thong tin doc, khong phai quyen han.
    /// ------------------------------------------------------------------
    /// </summary>
    public partial class BaoCao : BasePage
    {
        private const int CO_TRANG_PHI = 20;
        private const int SO_SACH_TOP = 10;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack) NapCa();
        }

        private void NapCa()
        {
            ltLuc.Text = HienThi.NgayGio(DateTime.Now);

            NapTongQuan();
            NapDoiSoat();
            NapChiNhanh();
            NapLuong();
            NapQuaHan();
            NapPhi();
            NapMuonNhieu();
        }

        private void NapTongQuan()
        {
            ThongKeModel t = ThongKeBLL.TongQuan();
            if (t == null) return;

            ltSoChiNhanh.Text = HienThi.So(t.SoChiNhanh);
            ltSoTaiLieu.Text = HienThi.So(t.SoTaiLieu);
            ltSoTrenKe.Text = HienThi.So(t.SoTrenKe);
            ltSoDangMuon.Text = HienThi.So(t.SoDangMuon);
            ltSoLuanChuyen.Text = HienThi.So(t.SoDangLuanChuyen);
            ltSoQuaHan.Text = HienThi.So(t.SoQuaHan);
            ltSoDatTruoc.Text = HienThi.So(t.SoDatTruoc);
            ltPhiChuaThu.Text = HienThi.SoTien(t.PhiChuaThu);
        }

        /// <summary>
        /// Doi soat bo dem.
        ///
        /// BANG RONG LA KET QUA DUNG, va phai noi ro dieu do. Mot bang trong
        /// khong kem cau nao doc y het nhu mot phep kiem chua chay - nguoi doc
        /// khong phan biet duoc "khong co loi" voi "khong kiem".
        /// </summary>
        private void NapDoiSoat()
        {
            List<BoDemLechModel> ds = ThongKeBLL.KiemTraBoDem();

            pnlKhopHet.Visible = ds.Count == 0;
            pnlCoLech.Visible = ds.Count > 0;

            ltNhanDoiSoat.Text = ds.Count == 0
                ? "<span class=\"nhan nhan-xanh\">Khớp hết</span>"
                : "<span class=\"nhan nhan-do\">" + ds.Count + " chỗ lệch</span>";

            if (ds.Count == 0) return;

            gvLech.DataSource = ds;
            gvLech.DataBind();
        }

        private void NapChiNhanh()
        {
            List<ThongKeChiNhanhModel> ds = ThongKeBLL.TheoChiNhanh();
            gvChiNhanh.DataSource = ds;
            gvChiNhanh.DataBind();

            // Bieu do: cung danh sach vua nap, khong truy van them.
            JsonChiNhanh = Json(ds.Select(c => new
            {
                ma = c.MaSo, ten = c.TenChiNhanh,
                trenKe = c.SoTrenKe, dangMuon = c.SoDangMuon,
                phieu = c.SoPhieu, quaHan = c.SoQuaHan, traHo = c.SoNhanTraHo
            }));
        }

        private void NapLuong()
        {
            List<ThongKeLuanChuyenModel> ds = ThongKeBLL.LuanChuyen();
            gvLuong.DataSource = ds;
            gvLuong.DataBind();

            // SoLan = hoan tat (3) + dang chay (1,2) + da huy (4): phan con lai
            // sau hai cot kia chinh la so lenh da huy (sp_ThongKe_LuanChuyen).
            JsonLuong = Json(ds.Select(l => new
            {
                tu = l.TuMaSo, den = l.DenMaSo,
                tuTen = l.TuTen, denTen = l.DenTen,
                hoanTat = l.SoHoanTat, dangChay = l.SoDangChay,
                daHuy = Math.Max(0, l.SoLan - l.SoHoanTat - l.SoDangChay)
            }));
            pnlKhongLuong.Visible = ds.Count == 0;
        }

        /// <summary>
        /// Sach qua han.
        ///
        /// Thu thu chi thay chi nhanh cua minh - do la danh sach ho phai goi
        /// dien nhac. Quan tri vien thay toan bo.
        /// </summary>
        private void NapQuaHan()
        {
            int? loc = AuthGuard.IsThuThu ? (int?)AuthGuard.CurrentChiNhanhId : null;

            List<QuaHanModel> ds = ThongKeBLL.QuaHan(loc);
            gvQuaHan.DataSource = ds;
            gvQuaHan.DataBind();

            pnlKhongQuaHan.Visible = ds.Count == 0;
            ltSoQuaHanBang.Text = ds.Count + " lượt"
                + (loc == null ? " (toàn hệ thống)" : " tại chi nhánh của bạn");
        }

        /// <summary>
        /// Phi chua thu.
        ///
        /// KHONG loc theo chi nhanh, ke ca voi thu thu: doc gia muon o chi
        /// nhanh nay hoan toan co the den dong phi o chi nhanh khac - dung
        /// tinh than "phan tan" cua de bai, va PhiTreBLL.Thu cung khong chan
        /// theo chi nhanh.
        /// </summary>
        private void NapPhi()
        {
            int trang = PhanTrang.DocTrang(Request);

            int tongSo;
            List<PhiTreModel> ds = PhiTreBLL.GetPaged(null, true, trang,
                                                      CO_TRANG_PHI, out tongSo);
            gvPhi.DataSource = ds;
            gvPhi.DataBind();

            pnlKhongPhi.Visible = ds.Count == 0;
            ltTongPhi.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG_PHI, ds.Count);
            ltPhanTrangPhi.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG_PHI,
                                                 "BaoCao.aspx?");
        }

        private void NapMuonNhieu()
        {
            List<SachMuonNhieuModel> ds = ThongKeBLL.SachMuonNhieu(SO_SACH_TOP);
            gvMuonNhieu.DataSource = ds;
            gvMuonNhieu.DataBind();

            JsonMuonNhieu = Json(ds.Select(t => new { ten = t.TieuDe, luot = t.SoLanMuon }));
            pnlKhongMuon.Visible = ds.Count == 0;
        }

        protected void gvPhi_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Thu") return;

            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            string thongBao;
            int kq = PhiTreBLL.Thu(ma, AuthGuard.CurrentUserId, out thongBao);

            if (kq > 0)
            {
                pnlLoi.Visible = false;
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else
            {
                pnlOk.Visible = false;
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
            }

            // Nap lai TAT CA: thu mot khoan phi doi ca con so "phi chua thu"
            // o phan tong quan. Nap lai mot bang thoi se de lai mot con so cu
            // ngay tren dau trang.
            NapCa();
        }

        // ------------------------------------------------------ du lieu bieu do

        /// <summary>Du lieu bieu do ECharts (JSON), lay tu chinh cac danh sach da nap cho bang.</summary>
        protected string JsonChiNhanh = "[]";
        protected string JsonLuong = "[]";
        protected string JsonMuonNhieu = "[]";

        /// <summary>JSON an toan de dat trong the script.</summary>
        private static string Json(object o)
        {
            return JsonHelper.Chuoi(o).Replace("</", "<\\/");
        }

        /// <summary>Do lech, kem dau - de biet bo dem dang dem thua hay thieu.</summary>
        protected string Lech(object luu, object dung)
        {
            int a = luu == null || luu == DBNull.Value ? 0 : Convert.ToInt32(luu);
            int b = dung == null || dung == DBNull.Value ? 0 : Convert.ToInt32(dung);
            int d = a - b;

            if (d == 0) return "<span class=\"mo\">0</span>";

            return "<span class=\"nhan nhan-do\">"
                + (d > 0 ? "+" : string.Empty) + d + "</span>";
        }

        /// <summary>
        /// So ngay trung binh mot chang luan chuyen.
        ///
        /// Chi co nghia khi da co lenh HOAN TAT. Chua hoan tat lenh nao thi
        /// sp_ThongKe_LuanChuyen tra ve 0, va in "0 ngay" o day se noi rang
        /// sach di mat khong ngay nao - mot con so sai han so voi "chua biet".
        /// </summary>
        protected string NgayTrungBinh(object soNgay, object soHoanTat)
        {
            int xong = soHoanTat == null || soHoanTat == DBNull.Value
                ? 0 : Convert.ToInt32(soHoanTat);
            if (xong <= 0) return "<span class=\"mo\">chưa có chặng nào xong</span>";

            int n = soNgay == null || soNgay == DBNull.Value
                ? 0 : Convert.ToInt32(soNgay);
            return n + " ngày";
        }
    }
}
