using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu chi nhanh thu vien.
    ///
    /// Tang nay KHONG chua SQL. Moi phep kiem o day la lop THU NHAT - de
    /// nguoi dung nhan duoc mot cau tieng Viet thay vi mot loi SQL; lop chan
    /// CUOI CUNG luon nam trong stored procedure va rang buoc CSDL.
    /// </summary>
    public static class ChiNhanhBLL
    {
        public static List<ChiNhanhModel> GetAll(bool chiKichHoat)
        {
            return ChiNhanhDAL.GetAll(chiKichHoat);
        }

        /// <summary>
        /// Danh sach chi nhanh kem so sach dang co tai do.
        ///
        /// Khac GetAll o cho no doc them bon con so thong ke, va bon con so
        /// do suy ra tu so su kien nen dat hon. Dung ban nay o man hinh danh
        /// ba chi nhanh, dung GetAll o cac o chon.
        /// </summary>
        public static List<ChiNhanhModel> GetTongQuan()
        {
            return ChiNhanhDAL.GetTongQuan();
        }

        public static ChiNhanhModel GetById(int maChiNhanh)
        {
            if (maChiNhanh <= 0) return null;
            return ChiNhanhDAL.GetById(maChiNhanh);
        }

        /// <summary>
        /// Them hoac sua mot chi nhanh - CHI QUAN TRI VIEN.
        ///
        /// Phep kiem nay PHAI o day chu khong chi o trang. Danh sach chi nhanh
        /// la goc cua toan bo phep chan pham vi trong he thong: moi lan
        /// AuthGuard.LaThuThuCuaChiNhanh so sanh mot con so, con so do tro toi
        /// mot dong o bang nay. Mot thu thu sua duoc bang nay la sua duoc
        /// chinh pham vi quyen cua minh.
        ///
        /// Trang QLChiNhanh.aspx da goi RequireRole(RoleAdmin), nhung mot
        /// trang moi mai sau co the goi ham nay ma quen dong do. Dieu kien
        /// quyen phai nam CUNG CHO voi phep ghi.
        /// </summary>
        public static int Luu(int maChiNhanh, string maSo, string tenChiNhanh,
                              string diaChi, string dienThoai, string gioMoCua,
                              bool kichHoat, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị sửa được danh sách chi nhánh.";
                return 0;
            }

            maSo = ValidationHelper.Trim(maSo).ToUpperInvariant();
            tenChiNhanh = ValidationHelper.Trim(tenChiNhanh);
            diaChi = ValidationHelper.Trim(diaChi);

            if (tenChiNhanh.Length < 3)
            {
                thongBao = "Tên chi nhánh phải có ít nhất 3 ký tự.";
                return 0;
            }

            if (diaChi.Length < 5)
            {
                thongBao = "Địa chỉ chi nhánh quá ngắn.";
                return 0;
            }

            if (dienThoai.Length > 0 && !ValidationHelper.IsValidPhone(dienThoai))
            {
                thongBao = "Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.";
                return 0;
            }

            if (maChiNhanh > 0)
            {
                // SUA: ma so chi nhanh KHONG doi duoc.
                //
                // Ma so la tien to cua ma vach tung ban sao (HN01.00007) va
                // duoc in tren the doc gia. Cho phep doi thi moi ma vach da
                // in ra tro thanh sai lech voi CSDL, ma khong co cach nao
                // phat hien - ma vach van duy nhat, van tra cuu duoc, chi la
                // khong con noi dung chi nhanh nao.
                return ChiNhanhDAL.Update(maChiNhanh,
                    ValidationHelper.CatBot(tenChiNhanh, 150),
                    ValidationHelper.CatBot(diaChi, 300),
                    ValidationHelper.CatBot(dienThoai, 20),
                    ValidationHelper.CatBot(gioMoCua, 100),
                    kichHoat, out thongBao);
            }

            if (!ValidationHelper.IsValidMaSoChiNhanh(maSo))
            {
                thongBao = "Mã số chi nhánh gồm 2 đến 10 ký tự, chỉ chữ in hoa và số.";
                return 0;
            }

            return ChiNhanhDAL.Insert(maSo,
                ValidationHelper.CatBot(tenChiNhanh, 150),
                ValidationHelper.CatBot(diaChi, 300),
                ValidationHelper.CatBot(dienThoai, 20),
                ValidationHelper.CatBot(gioMoCua, 100),
                kichHoat, out thongBao);
        }

        /// <summary>Xoa mot chi nhanh - CHI QUAN TRI VIEN. Xem chu thich cua Luu.</summary>
        public static int Xoa(int maChiNhanh, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị xoá được chi nhánh.";
                return 0;
            }

            if (maChiNhanh <= 0)
            {
                thongBao = "Không tìm thấy chi nhánh.";
                return 0;
            }
            return ChiNhanhDAL.Delete(maChiNhanh, out thongBao);
        }
    }
}
