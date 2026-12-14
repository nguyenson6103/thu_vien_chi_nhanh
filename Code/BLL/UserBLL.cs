using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu tai khoan: dang ky, dang nhap, doi mat khau, phan quyen.
    ///
    /// DAY LA NOI DUY NHAT trong he thong bam mat khau. Khong trang nao,
    /// khong lop DAL nao goi SecurityHelper.HashPassword - neu khong thi som
    /// muon se co hai cho bam theo hai cach, va mot nua tai khoan khong dang
    /// nhap duoc ma khong ai hieu tai sao.
    /// </summary>
    public static class UserBLL
    {
        public static UserModel GetById(int userId)
        {
            if (userId <= 0) return null;
            return UserDAL.GetById(userId);
        }

        public static UserModel GetByUsername(string username)
        {
            username = ValidationHelper.Trim(username);
            if (username.Length == 0) return null;
            return UserDAL.GetByUsername(username);
        }

        public static List<UserModel> GetPaged(string tuKhoa, string vaiTro,
                                               int? maChiNhanh, int trang,
                                               int coTrang, out int tongSo)
        {
            return UserDAL.GetPaged(ValidationHelper.Trim(tuKhoa),
                                    string.IsNullOrEmpty(vaiTro) ? null : vaiTro,
                                    maChiNhanh, trang, coTrang, out tongSo);
        }

        /// <summary>
        /// Doc gia tu dang ky tren web.
        ///
        /// KHONG NHAN THAM SO VAI TRO. Duong dang ky cong khai luon tao vai
        /// tro DocGia; neu ham nay nhan vai tro tu bieu mau thi chi can them
        /// mot o an la tu cap duoc quyen quan tri. Viec tao tai khoan co chon
        /// vai tro nam o ham Them, va chi man hinh quan tri goi tro toi.
        ///
        /// The doc gia duoc cap trong CUNG MOT GIAO DICH voi tai khoan - viec
        /// do do sp_User_DangKy lo, khong lam o day.
        /// </summary>
        public static int DangKy(string username, string matKhau, string hoTen,
                                 string email, string dienThoai, string diaChi,
                                 DateTime? ngaySinh, int maChiNhanhCap,
                                 out string thongBao)
        {
            username = ValidationHelper.Trim(username);

            if (!ValidationHelper.IsValidUsername(username))
            {
                thongBao = "Tên đăng nhập chỉ gồm chữ, số và dấu gạch dưới, từ 3 đến 50 ký tự.";
                return 0;
            }

            if (!ValidationHelper.IsStrongPassword(matKhau))
            {
                thongBao = "Mật khẩu tối thiểu 6 ký tự và phải có cả chữ lẫn số.";
                return 0;
            }

            hoTen = ValidationHelper.Trim(hoTen);
            if (hoTen.Length < 2)
            {
                thongBao = "Vui lòng cho biết họ tên.";
                return 0;
            }

            email = ValidationHelper.Trim(email);
            if (email.Length > 0 && !ValidationHelper.IsValidEmail(email))
            {
                thongBao = "Địa chỉ email không hợp lệ.";
                return 0;
            }

            dienThoai = ValidationHelper.Trim(dienThoai);
            if (dienThoai.Length > 0 && !ValidationHelper.IsValidPhone(dienThoai))
            {
                thongBao = "Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.";
                return 0;
            }

            if (maChiNhanhCap <= 0)
            {
                thongBao = "Vui lòng chọn chi nhánh đăng ký làm thẻ.";
                return 0;
            }

            string salt = SecurityHelper.GenerateSalt();
            string hash = SecurityHelper.HashPassword(matKhau, salt);

            return UserDAL.DangKy(username, hash, salt,
                                  ValidationHelper.CatBot(hoTen, 100),
                                  email.Length == 0 ? null : email,
                                  dienThoai.Length == 0 ? null : dienThoai,
                                  ValidationHelper.CatBot(diaChi, 300),
                                  ngaySinh, maChiNhanhCap, out thongBao);
        }

        /// <summary>
        /// Quan tri tao tai khoan, duoc chon vai tro.
        /// Tach khoi DangKy de duong dang ky cong khai KHONG BAO GIO nhan
        /// tham so vai tro.
        /// </summary>
        public static int Them(string username, string matKhau, string hoTen,
                               string email, string dienThoai, string vaiTro,
                               int? maChiNhanh, bool kichHoat, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị tạo được tài khoản có chọn vai trò.";
                return 0;
            }

            username = ValidationHelper.Trim(username);

            if (!ValidationHelper.IsValidUsername(username))
            {
                thongBao = "Tên đăng nhập chỉ gồm chữ, số và dấu gạch dưới, từ 3 đến 50 ký tự.";
                return 0;
            }

            if (!ValidationHelper.IsStrongPassword(matKhau))
            {
                thongBao = "Mật khẩu tối thiểu 6 ký tự và phải có cả chữ lẫn số.";
                return 0;
            }

            if (vaiTro != AuthGuard.RoleAdmin && vaiTro != AuthGuard.RoleThuThu
                && vaiTro != AuthGuard.RoleDocGia)
            {
                thongBao = "Vai trò không hợp lệ.";
                return 0;
            }

            // Thu thu BAT BUOC thuoc mot chi nhanh: pham vi tac nghiep cua ho
            // duoc tinh tu con so nay, va mot thu thu khong chi nhanh se thay
            // moi danh sach rong ma khong co thong bao gi.
            if (vaiTro == AuthGuard.RoleThuThu
                && (maChiNhanh == null || maChiNhanh.Value <= 0))
            {
                thongBao = "Thủ thư bắt buộc phải thuộc một chi nhánh.";
                return 0;
            }

            string salt = SecurityHelper.GenerateSalt();
            string hash = SecurityHelper.HashPassword(matKhau, salt);

            return UserDAL.Them(username, hash, salt,
                                ValidationHelper.CatBot(hoTen, 100),
                                ValidationHelper.Trim(email).Length == 0
                                    ? null : ValidationHelper.Trim(email),
                                ValidationHelper.CatBot(dienThoai, 20),
                                vaiTro,
                                vaiTro == AuthGuard.RoleThuThu ? maChiNhanh : null,
                                kichHoat, out thongBao);
        }

        /// <summary>
        /// Kiem tra dang nhap.
        ///
        /// TRA VE MOT THONG BAO DUY NHAT cho ca hai truong hop "khong co tai
        /// khoan nay" va "sai mat khau". Tach ra hai cau khac nhau la cho
        /// nguoi thu do biet tai khoan nao CO TON TAI - tu do chi can thu mat
        /// khau, khong phai thu ca ten.
        /// </summary>
        public static UserModel DangNhap(string username, string matKhau, out string thongBao)
        {
            string biKhoa;
            if (DangNhapThrottle.BiKhoa(username, out biKhoa))
            {
                thongBao = biKhoa;
                return null;
            }

            UserModel nguoiDung = DangNhapKhongGioiHan(username, matKhau, out thongBao);
            if (nguoiDung == null) DangNhapThrottle.GhiThatBai(username);
            else DangNhapThrottle.GhiThanhCong(username);
            return nguoiDung;
        }

        private static UserModel DangNhapKhongGioiHan(string username, string matKhau, out string thongBao)
        {
            username = ValidationHelper.Trim(username);
            thongBao = string.Empty;

            if (username.Length == 0 || string.IsNullOrEmpty(matKhau))
            {
                thongBao = "Vui lòng nhập tên đăng nhập và mật khẩu.";
                return null;
            }

            UserModel u = UserDAL.GetByUsername(username);

            if (u == null
                || !SecurityHelper.VerifyPassword(matKhau, u.PasswordSalt, u.PasswordHash))
            {
                thongBao = "Tên đăng nhập hoặc mật khẩu không đúng.";
                return null;
            }

            if (!u.KichHoat)
            {
                thongBao = "Tài khoản này đang bị khoá. Vui lòng liên hệ thủ thư.";
                return null;
            }

            return u;
        }

        /// <summary>
        /// Sua ho so - CHI CHU TAI KHOAN, hoac quan tri vien.
        ///
        /// Trang HoSo.aspx goi ham nay voi AuthGuard.CurrentUserId, nen tren
        /// duong di binh thuong khong ai sua duoc ho so nguoi khac. Nhung ham
        /// nay NHAN userId lam tham so, va mot tham so thi doi duoc: chi can
        /// mot cho goi khac truyen vao con so khac la sua duoc ten va email
        /// cua bat ky ai. Doi email cua nguoi khac la buoc dau tien de chiem
        /// tai khoan do.
        ///
        /// Dieu kien phai nam O DAY chu khong o trang: no la dieu kien cua
        /// PHEP GHI, khong phai cua man hinh.
        /// </summary>
        public static int SuaHoSo(int userId, string hoTen, string email,
                                  string dienThoai, string diaChi,
                                  DateTime? ngaySinh, out string thongBao)
        {
            if (userId <= 0
                || (userId != AuthGuard.CurrentUserId && !AuthGuard.IsAdmin))
            {
                thongBao = "Bạn chỉ sửa được hồ sơ của chính mình.";
                return 0;
            }

            hoTen = ValidationHelper.Trim(hoTen);
            if (hoTen.Length < 2)
            {
                thongBao = "Vui lòng cho biết họ tên.";
                return 0;
            }

            email = ValidationHelper.Trim(email);
            if (email.Length > 0 && !ValidationHelper.IsValidEmail(email))
            {
                thongBao = "Địa chỉ email không hợp lệ.";
                return 0;
            }

            dienThoai = ValidationHelper.Trim(dienThoai);
            if (dienThoai.Length > 0 && !ValidationHelper.IsValidPhone(dienThoai))
            {
                thongBao = "Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.";
                return 0;
            }

            return UserDAL.SuaHoSo(userId, ValidationHelper.CatBot(hoTen, 100),
                                   email.Length == 0 ? null : email,
                                   dienThoai.Length == 0 ? null : dienThoai,
                                   ValidationHelper.CatBot(diaChi, 300),
                                   ngaySinh, out thongBao);
        }

        /// <summary>
        /// Doi mat khau. PHAI kiem mat khau cu truoc.
        ///
        /// KHONG co phep kiem vai tro o day, va do la co y: viec BIET MAT
        /// KHAU CU chinh la bang chung quyen so huu, chac hon moi phep kiem
        /// phien dang nhap. Them "userId == CurrentUserId" vao day khong lam
        /// ham an toan hon, chi lam no khong dung duoc cho luong dat lai mat
        /// khau sau nay.
        ///
        /// Va SINH SALT MOI. Giu lai salt cu la mot thoi quen xau: hai chuoi
        /// bam cua cung mot tai khoan o hai thoi diem se dung chung salt, nen
        /// bat cu ai doc duoc mot ban sao luu cu cung so sanh duoc "mat khau
        /// da doi hay chua".
        /// </summary>
        public static int DoiMatKhau(int userId, string matKhauCu, string matKhauMoi,
                                     out string thongBao)
        {
        // Gioi han do mat khau CU: chi dem khi mat khau hien tai SAI (mat khau moi yeu
        // khong lam tang bo dem). Buoc nhap mat khau cu la cho ke ngoi truoc may dang
        // mo phien co the do mat khau; sai nhieu lan thi bi khoa tam thoi nhu dang nhap.
            string khoa = "doimk-" + userId;
            string biKhoa;
            if (DangNhapThrottle.BiKhoa(khoa, out biKhoa))
            {
                thongBao = biKhoa;
                return 0;
            }

            UserModel hienTai = UserDAL.GetById(userId);
            if (hienTai != null
                && !SecurityHelper.VerifyPassword(matKhauCu, hienTai.PasswordSalt, hienTai.PasswordHash))
            {
                DangNhapThrottle.GhiThatBai(khoa);
                thongBao = "Mật khẩu hiện tại không đúng.";
                return 0;
            }

            int kq = DoiMatKhauKhongGioiHan(userId, matKhauCu, matKhauMoi, out thongBao);
            if (kq > 0) DangNhapThrottle.GhiThanhCong(khoa);
            return kq;
        }

        private static int DoiMatKhauKhongGioiHan(int userId, string matKhauCu, string matKhauMoi,
                                                  out string thongBao)
        {
            UserModel u = UserDAL.GetById(userId);
            if (u == null)
            {
                thongBao = "Không tìm thấy tài khoản.";
                return 0;
            }

            if (!SecurityHelper.VerifyPassword(matKhauCu, u.PasswordSalt, u.PasswordHash))
            {
                thongBao = "Mật khẩu hiện tại không đúng.";
                return 0;
            }

            if (!ValidationHelper.IsStrongPassword(matKhauMoi))
            {
                thongBao = "Mật khẩu mới tối thiểu 6 ký tự và phải có cả chữ lẫn số.";
                return 0;
            }

            if (string.Equals(matKhauCu, matKhauMoi, StringComparison.Ordinal))
            {
                thongBao = "Mật khẩu mới phải khác mật khẩu hiện tại.";
                return 0;
            }

            string salt = SecurityHelper.GenerateSalt();
            string hash = SecurityHelper.HashPassword(matKhauMoi, salt);

            return UserDAL.DoiMatKhau(userId, hash, salt, out thongBao);
        }

        /// <summary>Quan tri dat lai mat khau, KHONG doi hoi mat khau cu.</summary>
        public static int DatLaiMatKhau(int userId, string matKhauMoi,
                                        out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị đặt lại được mật khẩu của người khác.";
                return 0;
            }

            if (!ValidationHelper.IsStrongPassword(matKhauMoi))
            {
                thongBao = "Mật khẩu mới tối thiểu 6 ký tự và phải có cả chữ lẫn số.";
                return 0;
            }

            string salt = SecurityHelper.GenerateSalt();
            string hash = SecurityHelper.HashPassword(matKhauMoi, salt);

            return UserDAL.DoiMatKhau(userId, hash, salt, out thongBao);
        }

        public static int DoiVaiTro(int userId, string vaiTro, int? maChiNhanh,
                                    int nguoiThucHien, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị đổi được vai trò.";
                return 0;
            }

            return UserDAL.DoiVaiTro(userId, vaiTro, maChiNhanh,
                                     nguoiThucHien, out thongBao);
        }

        public static int DoiTrangThai(int userId, bool kichHoat,
                                       int nguoiThucHien, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị khoá hoặc mở được tài khoản.";
                return 0;
            }

            return UserDAL.DoiTrangThai(userId, kichHoat, nguoiThucHien, out thongBao);
        }

        public static int Xoa(int userId, int nguoiThucHien, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị xoá được tài khoản.";
                return 0;
            }

            return UserDAL.Delete(userId, nguoiThucHien, out thongBao);
        }
    }
}
