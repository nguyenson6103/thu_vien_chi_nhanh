<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="NhatKyBanSao.aspx.cs" Inherits="WebApp.Admin.NhatKyBanSao" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="pg-nhatky">

<a class="nk-lui khong-in" href="<%= ResolveUrl("~/Admin/QLBanSao.aspx") %>"><i class="ph ph-arrow-left" aria-hidden="true"></i> Kho bản sao</a>
<span class="sr-only"><asp:Literal ID="ltMaVachDuong" runat="server" /></span>

<div class="adm-head">
    <div>
        <h1>
            Nhật ký di chuyển
            <span class="ma-vach nk-ma"><asp:Literal ID="ltMaVach" runat="server" /></span>
        </h1>
        <p>Mọi bước đi của <strong>một cuốn sách vật lý</strong>, theo thứ tự thời gian.</p>
    </div>
    <div class="nk-trangthai"><asp:Literal ID="ltNhanTrangThai" runat="server" /></div>
</div>

<asp:Panel ID="pnlXaNha" runat="server" Visible="false" CssClass="tb tb-canh">
    <span><asp:Literal ID="ltXaNha" runat="server" /></span>
</asp:Panel>

<div class="nk-luoi">
<div class="panel nk-thongtin">
    <div class="panel-head"><h2>Bản sao</h2></div>
    <div class="panel-body">
        <dl class="kv">
            <dt>Tài liệu</dt>
            <dd><asp:Literal ID="ltTieuDe" runat="server" /></dd>
            <dt>Loại</dt>
            <dd><asp:Literal ID="ltLoai" runat="server" /></dd>
            <dt>Tình trạng sách</dt>
            <dd><asp:Literal ID="ltTinhTrang" runat="server" /></dd>
            <dt>Thuộc chi nhánh</dt>
            <dd><asp:Literal ID="ltChiNhanhGoc" runat="server" /></dd>
            <dt>Đang ở chi nhánh</dt>
            <dd><asp:Literal ID="ltChiNhanhHienTai" runat="server" /></dd>
            <dt>Nhập kho ngày</dt>
            <dd><asp:Literal ID="ltNgayNhap" runat="server" /></dd>
        </dl>
    </div>
</div>

<div class="panel nk-dong">
    <div class="panel-head">
        <h2>Dòng thời gian</h2>
        <span class="nho mo"><asp:Literal ID="ltSoSuKien" runat="server" /></span>
    </div>
    <div class="panel-body">
    <%-- ==================================================================
         TRANG NAY LA CHO THE HIEN RO NHAT CACH THIET KE CUA DE 6.

         Vi tri va trang thai cua mot ban sao KHONG duoc luu thanh cot.
         Chung duoc SUY RA tu su kien moi nhat trong so su kien, bang ham
         fn_ViTriBanSao(). Nho vay:

           - khong bao gio co chuyen "cot vi tri noi mot dang, so su kien
             noi mot dang" - chi co MOT nguon su that;
           - moi buoc di cua cuon sach deu con dau vet, ke ca buoc sai.

         Doi lai, sua mot su kien da ghi la viec KHONG LAM DUOC: trigger
         trg_SuKienBanSao_ChiThem chan ca UPDATE va DELETE. Ghi sai thi
         phai ghi mot su kien moi de bu, dung nhu so sach ke toan. Do la ly
         do man hinh nay khong co nut sua nao.
         ================================================================== --%>
    <asp:Repeater ID="rptSuKien" runat="server">
        <HeaderTemplate><ul class="dong-thoi-gian"></HeaderTemplate>
        <ItemTemplate>
            <li class="<%# HienThi.LopSuKien(Eval("LoaiSuKien")) %>">
                <strong class="dtg-ten"><%# HienThi.TenSuKien(Eval("LoaiSuKien")) %></strong>
                <span class="dtg-noi">tại <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></span>
                <div class="dtg-moc">
                    <%# HienThi.NgayGio(Eval("ThoiDiem")) %>
                    · <%# HienThi.ThoiGianTuongDoi(Eval("ThoiDiem")) %>
                    <%# NguoiGhi(Eval("NguoiGhiTen")) %>
                </div>
                <%# DongPhieu(Eval("SoPhieu"), Eval("TenDocGia")) %>
                <%# DongGhiChu(Eval("GhiChu")) %>
            </li>
        </ItemTemplate>
        <FooterTemplate></ul></FooterTemplate>
    </asp:Repeater>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <strong>Chưa có sự kiện nào.</strong>
        Bản sao này chưa có sự kiện nào — kể cả sự kiện nhập kho. Đây là một
        chỗ lệch dữ liệu, vì sp_BanSao_Them luôn ghi sự kiện nhập kho cùng
        lúc với dòng bản sao.
    </asp:Panel>

    </div>
</div>
</div>

<p class="ghi-chu">
    <span>Sổ sự kiện là <strong>chỉ thêm</strong>: không sửa, không xoá. Vị trí
    hiện tại của cuốn sách được suy ra từ sự kiện mới nhất, nên phần thông tin
    và dòng thời gian không thể nói hai chuyện khác nhau.</span>
</p>

</div>

</asp:Content>
