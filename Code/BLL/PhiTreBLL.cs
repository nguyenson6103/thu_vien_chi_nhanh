using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu phi tra tre va phi lam mat tai lieu.
    ///
    /// Muc phi KHONG cam trong ma: no lay tu tblQuyDinh (PHI_TRE_MOI_NGAY va
    /// PHI_MAT_MOI_QUYEN) nen sua duoc tu man hinh quan tri ma khong phai
    /// bien dich lai.
    ///
    /// Khoan phi tra tre duoc GHI TU DONG trong sp_PhieuMuon_NhanTra, khong
    /// ghi o day - neu ghi o day thi mot cuon tra tre qua duong khac (huy
    /// phieu, bao mat) se khong co phi, va khong ai phat hien.
    /// </summary>
    public static class PhiTreBLL
    {
        public static List<PhiTreModel> GetPaged(int? maChiNhanh, bool chiChuaThu,
                                                 int trang, int coTrang,
                                                 out int tongSo)
        {
            return PhiTreDAL.GetPaged(maChiNhanh, chiChuaThu, trang, coTrang,
                                      out tongSo);
        }

        /// <summary>
        /// Ghi nhan da thu mot khoan phi.
        ///
        /// Chi thu thu tro len lam duoc. Khong kiem pham vi chi nhanh: doc gia
        /// muon o chi nhanh nay co the den dong phi o chi nhanh khac, dung nhu
        /// tinh than "phan tan" cua de bai.
        /// </summary>
        public static int Thu(int maPhi, int nguoiThu, out string thongBao)
        {
            if (!AuthGuard.IsThuThuTroLen)
            {
                thongBao = "Bạn không có quyền thu phí.";
                return 0;
            }

            if (maPhi <= 0)
            {
                thongBao = "Không tìm thấy khoản phí.";
                return 0;
            }

            return PhiTreDAL.Thu(maPhi, nguoiThu > 0 ? (int?)nguoiThu : null,
                                 out thongBao);
        }

        /// <summary>
        /// Ghi phi lam mat tai lieu. Chi goi duoc sau khi dong chi tiet da
        /// duoc ghi nhan la bi mat (sp_BanSao_GhiSuKienTrangThai voi loai 6).
        /// </summary>
        public static int GhiPhiMat(int maChiTiet, out string thongBao)
        {
            if (!AuthGuard.IsThuThuTroLen)
            {
                thongBao = "Bạn không có quyền ghi phí.";
                return 0;
            }

            return PhiTreDAL.GhiPhiMat(maChiTiet, out thongBao);
        }
    }
}
