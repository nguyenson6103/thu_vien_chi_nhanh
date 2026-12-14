using System;
using System.Data;
using System.Web.UI.WebControls;

namespace WebApp.Helpers
{
    /// <summary>
    /// Sap xep cho nhung GridView nap CA bang vao bo nho - cac bang danh muc
    /// nho: giao dien, chuyen muc, danh sach ca nhan, nguon RSS, quy dinh.
    ///
    /// Danh sach bai viet, binh luan, tai khoan va blog KHONG dung lop nay:
    /// chung phan trang duoi CSDL nen chi giu MOT TRANG du lieu trong tay.
    /// Sap xep tren mot trang chi sap dung trang dang xem chu khong sap toan
    /// bo - ket qua TRONG NHU da sap ma that ra sai, va khong co dau hieu gi
    /// de nhan ra. Sap xep cua nhung trang do nam trong chinh thu tuc
    /// (sp_BaiViet_GetQuanLy, sp_BinhLuan_GetPaged, sp_User_GetPaged,
    /// sp_Blog_GetPaged).
    /// </summary>
    public static class GridHelper
    {
        /// <summary>
        /// Tinh cot va chieu sap xep moi khi nguoi dung bam vao tieu de cot.
        /// Bam lai dung cot dang sap thi dao chieu, bam cot khac thi sap tang dan.
        /// </summary>
        public static void DoiChieu(GridViewSortEventArgs e, ref string cot, ref bool giam)
        {
            if (e == null || string.IsNullOrEmpty(e.SortExpression)) return;

            if (string.Equals(cot, e.SortExpression, StringComparison.Ordinal))
            {
                giam = !giam;
            }
            else
            {
                cot = e.SortExpression;
                giam = false;
            }
        }

        /// <summary>
        /// Tra ve khung nhin da sap xep de gan vao DataSource.
        ///
        /// BAT BUOC kiem tra ten cot co that trong bang: DataView.Sort nhan mot
        /// ten khong ton tai se nem loi lam vo ca trang, va ten do den tu chuoi
        /// tren duong dan nen khong duoc tin.
        /// </summary>
        public static DataView SapXep(DataTable dt, string cot, bool giam)
        {
            if (dt == null) return null;
            if (!string.IsNullOrEmpty(cot) && dt.Columns.Contains(cot))
            {
                dt.DefaultView.Sort = cot + (giam ? " DESC" : " ASC");
            }
            return dt.DefaultView;
        }
    }
}
