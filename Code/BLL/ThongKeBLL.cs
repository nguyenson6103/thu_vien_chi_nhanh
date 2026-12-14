using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Bao cao va doi soat so lieu.
    /// </summary>
    public static class ThongKeBLL
    {
        public static ThongKeModel TongQuan(int? maChiNhanh = null)
        {
            return ThongKeDAL.TongQuan(maChiNhanh);
        }

        public static List<ThongKeChiNhanhModel> TheoChiNhanh()
        {
            return ThongKeDAL.TheoChiNhanh();
        }

        /// <summary>
        /// Bang luan chuyen giua cac cap chi nhanh.
        ///
        /// Bao cao nay do truc tiep muc do "phan tan" that su cua he thong:
        /// neu moi dong deu bang 0 thi chua co cuon sach nao di khoi chi nhanh
        /// goc, tuc la chuc nang trung tam cua de bai chua duoc dung den.
        /// </summary>
        public static List<ThongKeLuanChuyenModel> LuanChuyen()
        {
            return ThongKeDAL.LuanChuyen();
        }

        public static List<SachMuonNhieuModel> SachMuonNhieu(int soLuong)
        {
            if (soLuong <= 0) soLuong = 10;
            return ThongKeDAL.SachMuonNhieu(soLuong);
        }

        public static List<QuaHanModel> QuaHan(int? maChiNhanh)
        {
            return ThongKeDAL.QuaHan(maChiNhanh);
        }

        /// <summary>
        /// DOI SOAT BO DEM GHI SAN VOI DU LIEU GOC.
        ///
        /// Tra ve MOT DONG CHO MOI CHO LECH. Danh sach rong la trang thai
        /// binh thuong.
        ///
        /// Vi sao man hinh bao cao phai hien ket qua nay: bo dem ghi san
        /// (tblTaiLieu.SoBanSao) ton tai vi ly do toc do, va cai gia phai tra
        /// la con so CO THE LECH ma khong co dau hieu gi - khong ngoai le,
        /// khong dong nao trong nhat ky, chi la hai con so khac nhau o hai
        /// man hinh. Dat phep doi soat ngay tren man hinh nguoi cham bai mo
        /// nghia la mot cho lech se bi nhin thay, chu khong am tham ton tai.
        ///
        /// Cung thu tuc nay duoc goi o cuoi 03_SeedData.sql va trong bo kiem
        /// thu tu dong - ba cho, mot dinh nghia.
        /// </summary>
        public static List<BoDemLechModel> KiemTraBoDem()
        {
            return ThongKeDAL.KiemTraBoDem();
        }
    }
}
