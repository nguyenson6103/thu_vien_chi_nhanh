using System;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// The doc gia cua chinh nguoi dang dang nhap.
    ///
    /// KHONG NHAN MA THE TU DIA CHI. Ma the lay tu phien dang nhap
    /// (AuthGuard.CurrentMaThe), nen khong co gi de sua tren dia chi ma xem
    /// duoc the nguoi khac. Trang xem the cua nguoi khac la viec cua thu thu,
    /// va no nam trong Admin/QLTheDocGia.aspx voi phep kiem quyen rieng.
    /// </summary>
    public partial class TheCuaToi : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;

            if (!IsPostBack)
            {
                pnlChaoMoi.Visible = Request.QueryString["moi"] == "1";
                Nap();
            }
        }

        private void Nap()
        {
            TheDocGiaModel t = TheDocGiaBLL.GetByUser(AuthGuard.CurrentUserId);

            if (t == null)
            {
                // Thu thu va quan tri vien khong co the doc gia - do la trang
                // thai binh thuong, khong phai loi. Dua ho ve khu nghiep vu.
                if (AuthGuard.IsThuThuTroLen)
                {
                    AuthGuard.ChuyenHuong("~/Admin/Default.aspx");
                    return;
                }

                AuthGuard.ChuyenHuong("~/Error.aspx?code=404");
                return;
            }

            ltSoThe.Text = Server.HtmlEncode(t.SoThe);
            ltHoTen.Text = Server.HtmlEncode(t.HoTen);
            ltChiNhanhCap.Text = Server.HtmlEncode(t.TenChiNhanh);
            ltNgayCap.Text = HienThi.Ngay(t.NgayCap);
            ltNgayHetHan.Text = HienThi.Ngay(t.NgayHetHan);
            ltTrangThai.Text = HienThi.NhanTrangThaiThe(t.TrangThai);

            // NHAN "con hieu luc" LAY TU COT ConHieuLuc, khong tu suy ra.
            //
            // Suy ra o day (TrangThai == 1 && NgayHetHan >= hom nay) se tao
            // ra mot ban thu hai cua dinh nghia dang nam trong
            // fn_TheConHieuLuc - va hai ban thi som muon lech: man hinh bao
            // "con hieu luc" trong khi thu tuc cho muon tu choi, hoac nguoc lai.
            ltNhanHieuLuc.Text = HienThi.NhanTheConHieuLuc(t.ConHieuLuc);

            int hanMuc = QuyDinhBLL.Lay(QuyDinhBLL.MuonToiDa, 5);
            ltDangMuon.Text = Server.HtmlEncode(
                t.SoDangMuon + " / " + hanMuc + " quyển");

            if (t.GhiChu.Length > 0)
            {
                pnlGhiChu.Visible = true;
                ltGhiChu.Text = Server.HtmlEncode(t.GhiChu);
            }

            NhacHetHan(t);
        }

        /// <summary>
        /// Nhac truoc khi the het han.
        ///
        /// Nguong 30 ngay: bao dung ngay het han thi nguoi doc chi biet luc bi
        /// tu choi tai quay, va luc do ho da di den thu vien roi.
        /// </summary>
        private void NhacHetHan(TheDocGiaModel t)
        {
            int conLai = (t.NgayHetHan.Date - DateTime.Today).Days;

            if (conLai < 0)
            {
                pnlSapHetHan.Visible = true;
                ltSapHetHan.Text = "Thẻ đã <strong>hết hạn</strong> từ ngày "
                    + HienThi.Ngay(t.NgayHetHan)
                    + ". Vui lòng đến bất kỳ chi nhánh nào để gia hạn thẻ.";
            }
            else if (conLai <= 30)
            {
                pnlSapHetHan.Visible = true;
                ltSapHetHan.Text = "Thẻ sẽ hết hạn sau <strong>" + conLai
                    + " ngày</strong> (" + HienThi.Ngay(t.NgayHetHan)
                    + "). Bạn có thể đến bất kỳ chi nhánh nào để gia hạn.";
            }
        }
    }
}
