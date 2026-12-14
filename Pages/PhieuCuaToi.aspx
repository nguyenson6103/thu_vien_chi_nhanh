<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="PhieuCuaToi.aspx.cs" Inherits="WebApp.Pages.PhieuCuaToi" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Phiếu mượn của tôi</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-reader pg-phieu">
    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Phiếu mượn của tôi</span>
        </nav>
        <h1>Phiếu mượn của tôi</h1>
        <p class="lead">Tài liệu bạn đang giữ, hạn trả và toàn bộ lịch sử mượn ở các chi nhánh.</p>
    </div>

    <nav class="my-nav" aria-label="Thư viện của tôi">
        <a href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>"><i class="ph ph-identification-card" aria-hidden="true"></i>Thẻ của tôi</a>
        <a class="dang" aria-current="page" href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>"><i class="ph ph-file-text" aria-hidden="true"></i>Phiếu mượn</a>
        <a href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>"><i class="ph ph-bookmark-simple" aria-hidden="true"></i>Đặt trước</a>
        <a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>"><i class="ph ph-user-circle" aria-hidden="true"></i>Hồ sơ cá nhân</a>
        <a href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>"><i class="ph ph-key" aria-hidden="true"></i>Đổi mật khẩu</a>
    </nav>

    <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
        <span><asp:Literal ID="ltOk" runat="server" /></span>
    </asp:Panel>
    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <span><asp:Literal ID="ltLoi" runat="server" /></span>
    </asp:Panel>

    <%-- Canh bao qua han dat TREN danh sach, khong lan trong bang: mot dong
         mau do giua hai chuc dong khac rat de bi bo qua, va hau qua la doc gia
         khong muon tiep duoc ma khong hieu tai sao. --%>
    <asp:Panel ID="pnlQuaHan" runat="server" Visible="false" CssClass="tb tb-loi">
        <span><asp:Literal ID="ltQuaHan" runat="server" /></span>
    </asp:Panel>

    <%-- ================= Tai lieu dang giu ================= --%>
    <section class="the rd-section" aria-labelledby="hDangGiu">
        <div class="the-dau">
            <h2 id="hDangGiu">Tài liệu đang giữ</h2>
            <span class="rd-dem"><i class="ph ph-books" aria-hidden="true"></i><asp:Literal ID="ltDangGiu" runat="server" /></span>
        </div>

        <%-- Tren dien thoai, moi dong bang thanh mot the xep doc (xem
             reader.css, .bang-the) - nhan cot lay tu data-label. --%>
        <asp:Repeater ID="rptDangMuon" runat="server" OnItemCommand="rptDangMuon_ItemCommand">
            <HeaderTemplate>
                <div class="bang-cuon lien">
                <table class="bang bang-the">
                    <thead><tr>
                        <th>Tài liệu</th>
                        <th>Mã vạch</th>
                        <th>Mượn tại</th>
                        <th>Hẹn trả</th>
                        <th class="giua">Gia hạn</th>
                        <th><span class="sr-only">Thao tác</span></th>
                    </tr></thead>
                    <tbody>
            </HeaderTemplate>

            <ItemTemplate>
                <tr class='<%# Convert.ToInt32(Eval("SoNgayTre")) > 0 ? "qua-han" : "" %>'>
                    <td data-label="Tài liệu">
                        <span class="rd-tl">
                            <%# HienThi.Bia(null, Eval("TieuDe"), Eval("TacGia"), Eval("TenLoai"), Eval("MaTaiLieu"), true) %>
                            <span>
                                <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                                <span class="nho mo rd-loai"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span>
                            </span>
                        </span>
                    </td>
                    <td data-label="Mã vạch"><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></td>
                    <td data-label="Mượn tại" class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhGoc"))) %></td>
                    <td data-label="Hẹn trả">
                        <span class="rd-han">
                            <span class="mono"><%# HienThi.Ngay(Eval("NgayHenTra")) %></span>
                            <%# HienThi.NhanTre(Eval("SoNgayTre")) %>
                        </span>
                    </td>
                    <td data-label="Gia hạn" class="giua nho"><span class="mono"><%# Eval("SoLanGiaHan") %> / <%# Eval("GiaHanToiDa") %></span></td>
                    <td class="phai rd-tac">
                        <asp:LinkButton ID="btnGiaHan" runat="server" CssClass="btn btn-soft btn-nho"
                                        CommandName="GiaHan"
                                        CommandArgument='<%# Eval("MaChiTiet") %>'
                                        OnClientClick="return HoiThucHien('Gia hạn tài liệu này?');"
                                        Text="Gia hạn" />
                    </td>
                </tr>
            </ItemTemplate>

            <FooterTemplate></tbody></table></div></FooterTemplate>
        </asp:Repeater>

        <asp:Panel ID="pnlKhongGiu" runat="server" Visible="false" CssClass="trong">
            <strong>Bạn đang không giữ tài liệu nào.</strong>
            <a href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu tài liệu</a>
        </asp:Panel>

        <p class="rd-ghichu">
            <i class="ph ph-arrows-left-right" aria-hidden="true"></i>
            <span>Bạn có thể trả tài liệu ở <strong>bất kỳ chi nhánh nào</strong>, không
            bắt buộc phải là nơi đã mượn.</span>
        </p>
    </section>

    <%-- ================= Lich su phieu muon ================= --%>
    <section class="the rd-section" aria-labelledby="hLichSu">
        <div class="the-dau">
            <h2 id="hLichSu">Lịch sử phiếu mượn</h2>
            <span class="rd-dem"><i class="ph ph-file-text" aria-hidden="true"></i><asp:Literal ID="ltTongSo" runat="server" /></span>
        </div>

        <div class="bang-cuon lien">
            <asp:GridView ID="gvPhieu" runat="server" CssClass="bang bang-ls"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true">
                <Columns>
                    <asp:TemplateField HeaderText="Số phiếu">
                        <ItemTemplate><span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("SoPhieu"))) %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Ngày mượn">
                        <ItemTemplate><span class="mono nho"><%# HienThi.Ngay(Eval("NgayMuon")) %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Mượn tại">
                        <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhMuon"))) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Số quyển" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><%# Eval("SoQuyen") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Chưa trả" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><%# Eval("SoChuaTra") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate>
                            <span class="rd-nhan">
                                <%# HienThi.NhanTrangThaiPhieu(Eval("TrangThai")) %>
                                <%# Convert.ToBoolean(Eval("CoQuaHan"))
                                    ? " <span class=\"nhan nhan-do\">Có quá hạn</span>" : "" %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
    </section>
</div>

</asp:Content>
