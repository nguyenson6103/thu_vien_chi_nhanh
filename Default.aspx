<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebApp._Default" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Thư viện phân tán trực tuyến – Tra cứu và mượn tài liệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<%-- ================= HERO ================= --%>
<section class="hero">
    <div class="tv-container hero-in">
        <div>
            <p class="eyebrow"><i class="ph ph-identification-card" aria-hidden="true"></i>Một thẻ – Nhiều thư viện</p>
            <h1>Tri thức không giới hạn khoảng cách.</h1>
            <p class="lead">Tra cứu tài liệu của mọi chi nhánh trong một lần tìm. Mượn ở chi nhánh này, trả ở chi nhánh khác – sách được hệ thống chuyển về nơi nó thuộc về.</p>

            <%-- O tim lon: Panel + DefaultButton nhu o tim tren header, bam
                 Enter la tim. Chuyen sang TraCuu.aspx?q=... (xem code-behind). --%>
            <asp:Panel ID="pnlTimLon" runat="server" CssClass="hero-search" DefaultButton="btnTimLon" role="search">
                <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
                <label class="sr-only" for="<%= txtTimLon.ClientID %>">Tìm tài liệu</label>
                <asp:TextBox ID="txtTimLon" runat="server" MaxLength="200"
                             placeholder="Tên sách, tác giả, ISBN..." />
                <asp:Button ID="btnTimLon" runat="server" CssClass="btn btn-primary" Text="Tra cứu"
                            OnClick="btnTimLon_Click" CausesValidation="false" />
            </asp:Panel>
            <p class="hero-hint">Không cần đăng nhập để tra cứu. <a href="<%= ResolveUrl("~/Pages/DanhSachChiNhanh.aspx") %>">Xem các chi nhánh</a></p>
        </div>

        <figure class="hero-photo">
            <img src="<%= ResolveUrl("~/Static/images/thu-vien-hero.jpg") %>"
                 alt="Phòng đọc với kệ sách và bàn học tại Thư viện Công cộng Stockholm"
                 width="1400" height="1050" fetchpriority="high" />
            <figcaption>
                <span>Phòng đọc · Thư viện Công cộng Stockholm</span>
                <a href="https://unsplash.com/photos/a-library-filled-with-lots-of-tables-and-chairs-opPMZgpkfnY"
                   target="_blank" rel="noopener noreferrer">Ảnh Daniel Forsman / Unsplash</a>
            </figcaption>
        </figure>
    </div>
</section>

<div class="tv-container">

    <%-- ==================================================================
         BON O SO LIEU: khong phai de trang tri. Ca bon lay tu MOT lan goi
         sp_ThongKe_TongQuan (xem code-behind).
         ================================================================== --%>
    <div class="stat-band">
        <div class="stat">
            <span class="stat-ico"><i class="ph ph-books" aria-hidden="true"></i></span>
            <b><asp:Literal ID="ltSoTaiLieu" runat="server" Text="0" /></b>
            <span>Đầu tài liệu</span>
        </div>
        <div class="stat">
            <span class="stat-ico"><i class="ph ph-book-bookmark" aria-hidden="true"></i></span>
            <b><asp:Literal ID="ltSoTrenKe" runat="server" Text="0" /></b>
            <span>Bản sao đang trên kệ</span>
        </div>
        <div class="stat st-lam">
            <span class="stat-ico"><i class="ph ph-buildings" aria-hidden="true"></i></span>
            <b><asp:Literal ID="ltSoChiNhanh" runat="server" Text="0" /></b>
            <span>Chi nhánh đang hoạt động</span>
        </div>
        <div class="stat st-cam">
            <span class="stat-ico"><i class="ph ph-hand-arrow-down" aria-hidden="true"></i></span>
            <b><asp:Literal ID="ltSoDangMuon" runat="server" Text="0" /></b>
            <span>Bản đang cho mượn</span>
        </div>
    </div>

    <%-- ================= CHU DE ================= --%>
    <section class="section" aria-labelledby="hChuDe">
        <div class="section-head">
            <div>
                <h2 id="hChuDe">Khám phá theo chủ đề</h2>
                <p>Mỗi chủ đề gom tài liệu của tất cả chi nhánh.</p>
            </div>
        </div>
        <asp:Repeater ID="rptChuDe" runat="server">
            <HeaderTemplate><div class="topic-grid"></HeaderTemplate>
            <ItemTemplate>
                <a class="topic" href='<%# HienThi.Duong("~/Pages/TraCuu.aspx") %>?chude=<%# Eval("MaChuDe") %>'>
                    <span class="topic-ico"><i class='<%# "ph " + IconChuDe(Container.ItemIndex) %>' aria-hidden="true"></i></span>
                    <span>
                        <span class="topic-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChuDe"))) %></span>
                        <span class="topic-so"><%# Eval("SoTaiLieu") %> tài liệu</span>
                    </span>
                </a>
            </ItemTemplate>
            <FooterTemplate></div></FooterTemplate>
        </asp:Repeater>
    </section>

    <%-- ================= TAI LIEU MOI NHAP ================= --%>
    <section class="section" aria-labelledby="hMoi">
        <div class="section-head">
            <div>
                <h2 id="hMoi">Tài liệu mới nhập</h2>
                <p>Có cả những đầu đang được mượn hết – bạn vẫn có thể đặt trước.</p>
            </div>
            <a class="link-more" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Xem tất cả <i class="ph ph-arrow-right" aria-hidden="true"></i></a>
        </div>

        <asp:Repeater ID="rptMoi" runat="server">
            <HeaderTemplate><div class="book-grid shelf"></HeaderTemplate>
            <ItemTemplate>
                <a class="book" href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'>
                    <%# HienThi.Bia(Eval("AnhBia"), Eval("TieuDe"), Eval("TacGia"), Eval("TenLoai"), Eval("MaTaiLieu")) %>
                    <span class="book-body">
                        <span class="book-loai"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span>
                        <span class="book-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></span>
                        <span class="book-tg"><%# HienThi.HoacGach(Eval("TacGia")) %></span>
                        <span class="book-foot">
                            <%# Convert.ToInt32(Eval("SoTrenKe")) > 0
                                ? "<span class=\"ton\">Còn " + Eval("SoTrenKe") + " bản trên kệ</span>"
                                : "<span class=\"ton het\">Hết bản trên kệ</span>" %>
                        </span>
                    </span>
                </a>
            </ItemTemplate>
            <FooterTemplate></div></FooterTemplate>
        </asp:Repeater>

        <asp:Panel ID="pnlChuaCo" runat="server" Visible="false" CssClass="trong">
            <strong>Danh mục chưa có tài liệu nào</strong>
            Hãy chạy tệp <code>03_SeedData.sql</code> để nạp dữ liệu mẫu.
        </asp:Panel>
    </section>

    <%-- ================= MUON NHIEU + MANG LUOI ================= --%>
    <div class="section home-split">
        <section class="side-card" aria-labelledby="hMuonNhieu">
            <div class="section-head">
                <h2 id="hMuonNhieu">Được mượn nhiều nhất</h2>
            </div>
            <asp:Repeater ID="gvMuonNhieu" runat="server">
                <HeaderTemplate><ol class="rank"></HeaderTemplate>
                <ItemTemplate>
                    <li>
                        <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'>
                            <%# HienThi.Bia(null, Eval("TieuDe"), Eval("TacGia"), Eval("TenLoai"), Eval("MaTaiLieu"), true) %>
                            <span>
                                <span class="rank-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></span>
                                <span class="rank-tg"><%# HienThi.HoacGach(Eval("TacGia")) %> · <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span>
                            </span>
                            <span class="rank-so"><b><%# Eval("SoLanMuon") %></b>lượt mượn</span>
                        </a>
                    </li>
                </ItemTemplate>
                <FooterTemplate></ol></FooterTemplate>
            </asp:Repeater>
        </section>

        <section aria-labelledby="hMangLuoi">
            <div class="section-head">
                <div>
                    <h2 id="hMangLuoi">Mạng lưới chi nhánh</h2>
                    <p><b><asp:Literal ID="ltSoLuanChuyen" runat="server" Text="0" /></b> bản sao đang luân chuyển giữa các chi nhánh.</p>
                </div>
                <a class="link-more" href="<%= ResolveUrl("~/Pages/DanhSachChiNhanh.aspx") %>">Tất cả chi nhánh <i class="ph ph-arrow-right" aria-hidden="true"></i></a>
            </div>
            <asp:Repeater ID="rptChiNhanh" runat="server">
                <HeaderTemplate><div class="net-list"></HeaderTemplate>
                <ItemTemplate>
                    <a class="net-item" href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'>
                        <span class="net-ico"><i class="ph ph-books" aria-hidden="true"></i></span>
                        <span>
                            <span class="net-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></span>
                            <span class="net-dc"><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></span>
                            <span class="net-so"><i class="ph ph-book-bookmark" aria-hidden="true"></i><%# Eval("SoTrenKe") %> bản trên kệ</span>
                        </span>
                    </a>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>

            <div class="one-card mt16">
                <span class="one-card-ico"><i class="ph ph-identification-card" aria-hidden="true"></i></span>
                <div>
                    <strong>Mượn ở đâu cũng được</strong>
                    <p>Mượn tài liệu ở một chi nhánh và trả ở chi nhánh khác — sách sẽ được hệ thống tự chuyển về nơi nó thuộc về.</p>
                </div>
            </div>
        </section>
    </div>
</div>

</asp:Content>
