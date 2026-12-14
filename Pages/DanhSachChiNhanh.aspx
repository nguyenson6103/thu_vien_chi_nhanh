<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="DanhSachChiNhanh.aspx.cs" Inherits="WebApp.Pages.DanhSachChiNhanh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Các chi nhánh thư viện</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Chi nhánh
</div>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Các chi nhánh thư viện</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <p class="mo">
        Thẻ đọc giả dùng được ở <strong>mọi chi nhánh</strong>. Bạn có thể mượn
        ở chi nhánh này và trả ở chi nhánh khác.
    </p>
</div>

<asp:Repeater ID="rptChiNhanh" runat="server">
    <ItemTemplate>
        <div class="the">
            <div class="the-dau">
                <h2 class="mb0">
                    <span class="ma-vach nhan nhan-lam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span>
                    <a href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></a>
                </h2>
                <a class="btn btn-nho" href='<%# HienThi.Duong("~/Pages/TraCuu.aspx") %>?cn=<%# Eval("MaChiNhanh") %>&conke=1'>Xem tài liệu còn tại đây</a>
            </div>

            <div class="luoi luoi-2">
                <div>
                    <p class="mb0">
                        <strong>Địa chỉ:</strong> <%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %><br />
                        <strong>Điện thoại:</strong> <%# HienThi.HoacGach(Eval("DienThoai")) %><br />
                        <strong>Giờ mở cửa:</strong> <%# HienThi.HoacGach(Eval("GioMoCua")) %>
                    </p>
                </div>

                <%-- Bon con so cua chi nhanh. "Dang cho muon" la sach cua chi
                     nhanh nay dang o tay doc gia; "Tren ke" la sach DANG NAM
                     VAT LY tai day - va hai con so nay khong nhat thiet noi
                     ve cung mot tap sach, vi mot cuon cua chi nhanh khac co
                     the dang nam o day cho chuyen ve. --%>
                <div class="luoi luoi-2">
                    <div class="o-so xanh">
                        <div class="con-so"><%# Eval("SoTrenKe") %></div>
                        <div class="nhan-so">đang trên kệ tại đây</div>
                    </div>
                    <div class="o-so">
                        <div class="con-so"><%# Eval("SoDangMuon") %></div>
                        <div class="nhan-so">đang cho mượn</div>
                    </div>
                    <div class="o-so tim">
                        <div class="con-so"><%# Eval("SoTheCap") %></div>
                        <div class="nhan-so">thẻ đọc giả đã cấp</div>
                    </div>
                    <div class="o-so cam">
                        <div class="con-so"><%# Eval("SoThuThu") %></div>
                        <div class="nhan-so">thủ thư phụ trách</div>
                    </div>
                </div>
            </div>
        </div>
    </ItemTemplate>
</asp:Repeater>

<asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="the trong">
    Hệ thống chưa có chi nhánh nào đang hoạt động.
</asp:Panel>

</asp:Content>
