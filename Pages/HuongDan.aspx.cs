using System;
using WebApp.BLL;
using WebApp.Helpers;

namespace WebApp.Pages
{
    /// <summary>
    /// Huong dan su dung. KHONG doi hoi dang nhap.
    ///
    /// MOI CON SO TREN TRANG NAY DOC TU tblQuyDinh va tblLoaiTaiLieu, khong
    /// go vao markup.
    ///
    /// Ly do: quan tri vien doi duoc nhung con so do tu man hinh Tham so va
    /// man hinh Danh muc. Neu go cung vao trang huong dan thi sau lan doi dau
    /// tien, trang nay se noi mot dieu va he thong lam mot dieu khac - va
    /// khong ai kiem lai trang huong dan.
    /// </summary>
    public partial class HuongDan : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            rptLoai.DataSource = LoaiTaiLieuBLL.GetAll(true);
            rptLoai.DataBind();

            ltHanMuc.Text = HienThi.So(QuyDinhBLL.Lay(QuyDinhBLL.MuonToiDa, 5));
            ltPhiTre.Text = HienThi.SoTien(QuyDinhBLL.Lay(QuyDinhBLL.PhiTreMoiNgay, 2000));
            ltGiuNgay.Text = HienThi.So(QuyDinhBLL.Lay(QuyDinhBLL.DatGiuNgay, 3));
            ltDatNgay.Text = HienThi.So(QuyDinhBLL.Lay(QuyDinhBLL.DatHieuLucNgay, 14));
        }

        /// <summary>
        /// "14 ngày" hoac "đọc tại chỗ".
        ///
        /// Loai khong cho muon ve nha co SoNgayMuon = 0, va hien "0 ngày" o
        /// day se lam nguoi doc tuong la mot loi hien thi chu khong hieu day
        /// la mot quy tac.
        /// </summary>
        protected string NhanSoNgay(object choMuonVeNha, object soNgay)
        {
            bool veNha = choMuonVeNha != null && choMuonVeNha != DBNull.Value
                         && Convert.ToBoolean(choMuonVeNha);

            if (!veNha) return "đọc tại chỗ";
            return Convert.ToInt32(soNgay) + " ngày";
        }

        protected string NhanGiaHan(object choMuonVeNha, object soLan)
        {
            bool veNha = choMuonVeNha != null && choMuonVeNha != DBNull.Value
                         && Convert.ToBoolean(choMuonVeNha);

            if (!veNha) return "không mang về nhà";

            int n = soLan == null || soLan == DBNull.Value ? 0 : Convert.ToInt32(soLan);
            return n == 0 ? "không gia hạn" : "gia hạn tối đa " + n + " lần";
        }
    }
}
