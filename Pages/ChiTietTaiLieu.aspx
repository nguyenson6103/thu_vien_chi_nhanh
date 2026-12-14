<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="ChiTietTaiLieu.aspx.cs" Inherits="WebApp.Pages.ChiTietTaiLieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<asp:Panel ID="pnlNoiDung" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span>
    <asp:HyperLink ID="lnkVeTraCuu" runat="server">Tra cứu</asp:HyperLink>
    <span>/</span> <asp:Literal ID="ltDuongDanTen" runat="server" />
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="hai-cot">
    <div>
        <div class="the">
            <div style="display:flex;gap:20px;flex-wrap:wrap;">
                <div style="flex:0 0 170px;">
                    <div class="tl-bia" style="border-radius:var(--bo);">
                        <asp:Literal ID="ltBia" runat="server" />
                    </div>
                </div>

                <div style="flex:1;min-width:240px;">
                    <h1><asp:Literal ID="ltTieuDe" runat="server" /></h1>

                    <table class="bang" style="font-size:14px;">
                        <tr><th style="width:130px;">Tác giả</th>
                            <td><asp:Literal ID="ltTacGia" runat="server" /></td></tr>
                        <tr><th>Nhà xuất bản</th>
                            <td><asp:Literal ID="ltNhaXuatBan" runat="server" /></td></tr>
                        <tr><th>Năm xuất bản</th>
                            <td><asp:Literal ID="ltNam" runat="server" /></td></tr>
                        <tr><th>Loại tài liệu</th>
                            <td><asp:Literal ID="ltLoai" runat="server" /></td></tr>
                        <tr><th>Chủ đề</th>
                            <td><asp:Literal ID="ltChuDe" runat="server" /></td></tr>
                        <tr><th>Mã ISBN</th>
                            <td><asp:Literal ID="ltISBN" runat="server" /></td></tr>
                        <tr><th>Quy tắc mượn</th>
                            <td><asp:Literal ID="ltQuyTac" runat="server" /></td></tr>
                    </table>
                </div>
            </div>

            <asp:Panel ID="pnlTomTat" runat="server" Visible="false" CssClass="mt16">
                <h3>Tóm tắt</h3>
                <p class="mb0"><asp:Literal ID="ltTomTat" runat="server" /></p>
            </asp:Panel>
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
        <div class="the">
            <div class="the-dau">
                <h2 class="mb0">Đang có ở chi nhánh nào</h2>
                <span class="mo nho">Số liệu suy ra từ nhật ký lưu thông</span>
            </div>

            <div class="bang-cuon">
                <asp:GridView ID="gvTonKho" runat="server" CssClass="bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderText="Chi nhánh">
                            <ItemTemplate>
                                <span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span>
                                <a href='<%# HienThi.Duong("~/Pages/ChiTietChiNhanh.aspx") %>?id=<%# Eval("MaChiNhanh") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></a>
                                <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></div>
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

            <p class="goi-y mt16 mb0">
                Bạn có thể mượn ở một chi nhánh và trả ở chi nhánh khác. Sách
                sẽ được hệ thống tự chuyển về chi nhánh mà nó thuộc về.
            </p>
        </div>
    </div>

    <aside>
        <%-- Khoi hanh dong: dat truoc. Chi hien khi da dang nhap va co the. --%>
        <div class="the">
            <h3 style="font-size:15px;">Mượn tài liệu này</h3>

            <asp:Panel ID="pnlChuaDangNhap" runat="server" Visible="false">
                <p class="nho mo">
                    Bạn cần đăng nhập bằng tài khoản có thẻ đọc giả để đặt trước
                    hoặc đăng ký mượn.
                </p>
                <asp:HyperLink ID="lnkVaoDeDat" runat="server" CssClass="btn btn-primary"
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

                <asp:Button ID="btnDatTruoc" runat="server" CssClass="btn btn-primary"
                            Text="Đặt trước tài liệu này" OnClick="btnDatTruoc_Click"
                            CausesValidation="false" data-mot-lan="1"
                            Style="width:100%;" />
            </asp:Panel>

            <asp:Panel ID="pnlKhongMuon" runat="server" Visible="false" CssClass="tb tb-tin mb0">
                <asp:Literal ID="ltLyDoKhongMuon" runat="server" />
            </asp:Panel>
        </div>

        <div class="the">
            <div class="khoi-ben">
                <h3>Các bản sao</h3>
                <asp:Repeater ID="rptBanSao" runat="server">
                    <HeaderTemplate><ul class="ds-ben"></HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span>
                            <div class="nho">
                                <%# HienThi.NhanTrangThaiBanSao(Eval("TrangThai")) %>
                                <span class="mo">tại <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhHienTai"))) %></span>
                            </div>
                            <%# ViTriKhacGoc(Eval("MaChiNhanhGoc"), Eval("MaChiNhanhHienTai"), Eval("TenChiNhanhGoc")) %>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
            </div>
        </div>
    </aside>
</div>

</asp:Panel>

</asp:Content>
