using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using WebApp.BLL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.Admin
{
    /// <summary>
    /// Hang doi dat truoc.
    ///
    /// THU TU LA MOT PHAN CUA NGHIEP VU, khong phai cach sap xep de xem cho
    /// de. Cot "Thu tu" den tu sp_DatTruoc_GetPaged, tinh theo ngay dat trong
    /// cung mot tai lieu va cung mot chi nhanh nhan. Ai dat truoc duoc goi
    /// truoc; man hinh nay khong duoc quyen doi thu tu do.
    /// </summary>
    public partial class QLDatTruoc : BasePage
    {
        private const int CO_TRANG = 20;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin, AuthGuard.RoleThuThu))
                return;

            if (!IsPostBack)
            {
                NapOChon();
                DocLocTuDiaChi();

                // QUET NGAY KHI MO MAN HINH, khong cho bam nut.
                //
                // De tai nay khong co tien trinh chay nen, nen khong co ai
                // danh dau "da co sach" vao luc mot cuon vua len ke. Neu doi
                // nguoi dung bam nut thi hang doi hien ra CU: mot luot da co
                // sach tu hom qua van nam o "dang cho", va thu thu khong biet
                // de goi nguoi doc.
                //
                // Phep quet nay KHONG PHAI mot thao tac cua nguoi dung: no
                // suy ra trang thai tu so ban sao tren ke, chay bao nhieu lan
                // cung cho cung ket qua. Vi vay chay tren GET la chap nhan
                // duoc - khac han mot lenh ghi du lieu nguoi dung.
                string bo;
                DatTruocBLL.CapNhatSanSang(LocChiNhanh(), out bo);

                Nap();
            }
        }

        private void NapOChon()
        {
            ddlChiNhanh.Items.Clear();
            ddlChiNhanh.Items.Add(new ListItem("— Mọi chi nhánh —", "0"));
            foreach (ChiNhanhModel c in ChiNhanhBLL.GetAll(false))
                ddlChiNhanh.Items.Add(new ListItem(c.MaSo + " – " + c.TenChiNhanh,
                                                   c.MaChiNhanh.ToString()));

            if (AuthGuard.IsThuThu)
            {
                ListItem it = ddlChiNhanh.Items.FindByValue(
                    AuthGuard.CurrentChiNhanhId.ToString());
                if (it != null) ddlChiNhanh.SelectedValue = it.Value;
            }
        }

        private void DocLocTuDiaChi()
        {
            ChonNeuCo(ddlTrangThai, Request.QueryString["tt"]);
            ChonNeuCo(ddlChiNhanh, Request.QueryString["cn"]);
        }

        private static void ChonNeuCo(DropDownList o, string giaTri)
        {
            if (string.IsNullOrEmpty(giaTri)) return;
            ListItem it = o.Items.FindByValue(giaTri.Trim());
            if (it != null) o.SelectedValue = it.Value;
        }

        private int? LocChiNhanh()
        {
            int n = ValidationHelper.SoNguyen(ddlChiNhanh.SelectedValue, 0);
            return n > 0 ? (int?)n : null;
        }

        private void Nap()
        {
            int trang = PhanTrang.DocTrang(Request);

            byte? tt = null;
            int n = ValidationHelper.SoNguyen(ddlTrangThai.SelectedValue, 0);
            if (n > 0) tt = (byte)n;

            int tongSo;
            List<DatTruocModel> ds = DatTruocBLL.GetPaged(LocChiNhanh(), tt, trang,
                                                          CO_TRANG, out tongSo);
            gvDatTruoc.DataSource = ds;
            gvDatTruoc.DataBind();

            ltTongSo.Text = PhanTrang.TomTat(trang, tongSo, CO_TRANG, ds.Count);
            pnlTrong.Visible = ds.Count == 0;

            string duong = "QLDatTruoc.aspx?tt=" + ddlTrangThai.SelectedValue
                + "&cn=" + ddlChiNhanh.SelectedValue + "&";
            ltPhanTrang.Text = PhanTrang.Sinh(trang, tongSo, CO_TRANG, duong);

            NapTrinhBay();
        }

        // ---------------- CHI LA TRINH BAY ----------------
        // KPI va khu "moi den lay" goi lai chinh DatTruocBLL.GetPaged theo
        // chi nhanh dang loc - khong them truy van, khong ghi gi.

        protected int SoDangCho, SoCoSach, SoThanhPhieu;

        private void NapTrinhBay()
        {
            int? loc = LocChiNhanh();
            SoDangCho = Dem(loc, 1);
            SoThanhPhieu = Dem(loc, 3);

            int tong;
            List<DatTruocModel> san = DatTruocBLL.GetPaged(loc, 2, 1, CO_TRANG, out tong);
            SoCoSach = tong;

            phSanSang.Visible = ddlTrangThai.SelectedValue == "0" && san.Count > 0;
            rptSanSang.DataSource = san;
            rptSanSang.DataBind();
        }

        private static int Dem(int? loc, byte trangThai)
        {
            int tong;
            DatTruocBLL.GetPaged(loc, trangThai, 1, 1, out tong);
            return tong;
        }

        /// <summary>Duong cua o KPI: loc theo trang thai, giu chi nhanh dang loc.</summary>
        protected string DuongKpi(int trangThai)
        {
            return "QLDatTruoc.aspx?tt=" + trangThai + "&cn=" + ddlChiNhanh.SelectedValue;
        }

        /// <summary>Thu tu trong hang doi; 0 nghia la du lieu khong co con so nay.</summary>
        protected string ThuTu(object viTri)
        {
            int n = viTri == null || viTri == DBNull.Value ? 0 : Convert.ToInt32(viTri);
            return n > 0 ? n.ToString() : "—";
        }

        protected string LienHe(object dienThoai, object email)
        {
            string dt = dienThoai == null || dienThoai == DBNull.Value ? "" : Convert.ToString(dienThoai).Trim();
            string em = email == null || email == DBNull.Value ? "" : Convert.ToString(email).Trim();
            var phan = new List<string>();
            if (dt.Length > 0) phan.Add("<span class=\"mono\">" + Server.HtmlEncode(dt) + "</span>");
            if (em.Length > 0) phan.Add("<span>" + Server.HtmlEncode(em) + "</span>");
            return string.Join(" ", phan);
        }

        protected void Loc_Changed(object sender, EventArgs e)
        {
            Nap();
        }

        /// <summary>
        /// Quet lai bang tay. Bao ro so luot vua doi trang thai, vi mot nut
        /// khong noi gi sau khi bam thi khong ai biet no co chay hay khong.
        /// </summary>
        protected void btnQuet_Click(object sender, EventArgs e)
        {
            string thongBao;
            int kq = DatTruocBLL.CapNhatSanSang(LocChiNhanh(), out thongBao);

            pnlOk.Visible = kq > 0;
            pnlLoi.Visible = kq <= 0;
            if (kq > 0) ltOk.Text = Server.HtmlEncode(thongBao);
            else ltLoi.Text = Server.HtmlEncode(thongBao);

            Nap();
        }

        protected void gvDatTruoc_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Huy") return;

            int ma = ValidationHelper.SoNguyen(Convert.ToString(e.CommandArgument), 0);
            if (ma <= 0) return;

            // docGiaTuHuy = false: day la thu thu huy ho. DatTruocBLL.Huy tu
            // kiem vai tro, khong tin vao viec nut co hien hay khong.
            string thongBao;
            int kq = DatTruocBLL.Huy(ma, false, out thongBao);

            pnlOk.Visible = kq > 0;
            pnlLoi.Visible = kq <= 0;
            if (kq > 0) ltOk.Text = Server.HtmlEncode(thongBao);
            else ltLoi.Text = Server.HtmlEncode(thongBao);

            Nap();
        }

        /// <summary>Chi luot con song moi huy duoc: dang cho, hoac da co sach.</summary>
        protected bool HuyDuoc(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value) return false;
            int tt = Convert.ToInt32(trangThai);
            return tt == 1 || tt == 2;
        }

        protected string DuongLapPhieu(object soThe)
        {
            string s = soThe == null || soThe == DBNull.Value
                ? string.Empty : Convert.ToString(soThe);
            return "~/Admin/LapPhieu.aspx?the=" + Server.UrlEncode(s);
        }

        /// <summary>
        /// Nhan "cho nhung chua co sach o chi nhanh nhan", KEM DUONG DI TIEP.
        ///
        /// Mot luot dang cho ma chi nhanh nhan khong con quyen nao tren ke la
        /// tin hieu phai dieu sach tu chi nhanh khac ve. Khong co nhan nay thi
        /// con so 0 nam lang le trong cot "Nhan tai" va khong ai de y.
        ///
        /// Nhan nay dan sang man hinh luan chuyen - noi co bieu mau tu tao
        /// lenh dieu sach. Mot canh bao chi ra viec phai lam ma khong chi ra
        /// cho lam no thi chi lam nguoi dung ben le.
        /// </summary>
        protected string NhanThieuSach(object trangThai, object soTrenKe)
        {
            if (trangThai == null || trangThai == DBNull.Value) return string.Empty;
            if (Convert.ToInt32(trangThai) != 1) return string.Empty;

            int n = soTrenKe == null || soTrenKe == DBNull.Value
                ? 0 : Convert.ToInt32(soTrenKe);
            if (n > 0) return string.Empty;

            return "<div class=\"nho\"><span class=\"nhan nhan-cam\">"
                + "Chưa có sách tại chi nhánh nhận</span> "
                + "<a href=\"" + HienThi.Duong("~/Admin/QLLuanChuyen.aspx")
                + "\">điều một cuốn về</a></div>";
        }
    }
}
