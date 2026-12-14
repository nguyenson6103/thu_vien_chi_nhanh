<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="NhatKyBanSao.aspx.cs" Inherits="WebApp.Admin.NhatKyBanSao" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan khong-in">
    <a href="<%= ResolveUrl("~/Admin/Default.aspx") %>">Khu nghiệp vụ</a>
    <span>/</span>
    <a href="<%= ResolveUrl("~/Admin/QLBanSao.aspx") %>">Kho bản sao</a>
    <span>/</span> <asp:Literal ID="ltMaVachDuong" runat="server" />
</div>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">
            Nhật ký di chuyển
            <span class="ma-vach"><asp:Literal ID="ltMaVach" runat="server" /></span>
        </h1>
        <asp:Literal ID="ltNhanTrangThai" runat="server" />
    </div>

    <div class="luoi luoi-2">
        <table class="bang" style="font-size:14px;">
            <tr><th style="width:150px;">Tài liệu</th>
                <td><asp:Literal ID="ltTieuDe" runat="server" /></td></tr>
            <tr><th>Loại</th>
                <td><asp:Literal ID="ltLoai" runat="server" /></td></tr>
            <tr><th>Tình trạng sách</th>
                <td><asp:Literal ID="ltTinhTrang" runat="server" /></td></tr>
        </table>

        <table class="bang" style="font-size:14px;">
            <tr><th style="width:150px;">Thuộc chi nhánh</th>
                <td><asp:Literal ID="ltChiNhanhGoc" runat="server" /></td></tr>
            <tr><th>Đang ở chi nhánh</th>
                <td><asp:Literal ID="ltChiNhanhHienTai" runat="server" /></td></tr>
            <tr><th>Nhập kho ngày</th>
                <td><asp:Literal ID="ltNgayNhap" runat="server" /></td></tr>
        </table>
    </div>

    <asp:Panel ID="pnlXaNha" runat="server" Visible="false" CssClass="tb tb-canh mt16">
        <asp:Literal ID="ltXaNha" runat="server" />
    </asp:Panel>
</div>

<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Dòng thời gian</h2>
        <span class="mo nho"><asp:Literal ID="ltSoSuKien" runat="server" /></span>
    </div>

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
                <strong><%# HienThi.TenSuKien(Eval("LoaiSuKien")) %></strong>
                tại <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %>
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
        Bản sao này chưa có sự kiện nào — kể cả sự kiện nhập kho. Đây là một
        chỗ lệch dữ liệu, vì sp_BanSao_Them luôn ghi sự kiện nhập kho cùng
        lúc với dòng bản sao.
    </asp:Panel>

    <p class="goi-y mt16 mb0">
        Sổ sự kiện là <strong>chỉ thêm</strong>: không sửa, không xoá. Vị trí
        hiện tại của cuốn sách được suy ra từ sự kiện mới nhất, nên bảng trên
        và dòng thời gian dưới không thể nói hai chuyện khác nhau.
    </p>
</div>

</asp:Content>
