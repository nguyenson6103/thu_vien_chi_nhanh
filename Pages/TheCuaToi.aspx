<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="TheCuaToi.aspx.cs" Inherits="WebApp.Pages.TheCuaToi" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Thẻ đọc giả của tôi</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Thẻ của tôi
</div>

<asp:Panel ID="pnlChaoMoi" runat="server" Visible="false" CssClass="tb tb-ok">
    Đã tạo tài khoản và cấp thẻ đọc giả. Thẻ này dùng được ở
    <strong>mọi chi nhánh</strong> của hệ thống.
</asp:Panel>

<div class="hai-cot">
    <div>
        <div class="the">
            <div class="the-dau">
                <h1 class="mb0">Thẻ đọc giả</h1>
                <asp:Literal ID="ltNhanHieuLuc" runat="server" />
            </div>

            <table class="bang" style="font-size:14px;">
                <tr><th style="width:150px;">Số thẻ</th>
                    <td><span class="ma-vach dam"><asp:Literal ID="ltSoThe" runat="server" /></span></td></tr>
                <tr><th>Họ và tên</th>
                    <td><asp:Literal ID="ltHoTen" runat="server" /></td></tr>
                <tr><th>Chi nhánh cấp thẻ</th>
                    <td><asp:Literal ID="ltChiNhanhCap" runat="server" /></td></tr>
                <tr><th>Ngày cấp</th>
                    <td><asp:Literal ID="ltNgayCap" runat="server" /></td></tr>
                <tr><th>Hạn sử dụng</th>
                    <td><asp:Literal ID="ltNgayHetHan" runat="server" /></td></tr>
                <tr><th>Trạng thái thẻ</th>
                    <td><asp:Literal ID="ltTrangThai" runat="server" /></td></tr>
                <tr><th>Đang giữ</th>
                    <td><asp:Literal ID="ltDangMuon" runat="server" /></td></tr>
            </table>

            <asp:Panel ID="pnlGhiChu" runat="server" Visible="false" CssClass="tb tb-canh mt16 mb0">
                <strong>Ghi chú của thủ thư:</strong> <asp:Literal ID="ltGhiChu" runat="server" />
            </asp:Panel>

            <%-- Canh bao khi the sap het han. Hien SOM 30 ngay: neu chi bao
                 vao dung ngay het han thi nguoi doc chi biet luc bi tu choi
                 tai quay. --%>
            <asp:Panel ID="pnlSapHetHan" runat="server" Visible="false" CssClass="tb tb-canh mt16 mb0">
                <asp:Literal ID="ltSapHetHan" runat="server" />
            </asp:Panel>
        </div>
    </div>

    <aside>
        <div class="the">
            <div class="khoi-ben">
                <h3>Việc của tôi</h3>
                <ul class="ds-ben">
                    <li><a href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>">Phiếu mượn của tôi</a></li>
                    <li><a href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>">Tài liệu tôi đặt trước</a></li>
                    <li><a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>">Sửa hồ sơ cá nhân</a></li>
                    <li><a href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>">Đổi mật khẩu</a></li>
                </ul>
            </div>
        </div>

        <div class="the">
            <h3 style="font-size:15px;">Thẻ dùng ở đâu?</h3>
            <p class="nho mo mb0">
                Thẻ được cấp tại một chi nhánh nhưng <strong>dùng được ở mọi
                chi nhánh</strong>. Bạn mượn tài liệu ở chi nhánh nào cũng
                được, và trả ở chi nhánh nào cũng được.
            </p>
        </div>
    </aside>
</div>

</asp:Content>
