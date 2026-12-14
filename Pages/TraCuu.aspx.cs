using System;
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Tra cuu tai lieu - man hinh nguoi doc dung nhieu nhat.
    ///
    /// KHONG DOI HOI DANG NHAP: xem chu thich cua Default.aspx.cs.
    ///
    /// ------------------------------------------------------------------
    /// MOI DIEU KIEN LOC NAM TREN DIA CHI, khong nam trong ViewState.
    ///
    /// Nho vay mot ket qua tra cuu co dia chi rieng: chia se duoc, luu lai
    /// duoc, mo tab moi duoc, va nut Lui cua trinh duyet chay dung. Neu giu
    /// trong ViewState thi bam Lui se ra hop thoai "gui lai bieu mau", va
    /// khong ai gui duoc cho nguoi khac mot duong dan toi ket qua minh vua
    /// tim.
    /// ------------------------------------------------------------------
    /// </summary>
    public partial class TraCuu : BasePage
    {
        private const int CO_TRANG_MAC_DINH = 12;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                NapOChon();
                DocLocTuDiaChi();
                Nap();
            }
        }

        private void NapOChon()
        {
            ddlLoai.Items.Clear();
            ddlLoai.Items.Add(new ListItem("— Tất cả loại —", "0"));
            foreach (LoaiTaiLieuModel l in LoaiTaiLieuBLL.GetAll(true))
                ddlLoai.Items.Add(new ListItem(l.TenLoai, l.MaLoai.ToString()));

            ddlChuDe.Items.Clear();
            ddlChuDe.Items.Add(new ListItem("— Tất cả chủ đề —", "0"));
            foreach (ChuDeModel c in ChuDeBLL.GetAll(true))
                ddlChuDe.Items.Add(new ListItem(c.TenChuDe, c.MaChuDe.ToString()));

            ddlChiNhanh.Items.Clear();
            ddlChiNhanh.Items.Add(new ListItem("— Mọi chi nhánh —", "0"));
            foreach (ChiNhanhModel cn in ChiNhanhBLL.GetAll(true))
                ddlChiNhanh.Items.Add(new ListItem(cn.MaSo + " – " + cn.TenChiNhanh,
                                                   cn.MaChiNhanh.ToString()));
        }

        /// <summary>
        /// Dat lai cac o loc theo tham so tren dia chi.
        ///
        /// Dung SetGiaTri thay vi ddl.SelectedValue = ... : gan mot gia tri
        /// KHONG CO trong danh sach se nem ArgumentOutOfRangeException va lam
        /// trang tra ve 500. Tham so tren dia chi la chuoi nguoi gui tu dat,
        /// nen "?loai=999" hoac "?loai=abc" la hoan toan co the.
        /// </summary>
        private void DocLocTuDiaChi()
        {
            txtTuKhoa.Text = ValidationHelper.CatBot(Request.QueryString["q"], 200);
            SetGiaTri(ddlLoai, Request.QueryString["loai"]);
            SetGiaTri(ddlChuDe, Request.QueryString["chude"]);
            SetGiaTri(ddlChiNhanh, Request.QueryString["cn"]);
            chkConTrenKe.Checked = Request.QueryString["conke"] == "1";
        }

        private static void SetGiaTri(DropDownList ddl, string giaTri)
        {
            if (string.IsNullOrEmpty(giaTri)) return;
            ListItem it = ddl.Items.FindByValue(giaTri.Trim());
            if (it != null) ddl.SelectedValue = it.Value;
        }

        private void Nap()
        {
            int trang = ValidationHelper.SoNguyen(Request.QueryString["trang"], 1);
            if (trang < 1) trang = 1;

            int coTrang = QuyDinhBLL.Lay(QuyDinhBLL.TrangCo, CO_TRANG_MAC_DINH);
            if (coTrang < 1) coTrang = CO_TRANG_MAC_DINH;

            string tuKhoa = ValidationHelper.Trim(txtTuKhoa.Text);
            int? maLoai = SoHoacNull(ddlLoai.SelectedValue);
            int? maChuDe = SoHoacNull(ddlChuDe.SelectedValue);
            int? maChiNhanh = SoHoacNull(ddlChiNhanh.SelectedValue);
            bool conKe = chkConTrenKe.Checked;

            int tongSo;
            List<TaiLieuModel> ds = TaiLieuBLL.TraCuu(tuKhoa, maLoai, maChuDe,
                                                      maChiNhanh, conKe, trang,
                                                      coTrang, out tongSo);

            rptKetQua.DataSource = ds;
            rptKetQua.DataBind();

            ltTongSo.Text = tongSo == 0
                ? "Không có kết quả"
                : "Tìm thấy " + HienThi.So(tongSo) + " tài liệu";

            pnlTrong.Visible = ds.Count == 0;
            if (ds.Count == 0)
            {
                ltTrong.Text = tuKhoa.Length > 0
                    ? "Không tìm thấy tài liệu nào khớp với \""
                      + Server.HtmlEncode(tuKhoa) + "\"."
                    : "Không có tài liệu nào khớp với điều kiện lọc.";
            }

            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, coTrang, DuongCoSan());

            ltTieuDeTrang.Text = tuKhoa.Length > 0
                ? Server.HtmlEncode("Tra cứu: " + tuKhoa)
                : "Tra cứu tài liệu";
        }

        private static int? SoHoacNull(string s)
        {
            int n = ValidationHelper.SoNguyen(s, 0);
            return n > 0 ? (int?)n : null;
        }

        /// <summary>
        /// Dia chi hien tai kem moi dieu kien loc, CHUA co tham so trang -
        /// dung cho day so phan trang va cho lien ket sang trang chi tiet.
        /// </summary>
        private string DuongCoSan()
        {
            var sb = new StringBuilder("TraCuu.aspx?");
            Them(sb, "q", ValidationHelper.Trim(txtTuKhoa.Text));
            Them(sb, "loai", Bo0(ddlLoai.SelectedValue));
            Them(sb, "chude", Bo0(ddlChuDe.SelectedValue));
            Them(sb, "cn", Bo0(ddlChiNhanh.SelectedValue));
            if (chkConTrenKe.Checked) sb.Append("conke=1&");
            return sb.ToString();
        }

        /// <summary>
        /// Doan tham so loc de gan vao lien ket sang trang chi tiet, de khi
        /// nguoi doc bam Lui thi ve dung ket qua tra cuu vua roi.
        /// </summary>
        protected string LocTrenDiaChi()
        {
            var sb = new StringBuilder();
            Them(sb, "q", ValidationHelper.Trim(txtTuKhoa.Text));
            Them(sb, "cn", Bo0(ddlChiNhanh.SelectedValue));
            string s = sb.ToString();
            return s.Length == 0 ? string.Empty : "&" + s.TrimEnd('&');
        }

        private static void Them(StringBuilder sb, string ten, string giaTri)
        {
            if (string.IsNullOrEmpty(giaTri)) return;
            sb.Append(ten).Append('=').Append(HttpUtility.UrlEncode(giaTri)).Append('&');
        }

        private static string Bo0(string s)
        {
            return s == "0" ? string.Empty : s;
        }

        /// <summary>
        /// Nhan "con bao nhieu quyen".
        ///
        /// Loai KHONG cho muon ve nha thi hien "Đọc tại chỗ" thay vi "Còn 2" -
        /// mot con so o day se lam nguoi doc den thu vien de muon mot to bao
        /// ve nha, va bi tu choi tai quay.
        /// </summary>
        protected string NhanConLai(object soTrenKe, object choMuonVeNha)
        {
            bool veNha = choMuonVeNha != null && choMuonVeNha != DBNull.Value
                         && Convert.ToBoolean(choMuonVeNha);

            if (!veNha)
                return "<span class=\"nhan nhan-tim\">Đọc tại chỗ</span>";

            int so = soTrenKe == null || soTrenKe == DBNull.Value
                     ? 0 : Convert.ToInt32(soTrenKe);

            return so > 0
                ? "<span class=\"nhan nhan-xanh\">Còn " + so + "</span>"
                : "<span class=\"nhan nhan-do\">Hết</span>";
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            // Chuyen huong sang chinh dia chi da mang dieu kien loc, thay vi
            // nap lai tai cho: xem chu thich dau lop ve viec giu loc tren
            // dia chi.
            Response.Redirect(DuongCoSan().TrimEnd('&'));
        }

        protected void btnXoaLoc_Click(object sender, EventArgs e)
        {
            Response.Redirect("TraCuu.aspx");
        }
    }
}
