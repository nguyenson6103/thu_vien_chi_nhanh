<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WebApp.Login" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đăng nhập</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the" style="max-width:440px;margin:28px auto;">
    <div class="the-dau">
        <h1 class="mb0">Đăng nhập</h1>
    </div>

    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <asp:Literal ID="ltLoi" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="vsDangNhap" runat="server" ValidationGroup="vgVao"
                           CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

    <div class="o-nhom">
        <asp:Label ID="lblTen" runat="server" AssociatedControlID="txtTen"
                   CssClass="nhan-o">Tên đăng nhập</asp:Label>
        <asp:TextBox ID="txtTen" runat="server" CssClass="o-nhap" MaxLength="50"
                     autocomplete="username" />
        <asp:RequiredFieldValidator ID="rfvTen" runat="server" ControlToValidate="txtTen"
                                    ValidationGroup="vgVao" Display="Dynamic"
                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập tên đăng nhập." />
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblMatKhau" runat="server" AssociatedControlID="txtMatKhau"
                   CssClass="nhan-o">Mật khẩu</asp:Label>
        <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap" TextMode="Password"
                     MaxLength="100" autocomplete="current-password" />
        <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau"
                                    ValidationGroup="vgVao" Display="Dynamic"
                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu." />
    </div>

    <div class="o-nhom">
        <asp:CheckBox ID="chkGhiNho" runat="server" Text=" Ghi nhớ đăng nhập trên máy này" />
    </div>

    <div class="hang-nut">
        <asp:Button ID="btnVao" runat="server" CssClass="btn btn-primary" Text="Đăng nhập"
                    ValidationGroup="vgVao" OnClick="btnVao_Click" />
        <a class="btn" href="<%= ResolveUrl("~/Register.aspx") %>">Chưa có thẻ? Đăng ký</a>
    </div>

    <p class="goi-y mt16">
        Việc tra cứu danh mục và xem tài liệu đang có ở chi nhánh nào
        <strong>không cần đăng nhập</strong>. Bạn chỉ cần đăng nhập khi muốn
        đăng ký mượn, gia hạn hoặc đặt trước.
    </p>
</div>

</asp:Content>
