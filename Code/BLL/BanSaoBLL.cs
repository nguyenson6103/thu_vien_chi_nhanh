using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Nghiep vu ban sao vat ly.
    ///
    /// TANG NAY KHONG TU SUY RA VI TRI HAY TRANG THAI cua ban sao. Moi ham
    /// doc di qua DAL, tuc la qua vw_BanSaoDayDu, tuc la qua fn_ViTriBanSao -
    /// noi duy nhat dinh nghia "cuon nay dang o dau". Tinh mot con so tuong
    /// tu o day se tao ra ban thu hai cua quy tac, va hai ban thi som muon
    /// lech.
    /// </summary>
    public static class BanSaoBLL
    {
        /// <summary>Ma su kien: bao mat.</summary>
        public const byte SuKienBaoMat = 6;

        /// <summary>Ma su kien: thanh ly.</summary>
        public const byte SuKienThanhLy = 7;

        public static BanSaoModel GetById(int maBanSao)
        {
            if (maBanSao <= 0) return null;
            return BanSaoDAL.GetById(maBanSao);
        }

        /// <summary>Tra ban sao theo ma vach - duong thu thu dung o quay.</summary>
        public static BanSaoModel GetByMaVach(string maVach)
        {
            maVach = ValidationHelper.Trim(maVach).ToUpperInvariant();
            if (maVach.Length == 0) return null;
            return BanSaoDAL.GetByMaVach(maVach);
        }

        public static List<BanSaoModel> GetTheoTaiLieu(int maTaiLieu)
        {
            if (maTaiLieu <= 0) return new List<BanSaoModel>();
            return BanSaoDAL.GetTheoTaiLieu(maTaiLieu);
        }

        public static List<BanSaoModel> GetPaged(string tuKhoa, int? maChiNhanh,
                                                 byte? trangThai, int trang,
                                                 int coTrang, out int tongSo)
        {
            return BanSaoDAL.GetPaged(ValidationHelper.Trim(tuKhoa), maChiNhanh,
                                      trangThai, trang, coTrang, out tongSo);
        }

        /// <summary>
        /// Nhat ky di chuyen cua mot ban sao - "cuon sach nay da di nhung dau".
        ///
        /// Man hinh nay chi doc duoc vi so su kien la chi-them: khong dong
        /// nao tung bi sua hay xoa, nen day la lich su that.
        /// </summary>
        public static List<SuKienBanSaoModel> NhatKy(int maBanSao)
        {
            if (maBanSao <= 0) return new List<SuKienBanSaoModel>();
            return BanSaoDAL.NhatKy(maBanSao);
        }

        /// <summary>
        /// Them mot ban sao va nhap kho.
        ///
        /// Kiem pham vi: chi nhap kho duoc vao chi nhanh cua minh. Neu khong
        /// thi thu thu Ha Noi tao duoc ban sao "thuoc" chi nhanh Da Nang, va
        /// cuon sach do se nam trong so sach cua Da Nang du khong ai o Da Nang
        /// tung thay no.
        /// </summary>
        public static int Them(string maVach, int maTaiLieu, int maChiNhanhGoc,
                               string tinhTrang, int nguoiGhi, out string thongBao)
        {
            maVach = ValidationHelper.Trim(maVach).ToUpperInvariant();

            if (!ValidationHelper.IsValidMaVach(maVach))
            {
                thongBao = "Mã vạch gồm 4 đến 30 ký tự, chỉ chữ in hoa, số, dấu chấm và gạch ngang.";
                return 0;
            }

            if (maTaiLieu <= 0)
            {
                thongBao = "Vui lòng chọn tài liệu.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(maChiNhanhGoc))
            {
                thongBao = "Bạn chỉ nhập kho được tại chi nhánh của mình.";
                return 0;
            }

            return BanSaoDAL.Insert(maVach, maTaiLieu, maChiNhanhGoc,
                                    ValidationHelper.CatBot(tinhTrang, 100),
                                    nguoiGhi > 0 ? (int?)nguoiGhi : null,
                                    out thongBao);
        }

        /// <summary>
        /// Bao mat hoac thanh ly mot ban sao.
        ///
        /// Ca hai viec deu la GHI THEM mot dong vao so su kien, khong phai sua
        /// tblBanSao - trang thai la thu suy ra tu su kien moi nhat.
        ///
        /// Kiem pham vi theo CHI NHANH DANG GIU cuon sach, khong theo chi
        /// nhanh goc: cuon sach dang nam o Ha Noi thi thu thu Ha Noi moi la
        /// nguoi nhin thay no va biet no con hay mat.
        /// </summary>
        public static int GhiSuKienTrangThai(int maBanSao, byte loaiSuKien,
                                             int nguoiGhi, string ghiChu,
                                             out string thongBao)
        {
            if (loaiSuKien != SuKienBaoMat && loaiSuKien != SuKienThanhLy)
            {
                thongBao = "Chỉ ghi được sự kiện báo mất hoặc thanh lý.";
                return 0;
            }

            BanSaoModel b = BanSaoDAL.GetById(maBanSao);
            if (b == null)
            {
                thongBao = "Không tìm thấy bản sao.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(b.MaChiNhanhHienTai))
            {
                thongBao = "Bản sao này đang ở chi nhánh khác, bạn không xử lý được.";
                return 0;
            }

            return BanSaoDAL.GhiSuKienTrangThai(maBanSao, loaiSuKien,
                                                nguoiGhi > 0 ? (int?)nguoiGhi : null,
                                                ValidationHelper.CatBot(ghiChu, 300),
                                                out thongBao);
        }

        public static int Xoa(int maBanSao, out string thongBao)
        {
            BanSaoModel b = BanSaoDAL.GetById(maBanSao);
            if (b == null)
            {
                thongBao = "Không tìm thấy bản sao.";
                return 0;
            }

            if (!AuthGuard.LaThuThuCuaChiNhanh(b.MaChiNhanhGoc))
            {
                thongBao = "Bạn chỉ xoá được bản sao thuộc chi nhánh của mình.";
                return 0;
            }

            return BanSaoDAL.Delete(maBanSao, out thongBao);
        }
    }
}
