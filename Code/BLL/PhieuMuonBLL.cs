using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu muon va tra tai lieu - LOI CUA DE TAI.
    ///
    /// ------------------------------------------------------------------
    /// TANG NAY KHONG TU KIEM BAY DIEU KIEN CHO MUON.
    ///
    /// Bay dieu kien do (the con hieu luc, tai khoan con mo, chi nhanh dang
    /// hoat dong, khong con sach qua han, ban sao dang tren ke TAI DUNG chi
    /// nhanh lam thu tuc, loai cho muon ve nha, chua vuot han muc) nam trong
    /// sp_PhieuMuon_LapPhieu.
    ///
    /// Vi sao khong kiem lai o day: ba duong khac nhau deu dan toi viec lap
    /// phieu - thu thu lap tai quay, doc gia dang ky tren web, va luot dat
    /// truoc duoc dap ung. Kiem o tang nay nghia la kiem o ba cho, va ba cho
    /// se lech nhau ngay lan dau co ai them mot dieu kien. Ngoai ra dieu kien
    /// thu 5 phai doc so su kien de biet ban sao dang o dau, va phep doc do
    /// phai nam TRONG CUNG GIAO DICH voi lenh ghi - lam o C# se de lai mot
    /// khe thoi gian giua luc kiem va luc ghi.
    ///
    /// Viec cua tang nay: kiem cai ma CSDL khong biet - QUYEN CUA NGUOI DANG
    /// THAO TAC.
    /// ------------------------------------------------------------------
    /// </summary>
    public static class PhieuMuonBLL
    {
        public static PhieuMuonModel GetById(int maPhieu)
        {
            if (maPhieu <= 0) return null;
            return PhieuMuonDAL.GetById(maPhieu);
        }

        public static List<ChiTietMuonModel> ChiTiet(int maPhieu)
        {
            if (maPhieu <= 0) return new List<ChiTietMuonModel>();
            return PhieuMuonDAL.ChiTiet(maPhieu);
        }

        public static List<PhieuMuonModel> GetPaged(string tuKhoa, int? maChiNhanh,
                                                    byte? trangThai, bool chiQuaHan,
                                                    int trang, int coTrang,
                                                    out int tongSo)
        {
            return PhieuMuonDAL.GetPaged(ValidationHelper.Trim(tuKhoa), maChiNhanh,
                                         trangThai, chiQuaHan, trang, coTrang,
                                         out tongSo);
        }

        public static List<PhieuMuonModel> GetTheoThe(int maThe, int trang,
                                                      int coTrang, out int tongSo)
        {
            if (maThe <= 0)
            {
                tongSo = 0;
                return new List<PhieuMuonModel>();
            }
            return PhieuMuonDAL.GetTheoThe(maThe, trang, coTrang, out tongSo);
        }

        /// <summary>
        /// Thu thu lap phieu tai quay.
        ///
        /// KIEM PHAM VI CHI NHANH O DAY. Day la thu CSDL khong tu biet duoc:
        /// stored procedure kiem "ban sao co tren ke tai chi nhanh nay khong",
        /// nhung khong biet NGUOI DANG BAM co quyen lam viec tai chi nhanh do
        /// hay khong. Thieu phep kiem nay thi thu thu Da Nang lap duoc phieu
        /// tai Ha Noi - moi dieu kien cua thu tuc deu qua, vi sach that su
        /// dang o Ha Noi.
        /// </summary>
        public static int LapPhieu(int maThe, int chiNhanhMuon,
                                   IEnumerable<int> maBanSaos, int nguoiLap,
                                   string ghiChu, out string thongBao)
        {
            if (!AuthGuard.LaThuThuCuaChiNhanh(chiNhanhMuon))
            {
                thongBao = "Bạn chỉ lập được phiếu tại chi nhánh của mình.";
                return 0;
            }

            string ds = GhepDanhSach(maBanSaos);
            if (ds.Length == 0)
            {
                thongBao = "Chưa chọn tài liệu nào.";
                return 0;
            }

            return PhieuMuonDAL.LapPhieu(maThe, chiNhanhMuon, ds,
                                         nguoiLap > 0 ? (int?)nguoiLap : null,
                                         ValidationHelper.CatBot(ghiChu, 300),
                                         out thongBao);
        }

        /// <summary>
        /// Doc gia dang ky muon tren web - phieu o trang thai CHO LAY.
        ///
        /// Khong kiem pham vi chi nhanh: doc gia chon chi nhanh nao cung
        /// duoc, do dung la yeu cau cua de bai. Nhung PHAI kiem the la CUA
        /// CHINH HO - ma the den tu phien dang nhap, khong tu bieu mau.
        /// </summary>
        public static int DangKyMuon(int maThe, int chiNhanhLay,
                                     IEnumerable<int> maBanSaos, out string thongBao)
        {
            if (maThe <= 0 || maThe != AuthGuard.CurrentMaThe)
            {
                thongBao = "Bạn cần đăng nhập bằng tài khoản có thẻ độc giả.";
                return 0;
            }

            string ds = GhepDanhSach(maBanSaos);
            if (ds.Length == 0)
            {
                thongBao = "Chưa chọn tài liệu nào.";
                return 0;
            }

            return PhieuMuonDAL.DangKyMuon(maThe, chiNhanhLay, ds, out thongBao);
        }

        /// <summary>
        /// NHAN TRA - thu tuc quan trong nhat cua de tai.
        ///
        /// Chi nhanh nhan tra CO THE khac chi nhanh muon. Khi do stored
        /// procedure tu tao lenh luan chuyen dua sach ve chi nhanh goc; tang
        /// nay khong lam gi them va khong duoc lam gi them - neu tao lenh o
        /// day thi mot cuon tra o chi nhanh khac se co HAI lenh luan chuyen.
        ///
        /// Kiem pham vi: nguoi nhan tra phai la thu thu CUA CHI NHANH DANG
        /// NHAN. Thieu phep kiem nay thi mot thu thu bam nhan tra ho chi
        /// nhanh khac, va he thong se ghi rang cuon sach dang o chi nhanh
        /// cua ho - trong khi no dang nam vat ly o noi khac.
        /// </summary>
        public static int NhanTra(int maChiTiet, int chiNhanhTra,
                                  int nguoiNhanTra, string ghiChu,
                                  out string thongBao)
        {
            if (!AuthGuard.LaThuThuCuaChiNhanh(chiNhanhTra))
            {
                thongBao = "Bạn chỉ nhận trả được tại chi nhánh của mình.";
                return 0;
            }

            return PhieuMuonDAL.NhanTra(maChiTiet, chiNhanhTra,
                                        nguoiNhanTra > 0 ? (int?)nguoiNhanTra : null,
                                        ValidationHelper.CatBot(ghiChu, 300),
                                        out thongBao);
        }

        /// <summary>
        /// Huy mot phieu CHO LAY.
        ///
        /// Doc gia tu huy phieu cua chinh minh, hoac thu thu huy tai chi
        /// nhanh cua minh. Phep kiem quyen so huu o day la bat buoc: ma phieu
        /// den tu dia chi, va doi con so do la huy duoc phieu cua nguoi khac.
        /// </summary>
        public static int Huy(int maPhieu, int nguoiHuy, out string thongBao)
        {
            PhieuMuonModel p = PhieuMuonDAL.GetById(maPhieu);
            if (p == null)
            {
                thongBao = "Không tìm thấy phiếu mượn.";
                return 0;
            }

            bool laChuThe = p.MaThe > 0 && p.MaThe == AuthGuard.CurrentMaThe;
            bool laThuThuTaiDo = AuthGuard.LaThuThuCuaChiNhanh(p.ChiNhanhMuon);

            if (!laChuThe && !laThuThuTaiDo)
            {
                thongBao = "Bạn không có quyền huỷ phiếu này.";
                return 0;
            }

            return PhieuMuonDAL.Huy(maPhieu, nguoiHuy > 0 ? (int?)nguoiHuy : null,
                                    out thongBao);
        }

        /// <summary>
        /// Ghep danh sach ma ban sao thanh chuoi cach nhau bang dau phay -
        /// dinh dang ma sp_PhieuMuon_LapPhieu tach bang STRING_SPLIT.
        ///
        /// Bo cac ma <= 0 va cac ma trung nhau: chung den tu mot danh sach o
        /// tich tren trang, va mot ma trung se lam thu tuc bao "ban sao nay
        /// khong co san" o lan thu hai - mot thong bao vo nghia voi nguoi
        /// dung.
        /// </summary>
        private static string GhepDanhSach(IEnumerable<int> ma)
        {
            if (ma == null) return string.Empty;

            var da = new List<int>();
            foreach (int m in ma)
            {
                if (m > 0 && !da.Contains(m)) da.Add(m);
            }
            return string.Join(",", da.ConvertAll(x => x.ToString()).ToArray());
        }
    }
}
