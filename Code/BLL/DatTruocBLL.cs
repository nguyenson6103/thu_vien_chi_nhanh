using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu dat truoc mot dau tai lieu.
    ///
    /// Doc gia dat truoc theo DAU TAI LIEU (khong theo ban sao cu the) va
    /// chon CHI NHANH DEN LAY - day cung la mot bieu hien cua tinh phan tan:
    /// sach co the dang o chi nhanh khac va phai luan chuyen ve truoc khi giao.
    /// </summary>
    public static class DatTruocBLL
    {
        public static List<DatTruocModel> GetTheoThe(int maThe)
        {
            if (maThe <= 0) return new List<DatTruocModel>();
            return DatTruocDAL.GetTheoThe(maThe);
        }

        public static List<DatTruocModel> GetPaged(int? maChiNhanh, byte? trangThai,
                                                   int trang, int coTrang,
                                                   out int tongSo)
        {
            return DatTruocDAL.GetPaged(maChiNhanh, trangThai, trang, coTrang,
                                        out tongSo);
        }

        /// <summary>
        /// Doc gia dat truoc.
        ///
        /// The PHAI la the cua chinh nguoi dang dang nhap: ma the lay tu phien,
        /// khong lay tu bieu mau. Neu de bieu mau quyet dinh thi doi mot con so
        /// la dat truoc duoc bang the nguoi khac - va nguoi do se nhan thong
        /// bao "sach da co, moi den lay" cho mot cuon ho khong dat.
        /// </summary>
        public static int Dat(int maTaiLieu, int maThe, int chiNhanhLay,
                              out string thongBao)
        {
            if (maThe <= 0 || maThe != AuthGuard.CurrentMaThe)
            {
                thongBao = "Bạn cần đăng nhập bằng tài khoản có thẻ đọc giả.";
                return 0;
            }

            if (maTaiLieu <= 0)
            {
                thongBao = "Không tìm thấy tài liệu.";
                return 0;
            }

            if (chiNhanhLay <= 0)
            {
                thongBao = "Vui lòng chọn chi nhánh đến lấy.";
                return 0;
            }

            return DatTruocDAL.Insert(maTaiLieu, maThe, chiNhanhLay, out thongBao);
        }

        /// <summary>
        /// Huy mot luot dat truoc.
        ///
        /// Doc gia tu huy thi truyen maThe cua chinh minh - thu tuc se kiem
        /// luot do co phai cua the do khong. Thu thu huy ho thi truyen null,
        /// nhung phai la thu thu cua chi nhanh den lay.
        /// </summary>
        public static int Huy(int maDatTruoc, bool docGiaTuHuy, out string thongBao)
        {
            if (docGiaTuHuy)
                return DatTruocDAL.Huy(maDatTruoc, AuthGuard.CurrentMaThe, out thongBao);

            if (!AuthGuard.IsThuThuTroLen)
            {
                thongBao = "Bạn không có quyền huỷ lượt đặt trước này.";
                return 0;
            }

            return DatTruocDAL.Huy(maDatTruoc, null, out thongBao);
        }

        /// <summary>
        /// Cap nhat nhung luot dat truoc DA CO SACH tai chi nhanh nguoi doc chon,
        /// va cho het hieu luc nhung luot da qua han.
        ///
        /// Chay khi mo man hinh dat truoc cua thu thu, KHONG chay theo lich -
        /// de tai nay khong co tien trinh chay nen. Do la mot han che duoc ghi
        /// ro trong bao cao, khong phai mot cai nhin sot.
        /// </summary>
        public static int CapNhatSanSang(int? maChiNhanh, out string thongBao)
        {
            // THU THU TRO LEN. Phep quet nay chi suy ra trang thai tu so ban
            // sao tren ke, khong nhan du lieu tu nguoi dung - nhung no GHI vao
            // tblDatTruoc, va mot lenh ghi khong duoc de ngo cho khach.
            if (!AuthGuard.IsThuThuTroLen)
            {
                thongBao = "Chỉ thủ thư trở lên chạy được phép quét này.";
                return 0;
            }

            return DatTruocDAL.CapNhatSanSang(maChiNhanh, out thongBao);
        }
    }
}
