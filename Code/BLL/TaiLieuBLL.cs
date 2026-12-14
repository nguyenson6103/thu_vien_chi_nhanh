using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu dau tai lieu (ban ghi thu muc).
    ///
    /// Phan biet ro voi BanSaoBLL: lop nay lam viec voi DAU TAI LIEU, lop kia
    /// lam viec voi CUON SACH VAT LY. Nguoi doc tra cuu theo dau tai lieu;
    /// viec muon tra thi lam tren tung ban sao.
    /// </summary>
    public static class TaiLieuBLL
    {
        public static TaiLieuModel GetById(int maTaiLieu)
        {
            if (maTaiLieu <= 0) return null;
            return TaiLieuDAL.GetById(maTaiLieu);
        }

        /// <summary>
        /// Tra cuu cho nguoi doc. KHONG doi hoi dang nhap - de bai xep
        /// "Tim kiem thong tin" vao nhom nguoi doc, va viec tra cuu danh muc
        /// khong doi hoi the.
        /// </summary>
        public static List<TaiLieuModel> TraCuu(string tuKhoa, int? maLoai,
                                                int? maChuDe, int? maChiNhanh,
                                                bool chiConTrenKe, int trang,
                                                int coTrang, out int tongSo)
        {
            return TaiLieuDAL.TraCuu(ValidationHelper.Trim(tuKhoa), maLoai, maChuDe,
                                     maChiNhanh, chiConTrenKe, trang, coTrang,
                                     out tongSo);
        }

        public static List<TaiLieuModel> GetPaged(string tuKhoa, int? maLoai,
                                                  int? maChuDe, int trang,
                                                  int coTrang, out int tongSo)
        {
            return TaiLieuDAL.GetPaged(ValidationHelper.Trim(tuKhoa), maLoai,
                                       maChuDe, trang, coTrang, out tongSo);
        }

        /// <summary>
        /// "Dau sach nay dang co bao nhieu ban o tung chi nhanh".
        ///
        /// Day la ham the hien ro nhat tinh phan tan cua de bai, va la thu
        /// nguoi doc thuc su can biet truoc khi den thu vien.
        /// </summary>
        public static List<TonKhoChiNhanhModel> TonKhoTheoChiNhanh(int maTaiLieu)
        {
            if (maTaiLieu <= 0) return new List<TonKhoChiNhanhModel>();
            return TaiLieuDAL.TonKhoTheoChiNhanh(maTaiLieu);
        }

        /// <summary>
        /// Them hoac sua mot dau sach trong bien muc - THU THU TRO LEN.
        ///
        /// KHONG kiem pham vi chi nhanh, va do la co y: mot dong tai lieu
        /// khong thuoc chi nhanh nao. Cuon "Lập trình Web với ASP.NET" la MOT
        /// dong bien muc dung chung; moi chi nhanh giu bao nhieu ban thi do la
        /// viec cua bang ban sao. Khong co chi nhanh de chan.
        ///
        /// Nhung VAI TRO thi van phai kiem: doc gia khong duoc sua bien muc.
        /// </summary>
        public static int Luu(int maTaiLieu, string maISBN, string tieuDe,
                              string tacGia, string nhaXuatBan, int? namXuatBan,
                              int maLoai, int? maChuDe, string tomTat,
                              string anhBia, bool kichHoat, out string thongBao)
        {
            if (!AuthGuard.IsThuThuTroLen)
            {
                thongBao = "Chỉ thủ thư trở lên sửa được biên mục tài liệu.";
                return 0;
            }

            tieuDe = ValidationHelper.Trim(tieuDe);
            if (tieuDe.Length < 2)
            {
                thongBao = "Tiêu đề tài liệu quá ngắn.";
                return 0;
            }

            if (maLoai <= 0)
            {
                thongBao = "Vui lòng chọn loại tài liệu.";
                return 0;
            }

            if (!ValidationHelper.IsValidNamXuatBan(namXuatBan))
            {
                thongBao = "Năm xuất bản phải trong khoảng 1400 đến 2200.";
                return 0;
            }

            return TaiLieuDAL.Luu(maTaiLieu,
                ValidationHelper.CatBot(maISBN, 20),
                ValidationHelper.CatBot(tieuDe, 300),
                ValidationHelper.CatBot(tacGia, 200),
                ValidationHelper.CatBot(nhaXuatBan, 150),
                namXuatBan, maLoai,
                maChuDe != null && maChuDe.Value > 0 ? maChuDe : null,
                ValidationHelper.CatBot(tomTat, 1000),
                ValidationHelper.CatBot(anhBia, 200),
                kichHoat, out thongBao);
        }

        /// <summary>Xoa mot dau sach - THU THU TRO LEN. Xem chu thich cua Luu.</summary>
        public static int Xoa(int maTaiLieu, out string thongBao)
        {
            if (!AuthGuard.IsThuThuTroLen)
            {
                thongBao = "Chỉ thủ thư trở lên xoá được tài liệu.";
                return 0;
            }

            if (maTaiLieu <= 0)
            {
                thongBao = "Không tìm thấy tài liệu.";
                return 0;
            }
            return TaiLieuDAL.Delete(maTaiLieu, out thongBao);
        }
    }
}
