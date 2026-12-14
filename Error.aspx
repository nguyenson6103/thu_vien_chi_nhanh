<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="WebApp.Error" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the" style="max-width:640px;margin:32px auto;text-align:center;">
    <div style="font-size:52px;font-weight:700;color:var(--chinh);line-height:1;">
        <asp:Literal ID="ltMa" runat="server" /></div>

    <h1 style="margin-top:14px;"><asp:Literal ID="ltTieuDe" runat="server" /></h1>

    <p class="mo"><asp:Literal ID="ltMoTa" runat="server" /></p>

    <div class="hang-nut" style="justify-content:center;margin-top:20px;">
        <a class="btn btn-primary" href="<%= ResolveUrl("~/Default.aspx") %>">Về trang chủ</a>
        <a class="btn" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu tài liệu</a>
        <asp:HyperLink ID="lnkDangNhap" runat="server" CssClass="btn" Visible="false"
                       NavigateUrl="~/Login.aspx">Đăng nhập</asp:HyperLink>
    </div>
</div>

</asp:Content>
