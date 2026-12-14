<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="WebApp.Error" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-loi">
    <div class="loi-card">
        <p class="loi-ma"><span class="loi-ico"><i class="ph ph-compass" aria-hidden="true"></i></span><asp:Literal ID="ltMa" runat="server" /></p>

        <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>

        <p class="loi-mota"><asp:Literal ID="ltMoTa" runat="server" /></p>

        <div class="hang-nut loi-nut">
            <a class="btn btn-primary" href="<%= ResolveUrl("~/Default.aspx") %>"><i class="ph ph-house" aria-hidden="true"></i>Về trang chủ</a>
            <a class="btn" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>"><i class="ph ph-magnifying-glass" aria-hidden="true"></i>Tra cứu tài liệu</a>
            <asp:HyperLink ID="lnkDangNhap" runat="server" CssClass="btn" Visible="false"
                           NavigateUrl="~/Login.aspx">Đăng nhập</asp:HyperLink>
        </div>
    </div>
</div>

</asp:Content>
