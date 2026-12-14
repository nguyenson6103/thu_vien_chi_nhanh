using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu the doc gia.
    ///
    /// The duoc CAP tai mot chi nhanh nhung DUNG DUOC o moi chi nhanh - do
    /// la yeu cau cua de bai. Vi vay khong co phep kiem pham vi chi nhanh nao
    /// o day tru viec doi trang thai, la viec chi thu thu cua chi nhanh cap
    /// hoac quan tri vien duoc lam.
    /// </summary>
    public static class TheDocGiaBLL
    {
        public static TheDocGiaModel GetById(int maThe)
        {
            if (maThe <= 0) return null;
            return TheDocGiaDAL.GetById(maThe);
        }

        public static TheDocGiaModel GetByUser(int userId)
        {
            if (userId <= 0) return null;
            return TheDocGiaDAL.GetByUser(userId);
        }

        /// <summary>
        /// Tra the theo so the - duong thu thu dung o quay: quet the roi lam
        /// thu tuc.
        /// </summary>
        public static TheDocGiaModel GetBySoThe(string soThe)
        {
            soThe = ValidationHelper.Trim(soThe);
            if (soThe.Length == 0) return null;
            return TheDocGiaDAL.GetBySoThe(soThe);
        }

        public static List<TheDocGiaModel> GetPaged(string tuKhoa, int? maChiNhanh,
                                                    byte? trangThai, int trang,
                                                    int coTrang, out int tongSo)
        {
            return TheDocGiaDAL.GetPaged(ValidationHelper.Trim(tuKhoa), maChiNhanh,
                                         trangThai, trang, coTrang, out tongSo);
        }

        /// <summary>
        /// Khoa / mo / danh dau het han mot the.
        ///
        /// KHONG cho khoa the dang con sach chua tra: khoa the thi doc gia
        /// khong dang nhap gia han duoc, va cung khong duoc muon tiep - nhung
        /// nhung cuon dang o ngoai thi VAN o ngoai. Nghiep vu dung la nhac
        /// tra sach truoc, khoa the sau.
        /// </summary>
        public static int DoiTrangThai(int maThe, byte trangThai, string ghiChu,
                                       out string thongBao)
        {
            TheDocGiaModel t = TheDocGiaDAL.GetById(maThe);
            if (t == null)
            {
                thongBao = "Không tìm thấy thẻ độc giả.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(t.MaChiNhanhCap))
            {
                thongBao = "Bạn chỉ xử lý được thẻ do chi nhánh của mình cấp.";
                return 0;
            }

            return TheDocGiaDAL.DoiTrangThai(maThe, trangThai,
                                             ValidationHelper.CatBot(ghiChu, 300),
                                             out thongBao);
        }

        public static int GiaHanThe(int maThe, int? soThang, out string thongBao)
        {
            TheDocGiaModel t = TheDocGiaDAL.GetById(maThe);
            if (t == null)
            {
                thongBao = "Không tìm thấy thẻ độc giả.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(t.MaChiNhanhCap))
            {
                thongBao = "Bạn chỉ gia hạn được thẻ do chi nhánh của mình cấp.";
                return 0;
            }

            if (soThang != null && (soThang.Value <= 0 || soThang.Value > 60))
            {
                thongBao = "Số tháng gia hạn phải từ 1 đến 60.";
                return 0;
            }

            return TheDocGiaDAL.GiaHanThe(maThe, soThang, out thongBao);
        }
    }
}
