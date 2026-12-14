using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Lap phieu muon tai quay.
    ///
    /// TRANG NAY KHONG TU KIEM BAY DIEU KIEN CHO MUON. Bay dieu kien do nam
    /// trong sp_PhieuMuon_LapPhieu - xem chu thich cua PhieuMuonBLL.
    ///
    /// Viec cua trang: chi hien nhung ban sao THUC SU CHON DUOC (dang tren ke
    /// tai chinh chi nhanh nay), va bao truoc ba ly do tu choi hay gap de thu
    /// thu khong phai chon xong roi lam lai.
    /// </summary>
    public partial class LapPhieu : BasePage
    {
        /// <summary>
        /// Ten chi nhanh lam thu tuc, da HTML-encode - hien lai o khung tom
        /// tat phieu. Chi la trinh bay. Giu qua ViewState vi KiemChiNhanh chi
        /// chay o lan mo dau tien.
        /// </summary>
        protected string TenChiNhanhLam
        {
            get { return Convert.ToString(ViewState["tencn"] ?? "—"); }
            set { ViewState["tencn"] = value; }
        }

        private Dictionary<int, LoaiTaiLieuModel> _loai;

        /// <summary>
        /// Han tra DU KIEN cua mot ban sao neu cho muon hom nay: hom nay cong
        /// SoNgayMuon cua loai tai lieu - dung cong thuc ma
        /// sp_PhieuMuon_LapPhieu dung de ghi han tung dong. CHI LA TRINH BAY;
        /// han that do thu tuc ghi khi lap phieu.
        /// </summary>
        protected string HanTraDuKien(object maLoai)
        {
            if (_loai == null)
            {
                _loai = new Dictionary<int, LoaiTaiLieuModel>();
                foreach (LoaiTaiLieuModel l in LoaiTaiLieuBLL.GetAll(false))
                    _loai[l.MaLoai] = l;
            }

            int ma = maLoai == null || maLoai == DBNull.Value ? 0 : Convert.ToInt32(maLoai);
            LoaiTaiLieuModel loai;
            if (!_loai.TryGetValue(ma, out loai)) return "<span class=\"mo\">—</span>";

            // Loai khong cho muon ve nha: khong co han tra de du kien.
            if (!loai.ChoMuonVeNha) return "<span class=\"nhan nhan-xam\">Không cho mượn về nhà</span>";

            int soNgay = loai.SoNgayMuon;
            DateTime han = DateTime.Today.AddDays(soNgay);
            return "<span data-han=\"" + han.ToString("yyyy-MM-dd") + "\">"
                 + HienThi.Ngay(han) + "</span>"
                 + "<div class=\"nho mo\">" + soNgay + " ngày</div>";
        }

        private int MaTheDaTra
        {
            get { return ValidationHelper.SoNguyen(
                Convert.ToString(ViewState["the"]), 0); }
            set { ViewState["the"] = value; }
        }

        /// <summary>
        /// Chi nhanh lam thu tuc. Thu thu: chi nhanh cua chinh ho, KHONG doc
        /// tu dia chi. Quan tri vien: theo tham so ?cn=.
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

                // Cho phep mo san mot the qua dia chi, de tu man hinh the doc
                // gia bam sang lap phieu duoc.
                string soThe = Request.QueryString["the"];
                if (!string.IsNullOrEmpty(soThe))
                {
                    txtSoThe.Text = soThe;
                    TraThe(soThe);
                }
            }
        }

        private bool KiemChiNhanh()
        {
            int cn = ChiNhanhLamViec;

            if (cn <= 0)
            {
                pnlTimThe.Visible = false;
                pnlLoi.Visible = true;
                ltLoi.Text = "Bạn là quản trị viên nên không thuộc chi nhánh nào. "
                    + "Hãy mở màn hình này kèm chi nhánh, ví dụ "
                    + "<code>LapPhieu.aspx?cn=1</code>.";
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

        protected void btnTimThe_Click(object sender, EventArgs e)
        {
            TraThe(txtSoThe.Text);
        }

        /// <summary>
        /// Tra the theo so the va hien tinh trang.
        ///
        /// Ba ly do tu choi hien ngay o day, TRUOC khi thu thu chon sach:
        /// the het hieu luc, tai khoan bi khoa, hoac dang co sach qua han.
        /// Ba dieu kien nay do sp_PhieuMuon_LapPhieu kiem lan cuoi; hien
        /// truoc chi de khong bat nguoi doc dung cho o quay mot cach vo ich.
        /// </summary>
        private void TraThe(string soThe)
        {
            TraThe(soThe, null);
        }

        /// <param name="giuChon">Ban sao da tich truoc khi tra lai (tim sach
        /// lan nua, hoac lap phieu bi tu choi). null = tra the moi, bo chon.</param>
        private void TraThe(string soThe, List<int> giuChon)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = false;
            pnlThe.Visible = false;
            pnlCanhBao.Visible = false;
            MaTheDaTra = 0;

            soThe = ValidationHelper.Trim(soThe);
            if (soThe.Length == 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Vui lòng nhập số thẻ.";
                return;
            }

            TheDocGiaModel t = TheDocGiaBLL.GetBySoThe(soThe);
            if (t == null)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Không tìm thấy thẻ số " + Server.HtmlEncode(soThe) + ".";
                return;
            }

            MaTheDaTra = t.MaThe;
            pnlThe.Visible = true;

            ltTenDocGia.Text = Server.HtmlEncode(t.HoTen);
            ltSoTheHien.Text = Server.HtmlEncode(t.SoThe);
            ltChiNhanhCap.Text = Server.HtmlEncode(t.TenChiNhanh);
            ltHanThe.Text = HienThi.Ngay(t.NgayHetHan);
            ltNhanThe.Text = HienThi.NhanTheConHieuLuc(t.ConHieuLuc);

            int hanMuc = QuyDinhBLL.Lay(QuyDinhBLL.MuonToiDa, 5);
            ltDangGiu.Text = Server.HtmlEncode(
                t.SoDangMuon + " / " + hanMuc + " quyển");

            CanhBaoTruoc(t, hanMuc);
            NapTrenKe(giuChon);
        }

        private void CanhBaoTruoc(TheDocGiaModel t, int hanMuc)
        {
            var ly = new List<string>();

            if (!t.ConHieuLuc)
                ly.Add("thẻ <strong>không còn hiệu lực</strong> (hết hạn hoặc đang bị khoá)");

            if (!t.TaiKhoanMo)
                ly.Add("tài khoản của độc giả <strong>đang bị khoá</strong>");

            if (t.SoDangMuon >= hanMuc)
                ly.Add("đã <strong>đủ hạn mức</strong> " + hanMuc + " quyển");

            // Sach qua han: doc tu vw_SachQuaHan qua ThongKeBLL, khong tu dem.
            foreach (QuaHanModel q in ThongKeBLL.QuaHan(null))
            {
                if (q.MaThe != t.MaThe) continue;
                ly.Add("đang có <strong>tài liệu quá hạn</strong> chưa trả");
                break;
            }

            if (ly.Count == 0)
            {
                btnLap.Enabled = true;
                return;
            }

            // Van cho bam nut: quyet dinh cuoi cung do thu tuc o CSDL dua ra.
            // Tat nut o day se lam thu thu khong the thu lai sau khi nguoi doc
            // vua tra sach xong - trong khi luc do dieu kien da het.
            pnlCanhBao.Visible = true;
            ltCanhBao.Text = "Hệ thống sẽ từ chối lập phiếu vì: "
                + string.Join("; ", ly.ToArray()) + ".";
        }

        /// <summary>
        /// Ban sao dang tren ke TAI CHINH CHI NHANH NAY.
        ///
        /// TrangThai = 1 nghia la "tren ke"; loc them theo vi tri hien tai la
        /// chi nhanh dang lam thu tuc. Hai dieu kien nay chinh la dieu kien so
        /// 5 cua thu tuc lap phieu.
        /// </summary>
        private void NapTrenKe(List<int> giuChon)
        {
            int tongSo;
            List<BanSaoModel> ds = BanSaoBLL.GetPaged(
                ValidationHelper.Trim(txtTuKhoa.Text), ChiNhanhLamViec, 1,
                1, 60, out tongSo);

            // Giu nhung cuon da tich: tim cuon tiep theo (quet nhieu ma vach
            // lien tiep) khong duoc lam mat cac cuon da chon. Cuon da tich ma
            // khong nam trong ket qua tim moi thi ghim len dau bang - van hien
            // ra cho thu thu thay, dung y "chi lap phieu cho cuon nhin thay".
            // Chi ghim cuon VAN con tren ke tai chi nhanh nay.
            var chon = new HashSet<int>(giuChon ?? new List<int>());
            if (chon.Count > 0)
            {
                var daCo = new HashSet<int>();
                foreach (BanSaoModel b in ds) daCo.Add(b.MaBanSao);

                var ghim = new List<BanSaoModel>();
                foreach (int ma in chon)
                {
                    if (daCo.Contains(ma)) continue;
                    BanSaoModel b = BanSaoBLL.GetById(ma);
                    if (b != null && b.ChoMuonDuoc && b.MaChiNhanhHienTai == ChiNhanhLamViec)
                        ghim.Add(b);
                }
                ds.InsertRange(0, ghim);
            }

            gvTrenKe.DataSource = ds;
            gvTrenKe.DataBind();
            pnlKheTrong.Visible = ds.Count == 0;

            if (chon.Count == 0) return;
            foreach (GridViewRow r in gvTrenKe.Rows)
            {
                var chk = r.FindControl("chkChon") as CheckBox;
                var hdn = r.FindControl("hdnMaBanSao") as HiddenField;
                if (chk != null && hdn != null)
                    chk.Checked = chon.Contains(ValidationHelper.SoNguyen(hdn.Value, 0));
            }
        }

        /// <summary>Ma cac ban sao dang tich trong bang (theo du lieu vua gui len).</summary>
        private List<int> DocDaChon()
        {
            var chon = new List<int>();
            foreach (GridViewRow r in gvTrenKe.Rows)
            {
                var chk = r.FindControl("chkChon") as CheckBox;
                var hdn = r.FindControl("hdnMaBanSao") as HiddenField;
                if (chk == null || hdn == null || !chk.Checked) continue;

                int ma = ValidationHelper.SoNguyen(hdn.Value, 0);
                if (ma > 0) chon.Add(ma);
            }
            return chon;
        }

        protected void btnTimSach_Click(object sender, EventArgs e)
        {
            if (MaTheDaTra <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Hãy tra thẻ độc giả trước.";
                return;
            }

            pnlThe.Visible = true;
            TraThe(txtSoThe.Text, DocDaChon());
        }

        /// <summary>
        /// Nhan "cuon nay khong phai cua chi nhanh nay".
        ///
        /// Mot cuon thuoc chi nhanh khac dang nam o day VAN CHO MUON DUOC -
        /// do la he qua dung cua "muon o dau tra o dau cung duoc". Nhung thu
        /// thu can biet, vi khi nguoi doc tra no o mot chi nhanh thu ba thi
        /// duong ve nha cua no dai hon.
        /// </summary>
        protected string NhanKhachO(object maGoc)
        {
            if (maGoc == null || maGoc == DBNull.Value) return string.Empty;
            if (Convert.ToInt32(maGoc) == ChiNhanhLamViec) return string.Empty;
            return "<span class=\"nhan nhan-cam\">Của chi nhánh khác</span>";
        }

        protected void btnLap_Click(object sender, EventArgs e)
        {
            if (MaTheDaTra <= 0)
            {
                pnlLoi.Visible = true;
                ltLoi.Text = "Hãy tra thẻ độc giả trước.";
                return;
            }

            // Doc cac o tich TU GridView, khong tu ViewState rieng: danh sach
            // dang hien la danh sach thu thu that su nhin thay.
            List<int> chon = DocDaChon();

            if (chon.Count == 0)
            {
                pnlLoi.Visible = true;
                TraThe(txtSoThe.Text, chon);
                // TraThe an moi thong bao cu, nen dat loi SAU khi tra lai the.
                pnlLoi.Visible = true;
                ltLoi.Text = "Chưa chọn tài liệu nào.";
                return;
            }

            string thongBao;
            int ma_phieu = PhieuMuonBLL.LapPhieu(MaTheDaTra, ChiNhanhLamViec,
                                                 chon, AuthGuard.CurrentUserId,
                                                 txtGhiChu.Text, out thongBao);

            if (ma_phieu <= 0)
            {
                pnlLoi.Visible = true;
                TraThe(txtSoThe.Text, chon);
                // TraThe an moi thong bao cu; hien lai ly do tu choi.
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                return;
            }

            // Chuyen huong sang chi tiet phieu (mau Post-Redirect-Get): bam F5
            // sau do se khong lap phieu lan thu hai.
            AuthGuard.ChuyenHuong("~/Admin/ChiTietPhieu.aspx?id=" + ma_phieu + "&moi=1");
        }

        protected void btnBoQua_Click(object sender, EventArgs e)
        {
            MaTheDaTra = 0;
            txtSoThe.Text = string.Empty;
            txtTuKhoa.Text = string.Empty;
            txtGhiChu.Text = string.Empty;
            pnlThe.Visible = false;
        }
    }
}
