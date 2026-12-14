using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// NHAN TRA TAI LIEU - man hinh trung tam cua de tai.
    ///
    /// De bai: "Nguoi doc co the muon va tra tai lieu o cac chi nhanh khac
    /// nhau cua thu vien."
    ///
    /// Thu thu chi quet ma vach. Ba viec sau do do sp_PhieuMuon_NhanTra lam
    /// trong MOT giao dich:
    ///   1. Dong dong chi tiet, ghi ro TRA O CHI NHANH NAO.
    ///   2. Ghi su kien "nhan tra" tai chi nhanh nhan -> tu day
    ///      fn_ViTriBanSao bao cuon sach dang o day.
    ///   3. Neu chi nhanh nhan KHAC chi nhanh goc thi TU DONG tao lenh luan
    ///      chuyen dua sach ve nha.
    ///
    /// Trang nay KHONG tu tao lenh luan chuyen. Neu tao o day thi mot cuon
    /// tra o chi nhanh khac se co HAI lenh - mot cua thu tuc, mot cua trang.
    /// </summary>
    public partial class NhanTra : BasePage
    {
        /// <summary>
        /// Ten chi nhanh nhan tra (da HTML-encode) de hien lai trong khoi ket
        /// qua. Chi la trinh bay; giu qua ViewState vi KiemChiNhanh chi chay o
        /// lan mo dau tien.
        /// </summary>
        protected string TenChiNhanhLam
        {
            get { return Convert.ToString(ViewState["tencn"] ?? "—"); }
            set { ViewState["tencn"] = value; }
        }

        /// <summary>
        /// Ma ban sao dang tra. Giu trong o an de postback thu hai (bam
        /// "Nhan tra") con biet dang lam viec voi cuon nao.
        ///
        /// Dung ViewState chu khong dung Session: hai the trinh duyet cung mo
        /// man hinh nay se dung Session cua nhau, va thu thu se nhan tra cuon
        /// sach dang hien o the KIA.
        /// </summary>
        private string MaVachDangTra
        {
            get { return Convert.ToString(ViewState["mv"] ?? string.Empty); }
            set { ViewState["mv"] = value; }
        }

        /// <summary>
        /// Chi nhanh dang lam thu tuc.
        ///
        /// Quan tri vien khong thuoc chi nhanh nao nen phai chon; o day lay
        /// theo tham so ?cn=. Thu thu thi luon la chi nhanh cua chinh ho -
        /// KHONG doc tu dia chi, de khong the doi bang cach sua dia chi.
        /// </summary>
        private int ChiNhanhLamViec
        {
            get
            {
                if (AuthGuard.IsThuThu) return AuthGuard.CurrentChiNhanhId;
                return ValidationHelper.SoNguyen(Request.QueryString["cn"], 0);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack)
            {
                if (!KiemChiNhanh()) return;
                NapDangMuon();
            }
        }

        /// <summary>
        /// Bao dam co mot chi nhanh lam viec hop le.
        ///
        /// Quan tri vien mo trang nay ma khong kem ?cn= thi khong biet dang
        /// nhan tra o dau - va viec do quyet dinh ban sao se duoc ghi la dang
        /// o chi nhanh nao. Bat ho chon truoc thay vi doan.
        /// </summary>
        private bool KiemChiNhanh()
        {
            int cn = ChiNhanhLamViec;

            if (cn <= 0)
            {
                pnlTim.Visible = false;
                pnlLoi.Visible = true;
                ltLoi.Text = "Bạn là quản trị viên nên không thuộc chi nhánh nào. "
                    + "Hãy mở màn hình này kèm chi nhánh, ví dụ "
                    + "<code>NhanTra.aspx?cn=1</code>, hoặc chọn chi nhánh ở "
                    + "<a href=\"" + HienThi.Duong("~/Admin/QLChiNhanh.aspx")
                    + "\">màn hình Chi nhánh</a>.";
                return false;
            }

            ChiNhanhModel c = ChiNhanhBLL.GetById(cn);
            if (c == null)
            {
                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return false;
            }

            ltChiNhanh.Text = Server.HtmlEncode(c.MaSo + " – " + c.TenChiNhanh);
            TenChiNhanhLam = ltChiNhanh.Text;
            return true;
        }

        /// <summary>
        /// Danh sach ban sao DANG CHO MUON ma chi nhanh nay cho muon.
        ///
        /// Loc theo TrangThai = 2 (dang cho muon) va theo vi tri hien tai:
        /// mot cuon dang cho muon "tai" chi nhanh nay nghia la chinh chi nhanh
        /// nay da lam thu tuc muon. Danh sach nay chi de bam nhanh; duong
        /// chinh la quet ma vach.
        /// </summary>
        private void NapDangMuon()
        {
            int tongSo;
            List<BanSaoModel> ds = BanSaoBLL.GetPaged(null, ChiNhanhLamViec,
                                                      2, 1, 50, out tongSo);
            gvDangMuon.DataSource = ds;
            gvDangMuon.DataBind();

            ltSoDangMuon.Text = tongSo + " bản sao";
            pnlKhongCoMuon.Visible = ds.Count == 0;
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            Tra(txtMaVach.Text);
        }

        protected void gvDangMuon_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Chon") return;
            string mv = Convert.ToString(e.CommandArgument);
            txtMaVach.Text = mv;
            Tra(mv);
        }

        /// <summary>
        /// Tra mot ma vach va hien trang thai cuon sach.
        ///
        /// KHONG GHI GI O DAY - chi doc. Viec ghi cho tới khi thu thu bam
        /// "Nhan tra". Tra cuu la mot phep doc, va mot phep doc khong duoc
        /// thay doi trang thai he thong.
        /// </summary>
        private void Tra(string maVach)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = false;
            pnlKetQua.Visible = false;
            pnlSeLuanChuyen.Visible = false;
            pnlSeCoPhi.Visible = false;
            MaVachDangTra = string.Empty;

            maVach = ValidationHelper.Trim(maVach).ToUpperInvariant();
            if (maVach.Length == 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Vui lòng nhập mã vạch.";
                NapDangMuon();
                return;
            }

            BanSaoModel b = BanSaoBLL.GetByMaVach(maVach);
            if (b == null)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Không tìm thấy bản sao có mã vạch "
                    + Server.HtmlEncode(maVach) + ".";
                NapDangMuon();
                return;
            }

            MaVachDangTra = b.MaVach;
            pnlKetQua.Visible = true;

            ltTieuDe.Text = Server.HtmlEncode(b.TieuDe);
            ltMaVachHien.Text = Server.HtmlEncode(b.MaVach);
            ltChiNhanhGoc.Text = Server.HtmlEncode(b.TenChiNhanhGoc);
            ltChiNhanhHienTai.Text = Server.HtmlEncode(b.TenChiNhanhHienTai);
            ltNhanTrangThai.Text = HienThi.NhanTrangThaiBanSao(b.TrangThai);

            lnkNhatKy.NavigateUrl = "~/Admin/NhatKyBanSao.aspx?id=" + b.MaBanSao;

            rptNhatKy.DataSource = BanSaoBLL.NhatKy(b.MaBanSao);
            rptNhatKy.DataBind();

            TimDongChiTiet(b);
            NapDangMuon();
        }

        /// <summary>
        /// Tim dong chi tiet muon dang mo cua ban sao, de biet cuon nay dang
        /// o cho ai va hen tra ngay nao.
        ///
        /// Ban sao KHONG dang cho muon (trang thai khac 2) thi khong co gi de
        /// nhan tra: tat nut di va noi ro ly do. De nut bam duoc roi cho thu
        /// tuc tu choi la bat thu thu lam mot viec chac chan that bai.
        /// </summary>
        private void TimDongChiTiet(BanSaoModel b)
        {
            btnNhanTra.Enabled = b.TrangThai == 2;
            btnBaoMat.Enabled = b.TrangThai == 1 || b.TrangThai == 2;

            // Phieu va chi nhanh muon: chi co khi tim thay dong dang mo ben duoi.
            ltSoPhieu.Text = "<span class=\"mo\">—</span>";
            ltChiNhanhMuon.Text = "<span class=\"mo\">—</span>";

            if (b.TrangThai != 2)
            {
                ltNguoiGiu.Text = "<span class=\"mo\">—</span>";
                ltHenTra.Text = "<span class=\"mo\">—</span>";

                pnlSeLuanChuyen.Visible = true;
                ltSeLuanChuyen.Text = b.TrangThai == 1
                    ? "Bản sao này <strong>đang ở trên kệ</strong>, không có ai "
                      + "đang mượn nên không cần nhận trả."
                    : "Bản sao này đang ở trạng thái "
                      + HienThi.NhanTrangThaiBanSao(b.TrangThai)
                      + " nên không nhận trả được.";
                return;
            }

            // Tim phieu dang muon chua ban sao nay.
            int tongSo;
            List<PhieuMuonModel> dsPhieu = PhieuMuonBLL.GetPaged(
                null, null, 2, false, 1, 500, out tongSo);

            foreach (PhieuMuonModel p in dsPhieu)
            {
                foreach (ChiTietMuonModel ct in PhieuMuonBLL.ChiTiet(p.MaPhieu))
                {
                    if (ct.MaBanSao != b.MaBanSao || ct.TrangThai != 1) continue;

                    ViewState["ct"] = ct.MaChiTiet;
                    ltNguoiGiu.Text = Server.HtmlEncode(p.TenDocGia)
                        + " <span class=\"nho mo ma-vach\">" + Server.HtmlEncode(p.SoThe)
                        + "</span>";
                    ltHenTra.Text = HienThi.Ngay(ct.NgayHenTra)
                        + " " + HienThi.NhanTre(ct.SoNgayTre);

                    // Chi la hien them nhung gi phieu vua doc da co san.
                    ltSoPhieu.Text = "<a class=\"ma-vach dam\" href=\""
                        + HienThi.Duong("~/Admin/ChiTietPhieu.aspx?id=" + p.MaPhieu) + "\">"
                        + Server.HtmlEncode(p.SoPhieu) + "</a>";
                    ltChiNhanhMuon.Text = Server.HtmlEncode(p.TenChiNhanhMuon);

                    // Canh bao SE SINH LENH LUAN CHUYEN, truoc khi bam.
                    if (b.MaChiNhanhGoc != ChiNhanhLamViec)
                    {
                        pnlSeLuanChuyen.Visible = true;
                        ltSeLuanChuyen.Text =
                            "Cuốn này <strong>thuộc "
                            + Server.HtmlEncode(b.TenChiNhanhGoc)
                            + "</strong>. Khi nhận trả tại đây, hệ thống sẽ "
                            + "tự tạo một lệnh luân chuyển để đưa sách về nơi "
                            + "nó thuộc về — bạn không phải tạo lệnh thủ công.";
                    }

                    if (ct.SoNgayTre > 0)
                    {
                        int moiNgay = QuyDinhBLL.Lay(QuyDinhBLL.PhiTreMoiNgay, 2000);
                        pnlSeCoPhi.Visible = true;
                        ltSeCoPhi.Text = "Trả trễ <strong>" + ct.SoNgayTre
                            + " ngày</strong>. Hệ thống sẽ ghi phí "
                            + HienThi.SoTien(ct.SoNgayTre * moiNgay) + ".";
                    }
                    return;
                }
            }

            // Ban sao bao "dang cho muon" nhung khong tim thay dong chi tiet
            // nao dang mo -> HAI NGUON DU LIEU NOI HAI CHUYEN KHAC NHAU.
            //
            // Day dung la loai lech ma sp_ThongKe_KiemTraBoDem doi soat (nhanh so 2).
            // Khong im lang bo qua: noi ro va chi sang man hinh doi soat.
            btnNhanTra.Enabled = false;
            pnlLoi.Visible = true;
            ltLoi.Text = "Bản sao báo đang cho mượn nhưng không tìm thấy dòng "
                + "chi tiết mượn nào đang mở. Đây là một chỗ lệch dữ liệu — "
                + "xem <a href=\"" + HienThi.Duong("~/Admin/BaoCao.aspx")
                + "\">Báo cáo · đối soát bộ đếm</a>.";
        }

        protected void btnNhanTra_Click(object sender, EventArgs e)
        {
            int maChiTiet = ValidationHelper.SoNguyen(
                Convert.ToString(ViewState["ct"]), 0);

            if (maChiTiet <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Chưa chọn bản sao nào để nhận trả.";
                NapDangMuon();
                return;
            }

            string thongBao;
            int kq = PhieuMuonBLL.NhanTra(maChiTiet, ChiNhanhLamViec,
                                          AuthGuard.CurrentUserId,
                                          txtGhiChu.Text, out thongBao);

            if (kq <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                Tra(MaVachDangTra);
                return;
            }

            // Nap lai trang thai MOI cua cuon sach de thu thu thay ngay ket
            // qua: no da len ke, va neu can luan chuyen thi lenh da co.
            string mv = MaVachDangTra;
            txtGhiChu.Text = string.Empty;
            Tra(mv);

            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao);
        }

        protected void btnBaoMat_Click(object sender, EventArgs e)
        {
            BanSaoModel b = BanSaoBLL.GetByMaVach(MaVachDangTra);
            if (b == null)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Chưa chọn bản sao nào.";
                NapDangMuon();
                return;
            }

            string thongBao;
            int kq = BanSaoBLL.GhiSuKienTrangThai(b.MaBanSao,
                                                  BanSaoBLL.SuKienBaoMat,
                                                  AuthGuard.CurrentUserId,
                                                  txtGhiChu.Text, out thongBao);

            if (kq <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                Tra(MaVachDangTra);
                return;
            }

            // Ghi phi lam mat cho dong chi tiet tuong ung, neu co.
            //
            // sp_BanSao_GhiSuKienTrangThai da chuyen dong chi tiet sang trang
            // thai "bao mat"; buoc ghi phi la mot thu tuc rieng vi khong phai
            // truong hop nao cung thu phi (sach cu, sach thanh ly...).
            int maChiTiet = ValidationHelper.SoNguyen(
                Convert.ToString(ViewState["ct"]), 0);

            string tbPhi = string.Empty;
            if (maChiTiet > 0) PhiTreBLL.GhiPhiMat(maChiTiet, out tbPhi);

            string mv = MaVachDangTra;
            txtGhiChu.Text = string.Empty;
            Tra(mv);

            pnlOk.Visible = true;
            ltOk.Text = Server.HtmlEncode(thongBao)
                + (tbPhi.Length > 0 ? " " + Server.HtmlEncode(tbPhi) : string.Empty);
        }
    }
}
