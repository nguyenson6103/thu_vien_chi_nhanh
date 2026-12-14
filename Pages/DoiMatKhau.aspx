<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="DoiMatKhau.aspx.cs" Inherits="WebApp.Pages.DoiMatKhau" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đổi mật khẩu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span>
    <a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>">Hồ sơ</a>
    <span>/</span> Đổi mật khẩu
</div>

<div class="the" style="max-width:440px;">
    <div class="the-dau">
        <h1 class="mb0">Đổi mật khẩu</h1>
    </div>

    <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
        <asp:Literal ID="ltOk" runat="server" />
    </asp:Panel>
    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <asp:Literal ID="ltLoi" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="vsDoiMK" runat="server" ValidationGroup="vgDoiMK"
                           CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

    <div class="o-nhom">
        <asp:Label ID="lblCu" runat="server" AssociatedControlID="txtCu"
                   CssClass="nhan-o">Mật khẩu hiện tại</asp:Label>
        <asp:TextBox ID="txtCu" runat="server" CssClass="o-nhap" TextMode="Password"
                     MaxLength="100" autocomplete="current-password" />
        <asp:RequiredFieldValidator ID="rfvCu" runat="server" ControlToValidate="txtCu"
                                    ValidationGroup="vgDoiMK" Display="Dynamic"
                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu hiện tại." />
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblMoi" runat="server" AssociatedControlID="txtMoi"
                   CssClass="nhan-o">Mật khẩu mới</asp:Label>
        <asp:TextBox ID="txtMoi" runat="server" CssClass="o-nhap" TextMode="Password"
                     MaxLength="100" autocomplete="new-password" />
        <asp:RequiredFieldValidator ID="rfvMoi" runat="server" ControlToValidate="txtMoi"
                                    ValidationGroup="vgDoiMK" Display="Dynamic"
                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu mới." />
        <span class="goi-y">Tối thiểu 6 ký tự, có cả chữ và số.</span>
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblNhacLai" runat="server" AssociatedControlID="txtNhacLai"
                   CssClass="nhan-o">Nhắc lại mật khẩu mới</asp:Label>
        <asp:TextBox ID="txtNhacLai" runat="server" CssClass="o-nhap" TextMode="Password"
                     MaxLength="100" autocomplete="new-password" />
        <asp:CompareValidator ID="cvMoi" runat="server" ControlToValidate="txtNhacLai"
                              ControlToCompare="txtMoi" ValidationGroup="vgDoiMK"
                              Display="Dynamic" CssClass="loi-o"
                              ErrorMessage="Hai mật khẩu mới không giống nhau." />
    </div>

    <div class="hang-nut">
        <asp:Button ID="btnDoi" runat="server" CssClass="btn btn-primary" Text="Đổi mật khẩu"
                    ValidationGroup="vgDoiMK" OnClick="btnDoi_Click" />
        <a class="btn" href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>">Quay lại</a>
    </div>

    <p class="goi-y mt16 mb0">
        Mỗi lần đổi mật khẩu, hệ thống sinh một chuỗi <em>salt</em> mới rồi băm
        lại — trong cơ sở dữ liệu không có mật khẩu gốc ở bất kỳ đâu.
    </p>
</div>

</asp:Content>
