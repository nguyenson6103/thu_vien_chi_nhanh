<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="DanhSachChiNhanh.aspx.cs" Inherits="WebApp.Pages.DanhSachChiNhanh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Các chi nhánh thư viện</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-chinhanh">

    <div class="page-head page-head-row">
        <div>
            <nav class="crumb" aria-label="Đường dẫn">
                <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
                <i class="ph ph-caret-right" aria-hidden="true"></i>
                <span>Chi nhánh</span>
            </nav>
            <h1>Các chi nhánh thư viện</h1>
            <p class="lead">Địa chỉ, giờ mở cửa và số sách đang có của từng chi nhánh trong mạng lưới.</p>
        </div>
        <span class="cn-tong"><i class="ph ph-buildings" aria-hidden="true"></i><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="one-card cn-mot-the">
        <span class="one-card-ico"><i class="ph ph-identification-card" aria-hidden="true"></i></span>
        <div>
            <strong>Một thẻ, mọi chi nhánh</strong>
            <p>Thẻ độc giả dùng được ở <b>mọi chi nhánh</b>. Bạn có thể mượn
            ở chi nhánh này và trả ở chi nhánh khác.</p>
        </div>
    </div>

    <asp:Repeater ID="rptChiNhanh" runat="server">
        <HeaderTemplate><div class="cn-luoi"></HeaderTemplate>
        <ItemTemplate>
            <article class="cn-the">
                <div class="cn-dau">
                    <span class="cn-ico"><i class="ph ph-books" aria-hidden="true"></i></span>
                    <div class="cn-ten-khoi">
                        <span class="ma-cn"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span>
                        <h2 class="cn-ten">
                            <a href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></a>
                        </h2>
                    </div>
                </div>

                <dl class="cn-tt">
                    <div><dt><i class="ph ph-map-pin" aria-hidden="true"></i><span>Địa chỉ:</span></dt>
                         <dd><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></dd></div>
                    <div><dt><i class="ph ph-phone" aria-hidden="true"></i><span>Điện thoại:</span></dt>
                         <dd class="mono"><%# HienThi.HoacGach(Eval("DienThoai")) %></dd></div>
                    <div><dt><i class="ph ph-clock" aria-hidden="true"></i><span>Giờ mở cửa:</span></dt>
                         <dd><%# HienThi.HoacGach(Eval("GioMoCua")) %></dd></div>
                </dl>

                <%-- Bon con so cua chi nhanh. "Dang cho muon" la sach cua chi
                     nhanh nay dang o tay doc gia; "Tren ke" la sach DANG NAM
                     VAT LY tai day - va hai con so nay khong nhat thiet noi
                     ve cung mot tap sach, vi mot cuon cua chi nhanh khac co
                     the dang nam o day cho chuyen ve. --%>
                <div class="cn-so">
                    <div class="cn-o o-xanh">
                        <b><%# Eval("SoTrenKe") %></b>
                        <span>đang trên kệ tại đây</span>
                    </div>
                    <div class="cn-o o-lam">
                        <b><%# Eval("SoDangMuon") %></b>
                        <span>đang cho mượn</span>
                    </div>
                    <div class="cn-o">
                        <b><%# Eval("SoTheCap") %></b>
                        <span>thẻ độc giả đã cấp</span>
                    </div>
                    <div class="cn-o">
                        <b><%# Eval("SoThuThu") %></b>
                        <span>thủ thư phụ trách</span>
                    </div>
                </div>

                <div class="cn-chan">
                    <a class="btn btn-soft btn-nho" href='<%# HienThi.Duong("~/Pages/TraCuu.aspx") %>?cn=<%# Eval("MaChiNhanh") %>&conke=1'><i class="ph ph-magnifying-glass" aria-hidden="true"></i>Xem tài liệu còn tại đây</a>
                    <a class="link-more" href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'>Chi tiết <i class="ph ph-arrow-right" aria-hidden="true"></i></a>
                </div>
            </article>
        </ItemTemplate>
        <FooterTemplate></div></FooterTemplate>
    </asp:Repeater>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <strong>Chưa có chi nhánh</strong>
        Hệ thống chưa có chi nhánh nào đang hoạt động.
    </asp:Panel>
</div>

</asp:Content>
