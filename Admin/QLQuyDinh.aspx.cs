using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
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
            // Chi SAP LAI THU TU HIEN THI theo nhom nghiep vu (muon/the, phi,
            // dat truoc, hien thi) - khong doi du lieu. RowCommand van doc
            // dong theo DisplayIndex nen thu tu moi khong anh huong viec luu.
            List<QuyDinhModel> ds = QuyDinhBLL.GetAll()
                .OrderBy(q => ThuTuKhoa(q.Khoa))
                .ToList();
            _dsHienThi = ds;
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

            // Trinh bay: danh dau dong dau / dong cuoi cua moi nhom de CSS
            // ve nhom thanh mot khoi.
            int i = e.Row.DataItemIndex;
            string lop = "qd-dong";
            if (LaDauNhom(i)) lop += " qd-dau";
            if (_dsHienThi == null || i == _dsHienThi.Count - 1 || LaDauNhom(i + 1)) lop += " qd-cuoi";
            e.Row.CssClass = lop;
        }

        // ------------------------------------------------ trinh bay theo nhom

        /// <summary>Danh sach dang hien (da sap theo nhom), chi dung luc DataBind.</summary>
        private List<QuyDinhModel> _dsHienThi;

        private static readonly string[] ThuTuCacKhoa =
        {
            QuyDinhBLL.MuonToiDa, QuyDinhBLL.TheSoThang,
            QuyDinhBLL.PhiTreMoiNgay, QuyDinhBLL.PhiMatMoiQuyen,
            QuyDinhBLL.DatGiuNgay, QuyDinhBLL.DatHieuLucNgay,
            QuyDinhBLL.TrangCo
        };

        private static int ThuTuKhoa(string khoa)
        {
            int i = Array.IndexOf(ThuTuCacKhoa, khoa);
            return i < 0 ? 99 : i;
        }

        /// <summary>Nhom nghiep vu cua mot khoa (chi de trinh bay).</summary>
        private static string MaNhom(string khoa)
        {
            switch (khoa)
            {
                case QuyDinhBLL.MuonToiDa:
                case QuyDinhBLL.TheSoThang: return "muon";
                case QuyDinhBLL.PhiTreMoiNgay:
                case QuyDinhBLL.PhiMatMoiQuyen: return "phi";
                case QuyDinhBLL.DatGiuNgay:
                case QuyDinhBLL.DatHieuLucNgay: return "dat";
                case QuyDinhBLL.TrangCo: return "hienthi";
                default: return "khac";
            }
        }

        private bool LaDauNhom(int i)
        {
            if (_dsHienThi == null || i < 0 || i >= _dsHienThi.Count) return false;
            if (i == 0) return true;
            return MaNhom(_dsHienThi[i].Khoa) != MaNhom(_dsHienThi[i - 1].Khoa);
        }

        /// <summary>
        /// Tieu de nhom (h2 + mo ta) cho dong dau cua moi nhom; cac dong con
        /// lai tra ve chuoi rong.
        /// </summary>
        protected string DauNhom(int i)
        {
            if (!LaDauNhom(i)) return string.Empty;

            string tieuDe, moTa, icon;
            switch (MaNhom(_dsHienThi[i].Khoa))
            {
                case "muon":
                    tieuDe = "Mượn sách và thẻ độc giả"; icon = "ph-identification-card";
                    moTa = "Hạn mức giữ sách của một thẻ và thời hạn thẻ khi cấp mới hoặc gia hạn.";
                    break;
                case "phi":
                    tieuDe = "Phí trễ hạn và mất tài liệu"; icon = "ph-coins";
                    moTa = "Dùng khi nhận trả sách quá hạn và khi ghi nhận mất tài liệu.";
                    break;
                case "dat":
                    tieuDe = "Đặt trước"; icon = "ph-calendar-check";
                    moTa = "Thời gian giữ sách cho người đặt và thời hạn của một lượt đặt.";
                    break;
                case "hienthi":
                    tieuDe = "Tra cứu và hiển thị"; icon = "ph-rows";
                    moTa = "Số kết quả trên một trang ở các trang tra cứu.";
                    break;
                default:
                    tieuDe = "Tham số khác"; icon = "ph-sliders";
                    moTa = string.Empty;
                    break;
            }

            return "<div class=\"qd-nhom-dau\"><span class=\"qd-nhom-ico\"><i class=\"ph " + icon
                + "\" aria-hidden=\"true\"></i></span><div><h2>" + HttpUtility.HtmlEncode(tieuDe) + "</h2>"
                + (moTa.Length > 0 ? "<p>" + HttpUtility.HtmlEncode(moTa) + "</p>" : string.Empty)
                + "</div></div>";
        }

        /// <summary>Don vi ngan hien canh o nhap (vd: "đ", "ngày").</summary>
        protected string DonViNgan(object khoa)
        {
            switch (khoa == null ? string.Empty : Convert.ToString(khoa))
            {
                case QuyDinhBLL.MuonToiDa: return "quyển";
                case QuyDinhBLL.TheSoThang: return "tháng";
                case QuyDinhBLL.PhiTreMoiNgay: return "đ";
                case QuyDinhBLL.PhiMatMoiQuyen: return "đ";
                case QuyDinhBLL.DatGiuNgay: return "ngày";
                case QuyDinhBLL.DatHieuLucNgay: return "ngày";
                case QuyDinhBLL.TrangCo: return "dòng";
                default: return string.Empty;
            }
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
