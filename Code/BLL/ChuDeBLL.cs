using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Chu de / linh vuc cua tai lieu.
    /// </summary>
    public static class ChuDeBLL
    {
        public static List<ChuDeModel> GetAll(bool chiKichHoat)
        {
            return ChuDeDAL.GetAll(chiKichHoat);
        }

        public static ChuDeModel GetById(int maChuDe)
        {
            if (maChuDe <= 0) return null;
            return ChuDeDAL.GetById(maChuDe);
        }

        public static ChuDeModel GetByDuongDan(string duongDan)
        {
            duongDan = ValidationHelper.Trim(duongDan);
            if (duongDan.Length == 0) return null;
            return ChuDeDAL.GetByDuongDan(duongDan);
        }

        /// <summary>
        /// Luu chu de. Duong dan de rong thi TU SINH tu ten.
        ///
        /// Viec sinh duong dan lam o C# (ValidationHelper.TaoDuongDan) vi
        /// T-SQL khong co phep phan ra NFD de tach dau thanh khoi chu cai.
        /// Doi lai, viec BAO DAM DUONG DAN DUY NHAT lai lam o CSDL, trong
        /// cung giao dich voi lenh ghi - kiem o day se de lai mot khe thoi
        /// gian giua luc kiem va luc ghi.
        /// </summary>
        public static int Luu(int maChuDe, string tenChuDe, string duongDan,
                              int thuTu, bool kichHoat, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị sửa được danh mục chủ đề.";
                return 0;
            }

            tenChuDe = ValidationHelper.Trim(tenChuDe);
            if (tenChuDe.Length < 2)
            {
                thongBao = "Tên chủ đề quá ngắn.";
                return 0;
            }

            duongDan = ValidationHelper.Trim(duongDan).ToLowerInvariant();
            if (duongDan.Length == 0)
                duongDan = ValidationHelper.TaoDuongDan(tenChuDe);

            if (!ValidationHelper.IsValidDuongDan(duongDan))
            {
                thongBao = "Đường dẫn chỉ gồm chữ thường không dấu, số và dấu gạch ngang.";
                return 0;
            }

            return ChuDeDAL.Luu(maChuDe, ValidationHelper.CatBot(tenChuDe, 150),
                                ValidationHelper.CatBot(duongDan, 80),
                                thuTu, kichHoat, out thongBao);
        }

        public static int Xoa(int maChuDe, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị xoá được chủ đề.";
                return 0;
            }
            return ChuDeDAL.Delete(maChuDe, out thongBao);
        }
    }
}
