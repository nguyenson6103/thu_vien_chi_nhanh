using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Quan ly luan chuyen ban sao giua cac chi nhanh.
    ///
    /// MOT LENH CO HAI DAU, VA MOI DAU CHI MOT BEN BAM DUOC:
    ///   "Gui di"  -> chi nhanh DANG GIU sach.
    ///   "Nhan ve" -> chi nhanh DICH.
    ///
    /// Cho mot nguoi bam ca hai thi con so "dang tren duong" tro thanh vo
    /// nghia: he thong se ghi rang sach da ve toi noi trong khi no chua roi
    /// khoi chi nhanh cu. Phep chan nam trong LuanChuyenBLL (goi
    /// AuthGuard.LaThuThuCuaChiNhanh cho dung dau cua lenh); ba ham
    /// NutGuiDuoc / NutNhanDuoc / NutHuyDuoc o day chi lo viec AN NUT cho
    /// khoi bam vo ich.
    /// </summary>
    public partial class QLLuanChuyen : BasePage
    {
        private const int CO_TRANG = 20;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack)
            {
                NapOChon();
                NapFormTao();
                DocLocTuDiaChi();
                Nap();
            }
        }

        /// <summary>
        /// Bieu mau tu tao lenh - CHI HIEN VOI THU THU.
        ///
        /// Chi nhanh dang giu sach la ben phai dong goi va mang di, nen chi
        /// ho tao duoc lenh. Quan tri vien khong thuoc chi nhanh nao, va
        /// LuanChuyenBLL.Tao se tu choi - hien bieu mau cho ho chi tao ra mot
        /// bieu mau chac chan bao loi.
        ///
        /// O chon chi nhanh den BO chinh chi nhanh cua nguoi dang dang nhap:
        /// dieu mot cuon ve chinh cho no dang dung la mot lenh vo nghia, va
        /// dieu kien thu 4 cua thu tuc se tu choi no.
        /// </summary>
        private void NapFormTao()
        {
            pnlTao.Visible = AuthGuard.IsThuThu;
            if (!AuthGuard.IsThuThu) return;

            ltChiNhanhToi.Text = Server.HtmlEncode(AuthGuard.CurrentChiNhanhTen);

            ddlDen.Items.Clear();
            foreach (ChiNhanhModel c in ChiNhanhBLL.GetAll(true))
            {
                if (c.MaChiNhanh == AuthGuard.CurrentChiNhanhId) continue;
                ddlDen.Items.Add(new ListItem(c.MaSo + " – " + c.TenChiNhanh,
                                              c.MaChiNhanh.ToString()));
            }
        }

        protected void btnTao_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            // Tra ban sao theo MA VACH - con so thu thu doc duoc tren bia
            // sach. Bat ho go ma noi bo la bat ho tra mot bang khac truoc.
            BanSaoModel b = BanSaoBLL.GetByMaVach(txtMaVach.Text);
            if (b == null)
            {
                Bao(false, "Không tìm thấy bản sao mã vạch "
                    + ValidationHelper.Trim(txtMaVach.Text) + ".");
                Nap();
                return;
            }

            string thongBao;
            int kq = LuanChuyenBLL.Tao(b.MaBanSao,
                ValidationHelper.SoNguyen(ddlDen.SelectedValue, 0),
                AuthGuard.CurrentUserId, txtGhiChu.Text, out thongBao);

            Bao(kq > 0, thongBao);

            if (kq > 0)
            {
                txtMaVach.Text = string.Empty;
                txtGhiChu.Text = string.Empty;

                // Chuyen o loc sang "Cho gui" de lenh vua tao hien ngay tren
                // bang duoi. Tao xong ma khong thay gi thi khong ai biet no
                // co duoc tao hay khong.
                ddlTrangThai.SelectedValue = LuanChuyenBLL.ChoGui.ToString();
            }

            Nap();
        }

        private void Bao(bool ok, string thongBao)
        {
            pnlOk.Visible = ok;
            pnlLoi.Visible = !ok;

            if (ok) ltOk.Text = Server.HtmlEncode(thongBao);
            else ltLoi.Text = Server.HtmlEncode(thongBao);
        }

        /// <summary>
        /// O chon chi nhanh CHI HIEN VOI QUAN TRI VIEN.
        ///
        /// Thu thu luon xem chi nhanh cua chinh ho, va con so do khong doc tu
        /// dia chi - de khong the doi bang cach sua dia chi. Hien mot o chon
        /// cho ho chi tao ra mot dieu khien khong lam gi.
        /// </summary>
        private void NapOChon()
        {
            pnlLocChiNhanh.Visible = AuthGuard.IsAdmin;
            if (!AuthGuard.IsAdmin) return;

            ddlChiNhanh.Items.Clear();
            ddlChiNhanh.Items.Add(new ListItem("— Mọi chi nhánh —", "0"));
            foreach (ChiNhanhModel c in ChiNhanhBLL.GetAll(false))
                ddlChiNhanh.Items.Add(new ListItem(c.MaSo + " – " + c.TenChiNhanh,
                                                   c.MaChiNhanh.ToString()));
        }

        private void DocLocTuDiaChi()
        {
            string tt = Request.QueryString["tt"];
            if (!string.IsNullOrEmpty(tt))
            {
                ListItem it = ddlTrangThai.Items.FindByValue(tt.Trim());
                if (it != null) ddlTrangThai.SelectedValue = it.Value;
            }

            string cn = Request.QueryString["cn"];
            if (AuthGuard.IsAdmin && !string.IsNullOrEmpty(cn))
            {
                ListItem it = ddlChiNhanh.Items.FindByValue(cn.Trim());
                if (it != null) ddlChiNhanh.SelectedValue = it.Value;
            }
        }

        private void Nap()
        {
            int trang = ValidationHelper.SoNguyen(Request.QueryString["trang"], 1);
            if (trang < 1) trang = 1;

            byte? tt = null;
            int n = ValidationHelper.SoNguyen(ddlTrangThai.SelectedValue, 0);
            if (n > 0) tt = (byte)n;

            int? loc = AuthGuard.IsAdmin
                ? SoHoacNull(ddlChiNhanh.SelectedValue)
                : (int?)AuthGuard.CurrentChiNhanhId;

            int tongSo;
            List<LuanChuyenModel> ds = LuanChuyenBLL.GetPaged(loc, tt, trang,
                                                              CO_TRANG, out tongSo);
            gvLuanChuyen.DataSource = ds;
            gvLuanChuyen.DataBind();

            ltTongSo.Text = tongSo + " lệnh";
            pnlTrong.Visible = ds.Count == 0;

            string duong = "QLLuanChuyen.aspx?tt=" + ddlTrangThai.SelectedValue + "&";
            if (AuthGuard.IsAdmin && ddlChiNhanh.SelectedValue != "0")
                duong += "cn=" + ddlChiNhanh.SelectedValue + "&";

            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, duong);

            NapTrinhBay(loc, ds);
        }

        // ---------------- CHI LA TRINH BAY ----------------
        // Ba o KPI va dang xem "theo trang thai". Khong ghi gi, khong them
        // truy van moi: KPI goi lai chinh LuanChuyenBLL.GetPaged (lay 1 dong,
        // chi can tongSo) theo chi nhanh dang loc; bang Kanban dung lai
        // danh sach cua trang dang xem.

        protected int SoChoGui, SoDangDi, SoDaNhan;
        protected int KbChoGui, KbDangDi, KbDaNhan;
        private int? _locKpi;

        private void NapTrinhBay(int? loc, List<LuanChuyenModel> ds)
        {
            _locKpi = loc;
            SoChoGui = DemTheoTrangThai(loc, LuanChuyenBLL.ChoGui);
            SoDangDi = DemTheoTrangThai(loc, LuanChuyenBLL.DangDi);
            SoDaNhan = DemTheoTrangThai(loc, LuanChuyenBLL.DaNhan);

            List<LuanChuyenModel> cho = ds.FindAll(x => x.TrangThai == LuanChuyenBLL.ChoGui);
            List<LuanChuyenModel> di = ds.FindAll(x => x.TrangThai == LuanChuyenBLL.DangDi);
            List<LuanChuyenModel> nhan = ds.FindAll(x => x.TrangThai == LuanChuyenBLL.DaNhan);
            KbChoGui = cho.Count; KbDangDi = di.Count; KbDaNhan = nhan.Count;

            rptKbChoGui.DataSource = cho; rptKbChoGui.DataBind();
            rptKbDangDi.DataSource = di; rptKbDangDi.DataBind();
            rptKbDaNhan.DataSource = nhan; rptKbDaNhan.DataBind();
        }

        private static int DemTheoTrangThai(int? loc, byte trangThai)
        {
            int tong;
            LuanChuyenBLL.GetPaged(loc, trangThai, 1, 1, out tong);
            return tong;
        }

        /// <summary>Duong cua o KPI: loc theo trang thai, giu chi nhanh dang loc (chi quan tri vien).</summary>
        protected string DuongKpi(int trangThai)
        {
            string d = "QLLuanChuyen.aspx?tt=" + trangThai;
            if (AuthGuard.IsAdmin && _locKpi.HasValue) d += "&cn=" + _locKpi.Value;
            return d;
        }

        private static int? SoHoacNull(string s)
        {
            int n = ValidationHelper.SoNguyen(s, 0);
            return n > 0 ? (int?)n : null;
        }

        /// <summary>Nut "Gui di": lenh dang CHO GUI, va nguoi bam la thu thu chi nhanh gui.</summary>
        protected bool NutGuiDuoc(object trangThai, object chiNhanhTu)
        {
            if (trangThai == null || chiNhanhTu == null) return false;
            if (Convert.ToInt32(trangThai) != LuanChuyenBLL.ChoGui) return false;
            return AuthGuard.LaThuThuCuaChiNhanh(Convert.ToInt32(chiNhanhTu));
        }

        /// <summary>
        /// Nut "Nhan ve": lenh CHO GUI hoac DANG TREN DUONG, va nguoi bam la
        /// thu thu chi nhanh dich.
        ///
        /// Cho phep nhan tu trang thai "cho gui" vi thuc te co truong hop hai
        /// chi nhanh gan nhau, sach duoc mang sang ngay ma khong ai bam "gui
        /// di" - sp_LuanChuyen_NhanVe ghi bu su kien gui de nhat ky khong nhay
        /// mot chang.
        /// </summary>
        protected bool NutNhanDuoc(object trangThai, object chiNhanhDen)
        {
            if (trangThai == null || chiNhanhDen == null) return false;
            int tt = Convert.ToInt32(trangThai);
            if (tt != LuanChuyenBLL.ChoGui && tt != LuanChuyenBLL.DangDi) return false;
            return AuthGuard.LaThuThuCuaChiNhanh(Convert.ToInt32(chiNhanhDen));
        }

        /// <summary>
        /// Nut "Huy": chi lenh CHUA GUI, va chi chi nhanh dang giu sach.
        ///
        /// Da gui roi thi sach dang tren duong: huy lenh se de lai mot ban sao
        /// mang trang thai "dang luan chuyen" mai mai, va khong con lenh nao
        /// de bam nhan.
        /// </summary>
        protected bool NutHuyDuoc(object trangThai, object chiNhanhTu)
        {
            if (trangThai == null || chiNhanhTu == null) return false;
            if (Convert.ToInt32(trangThai) != LuanChuyenBLL.ChoGui) return false;
            return AuthGuard.LaThuThuCuaChiNhanh(Convert.ToInt32(chiNhanhTu));
        }

        protected void ddlTrangThai_Changed(object sender, EventArgs e)
        {
            Nap();
        }

        /// <summary>
        /// Xu ly lenh tren tung dong.
        ///
        /// CommandArgument la mot con so DI KEM YEU CAU HTTP nen sua duoc. Ba
        /// ham BLL duoi day deu doc lai lenh tu CSDL va kiem chi nhanh cua
        /// nguoi dang dang nhap - khong tin con so tren nut, va cung khong tin
        /// viec nut do co hien hay khong.
        /// </summary>
        protected void gvLuanChuyen_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            string thongBao;
            int kq;

            switch (e.CommandName)
            {
                case "GuiDi":
                    kq = LuanChuyenBLL.GuiDi(ma, AuthGuard.CurrentUserId, out thongBao);
                    break;
                case "NhanVe":
                    kq = LuanChuyenBLL.NhanVe(ma, AuthGuard.CurrentUserId, out thongBao);
                    break;
                case "Huy":
                    kq = LuanChuyenBLL.Huy(ma, out thongBao);
                    break;
                default:
                    return;
            }

            Bao(kq > 0, thongBao);
            Nap();
        }
    }
}
