using System;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Dinh dang gia tri de hien ra trang.
    ///
    /// VI SAO GOM VAO MOT CHO: cung mot ma trang thai xuat hien o danh sach
    /// bai, o man hinh quan ly bai, o hang cho binh luan va o thong ke. Moi
    /// noi tu viet mot switch thi som muon co cho ghi nguoc thu tu, va khong
    /// ai nhan ra vi trang van chay va van hien MOT cai nhan.
    ///
    /// Moi ham o day TU HTML-ENCODE phan van ban do nguoi dung nhap. Ham tra
    /// ve HTML nen goi tu markup bang asp:Literal, KHONG boc them
    /// Server.HtmlEncode mot lan nua - lam vay se hien ra "&amp;lt;" thay vi
    /// dau nho hon.
    /// </summary>
    public static class HienThi
    {
        public static string Ngay(object giaTri)
        {
            if (giaTri == null || giaTri == DBNull.Value) return "—";
            return Convert.ToDateTime(giaTri).ToString("dd/MM/yyyy");
        }

        public static string NgayGio(object giaTri)
        {
            if (giaTri == null || giaTri == DBNull.Value) return "—";
            return Convert.ToDateTime(giaTri).ToString("HH:mm dd/MM/yyyy");
        }

        /// <summary>
        /// Moc thoi gian tuong doi: "5 phut truoc", "3 gio truoc",
        /// "hom qua 21:40", roi tu 7 ngay tro len thi ghi ngay day du.
        ///
        /// VI SAO KHONG DUNG DANG TUONG DOI CHO MOI THU: "142 ngay truoc"
        /// khong noi len dieu gi. Nguoi doc chi can biet "vua xong" hay "lau
        /// roi"; qua mot tuan thi ngay thang cu the huu ich hon.
        /// </summary>
        public static string ThoiGianTuongDoi(object giaTri)
        {
            if (giaTri == null || giaTri == DBNull.Value) return "—";

            DateTime moc = Convert.ToDateTime(giaTri);
            TimeSpan cach = DateTime.Now - moc;

            // Moc o tuong lai (lech dong ho, du lieu mau) - dung hien
            // "-3 phut truoc", cu ghi thang ngay gio.
            if (cach.TotalSeconds < 0) return moc.ToString("HH:mm dd/MM/yyyy");

            if (cach.TotalMinutes < 1) return "vừa xong";
            if (cach.TotalMinutes < 60)
                return ((int)cach.TotalMinutes) + " phút trước";
            if (cach.TotalHours < 24)
                return ((int)cach.TotalHours) + " giờ trước";

            if (moc.Date == DateTime.Today.AddDays(-1))
                return "hôm qua " + moc.ToString("HH:mm");

            if (cach.TotalDays < 7)
                return ((int)cach.TotalDays) + " ngày trước";

            return moc.ToString("HH:mm dd/MM/yyyy");
        }

        /// <summary>
        /// Van ban thuong, thay chuoi rong bang dau gach.
        /// DA HTML-ENCODE - dung boc them.
        /// </summary>
        public static string HoacGach(object giaTri)
        {
            string s = giaTri == null || giaTri == DBNull.Value
                       ? string.Empty : giaTri.ToString().Trim();
            return s.Length == 0 ? "—" : HttpUtility.HtmlEncode(s);
        }

        /// <summary>
        /// Cat bot van ban dai de xem truoc, giu tron tu cuoi cung.
        ///
        /// Cat giua chung mot tu tieng Viet co dau se de lai mot chu cut
        /// nghia; lui ve khoang trang gan nhat dep hon va khong ton gi.
        /// </summary>
        public static string TomTat(object giaTri, int soKyTu)
        {
            string s = giaTri == null || giaTri == DBNull.Value
                       ? string.Empty : giaTri.ToString().Trim();
            if (s.Length == 0) return "—";
            if (s.Length <= soKyTu) return HttpUtility.HtmlEncode(s);

            string cat = s.Substring(0, soKyTu);
            int khoang = cat.LastIndexOf(' ');
            if (khoang > soKyTu / 2) cat = cat.Substring(0, khoang);

            return HttpUtility.HtmlEncode(cat.TrimEnd()) + "…";
        }

        /// <summary>So nguyen co dau phan nhom: 12345 -> "12.345".</summary>
        public static string So(object giaTri)
        {
            if (giaTri == null || giaTri == DBNull.Value) return "0";
            return Convert.ToInt64(giaTri).ToString(
                "N0", System.Globalization.CultureInfo.GetCultureInfo("vi-VN"));
        }

        private static string Nhan(string lop, string chu)
        {
            return "<span class=\"nhan " + lop + "\">"
                 + HttpUtility.HtmlEncode(chu) + "</span>";
        }

        /// <summary>
        /// Nhan trang thai BAN SAO, khop ma trang thai do fn_ViTriBanSao suy ra:
        /// 0 chua nhap kho, 1 tren ke, 2 dang cho muon, 3 dang luan chuyen,
        /// 4 da mat, 5 da thanh ly.
        ///
        /// Con so lay tu chinh CSDL chu khong dat lai cho de nho: chung do
        /// bieu thuc CASE trong fn_ViTriBanSao sinh ra. Doi so o day ma khong
        /// doi duoi kia thi nhan hien sai ma trang van chay - khong loi, khong
        /// canh bao, chi la mot chu sai tren man hinh.
        /// </summary>
        public static string NhanTrangThaiBanSao(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value)
                return Nhan("nhan-xam", "Không rõ");

            switch (Convert.ToInt32(trangThai))
            {
                case 0: return Nhan("nhan-xam",  "Chưa nhập kho");
                case 1: return Nhan("nhan-xanh", "Trên kệ");
                case 2: return Nhan("nhan-lam",  "Đang cho mượn");
                case 3: return Nhan("nhan-cam",  "Đang luân chuyển");
                case 4: return Nhan("nhan-do",   "Đã mất");
                case 5: return Nhan("nhan-xam",  "Đã thanh lý");
                default: return Nhan("nhan-xam", "Không rõ");
            }
        }

        /// <summary>
        /// Nhan trang thai PHIEU MUON, khop tblPhieuMuon.TrangThai:
        /// 1 cho lay, 2 dang muon, 3 da tra het, 4 da huy.
        /// </summary>
        public static string NhanTrangThaiPhieu(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value)
                return Nhan("nhan-xam", "Không rõ");

            switch (Convert.ToInt32(trangThai))
            {
                case 1: return Nhan("nhan-cam",  "Chờ lấy");
                case 2: return Nhan("nhan-lam",  "Đang mượn");
                case 3: return Nhan("nhan-xanh", "Đã trả hết");
                case 4: return Nhan("nhan-xam",  "Đã huỷ");
                default: return Nhan("nhan-xam", "Không rõ");
            }
        }

        /// <summary>
        /// Nhan trang thai DONG CHI TIET MUON, khop tblChiTietMuon.TrangThai:
        /// 1 dang muon, 2 da tra, 3 bao mat.
        /// </summary>
        public static string NhanTrangThaiChiTiet(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value)
                return Nhan("nhan-xam", "Không rõ");

            switch (Convert.ToInt32(trangThai))
            {
                case 1: return Nhan("nhan-lam",  "Đang mượn");
                case 2: return Nhan("nhan-xanh", "Đã trả");
                case 3: return Nhan("nhan-do",   "Báo mất");
                default: return Nhan("nhan-xam", "Không rõ");
            }
        }

        /// <summary>
        /// Nhan trang thai LENH LUAN CHUYEN, khop tblLuanChuyen.TrangThai:
        /// 1 cho gui, 2 dang tren duong, 3 da nhan, 4 da huy.
        /// </summary>
        public static string NhanTrangThaiLuanChuyen(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value)
                return Nhan("nhan-xam", "Không rõ");

            switch (Convert.ToInt32(trangThai))
            {
                case 1: return Nhan("nhan-cam",  "Chờ gửi");
                case 2: return Nhan("nhan-lam",  "Đang trên đường");
                case 3: return Nhan("nhan-xanh", "Đã nhận");
                case 4: return Nhan("nhan-xam",  "Đã huỷ");
                default: return Nhan("nhan-xam", "Không rõ");
            }
        }

        /// <summary>
        /// Nhan trang thai THE DOC GIA, khop tblTheDocGia.TrangThai:
        /// 1 dang dung, 2 tam khoa, 3 het han.
        ///
        /// CHU Y: nhan nay KHONG PHAI cau tra loi cho "the co dung duoc
        /// khong". Mot the mang TrangThai = 1 nhung da qua NgayHetHan thi van
        /// khong cho muon duoc - dieu kien that la fn_TheConHieuLuc. Dung
        /// NhanTheConHieuLuc khi can hien dieu do.
        /// </summary>
        public static string NhanTrangThaiThe(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value)
                return Nhan("nhan-xam", "Không rõ");

            switch (Convert.ToInt32(trangThai))
            {
                case 1: return Nhan("nhan-xanh", "Đang dùng");
                case 2: return Nhan("nhan-do",   "Tạm khoá");
                case 3: return Nhan("nhan-xam",  "Hết hạn");
                default: return Nhan("nhan-xam", "Không rõ");
            }
        }

        /// <summary>
        /// Nhan "the con dung duoc khong" - lay tu cot ConHieuLuc do
        /// fn_TheConHieuLuc sinh ra, khong tu suy ra tu TrangThai va NgayHetHan.
        /// </summary>
        public static string NhanTheConHieuLuc(object conHieuLuc)
        {
            bool ok = conHieuLuc != null && conHieuLuc != DBNull.Value
                      && Convert.ToBoolean(conHieuLuc);
            return ok ? Nhan("nhan-xanh", "Còn hiệu lực")
                      : Nhan("nhan-do", "Không dùng được");
        }

        /// <summary>
        /// Nhan trang thai DAT TRUOC, khop tblDatTruoc.TrangThai:
        /// 1 dang cho, 2 da co sach, 3 da thanh phieu muon, 4 het hieu luc,
        /// 5 doc gia huy.
        /// </summary>
        public static string NhanTrangThaiDatTruoc(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value)
                return Nhan("nhan-xam", "Không rõ");

            switch (Convert.ToInt32(trangThai))
            {
                case 1: return Nhan("nhan-tim",  "Đang chờ");
                case 2: return Nhan("nhan-xanh", "Đã có sách, mời đến lấy");
                case 3: return Nhan("nhan-lam",  "Đã thành phiếu mượn");
                case 4: return Nhan("nhan-xam",  "Hết hiệu lực");
                case 5: return Nhan("nhan-xam",  "Đã huỷ");
                default: return Nhan("nhan-xam", "Không rõ");
            }
        }

        /// <summary>
        /// Ten loai su kien ban sao, khop tblSuKienBanSao.LoaiSuKien:
        /// 1 nhap kho, 2 cho muon, 3 nhan tra, 4 gui luan chuyen,
        /// 5 nhan luan chuyen, 6 bao mat, 7 thanh ly.
        /// </summary>
        public static string TenSuKien(object loai)
        {
            if (loai == null || loai == DBNull.Value) return "Không rõ";

            switch (Convert.ToInt32(loai))
            {
                case 1: return "Nhập kho";
                case 2: return "Cho mượn";
                case 3: return "Nhận trả";
                case 4: return "Gửi luân chuyển";
                case 5: return "Nhận luân chuyển";
                case 6: return "Báo mất";
                case 7: return "Thanh lý";
                default: return "Không rõ";
            }
        }

        /// <summary>
        /// Lop CSS cho mot muc tren duong thoi gian nhat ky ban sao, de mau
        /// diem tron noi ngay loai su kien do la gi.
        /// </summary>
        public static string LopSuKien(object loai)
        {
            if (loai == null || loai == DBNull.Value) return string.Empty;

            switch (Convert.ToInt32(loai))
            {
                case 1: return "sk-xanh";   // nhap kho
                case 2: return "sk-lam";    // cho muon
                case 3: return "sk-xanh";   // nhan tra
                case 4: return "sk-cam";    // gui luan chuyen
                case 5: return "sk-xanh";   // nhan luan chuyen
                case 6: return "sk-do";     // bao mat
                case 7: return "sk-do";     // thanh ly
                default: return string.Empty;
            }
        }

        public static string NhanBat(object giaTri)
        {
            bool bat = giaTri != null && giaTri != DBNull.Value
                       && Convert.ToBoolean(giaTri);
            return bat ? Nhan("nhan-xanh", "Có") : Nhan("nhan-xam", "Không");
        }

        /// <summary>Ten vai tro tieng Viet, khop tblUser.VaiTro.</summary>
        public static string TenVaiTro(object vaiTro)
        {
            string v = vaiTro == null ? string.Empty : Convert.ToString(vaiTro);
            switch (v)
            {
                case "Admin":  return Nhan("nhan-do",   "Quản trị");
                case "ThuThu": return Nhan("nhan-lam",  "Thủ thư");
                case "DocGia": return Nhan("nhan-xam",  "Đọc giả");
                default:       return Nhan("nhan-xam",  "Không rõ");
            }
        }

        /// <summary>
        /// So tien dang "200.000 đ".
        ///
        /// Dinh dang bang CultureInfo("vi-VN") chu khong tu ghep dau cham:
        /// tu ghep thi so am va so 0 se ra sai, va khong ai thu hai truong
        /// hop do.
        /// </summary>
        public static string SoTien(object giaTri)
        {
            if (giaTri == null || giaTri == DBNull.Value) return "0 đ";
            decimal d = Convert.ToDecimal(giaTri);
            return d.ToString("#,##0", new System.Globalization.CultureInfo("vi-VN")) + " đ";
        }

        /// <summary>
        /// Khoi "tu chi nhanh A sang chi nhanh B" - dung o bang luan chuyen.
        /// Ghep san o day de moi cho hien giong nhau, thay vi moi bang mot kieu.
        /// </summary>
        public static string MuiTen(object maSoTu, object maSoDen)
        {
            string a = System.Web.HttpUtility.HtmlEncode(
                maSoTu == null ? string.Empty : Convert.ToString(maSoTu));
            string b = System.Web.HttpUtility.HtmlEncode(
                maSoDen == null ? string.Empty : Convert.ToString(maSoDen));

            return "<span class=\"mui-ten\"><span class=\"ma-cn\">" + a
                 + "</span><i>&#8594;</i><span class=\"ma-cn\">" + b + "</span></span>";
        }

        /// <summary>
        /// Nhan so ngay tre. 0 ngay thi KHONG hien gi - hien "trễ 0 ngày" o
        /// moi dong lam nguoi doc phai doc tung dong moi thay dong nao thuc
        /// su tre.
        /// </summary>
        public static string NhanTre(object soNgayTre)
        {
            if (soNgayTre == null || soNgayTre == DBNull.Value) return string.Empty;
            int n = Convert.ToInt32(soNgayTre);
            if (n <= 0) return string.Empty;
            return Nhan("nhan-do", "Trễ " + n + " ngày");
        }

        /// <summary>
        /// Duong dan tuyet doi tu duong dan dang "~/...".
        ///
        /// Dau ngã chi duoc ASP.NET hieu trong thuoc tinh cua server control.
        /// Khi tu ghep mot doan HTML trong C# thi phai doi tay - de nguyen se
        /// ra mot lien ket "~/Pages/..." va trinh duyet doc no la duong dan
        /// tuong doi, sai hoan toan khi trang dang o thu muc con.
        /// </summary>
        public static string Duong(string tuongDoi)
        {
            if (string.IsNullOrEmpty(tuongDoi)) return "#";
            return System.Web.VirtualPathUtility.ToAbsolute(tuongDoi);
        }
    }
}
