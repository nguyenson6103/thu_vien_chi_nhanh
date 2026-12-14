using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// To phieu muon - vua la man hinh tra cuu, vua la ban in cho doc gia ky.
    ///
    /// VI SAO MAN HINH NAY XEM DUOC PHIEU CUA MOI CHI NHANH:
    /// Mot phieu lap tai Ha Noi co the duoc tra tai Da Nang. Thu thu Da Nang
    /// phai doc duoc to phieu do de biet han tra va so lan gia han, neu khong
    /// ho khong tra loi duoc doc gia dang dung truoc mat. Nen o day chi chan
    /// theo VAI TRO.
    ///
    /// Con moi HANH DONG tren trang (nhan tra, huy phieu) van bi chan theo
    /// pham vi chi nhanh - phep chan do nam trong PhieuMuonBLL, khong nam o
    /// day. Xem duoc khong co nghia la sua duoc.
    /// </summary>
    public partial class ChiTietPhieu : BasePage
    {
        // Moc dau cua khoi "Dien bien phieu" (da HTML-encode). Chi trinh bay.
        protected string DienBienNgayMuon = "—", DienBienNoiMuon = "—";

        private int MaPhieu
        {
            get { return ValidationHelper.SoNguyen(Request.QueryString["id"], 0); }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack)
            {
                pnlMoi.Visible = Request.QueryString["moi"] == "1";
                Nap();
            }
        }

        /// <summary>
        /// Doc lai phieu tu CSDL o MOI lan hien - ke ca sau khi bam nut.
        ///
        /// Khong giu Model trong ViewState: sau mot lan nhan tra thi trang
        /// thai cua phieu va cua tung dong da doi, va mot ban chup cu se hien
        /// nut "Nhan tra" cho cuon vua tra xong.
        /// </summary>
        private void Nap()
        {
            PhieuMuonModel p = PhieuMuonBLL.GetById(MaPhieu);
            if (p == null)
            {
                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return;
            }

            ltTieuDeTrang.Text = "Phiếu mượn " + Server.HtmlEncode(p.SoPhieu);
            ltSoPhieu.Text = Server.HtmlEncode(p.SoPhieu);
            ltSoPhieuDuong.Text = Server.HtmlEncode(p.SoPhieu);
            ltNhanTrangThai.Text = HienThi.NhanTrangThaiPhieu(p.TrangThai);

            ltDocGia.Text = Server.HtmlEncode(p.TenDocGia);
            ltSoThe.Text = Server.HtmlEncode(p.SoThe);
            ltChiNhanhMuon.Text = Server.HtmlEncode(p.TenChiNhanhMuon);
            ltNgayMuon.Text = HienThi.Ngay(p.NgayMuon);
            ltHenTra.Text = HienThi.Ngay(p.NgayHenTra);
            ltSoQuyen.Text = Server.HtmlEncode(
                p.SoQuyen + " quyển, còn " + p.SoChuaTra + " chưa trả");

            ltTenKy.Text = Server.HtmlEncode(p.TenDocGia);
            ltNguoiLap.Text = Server.HtmlEncode(TenNguoiLap(p.NguoiLap, p.TenNguoiLap));

            pnlGhiChu.Visible = !string.IsNullOrEmpty(p.GhiChu);
            ltGhiChu.Text = Server.HtmlEncode(ValidationHelper.Trim(p.GhiChu));

            List<ChiTietMuonModel> ds = PhieuMuonBLL.ChiTiet(p.MaPhieu);
            gvChiTiet.DataSource = ds;
            gvChiTiet.DataBind();

            // Dien bien: CUNG danh sach dong vua doc, chi lay dong da tra /
            // bao mat, xep theo ngay tra. Khong doc them gi tu CSDL.
            DienBienNgayMuon = HienThi.Ngay(p.NgayMuon);
            DienBienNoiMuon = Server.HtmlEncode(p.TenChiNhanhMuon);
            var daXong = ds.FindAll(c => c.NgayTra.HasValue || c.TrangThai == 3);
            daXong.Sort((a, b) => Nullable.Compare(a.NgayTra, b.NgayTra));
            rptDienBien.DataSource = daXong;
            rptDienBien.DataBind();

            // Nut "Huy phieu": chi phieu CHO LAY moi huy duoc. Da giao sach ra
            // roi thi khong con la mot phieu de huy - phai nhan tra tung cuon.
            btnHuyPhieu.Visible = p.TrangThai == ChoLay;

            lnkNhanTra.NavigateUrl = "~/Admin/NhanTra.aspx";
            lnkNhanTra.Visible = p.SoChuaTra > 0;
        }

        /// <summary>Trang thai phieu: 1 cho lay - 2 dang muon - 3 da tra het - 4 da huy.</summary>
        private const byte ChoLay = 1;

        /// <summary>
        /// Ten thu thu da lap phieu, de in xuong duoi to phieu.
        ///
        /// Lay tu cot NguoiLap cua phieu - KHONG phai UserID (UserID la tai
        /// khoan cua doc gia; dung no thi dong ky thu thu in ra ten doc gia).
        /// NguoiLap = 0 nghia la phieu do CHINH DOC GIA dang ky tren web
        /// (sp_PhieuMuon_DangKyMuon khong co nguoi lap). Khi do to phieu in ra
        /// khong co ai ky ben thu thu cho den luc doc gia den lay sach.
        /// </summary>
        private static string TenNguoiLap(int nguoiLap, string tenNguoiLap)
        {
            if (nguoiLap <= 0) return "(độc giả tự đăng ký trên web)";
            return string.IsNullOrWhiteSpace(tenNguoiLap) ? "…………" : tenNguoiLap;
        }

        /// <summary>
        /// O "Tra tai" - hai gia tri nay di lien nhau nen tinh o cung mot cho.
        ///
        /// Chua tra thi khong co chi nhanh tra, va viec do KHONG phai thieu du
        /// lieu. In mot dau gach o day ro rang hon la de trong, vi o trong
        /// tren to phieu giay giong nhu mot cho can dien.
        /// </summary>
        protected string TraTai(object tenChiNhanhTra, object ngayTra)
        {
            if (tenChiNhanhTra == null || tenChiNhanhTra == DBNull.Value
                || Convert.ToString(tenChiNhanhTra).Length == 0)
                return "<span class=\"mo\">—</span>";

            return Server.HtmlEncode(Convert.ToString(tenChiNhanhTra))
                + "<div class=\"nho mo\">" + HienThi.Ngay(ngayTra) + "</div>";
        }

        /// <summary>
        /// O phi tre. Phan biet ro BA truong hop, vi ca ba deu ra mot con so:
        /// khong co phi, co phi chua thu, co phi da thu.
        /// </summary>
        protected string NhanPhi(object phiTre, object daThuPhi)
        {
            decimal phi = 0m;
            if (phiTre != null && phiTre != DBNull.Value)
                phi = Convert.ToDecimal(phiTre);

            if (phi <= 0m) return "<span class=\"mo\">—</span>";

            bool daThu = daThuPhi != null && daThuPhi != DBNull.Value
                         && Convert.ToBoolean(daThuPhi);

            return HienThi.SoTien(phi) + " <span class=\"nhan "
                + (daThu ? "nhan-xanh\">đã thu" : "nhan-do\">chưa thu")
                + "</span>";
        }

        /// <summary>
        /// Nhan tra ngay tu to phieu.
        ///
        /// Duong tat nay ton tai vi thuc te o quay: doc gia dat ca xap sach
        /// kem to phieu len ban. Bat thu thu quet lai tung ma vach o man hinh
        /// khac la them mot buoc khong can thiet.
        ///
        /// Chi nhanh nhan tra la CHI NHANH CUA NGUOI DANG BAM - khong phai chi
        /// nhanh cua phieu. Lay chi nhanh cua phieu se ghi sai noi tra ngay
        /// trong truong hop trung tam cua de bai: muon o Ha Noi, tra o Da Nang.
        /// </summary>
        protected void gvChiTiet_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "NhanTra") return;

            int maChiTiet = ValidationHelper.SoNguyen(
                Convert.ToString(e.CommandArgument), 0);
            if (maChiTiet <= 0) return;

            if (!AuthGuard.IsThuThu)
            {
                Bao(false, "Chỉ thủ thư của một chi nhánh mới nhận trả được. "
                    + "Quản trị viên không thuộc chi nhánh nào.");
                Nap();
                return;
            }

            string thongBao;
            int kq = PhieuMuonBLL.NhanTra(maChiTiet, AuthGuard.CurrentChiNhanhId,
                                          AuthGuard.CurrentUserId,
                                          "Nhận trả từ tờ phiếu", out thongBao);
            Bao(kq > 0, thongBao);
            Nap();
        }

        protected void btnHuyPhieu_Click(object sender, EventArgs e)
        {
            string thongBao;
            int kq = PhieuMuonBLL.Huy(MaPhieu, AuthGuard.CurrentUserId,
                                      out thongBao);
            Bao(kq > 0, thongBao);
            Nap();
        }

        private void Bao(bool ok, string thongBao)
        {
            pnlMoi.Visible = false;
            pnlOk.Visible = ok;
            pnlLoi.Visible = !ok;

            if (ok) ltOk.Text = Server.HtmlEncode(thongBao);
            else ltLoi.Text = Server.HtmlEncode(thongBao);
        }
    }
}
