using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu gia han muon tai lieu.
    ///
    /// De bai yeu cau ro "Dang ky, gia han muon tai lieu" o nhom nguoi doc,
    /// nen doc gia TU gia han duoc tren web - khong phai den quay.
    ///
    /// Nam dieu kien gia han nam trong sp_GiaHan_GiaHan. Viec cua tang nay la
    /// kiem QUYEN: dong chi tiet dang gia han phai thuoc phieu cua chinh
    /// nguoi dang dang nhap, hoac nguoi dang bam phai la thu thu.
    /// </summary>
    public static class GiaHanBLL
    {
        public static List<GiaHanModel> GetTheoChiTiet(int maChiTiet)
        {
            if (maChiTiet <= 0) return new List<GiaHanModel>();
            return GiaHanDAL.GetTheoChiTiet(maChiTiet);
        }

        /// <summary>
        /// Gia han mot dong chi tiet muon.
        ///
        /// PHEP KIEM QUYEN SO HUU O DAY LA BAT BUOC. Ma dong chi tiet den tu
        /// mot nut tren trang "phieu cua toi", va con so do di kem yeu cau
        /// HTTP nen sua duoc. Khong kiem lai thi doi con so la gia han duoc
        /// sach cua nguoi khac - va nguoi bi gia han ho se khong hieu vi sao
        /// ngay hen tra cua minh doi.
        /// </summary>
        public static int GiaHan(int maChiTiet, int nguoiGiaHan, out string thongBao)
        {
            if (maChiTiet <= 0)
            {
                thongBao = "Không tìm thấy dòng chi tiết mượn.";
                return 0;
            }

            if (!AuthGuard.IsLoggedIn)
            {
                thongBao = "Vui lòng đăng nhập.";
                return 0;
            }

            // Thu thu va quan tri vien gia han ho duoc. Doc gia thi phai la
            // sach cua chinh minh.
            if (!AuthGuard.IsThuThuTroLen && !LaSachCuaToi(maChiTiet))
            {
                thongBao = "Đây không phải tài liệu bạn đang mượn.";
                return 0;
            }

            return GiaHanDAL.GiaHan(maChiTiet,
                                    nguoiGiaHan > 0 ? (int?)nguoiGiaHan : null,
                                    out thongBao);
        }

        /// <summary>
        /// Dong chi tiet nay co thuoc mot phieu cua the dang dang nhap khong.
        ///
        /// Doc lai TU CSDL, khong tin gia tri nao tren trang. Cach lam: lay
        /// danh sach phieu cua the roi doi chieu chi tiet - so phieu cua mot
        /// doc gia luon nho nen phep doi chieu nay khong dat.
        /// </summary>
        private static bool LaSachCuaToi(int maChiTiet)
        {
            int maThe = AuthGuard.CurrentMaThe;
            if (maThe <= 0) return false;

            int tongSo;
            List<PhieuMuonModel> ds = PhieuMuonDAL.GetTheoThe(maThe, 1, 200, out tongSo);

            foreach (PhieuMuonModel p in ds)
            {
                foreach (ChiTietMuonModel ct in PhieuMuonDAL.ChiTiet(p.MaPhieu))
                {
                    if (ct.MaChiTiet == maChiTiet) return true;
                }
            }
            return false;
        }
    }
}
