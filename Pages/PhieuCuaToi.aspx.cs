using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Pages
{
    /// <summary>
    /// Phieu muon cua chinh nguoi dang dang nhap, kem chuc nang GIA HAN.
    ///
    /// De bai yeu cau ro "Dang ky, gia han muon tai lieu" o nhom nguoi doc,
    /// nen doc gia tu gia han duoc tren web - khong phai den quay.
    ///
    /// MA THE LAY TU PHIEN, KHONG TU DIA CHI: khong co gi de sua tren dia chi
    /// ma xem duoc phieu nguoi khac.
    /// </summary>
    public partial class PhieuCuaToi : BasePage
    {
        private const int CO_TRANG = 10;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireLogin()) return;

            if (AuthGuard.CurrentMaThe <= 0)
            {
                // Thu thu / quan tri vien khong co the doc gia.
                AuthGuard.ChuyenHuong(AuthGuard.IsThuThuTroLen
                    ? "~/Admin/QLPhieuMuon.aspx" : "~/Error.aspx?code=404");
                return;
            }

            if (!IsPostBack) Nap();
        }

        private void Nap()
        {
            int maThe = AuthGuard.CurrentMaThe;
            int trang = ValidationHelper.SoNguyen(Request.QueryString["trang"], 1);
            if (trang < 1) trang = 1;

            int tongSo;
            List<PhieuMuonModel> ds = PhieuMuonBLL.GetTheoThe(maThe, trang,
                                                              CO_TRANG, out tongSo);
            gvPhieu.DataSource = ds;
            gvPhieu.DataBind();

            ltTongSo.Text = tongSo + " phiếu";
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG,
                                              "PhieuCuaToi.aspx?");

            NapDangGiu(ds);
        }

        /// <summary>
        /// Gom moi dong chi tiet DANG MUON tu cac phieu con hieu luc.
        ///
        /// Doc chi tiet cua tung phieu roi loc, thay vi viet mot thu tuc
        /// "lay moi dong dang muon cua mot the": mot doc gia bi han muc toi
        /// da 5 quyen (tham so MUON_TOI_DA) nen so phieu con hieu luc luon
        /// rat nho, va them mot thu tuc chi de tiet kiem vai luot doc la
        /// them mot cho nua phai giu cho khop.
        /// </summary>
        private void NapDangGiu(List<PhieuMuonModel> dsPhieu)
        {
            var dangGiu = new List<ChiTietMuonModel>();
            int soQuaHan = 0;

            foreach (PhieuMuonModel p in dsPhieu)
            {
                // Chi phieu CHO LAY (1) hoac DANG MUON (2) con dong chua tra.
                if (p.TrangThai != 1 && p.TrangThai != 2) continue;

                foreach (ChiTietMuonModel ct in PhieuMuonBLL.ChiTiet(p.MaPhieu))
                {
                    if (ct.TrangThai != 1) continue;
                    dangGiu.Add(ct);
                    if (ct.SoNgayTre > 0) soQuaHan++;
                }
            }

            rptDangMuon.DataSource = dangGiu;
            rptDangMuon.DataBind();

            pnlKhongGiu.Visible = dangGiu.Count == 0;
            // Trinh bay: HeaderTemplate (dau bang) van sinh ra khi danh sach
            // rong - an ca Repeater de chi con trang thai trong.
            rptDangMuon.Visible = dangGiu.Count > 0;

            int hanMuc = QuyDinhBLL.Lay(QuyDinhBLL.MuonToiDa, 5);
            ltDangGiu.Text = dangGiu.Count + " / " + hanMuc + " quyển";

            if (soQuaHan > 0)
            {
                pnlQuaHan.Visible = true;
                ltQuaHan.Text = "Bạn đang có <strong>" + soQuaHan
                    + " tài liệu quá hạn</strong>. Hệ thống sẽ không cho mượn "
                    + "thêm và không cho gia hạn cho tới khi bạn trả những "
                    + "tài liệu này. Bạn có thể trả ở bất kỳ chi nhánh nào.";
            }
        }

        /// <summary>
        /// Bam Gia han.
        ///
        /// CommandArgument la ma dong chi tiet, va no DI KEM YEU CAU HTTP nen
        /// sua duoc. Vi vay GiaHanBLL.GiaHan kiem lai dong do co thuoc phieu
        /// cua chinh nguoi dang dang nhap hay khong - khong tin con so nay.
        /// </summary>
        protected void rptDangMuon_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "GiaHan") return;

            int maChiTiet = ValidationHelper.SoNguyen(
                Convert.ToString(e.CommandArgument), 0);

            string thongBao;
            int kq = GiaHanBLL.GiaHan(maChiTiet, AuthGuard.CurrentUserId, out thongBao);

            if (kq > 0)
            {
                pnlOk.Visible = true;
                ltOk.Text = Server.HtmlEncode(thongBao);
            }
            else
            {
                pnlLoi.Visible = true;
                ltLoi.Text = Server.HtmlEncode(thongBao);
            }

            // Nap lai de con so "gia han 1/2" va ngay hen tra hien dung ngay,
            // khong doi den lan tai trang sau.
            Nap();
        }
    }
}
