<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="ChiTietChiNhanh.aspx.cs" Inherits="WebApp.Pages.ChiTietChiNhanh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-cntiet">

    <nav class="crumb" aria-label="Đường dẫn">
        <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
        <i class="ph ph-caret-right" aria-hidden="true"></i>
        <a href="<%= ResolveUrl("~/Pages/DanhSachChiNhanh.aspx") %>">Chi nhánh</a>
        <i class="ph ph-caret-right" aria-hidden="true"></i>
        <span><asp:Literal ID="ltDuongDanTen" runat="server" /></span>
    </nav>

    <section class="cn-tieude" aria-labelledby="hChiNhanh">
        <div class="cn-tieude-dau">
            <span class="cn-ico cn-ico-lon"><i class="ph ph-books" aria-hidden="true"></i></span>
            <div class="cn-ten-khoi">
                <span class="ma-cn"><asp:Literal ID="ltMaSo" runat="server" /></span>
                <h1 id="hChiNhanh"><asp:Literal ID="ltTen" runat="server" /></h1>
            </div>
            <asp:HyperLink ID="lnkTaiLieuTaiDay" runat="server" CssClass="btn btn-primary"
                           Text="Xem tài liệu còn tại đây" />
        </div>

        <div class="cn-tieude-than">
            <dl class="cn-tt">
                <div><dt><i class="ph ph-map-pin" aria-hidden="true"></i><span>Địa chỉ</span></dt>
                     <dd><asp:Literal ID="ltDiaChi" runat="server" /></dd></div>
                <div><dt><i class="ph ph-phone" aria-hidden="true"></i><span>Điện thoại</span></dt>
                     <dd class="mono"><asp:Literal ID="ltDienThoai" runat="server" /></dd></div>
                <div><dt><i class="ph ph-clock" aria-hidden="true"></i><span>Giờ mở cửa</span></dt>
                     <dd><asp:Literal ID="ltGioMoCua" runat="server" /></dd></div>
                <div><dt><i class="ph ph-info" aria-hidden="true"></i><span>Trạng thái</span></dt>
                     <dd><asp:Literal ID="ltTrangThai" runat="server" /></dd></div>
            </dl>

            <div class="cn-so">
                <div class="cn-o o-xanh">
                    <b><asp:Literal ID="ltSoTrenKe" runat="server" /></b>
                    <span>đang trên kệ tại đây</span>
                </div>
                <div class="cn-o o-lam">
                    <b><asp:Literal ID="ltSoDangMuon" runat="server" /></b>
                    <span>đang cho mượn</span>
                </div>
                <div class="cn-o">
                    <b><asp:Literal ID="ltSoTheCap" runat="server" /></b>
                    <span>thẻ độc giả đã cấp</span>
                </div>
                <div class="cn-o">
                    <b><asp:Literal ID="ltSoThuThu" runat="server" /></b>
                    <span>thủ thư phụ trách</span>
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
        <p class="cn-ghichu">
            <i class="ph ph-info" aria-hidden="true"></i>
            <span>Con số “đang trên kệ tại đây” tính theo <strong>vị trí thực tế</strong>
            của từng bản sao, nên có thể gồm cả sách thuộc chi nhánh khác vừa được
            trả tại đây và đang chờ chuyển về. Những cuốn đó vẫn cho mượn được.</span>
        </p>
    </section>

    <section class="section" aria-labelledby="hKhach">
        <div class="section-head">
            <div>
                <h2 id="hKhach">Sách của chi nhánh khác đang ở đây</h2>
                <p>chờ chuyển về nơi thuộc về</p>
            </div>
        </div>

        <div class="bang-cuon">
            <asp:GridView ID="gvKhachO" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true">
                <Columns>
                    <asp:TemplateField HeaderText="Mã vạch">
                        <ItemTemplate><span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tài liệu">
                        <ItemTemplate>
                            <div class="cn-tl">
                                <%# HienThi.Bia(null, Eval("TieuDe"), Eval("TacGia"), Eval("TenLoai"), Eval("MaTaiLieu"), true) %>
                                <span>
                                    <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                                    <span class="nho mo cn-tl-tg"><%# HienThi.HoacGach(Eval("TacGia")) %></span>
                                </span>
                            </div>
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
            <strong>Không có sách đang chờ chuyển về</strong>
            Hiện không có bản sao nào của chi nhánh khác đang ở đây.
        </asp:Panel>
    </section>
</div>

</asp:Content>
