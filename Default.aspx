<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebApp._Default" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Thư viện phân tán trực tuyến – Tra cứu và mượn tài liệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<%-- ==================================================================
     BON O SO LIEU: khong phai de trang trong.

     Con so "đang luân chuyển" la con so rieng cua de tai nay - no cho
     biet co bao nhieu cuon sach dang tren duong giua hai chi nhanh. Ba
     con so kia (tren ke / dang cho muon / qua han) deu suy ra tu so su
     kien, khong lay tu cot luu san nao.
     ================================================================== --%>
<div class="luoi luoi-4" style="margin-bottom:20px;">
    <div class="o-so xanh">
        <div class="con-so"><asp:Literal ID="ltSoTrenKe" runat="server" /></div>
        <div class="nhan-so">bản sao đang trên kệ</div>
    </div>
    <div class="o-so">
        <div class="con-so"><asp:Literal ID="ltSoDangMuon" runat="server" /></div>
        <div class="nhan-so">đang cho mượn</div>
    </div>
    <div class="o-so cam">
        <div class="con-so"><asp:Literal ID="ltSoLuanChuyen" runat="server" /></div>
        <div class="nhan-so">đang luân chuyển giữa các chi nhánh</div>
    </div>
    <div class="o-so tim">
        <div class="con-so"><asp:Literal ID="ltSoChiNhanh" runat="server" /></div>
        <div class="nhan-so">chi nhánh đang hoạt động</div>
    </div>
</div>

<div class="hai-cot">
    <div>
        <div class="the">
            <div class="the-dau">
                <h1 class="mb0">Tài liệu mới nhập</h1>
                <a class="btn btn-nho" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Xem tất cả</a>
            </div>

            <asp:Repeater ID="rptMoi" runat="server">
                <HeaderTemplate><div class="tl-luoi"></HeaderTemplate>
                <ItemTemplate>
                    <a class="tl-the" href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'>
                        <span class="tl-bia">
                            <%# Convert.ToString(Eval("AnhBia")).Length > 0
                                ? "<img src=\"" + HienThi.Duong(Convert.ToString(Eval("AnhBia"))) + "\" alt=\"\" />"
                                : "&#128214;" %>
                        </span>
                        <span class="tl-noi">
                            <span class="tl-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></span>
                            <span class="tl-tg"><%# HienThi.HoacGach(Eval("TacGia")) %></span>
                            <span class="tl-chan">
                                <span class="nhan nhan-xam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span>
                                <%# Convert.ToInt32(Eval("SoTrenKe")) > 0
                                    ? "<span class=\"nhan nhan-xanh\">Còn " + Eval("SoTrenKe") + "</span>"
                                    : "<span class=\"nhan nhan-do\">Hết</span>" %>
                            </span>
                        </span>
                    </a>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlChuaCo" runat="server" Visible="false" CssClass="trong">
                Danh mục chưa có tài liệu nào. Hãy chạy tệp <code>03_SeedData.sql</code>
                để nạp dữ liệu mẫu.
            </asp:Panel>
        </div>

        <div class="the">
            <div class="the-dau">
                <h2 class="mb0">Được mượn nhiều nhất</h2>
            </div>

            <div class="bang-cuon">
                <asp:GridView ID="gvMuonNhieu" runat="server" CssClass="bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderText="Tài liệu">
                            <ItemTemplate>
                                <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                                <div class="nho mo"><%# HienThi.HoacGach(Eval("TacGia")) %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="TenLoai" HeaderText="Loại" />
                        <asp:BoundField DataField="SoBanSao" HeaderText="Số bản"
                                        ItemStyle-CssClass="giua" HeaderStyle-CssClass="giua" />
                        <asp:BoundField DataField="SoLanMuon" HeaderText="Lượt mượn"
                                        ItemStyle-CssClass="giua" HeaderStyle-CssClass="giua" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

    <aside>
        <div class="the">
            <div class="khoi-ben">
                <h3>Các chi nhánh</h3>
                <asp:Repeater ID="rptChiNhanh" runat="server">
                    <HeaderTemplate><ul class="ds-ben"></HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <span class="so"><%# Eval("SoTrenKe") %> quyển</span>
                            <a href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></a>
                            <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></div>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
            </div>

            <div class="khoi-ben">
                <h3>Chủ đề</h3>
                <asp:Repeater ID="rptChuDe" runat="server">
                    <HeaderTemplate><ul class="ds-ben"></HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <span class="so"><%# Eval("SoTaiLieu") %></span>
                            <a href='<%# HienThi.Duong("~/Pages/TraCuu.aspx") %>?chude=<%# Eval("MaChuDe") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TenChuDe"))) %></a>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="the">
            <h3 style="font-size:15px;">Mượn ở đâu cũng được</h3>
            <p class="nho mo mb0">
                Hệ thống gồm nhiều chi nhánh ở các địa điểm khác nhau. Bạn có
                thể <strong>mượn tài liệu ở một chi nhánh và trả ở chi nhánh
                khác</strong> — sách sẽ được hệ thống tự chuyển về nơi nó
                thuộc về.
            </p>
        </div>
    </aside>
</div>

</asp:Content>
