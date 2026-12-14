using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Kho ban sao - tung cuon sach vat ly.
    ///
    /// ------------------------------------------------------------------
    /// VI SAO MAN HINH NAY KHONG CO NUT XOA
    ///
    /// sp_BanSao_Insert ghi mot su kien "Nhap kho" cung luc voi dong ban
    /// sao, va sp_BanSao_Delete tu choi moi ban sao DA CO su kien. Hai dieu
    /// do cong lai co nghia la khong ban sao nao xoa duoc qua duong nay -
    /// mot nut "Xoa" o day se luon bao loi.
    ///
    /// Khong the "sua" bang cach cho phep xoa khi chi co dung su kien nhap
    /// kho: trigger trg_SuKienBanSao_ChiThem chan lenh DELETE tren so su
    /// kien, nen dong su kien do khong bo di duoc. Day la gia phai tra cho
    /// so ghi chi-them, va la mot cai gia co y.
    ///
    /// Duong ra cho mot cuon nhap sai la THANH LY. sp_BanSao_Delete van duoc
    /// giu lai vi no la cho phat bieu quy tac nay bang loi bao ro rang,
    /// nhung khong trang nao goi no.
    /// ------------------------------------------------------------------
    /// </summary>
    public partial class QLBanSao : BasePage
    {
        private const int CO_TRANG = 20;

        /// <summary>Ma tai lieu tu ?tl= - loc "moi ban sao cua mot dau sach".</summary>
        private int LocTaiLieu
        {
            get { return ValidationHelper.SoNguyen(Request.QueryString["tl"], 0); }
        }

        /// <summary>
        /// Chi nhanh se nhap kho vao. Thu thu: chi nhanh cua ho. Quan tri
        /// vien khong thuoc chi nhanh nao nen khong nhap kho duoc - va
        /// BanSaoBLL.Them se noi dung cau do.
        /// </summary>
        private int ChiNhanhNhap
        {
            get { return AuthGuard.IsThuThu ? AuthGuard.CurrentChiNhanhId : 0; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack)
            {
                NapOChon();
                DocLocTuDiaChi();
                Nap();
            }
        }

        private void NapOChon()
        {
            ddlChiNhanh.Items.Clear();
            ddlChiNhanh.Items.Add(new ListItem("— Mọi chi nhánh —", "0"));
            foreach (ChiNhanhModel c in ChiNhanhBLL.GetAll(false))
                ddlChiNhanh.Items.Add(new ListItem(c.MaSo + " – " + c.TenChiNhanh,
                                                   c.MaChiNhanh.ToString()));

            if (AuthGuard.IsThuThu)
            {
                ListItem it = ddlChiNhanh.Items.FindByValue(
                    AuthGuard.CurrentChiNhanhId.ToString());
                if (it != null) ddlChiNhanh.SelectedValue = it.Value;
            }
        }

        private void DocLocTuDiaChi()
        {
            txtTuKhoa.Text = ValidationHelper.Trim(Request.QueryString["q"]);
            ChonNeuCo(ddlTrangThai, Request.QueryString["tt"]);
            ChonNeuCo(ddlChiNhanh, Request.QueryString["cn"]);
        }

        private static void ChonNeuCo(DropDownList o, string giaTri)
        {
            if (string.IsNullOrEmpty(giaTri)) return;
            ListItem it = o.Items.FindByValue(giaTri.Trim());
            if (it != null) o.SelectedValue = it.Value;
        }

        /// <summary>
        /// Hai che do nap, va chung dung hai thu tuc khac nhau:
        ///
        ///   ?tl=N  -> sp_BanSao_GetTheoTaiLieu: MOI ban sao cua mot dau sach,
        ///             khong phan trang. Danh sach nay ngan (vai chuc quyen la
        ///             nhieu) va nguoi dung can thay tron ven de biet dau sach
        ///             nay dang phan bo o nhung chi nhanh nao.
        ///   khong  -> sp_BanSao_GetPaged: ca kho, co phan trang.
        ///
        /// Hai duong khong dung chung mot thu tuc vi cau hoi khac nhau: mot
        /// cau la "dau sach nay o dau", cau kia la "chi nhanh nay dang giu gi".
        /// </summary>
        private void Nap()
        {
            if (LocTaiLieu > 0)
            {
                NapTheoTaiLieu();
                return;
            }

            pnlLocTaiLieu.Visible = false;

            int trang = PhanTrang.DocTrang(Request);

            byte? tt = null;
            int n = ValidationHelper.SoNguyen(ddlTrangThai.SelectedValue, 0);
            if (n > 0) tt = (byte)n;

            int cn = ValidationHelper.SoNguyen(ddlChiNhanh.SelectedValue, 0);

            int tongSo;
            List<BanSaoModel> ds = BanSaoBLL.GetPaged(
                txtTuKhoa.Text, cn > 0 ? (int?)cn : null, tt, trang,
                CO_TRANG, out tongSo);

            gvBanSao.DataSource = ds;
            gvBanSao.DataBind();

            ltTongSo.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG, ds.Count);
            pnlTrong.Visible = ds.Count == 0;
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, DuongLoc());
        }

        private void NapTheoTaiLieu()
        {
            TaiLieuModel t = TaiLieuBLL.GetById(LocTaiLieu);
            if (t == null)
            {
                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return;
            }

            pnlLocTaiLieu.Visible = true;
            ltTenTaiLieu.Text = "<strong>" + Server.HtmlEncode(t.TieuDe) + "</strong>";

            List<BanSaoModel> ds = BanSaoBLL.GetTheoTaiLieu(t.MaTaiLieu);
            gvBanSao.DataSource = ds;
            gvBanSao.DataBind();

            ltTongSo.Text = ds.Count + " bản sao";
            pnlTrong.Visible = ds.Count == 0;
            ltPhanTrang.Text = string.Empty;
        }

        private string DuongLoc()
        {
            string d = "QLBanSao.aspx?";
            string q = ValidationHelper.Trim(txtTuKhoa.Text);

            if (q.Length > 0) d += "q=" + Server.UrlEncode(q) + "&";
            if (ddlTrangThai.SelectedValue != "0") d += "tt=" + ddlTrangThai.SelectedValue + "&";
            if (ddlChiNhanh.SelectedValue != "0") d += "cn=" + ddlChiNhanh.SelectedValue + "&";

            return d;
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            AuthGuard.ChuyenHuong("~/Admin/" + DuongLoc() + "trang=1");
        }

        // ------------------------------------------------------------- nhap kho

        protected void btnThem_Click(object sender, EventArgs e)
        {
            if (ChiNhanhNhap <= 0)
            {
                Loi("Bạn là quản trị viên nên không thuộc chi nhánh nào. "
                    + "Việc nhập kho phải do thủ thư của chi nhánh giữ sách làm.");
                return;
            }

            pnlForm.Visible = true;
            pnlOk.Visible = false;
            pnlLoi.Visible = false;

            ChiNhanhModel c = ChiNhanhBLL.GetById(ChiNhanhNhap);
            ltChiNhanhNhap.Text = c == null ? "…………"
                : Server.HtmlEncode(c.MaSo + " – " + c.TenChiNhanh);

            NapOTaiLieu();
            txtMaVach.Text = string.Empty;
            txtTinhTrang.Text = string.Empty;
        }

        /// <summary>
        /// O chon tai lieu cho bieu mau nhap kho.
        ///
        /// Chi lay tai lieu DANG CONG KHAI, va lay mot trang lon thay vi tat
        /// ca: mot o chon vai nghin muc thi khong ai dung duoc. Khi bien muc
        /// lon hon con so nay thi duong dung la mo bieu mau tu man hinh tai
        /// lieu (nut "Bản sao") chu khong phai keo dai o chon.
        /// </summary>
        private void NapOTaiLieu()
        {
            int tongSo;
            List<TaiLieuModel> ds = TaiLieuBLL.GetPaged(null, null, null, 1, 300,
                                                        out tongSo);
            ddlTaiLieu.Items.Clear();
            foreach (TaiLieuModel t in ds)
                ddlTaiLieu.Items.Add(new ListItem(
                    t.TieuDe + (string.IsNullOrEmpty(t.TacGia)
                                ? string.Empty : " — " + t.TacGia),
                    t.MaTaiLieu.ToString()));

            // Mo tu man hinh tai lieu thi chon san dung dau sach do.
            if (LocTaiLieu > 0) ChonNeuCo(ddlTaiLieu, LocTaiLieu.ToString());

            if (tongSo > ds.Count)
                ltChiNhanhNhap.Text += " <span class=\"nho mo\">(ô chọn hiện "
                    + ds.Count + " / " + tongSo + " đầu sách — mở từ màn hình "
                    + "Tài liệu để chọn đúng đầu sách cần nhập)</span>";
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            pnlForm.Visible = false;
        }

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string thongBao;
            int kq = BanSaoBLL.Them(txtMaVach.Text,
                ValidationHelper.SoNguyen(ddlTaiLieu.SelectedValue, 0),
                ChiNhanhNhap, txtTinhTrang.Text, AuthGuard.CurrentUserId,
                out thongBao);

            if (kq <= 0)
            {
                Loi(thongBao);
                return;
            }

            pnlForm.Visible = false;
            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
            Nap();
        }

        private void Loi(string thongBao)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = true;
            ltLoi.Text = Server.HtmlEncode(thongBao);
        }

        protected void gvBanSao_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            byte loai;
            if (e.CommandName == "BaoMat") loai = BanSaoBLL.SuKienBaoMat;
            else if (e.CommandName == "ThanhLy") loai = BanSaoBLL.SuKienThanhLy;
            else return;

            string thongBao;
            int kq = BanSaoBLL.GhiSuKienTrangThai(ma, loai, AuthGuard.CurrentUserId,
                                                  "Ghi từ màn hình kho bản sao",
                                                  out thongBao);

            if (kq > 0)
            {
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else Loi(thongBao);

            Nap();
        }

        /// <summary>
        /// Hai o "thuoc" va "dang o" tren cung mot dong.
        ///
        /// Bang nhau thi in mot dong cho gon. Khac nhau thi in ca hai kem mui
        /// ten - do la tin hieu "cuon nay dang di xa nha", va la thu nguoi
        /// doc man hinh nay tim.
        /// </summary>
        protected string ThuocVaDangO(object tenGoc, object tenHienTai,
                                      object maGoc, object maHienTai)
        {
            string g = Server.HtmlEncode(Convert.ToString(tenGoc));
            string h = Server.HtmlEncode(Convert.ToString(tenHienTai));

            int mg = maGoc == null || maGoc == DBNull.Value ? 0 : Convert.ToInt32(maGoc);
            int mh = maHienTai == null || maHienTai == DBNull.Value
                ? 0 : Convert.ToInt32(maHienTai);

            if (mg == mh) return g + "<div class=\"nho mo\">đang ở nhà</div>";

            return g + "<div class=\"nho\"><span class=\"nhan nhan-cam\">"
                + "đang ở " + h + "</span></div>";
        }

        /// <summary>
        /// Bao mat / thanh ly duoc: nguoi bam la thu thu cua chi nhanh DANG GIU
        /// cuon sach, va cuon do chua o trang thai mat hoac thanh ly.
        /// </summary>
        protected bool XuLyDuoc(object maChiNhanhHienTai, object trangThai)
        {
            if (maChiNhanhHienTai == null || maChiNhanhHienTai == DBNull.Value)
                return false;
            if (!AuthGuard.LaThuThuCuaChiNhanh(Convert.ToInt32(maChiNhanhHienTai)))
                return false;

            if (trangThai == null || trangThai == DBNull.Value) return false;
            int tt = Convert.ToInt32(trangThai);
            return tt == 1 || tt == 2 || tt == 3;
        }
    }
}
