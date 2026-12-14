<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="TraCuu.aspx.cs" Inherits="WebApp.Pages.TraCuu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Tra cứu tài liệu
</div>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Tra cứu tài liệu</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <%-- ==============================================================
         BO LOC.

         O "chi nhanh" la o dang chu y nhat: chon mot chi nhanh thi con
         so "con lai" cua tung dau tai lieu duoc dem RIENG tai chi nhanh
         do, chu khong phai tren toan he thong. Do la cau hoi that cua
         nguoi doc - "toi den chi nhanh gan nha thi co sach khong" - va
         la cau hoi chi mot he thong phan tan moi phai tra loi.
         ============================================================== --%>
    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Từ khoá</asp:Label>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" MaxLength="200"
                         placeholder="Tên tài liệu, tác giả, nhà xuất bản hoặc ISBN" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblLoai" runat="server" AssociatedControlID="ddlLoai"
                       CssClass="nhan-o">Loại tài liệu</asp:Label>
            <asp:DropDownList ID="ddlLoai" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChuDe" runat="server" AssociatedControlID="ddlChuDe"
                       CssClass="nhan-o">Chủ đề</asp:Label>
            <asp:DropDownList ID="ddlChuDe" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Có tại chi nhánh</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom khong-gian">
            <asp:CheckBox ID="chkConTrenKe" runat="server" Text=" Chỉ hiện tài liệu còn trên kệ" />
        </div>

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnLoc" runat="server" CssClass="btn btn-primary" Text="Tìm"
                        OnClick="btnLoc_Click" CausesValidation="false" />
            <asp:Button ID="btnXoaLoc" runat="server" CssClass="btn" Text="Bỏ lọc"
                        OnClick="btnXoaLoc_Click" CausesValidation="false" />
        </div>
    </div>
</div>

<div class="the">
    <asp:Repeater ID="rptKetQua" runat="server">
        <HeaderTemplate><div class="tl-luoi"></HeaderTemplate>
        <ItemTemplate>
            <a class="tl-the" href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %><%# LocTrenDiaChi() %>'>
                <span class="tl-bia">
                    <%# Convert.ToString(Eval("AnhBia")).Length > 0
                        ? "<img src=\"" + HienThi.Duong(Convert.ToString(Eval("AnhBia"))) + "\" alt=\"\" />"
                        : "&#128214;" %>
                </span>
                <span class="tl-noi">
                    <span class="tl-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></span>
                    <span class="tl-tg">
                        <%# HienThi.HoacGach(Eval("TacGia")) %>
                        <%# Eval("NamXuatBan") != null ? " · " + Eval("NamXuatBan") : "" %>
                    </span>
                    <span class="tl-chan">
                        <span class="nhan nhan-xam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span>
                        <%# NhanConLai(Eval("SoTrenKe"), Eval("ChoMuonVeNha")) %>
                    </span>
                </span>
            </a>
        </ItemTemplate>
        <FooterTemplate></div></FooterTemplate>
    </asp:Repeater>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <asp:Literal ID="ltTrong" runat="server" />
    </asp:Panel>

    <asp:Literal ID="ltPhanTrang" runat="server" />
</div>

</asp:Content>
