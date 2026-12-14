using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Chi tiet mot dau tai lieu, kem BANG TON KHO THEO CHI NHANH.
    ///
    /// Bang do la trung tam cua trang: no tra loi cau hoi "cuon nay dang co
    /// o dau", va do la cau hoi chi ton tai trong mot he thong phan tan.
    ///
    /// KHONG DOI HOI DANG NHAP de xem. Chi viec dat truoc moi can the.
    /// </summary>
    public partial class ChiTietTaiLieu : BasePage
    {
        private int _maTaiLieu;

        protected void Page_Load(object sender, EventArgs e)
        {
            _maTaiLieu = ValidationHelper.SoNguyen(Request.QueryString["id"], 0);

            if (!IsPostBack)
            {
                if (!Nap()) return;
                NapChiNhanhLay();
                HienKhoiHanhDong();
                HienThongBaoTuDiaChi();
            }
        }

        /// <summary>
        /// Nap du lieu. Tra ve false khi khong tim thay - luc do trang da
        /// chuyen huong va NGUOI GOI PHAI return ngay.
        /// </summary>
        private bool Nap()
        {
            TaiLieuModel tl = TaiLieuBLL.GetById(_maTaiLieu);

            // Tai lieu da ngung kich hoat thi coi nhu khong ton tai voi
            // nguoi doc - tra ve 404 chu khong tra ve 403.
            //
            // Vi sao 404: tra ve 403 la khang dinh "co tai lieu nay, chi la
            // ban khong duoc xem". Voi mot danh muc thu vien thi dieu do lam
            // lo chinh cai thong tin dang muon che - ai do do duoc so hieu
            // se biet duoc nhung dau nao da bi rut khoi danh muc.
            if (tl == null || !tl.KichHoat)
            {
                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return false;
            }

            ltTieuDeTrang.Text = Server.HtmlEncode(tl.TieuDe);
            // HienThi.TomTat da HtmlEncode san - khong encode lan nua
            // (truoc day hien "L&#226;p tr&#236;nh..." tren duong dan).
            ltDuongDanTen.Text = HienThi.TomTat(tl.TieuDe, 60);
            ltTieuDe.Text = Server.HtmlEncode(tl.TieuDe);
            ltTacGia.Text = HienThi.HoacGach(tl.TacGia);
            ltNhaXuatBan.Text = HienThi.HoacGach(tl.NhaXuatBan);
            ltNam.Text = tl.NamXuatBan == null ? "—" : tl.NamXuatBan.Value.ToString();
            ltLoai.Text = Server.HtmlEncode(tl.TenLoai);
            ltChuDe.Text = HienThi.HoacGach(tl.TenChuDe);
            ltISBN.Text = HienThi.HoacGach(tl.MaISBN);

            // Quy tac muon lay tu LOAI TAI LIEU, khong cam trong ma: bao va
            // tap chi muon khac sach, va quy tac do sua duoc tu man hinh
            // danh muc.
            ltQuyTac.Text = tl.ChoMuonVeNha
                ? Server.HtmlEncode("Mượn " + tl.SoNgayMuon + " ngày, gia hạn tối đa "
                                    + tl.SoLanGiaHan + " lần")
                : "<span class=\"nhan nhan-tim\">Chỉ đọc tại chỗ</span>";

            // Bia: dung HienThi.Bia nhu moi noi khac (anh that neu co, bia chu
            // neu khong). Chi la trinh bay.
            ltBia.Text = HienThi.Bia(tl.AnhBia, tl.TieuDe, tl.TacGia, tl.TenLoai,
                                     tl.MaTaiLieu);

            if (tl.TomTat.Length > 0)
            {
                pnlTomTat.Visible = true;
                ltTomTat.Text = Server.HtmlEncode(tl.TomTat);
            }

            List<TonKhoChiNhanhModel> tonKho = TaiLieuBLL.TonKhoTheoChiNhanh(_maTaiLieu);
            gvTonKho.DataSource = tonKho;
            gvTonKho.DataBind();

            List<BanSaoModel> banSao = BanSaoBLL.GetTheoTaiLieu(_maTaiLieu);
            rptBanSao.DataSource = banSao;
            rptBanSao.DataBind();
            pnlChuaCoBanSao.Visible = banSao.Count == 0;

            // Dai so lieu tom tat: CHI cong lai dung hai danh sach vua nap o
            // tren (khong goi them thu tuc nao), de con so o dau trang luon
            // khop voi bang ton kho va danh sach ban sao ben duoi.
            int trenKe = 0, dangMuon = 0, luanChuyen = 0;
            foreach (TonKhoChiNhanhModel k in tonKho)
            {
                trenKe += k.SoTrenKe;
                dangMuon += k.SoDangMuon;
                luanChuyen += k.SoDangLuanChuyen;
            }
            ltSoBanSao.Text = HienThi.So(banSao.Count);
            ltSoTrenKe.Text = HienThi.So(trenKe);
            ltSoDangMuon.Text = HienThi.So(dangMuon);
            ltSoLuanChuyen.Text = HienThi.So(luanChuyen);

            // Giu lai dieu kien tra cuu de nut "Tra cuu" o duong dan quay ve
            // dung ket qua nguoi doc vua xem.
            string q = Request.QueryString["q"];
            string cn = Request.QueryString["cn"];
            string ve = "~/Pages/TraCuu.aspx";
            if (!string.IsNullOrEmpty(q) || !string.IsNullOrEmpty(cn))
            {
                ve += "?";
                if (!string.IsNullOrEmpty(q)) ve += "q=" + HttpUtility.UrlEncode(q) + "&";
                if (!string.IsNullOrEmpty(cn)) ve += "cn=" + HttpUtility.UrlEncode(cn);
            }
            lnkVeTraCuu.NavigateUrl = ve.TrimEnd('&');

            return true;
        }

        private void NapChiNhanhLay()
        {
            ddlChiNhanhLay.Items.Clear();
            foreach (ChiNhanhModel cn in ChiNhanhBLL.GetAll(true))
            {
                ddlChiNhanhLay.Items.Add(new ListItem(
                    cn.MaSo + " – " + cn.TenChiNhanh, cn.MaChiNhanh.ToString()));
            }

            // Doc gia thi mac dinh chon chi nhanh CAP THE cua ho: do la noi
            // ho hay den nhat. Van doi duoc.
            TheDocGiaModel t = AuthGuard.CurrentMaThe > 0
                ? TheDocGiaBLL.GetById(AuthGuard.CurrentMaThe) : null;

            if (t != null)
            {
                ListItem it = ddlChiNhanhLay.Items.FindByValue(
                    t.MaChiNhanhCap.ToString());
                if (it != null) ddlChiNhanhLay.SelectedValue = it.Value;
            }
        }

        /// <summary>
        /// Quyet dinh hien khoi nao trong ba khoi hanh dong.
        ///
        /// Day chi la viec TRINH BAY. Phep chan that su nam trong
        /// sp_DatTruoc_Insert (the con hieu luc, chua dat trung, khong dang
        /// muon chinh cuon do) va trong DatTruocBLL (the phai la cua chinh
        /// nguoi dang dang nhap).
        /// </summary>
        private void HienKhoiHanhDong()
        {
            TaiLieuModel tl = TaiLieuBLL.GetById(_maTaiLieu);
            if (tl == null) return;

            if (!tl.ChoMuonVeNha)
            {
                pnlKhongMuon.Visible = true;
                ltLyDoKhongMuon.Text =
                    "Tài liệu thuộc loại <strong>chỉ đọc tại chỗ</strong>. "
                    + "Bạn có thể đến phòng đọc của chi nhánh đang có tài liệu.";
                return;
            }

            if (!AuthGuard.IsLoggedIn || AuthGuard.CurrentMaThe <= 0)
            {
                pnlChuaDangNhap.Visible = true;
                lnkVaoDeDat.NavigateUrl = "~/Login.aspx?ve="
                    + HttpUtility.UrlEncode(Request.Url.PathAndQuery);
                return;
            }

            pnlDatTruoc.Visible = true;
        }

        private void HienThongBaoTuDiaChi()
        {
            if (Request.QueryString["dat"] == "1")
            {
                pnlOk.Visible = true;
                ltOk.Text = "Đã đặt trước tài liệu này. Xem trạng thái ở trang "
                    + "<a href=\"" + HienThi.Duong("~/Pages/DatTruocCuaToi.aspx")
                    + "\">Đặt trước</a>.";
            }
        }

        /// <summary>
        /// Nhan "cuon nay dang khong o nha".
        ///
        /// Chi hien khi vi tri hien tai KHAC chi nhanh goc - do la dau vet
        /// truc tiep cua nghiep vu trung tam: mot cuon vua duoc tra o chi
        /// nhanh khac va dang cho chuyen ve.
        ///
        /// Khong hien gi khi hai chi nhanh trung nhau: mot dong "dang o
        /// chinh chi nhanh goc" o moi ban sao lam nguoi doc phai doc het moi
        /// dong moi thay dong nao dang bat thuong.
        /// </summary>
        protected string ViTriKhacGoc(object maGoc, object maHienTai, object tenGoc)
        {
            if (maGoc == null || maHienTai == null) return string.Empty;
            if (Convert.ToInt32(maGoc) == Convert.ToInt32(maHienTai)) return string.Empty;

            return "<div class=\"nho\"><span class=\"nhan nhan-cam\">Chưa về nhà</span> "
                 + "<span class=\"mo\">thuộc "
                 + Server.HtmlEncode(Convert.ToString(tenGoc)) + "</span></div>";
        }

        protected void btnDatTruoc_Click(object sender, EventArgs e)
        {
            int chiNhanhLay = ValidationHelper.SoNguyen(ddlChiNhanhLay.SelectedValue, 0);

            string thongBao;
            int ma = DatTruocBLL.Dat(_maTaiLieu, AuthGuard.CurrentMaThe,
                                     chiNhanhLay, out thongBao);

            if (ma <= 0)
            {
                // Nap lai trang de bang ton kho va danh sach ban sao con dung,
                // roi hien loi.
                Nap();
                NapChiNhanhLay();
                HienKhoiHanhDong();
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
                return;
            }

            // Chuyen huong sau khi ghi thanh cong (mau Post-Redirect-Get):
            // bam F5 sau do se khong dat truoc lan thu hai.
            AuthGuard.ChuyenHuong("~/Pages/ChiTietTaiLieu.aspx?id="
                                  + _maTaiLieu + "&dat=1");
        }
    }
}
