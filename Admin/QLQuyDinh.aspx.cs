using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Tham so he thong - CHI QUAN TRI VIEN.
    ///
    /// KHONG THEM VA KHONG XOA KHOA. Mot khoa chi co nghia khi co mot thu tuc
    /// doc no, va viec do phai viet trong ma nguon. Man hinh cho phep them
    /// khoa tu do se sinh ra nhung dong khong ai doc - nguoi dung tuong minh
    /// vua dat mot quy dinh, trong khi khong co gi thay doi. Do la loai loi
    /// khong bao gi.
    /// </summary>
    public partial class QLQuyDinh : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;

            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            List<QuyDinhModel> ds = QuyDinhBLL.GetAll();
            gvQuyDinh.DataSource = ds;
            gvQuyDinh.DataBind();

            ltTongSo.Text = ds.Count + " tham số";
            pnlTrong.Visible = ds.Count == 0;
        }

        /// <summary>
        /// Dat ten goi cho tung o nhap.
        ///
        /// O nhap nam trong mau nen KHONG co asp:Label nao tro tay vao no
        /// duoc: mot nhan duy nhat se tro toi tat ca cac dong. Tieu de cot
        /// "Giá trị" giup nguoi nhin thay bang, nhung nguoi dung trinh doc
        /// man hinh di theo tung o va chi nghe "hop nhap, 5" - khong biet 5
        /// la han muc muon hay so thang cua the.
        ///
        /// Ghep ten goi tu chinh KHOA cua dong do la cach duy nhat cho ra mot
        /// ten dung cho tung o.
        /// </summary>
        protected void gvQuyDinh_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            QuyDinhModel q = e.Row.DataItem as QuyDinhModel;
            if (q == null) return;

            TextBox o = e.Row.FindControl("txtGiaTri") as TextBox;
            if (o == null) return;

            o.Attributes["aria-label"] = "Giá trị của " + q.Khoa
                + " (" + DonVi(q.Khoa) + ")";
        }

        /// <summary>
        /// Luu mot dong.
        ///
        /// CommandArgument la CHI SO DONG, khong phai khoa: o nhap va o an
        /// nam trong mau nen phai lay qua FindControl cua dung dong do. Doc
        /// khoa tu o an chu khong tu CommandArgument de chi co MOT nguon noi
        /// dong nay ung voi khoa nao.
        /// </summary>
        protected void gvQuyDinh_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Luu") return;

            int dong = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), -1);
            if (dong < 0 || dong >= gvQuyDinh.Rows.Count) return;

            GridViewRow r = gvQuyDinh.Rows[dong];
            TextBox o = r.FindControl("txtGiaTri") as TextBox;
            HiddenField h = r.FindControl("hdnKhoa") as HiddenField;

            if (o == null || h == null) return;

            string khoa = ValidationHelper.Trim(h.Value);
            string s = ValidationHelper.Trim(o.Text);

            // O trong KHONG duoc coi la 0: mot tham so bang 0 la mot quy dinh
            // that ("khong cho gia han lan nao"), con o trong la nguoi dung
            // chua go gi. Gop hai truong hop lai se am tham dat han muc muon
            // ve 0 va chan moi luot muon trong toan he thong.
            if (s.Length == 0)
            {
                Loi("Chưa nhập giá trị cho " + khoa + ".");
                return;
            }

            int giaTri = ValidationHelper.SoNguyen(s, -1);
            if (giaTri < 0)
            {
                Loi("Giá trị của " + khoa + " phải là một số không âm.");
                return;
            }

            string thongBao;
            int kq = QuyDinhBLL.Sua(khoa, giaTri, out thongBao);

            if (kq > 0)
            {
                pnlLoi.Visible = false;
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else Loi(thongBao);

            Nap();
        }

        private void Loi(string thongBao)
        {
            pnlOk.Visible = false;
            pnlLoi.Visible = true;
            ltLoi.Text = Server.HtmlEncode(thongBao);
        }

        /// <summary>
        /// Don vi cua tung khoa.
        ///
        /// Mot bang toan so khong don vi la mot bang de sua sai: "2000" la hai
        /// nghin dong hay hai nghin ngay? Danh sach nay khop bay khoa hang so
        /// trong QuyDinhBLL.
        /// </summary>
        protected string DonVi(object khoa)
        {
            string k = khoa == null ? string.Empty : Convert.ToString(khoa);

            switch (k)
            {
                case QuyDinhBLL.MuonToiDa: return "quyển mỗi thẻ";
                case QuyDinhBLL.TheSoThang: return "tháng";
                case QuyDinhBLL.PhiTreMoiNgay: return "đồng mỗi ngày";
                case QuyDinhBLL.PhiMatMoiQuyen: return "đồng mỗi quyển";
                case QuyDinhBLL.DatGiuNgay: return "ngày giữ sách";
                case QuyDinhBLL.DatHieuLucNgay: return "ngày hiệu lực";
                case QuyDinhBLL.TrangCo: return "dòng mỗi trang";
                default: return "—";
            }
        }
    }
}
