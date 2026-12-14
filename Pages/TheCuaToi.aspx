<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="TheCuaToi.aspx.cs" Inherits="WebApp.Pages.TheCuaToi" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Thẻ độc giả của tôi</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-reader pg-the">
    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Thẻ của tôi</span>
        </nav>
        <h1>Thẻ độc giả</h1>
        <p class="lead">Thẻ thư viện điện tử của bạn – dùng để mượn và trả tài liệu ở mọi chi nhánh.</p>
    </div>

    <%-- Dieu huong "Thu vien cua toi": cung mot khoi o 5 trang ca nhan. --%>
    <nav class="my-nav" aria-label="Thư viện của tôi">
        <a class="dang" aria-current="page" href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>"><i class="ph ph-identification-card" aria-hidden="true"></i>Thẻ của tôi</a>
        <a href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>"><i class="ph ph-file-text" aria-hidden="true"></i>Phiếu mượn</a>
        <a href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>"><i class="ph ph-bookmark-simple" aria-hidden="true"></i>Đặt trước</a>
        <a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>"><i class="ph ph-user-circle" aria-hidden="true"></i>Hồ sơ cá nhân</a>
        <a href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>"><i class="ph ph-key" aria-hidden="true"></i>Đổi mật khẩu</a>
    </nav>

    <asp:Panel ID="pnlChaoMoi" runat="server" Visible="false" CssClass="tb tb-ok">
        <span>Đã tạo tài khoản và cấp thẻ độc giả. Thẻ này dùng được ở
        <strong>mọi chi nhánh</strong> của hệ thống.</span>
    </asp:Panel>

    <div class="the-layout">
        <%-- ======== The dien tu: chi hien cac truong co that trong
             TheDocGiaModel. Khong ve ma vach / QR gia. ======== --%>
        <div class="the-col">
            <section class="member-card" aria-label="Thẻ độc giả">
                <div class="mc-top">
                    <span class="mc-brand">
                        <img src="<%= ResolveUrl("~/Static/images/logo.png") %>" alt="" width="28" height="28" />
                        Thư viện phân tán
                    </span>
                    <span class="mc-loai">Thẻ độc giả</span>
                </div>

                <div class="mc-so">
                    <span class="mc-nhan">Số thẻ</span>
                    <span class="mc-ma mono"><asp:Literal ID="ltSoThe" runat="server" /></span>
                </div>

                <div class="mc-ten"><asp:Literal ID="ltHoTen" runat="server" /></div>

                <dl class="mc-grid">
                    <div class="mc-o mc-o-rong">
                        <dt>Chi nhánh cấp thẻ</dt>
                        <dd><asp:Literal ID="ltChiNhanhCap" runat="server" /></dd>
                    </div>
                    <div class="mc-o">
                        <dt>Ngày cấp</dt>
                        <dd class="mono"><asp:Literal ID="ltNgayCap" runat="server" /></dd>
                    </div>
                    <div class="mc-o">
                        <dt>Hạn sử dụng</dt>
                        <dd class="mono"><asp:Literal ID="ltNgayHetHan" runat="server" /></dd>
                    </div>
                </dl>
            </section>

            <div class="one-card mt16">
                <span class="one-card-ico"><i class="ph ph-buildings" aria-hidden="true"></i></span>
                <div>
                    <strong>Thẻ dùng ở đâu?</strong>
                    <p>Thẻ được cấp tại một chi nhánh nhưng dùng được ở mọi chi nhánh.
                    Bạn mượn tài liệu ở chi nhánh nào cũng được, và trả ở chi nhánh nào cũng được.</p>
                </div>
            </div>
        </div>

        <%-- ======== Tinh trang the ======== --%>
        <section class="the tt-card" aria-labelledby="hTinhTrang">
            <div class="the-dau">
                <h2 id="hTinhTrang">Tình trạng thẻ</h2>
                <asp:Literal ID="ltNhanHieuLuc" runat="server" />
            </div>

            <dl class="kv-doc">
                <div>
                    <dt>Trạng thái thẻ</dt>
                    <dd><asp:Literal ID="ltTrangThai" runat="server" /></dd>
                </div>
                <div>
                    <dt>Đang giữ</dt>
                    <dd><span class="kv-so"><asp:Literal ID="ltDangMuon" runat="server" /></span></dd>
                </div>
            </dl>

            <asp:Panel ID="pnlGhiChu" runat="server" Visible="false" CssClass="tb tb-canh mt16 mb0">
                <span><strong>Ghi chú của thủ thư:</strong> <asp:Literal ID="ltGhiChu" runat="server" /></span>
            </asp:Panel>

            <%-- Canh bao khi the sap het han. Hien SOM 30 ngay: neu chi bao
                 vao dung ngay het han thi nguoi doc chi biet luc bi tu choi
                 tai quay. --%>
            <asp:Panel ID="pnlSapHetHan" runat="server" Visible="false" CssClass="tb tb-canh mt16 mb0">
                <span><asp:Literal ID="ltSapHetHan" runat="server" /></span>
            </asp:Panel>

            <div class="tt-nhanh">
                <a class="tt-link" href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>"><i class="ph ph-file-text" aria-hidden="true"></i><span>Phiếu mượn của tôi</span><i class="ph ph-caret-right" aria-hidden="true"></i></a>
                <a class="tt-link" href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>"><i class="ph ph-bookmark-simple" aria-hidden="true"></i><span>Tài liệu tôi đặt trước</span><i class="ph ph-caret-right" aria-hidden="true"></i></a>
                <a class="tt-link" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>"><i class="ph ph-magnifying-glass" aria-hidden="true"></i><span>Tra cứu tài liệu</span><i class="ph ph-caret-right" aria-hidden="true"></i></a>
            </div>
        </section>
    </div>
</div>

</asp:Content>
