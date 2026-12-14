using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Loai tai lieu, KEM QUY TAC MUON RIENG cua tung loai.
    ///
    /// De bai noi ro "dau sach, bao, tap chi", va ba loai nay muon khac nhau:
    /// bao thuong chi doc tai cho. Vi vay so ngay muon va so lan gia han la
    /// THUOC TINH CUA LOAI luu trong bang, khong phai con so cam trong ma -
    /// them mot loai moi khong phai sua mot dong ma nao.
    /// </summary>
    public static class LoaiTaiLieuBLL
    {
        public static List<LoaiTaiLieuModel> GetAll(bool chiKichHoat)
        {
            return LoaiTaiLieuDAL.GetAll(chiKichHoat);
        }

        public static LoaiTaiLieuModel GetById(int maLoai)
        {
            if (maLoai <= 0) return null;
            return LoaiTaiLieuDAL.GetById(maLoai);
        }

        public static int Luu(int maLoai, string tenLoai, int soNgayMuon,
                              int soLanGiaHan, bool choMuonVeNha, bool kichHoat,
                              out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị sửa được danh mục loại tài liệu.";
                return 0;
            }

            tenLoai = ValidationHelper.Trim(tenLoai);
            if (tenLoai.Length < 2)
            {
                thongBao = "Tên loại tài liệu quá ngắn.";
                return 0;
            }

            // Loai khong cho muon ve nha thi so ngay muon PHAI la 0 - hai cot
            // khong duoc noi hai chuyen khac nhau. Chinh lai o day thay vi bao
            // loi: nguoi dung bo tich "cho muon ve nha" nhung quen xoa so ngay
            // la mot thao tac hoan toan tu nhien.
            if (!choMuonVeNha) soNgayMuon = 0;

            if (choMuonVeNha && soNgayMuon <= 0)
            {
                thongBao = "Loại cho mượn về nhà phải có số ngày mượn lớn hơn 0.";
                return 0;
            }

            if (soNgayMuon > 180)
            {
                thongBao = "Số ngày mượn tối đa là 180.";
                return 0;
            }

            if (soLanGiaHan < 0 || soLanGiaHan > 5)
            {
                thongBao = "Số lần gia hạn phải từ 0 đến 5.";
                return 0;
            }

            return LoaiTaiLieuDAL.Luu(maLoai, ValidationHelper.CatBot(tenLoai, 100),
                                      soNgayMuon, soLanGiaHan, choMuonVeNha,
                                      kichHoat, out thongBao);
        }

        public static int Xoa(int maLoai, out string thongBao)
        {
            if (!AuthGuard.IsAdmin)
            {
                thongBao = "Chỉ người quản trị xoá được loại tài liệu.";
                return 0;
            }
            return LoaiTaiLieuDAL.Delete(maLoai, out thongBao);
        }
    }
}
