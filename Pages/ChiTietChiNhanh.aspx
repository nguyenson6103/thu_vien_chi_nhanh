<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="ChiTietChiNhanh.aspx.cs" Inherits="WebApp.Pages.ChiTietChiNhanh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span>
    <a href="<%= ResolveUrl("~/Pages/DanhSachChiNhanh.aspx") %>">Chi nhánh</a>
    <span>/</span> <asp:Literal ID="ltDuongDanTen" runat="server" />
</div>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">
            <span class="ma-vach nhan nhan-lam"><asp:Literal ID="ltMaSo" runat="server" /></span>
            <asp:Literal ID="ltTen" runat="server" />
        </h1>
        <asp:HyperLink ID="lnkTaiLieuTaiDay" runat="server" CssClass="btn btn-primary btn-nho"
                       Text="Xem tài liệu còn tại đây" />
    </div>

    <div class="luoi luoi-2">
        <div>
            <table class="bang" style="font-size:14px;">
                <tr><th style="width:120px;">Địa chỉ</th>
                    <td><asp:Literal ID="ltDiaChi" runat="server" /></td></tr>
                <tr><th>Điện thoại</th>
                    <td><asp:Literal ID="ltDienThoai" runat="server" /></td></tr>
                <tr><th>Giờ mở cửa</th>
                    <td><asp:Literal ID="ltGioMoCua" runat="server" /></td></tr>
                <tr><th>Trạng thái</th>
                    <td><asp:Literal ID="ltTrangThai" runat="server" /></td></tr>
            </table>
        </div>

        <div class="luoi luoi-2">
            <div class="o-so xanh">
                <div class="con-so"><asp:Literal ID="ltSoTrenKe" runat="server" /></div>
                <div class="nhan-so">đang trên kệ tại đây</div>
            </div>
            <div class="o-so">
                <div class="con-so"><asp:Literal ID="ltSoDangMuon" runat="server" /></div>
                <div class="nhan-so">đang cho mượn</div>
            </div>
            <div class="o-so tim">
                <div class="con-so"><asp:Literal ID="ltSoTheCap" runat="server" /></div>
                <div class="nhan-so">thẻ đọc giả đã cấp</div>
            </div>
            <div class="o-so cam">
                <div class="con-so"><asp:Literal ID="ltSoThuThu" runat="server" /></div>
                <div class="nhan-so">thủ thư phụ trách</div>
            </div>
        </div>
    </div>

    <%-- ==============================================================
         GHI CHU QUAN TRONG cho nguoi doc: con so "dang tren ke tai day"
         KHONG chi gom sach thuoc chi nhanh nay.

         Mot cuon cua chi nhanh khac vua duoc tra o day va dang cho chuyen
         ve cung nam trong con so do - va no VAN CHO MUON DUOC. Do la he
         qua truc tiep cua viec "muon o dau tra o dau cung duoc", va la
         diem nguoi doc de hieu nham nhat.
         ============================================================== --%>
    <p class="goi-y mt16 mb0">
        Con số “đang trên kệ tại đây” tính theo <strong>vị trí thực tế</strong>
        của từng bản sao, nên có thể gồm cả sách thuộc chi nhánh khác vừa được
        trả tại đây và đang chờ chuyển về. Những cuốn đó vẫn cho mượn được.
    </p>
</div>

<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Sách của chi nhánh khác đang ở đây</h2>
        <span class="mo nho">chờ chuyển về nơi thuộc về</span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvKhachO" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Mã vạch">
                    <ItemTemplate><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thuộc chi nhánh">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhGoc"))) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiBanSao(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongCoKhach" runat="server" Visible="false" CssClass="trong">
        Hiện không có bản sao nào của chi nhánh khác đang ở đây.
    </asp:Panel>
</div>

</asp:Content>
