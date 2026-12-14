<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="ChiTietTaiLieu.aspx.cs" Inherits="WebApp.Pages.ChiTietTaiLieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<asp:Panel ID="pnlNoiDung" runat="server" CssClass="tv-container pg-tltiet">

<nav class="crumb" aria-label="Đường dẫn">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <i class="ph ph-caret-right" aria-hidden="true"></i>
    <asp:HyperLink ID="lnkVeTraCuu" runat="server">Tra cứu</asp:HyperLink>
    <i class="ph ph-caret-right" aria-hidden="true"></i>
    <span><asp:Literal ID="ltDuongDanTen" runat="server" /></span>
</nav>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <span><asp:Literal ID="ltOk" runat="server" /></span>
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <span><asp:Literal ID="ltLoi" runat="server" /></span>
</asp:Panel>

<%-- ==================================================================
     PHAN DAU: thong tin DAU TAI LIEU (mot dong bien muc dung chung cho
     moi chi nhanh). Ban sao vat ly nam o hai khoi ben duoi.
     ================================================================== --%>
<div class="tlc-dau">
    <div class="tlc-bia">
        <asp:Literal ID="ltBia" runat="server" />
    </div>

    <div class="tlc-tt">
        <p class="eyebrow"><i class="ph ph-book-open" aria-hidden="true"></i>Đầu tài liệu</p>
        <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>

        <dl class="tlc-kv">
            <div><dt>Tác giả</dt><dd><asp:Literal ID="ltTacGia" runat="server" /></dd></div>
            <div><dt>Nhà xuất bản</dt><dd><asp:Literal ID="ltNhaXuatBan" runat="server" /></dd></div>
            <div><dt>Năm xuất bản</dt><dd><asp:Literal ID="ltNam" runat="server" /></dd></div>
            <div><dt>Loại tài liệu</dt><dd><asp:Literal ID="ltLoai" runat="server" /></dd></div>
            <div><dt>Chủ đề</dt><dd><asp:Literal ID="ltChuDe" runat="server" /></dd></div>
            <div><dt>Mã ISBN</dt><dd class="mono"><asp:Literal ID="ltISBN" runat="server" /></dd></div>
            <div class="tlc-kv-rong"><dt>Quy tắc mượn</dt><dd><asp:Literal ID="ltQuyTac" runat="server" /></dd></div>
        </dl>

        <%-- Bon con so cong tu bang ton kho + danh sach ban sao ben duoi
             (xem code-behind) - khong phai mot nguon so lieu thu hai. --%>
        <div class="tlc-so">
            <div class="tlc-o">
                <b><asp:Literal ID="ltSoBanSao" runat="server" Text="0" /></b>
                <span>Bản sao trong hệ thống</span>
            </div>
            <div class="tlc-o o-xanh">
                <b><asp:Literal ID="ltSoTrenKe" runat="server" Text="0" /></b>
                <span>Đang trên kệ</span>
            </div>
            <div class="tlc-o o-lam">
                <b><asp:Literal ID="ltSoDangMuon" runat="server" Text="0" /></b>
                <span>Đang cho mượn</span>
            </div>
            <div class="tlc-o o-cam">
                <b><asp:Literal ID="ltSoLuanChuyen" runat="server" Text="0" /></b>
                <span>Đang luân chuyển</span>
            </div>
        </div>

        <asp:Panel ID="pnlTomTat" runat="server" Visible="false" CssClass="tlc-tomtat">
            <h2>Tóm tắt</h2>
            <p class="mb0"><asp:Literal ID="ltTomTat" runat="server" /></p>
        </asp:Panel>
    </div>

    <%-- Khoi hanh dong: dat truoc. Chi hien khi da dang nhap va co the. --%>
    <aside class="tlc-ben">
        <div class="side-card tlc-muon">
            <h2><i class="ph ph-hand-arrow-down" aria-hidden="true"></i>Mượn tài liệu này</h2>

            <asp:Panel ID="pnlChuaDangNhap" runat="server" Visible="false" CssClass="tlc-chuavao">
                <p class="nho mo">
                    Bạn cần đăng nhập bằng tài khoản có thẻ độc giả để đặt trước
                    hoặc đăng ký mượn.
                </p>
                <asp:HyperLink ID="lnkVaoDeDat" runat="server" CssClass="btn btn-primary btn-block"
                               Text="Đăng nhập" />
            </asp:Panel>

            <asp:Panel ID="pnlDatTruoc" runat="server" Visible="false">
                <div class="o-nhom">
                    <asp:Label ID="lblChiNhanhLay" runat="server"
                               AssociatedControlID="ddlChiNhanhLay"
                               CssClass="nhan-o">Đến lấy tại chi nhánh</asp:Label>
                    <asp:DropDownList ID="ddlChiNhanhLay" runat="server" CssClass="o-chon" />
                    <span class="goi-y">
                        Chọn chi nhánh gần bạn. Nếu chi nhánh đó chưa có sách,
                        thủ thư sẽ điều sách từ nơi khác về.
                    </span>
                </div>

                <asp:Button ID="btnDatTruoc" runat="server" CssClass="btn btn-primary btn-block"
                            Text="Đặt trước tài liệu này" OnClick="btnDatTruoc_Click"
                            CausesValidation="false" data-mot-lan="1" />
            </asp:Panel>

            <asp:Panel ID="pnlKhongMuon" runat="server" Visible="false" CssClass="tb tb-tin mb0">
                <span><asp:Literal ID="ltLyDoKhongMuon" runat="server" /></span>
            </asp:Panel>
        </div>

        <div class="one-card">
            <span class="one-card-ico"><i class="ph ph-identification-card" aria-hidden="true"></i></span>
            <div>
                <strong>Một thẻ, mọi chi nhánh</strong>
                <p>Bạn có thể mượn ở một chi nhánh và trả ở chi nhánh khác. Sách
                sẽ được hệ thống tự chuyển về chi nhánh mà nó thuộc về.</p>
            </div>
        </div>
    </aside>
</div>

<%-- ==============================================================
     BANG TON KHO THEO CHI NHANH - TRUNG TAM CUA TRANG NAY.

     Day la cau tra loi cho cau hoi that cua nguoi doc: "cuon nay
     dang co o dau". Trong mot he thong mot chi nhanh thi bang nay
     khong ton tai; trong mot he thong phan tan thi no la thu quan
     trong nhat tren trang.

     Ba con so cua tung chi nhanh deu SUY RA tu so su kien qua
     fn_ViTriBanSao, khong lay tu cot luu san nao - nen chung khong
     the lech voi nhat ky di chuyen cua tung ban sao.
     ============================================================== --%>
<section class="section tlc-khoi" aria-labelledby="hTonKho">
    <div class="section-head">
        <div>
            <h2 id="hTonKho">Đang có ở chi nhánh nào</h2>
            <p>Số liệu suy ra từ nhật ký lưu thông</p>
        </div>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvTonKho" runat="server" CssClass="bang tlc-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Chi nhánh">
                    <ItemTemplate>
                        <div class="tlc-cn">
                            <span class="ma-cn"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span>
                            <span>
                                <a href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></a>
                                <span class="nho mo tlc-dc"><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></span>
                            </span>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trên kệ" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate>
                        <%# Convert.ToInt32(Eval("SoTrenKe")) > 0
                            ? "<span class=\"nhan nhan-xanh\">" + Eval("SoTrenKe") + "</span>"
                            : "<span class=\"mo\">0</span>" %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đang cho mượn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><span class="mo"><%# Eval("SoDangMuon") %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đang luân chuyển" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate>
                        <%# Convert.ToInt32(Eval("SoDangLuanChuyen")) > 0
                            ? "<span class=\"nhan nhan-cam\">" + Eval("SoDangLuanChuyen") + "</span>"
                            : "<span class=\"mo\">0</span>" %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Giờ mở cửa">
                    <ItemTemplate><span class="nho mo"><%# HienThi.HoacGach(Eval("GioMoCua")) %></span></ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</section>

<%-- BAN SAO VAT LY: tung cuon cu the, co ma vach rieng. --%>
<section class="section tlc-khoi" aria-labelledby="hBanSao">
    <div class="section-head">
        <div>
            <h2 id="hBanSao">Các bản sao</h2>
            <p>Mỗi bản sao là một cuốn sách thật, có mã vạch riêng và đang nằm ở một chi nhánh cụ thể.</p>
        </div>
    </div>

    <asp:Repeater ID="rptBanSao" runat="server">
        <HeaderTemplate><ul class="tlc-bansao"></HeaderTemplate>
        <ItemTemplate>
            <li>
                <span class="tlc-bs-dau">
                    <i class="ph ph-barcode" aria-hidden="true"></i>
                    <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span>
                </span>
                <span class="tlc-bs-tt">
                    <%# HienThi.NhanTrangThaiBanSao(Eval("TrangThai")) %>
                    <span class="nho mo">tại <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhHienTai"))) %></span>
                </span>
                <%# ViTriKhacGoc(Eval("MaChiNhanhGoc"), Eval("MaChiNhanhHienTai"), Eval("TenChiNhanhGoc")) %>
            </li>
        </ItemTemplate>
        <FooterTemplate></ul></FooterTemplate>
    </asp:Repeater>

    <asp:Panel ID="pnlChuaCoBanSao" runat="server" Visible="false" CssClass="trong">
        <strong>Chưa có bản sao nào</strong>
        Tài liệu này đã có trong danh mục nhưng thư viện chưa nhập bản sao nào.
    </asp:Panel>
</section>

</asp:Panel>

</asp:Content>
