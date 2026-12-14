<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="PhieuCuaToi.aspx.cs" Inherits="WebApp.Pages.PhieuCuaToi" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Phiếu mượn của tôi</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Phiếu mượn của tôi
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- Canh bao qua han dat TREN danh sach, khong lan trong bang: mot dong
     mau do giua hai chuc dong khac rat de bi bo qua, va hau qua la doc gia
     khong muon tiep duoc ma khong hieu tai sao. --%>
<asp:Panel ID="pnlQuaHan" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltQuaHan" runat="server" />
</asp:Panel>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Tài liệu đang giữ</h1>
        <span class="mo nho"><asp:Literal ID="ltDangGiu" runat="server" /></span>
    </div>

    <asp:Repeater ID="rptDangMuon" runat="server" OnItemCommand="rptDangMuon_ItemCommand">
        <HeaderTemplate>
            <div class="bang-cuon">
            <table class="bang">
                <thead><tr>
                    <th>Tài liệu</th>
                    <th>Mã vạch</th>
                    <th>Mượn tại</th>
                    <th>Hẹn trả</th>
                    <th class="giua">Gia hạn</th>
                    <th></th>
                </tr></thead>
                <tbody>
        </HeaderTemplate>

        <ItemTemplate>
            <tr>
                <td>
                    <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                    <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></div>
                </td>
                <td><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></td>
                <td class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhGoc"))) %></td>
                <td>
                    <%# HienThi.Ngay(Eval("NgayHenTra")) %>
                    <div><%# HienThi.NhanTre(Eval("SoNgayTre")) %></div>
                </td>
                <td class="giua nho"><%# Eval("SoLanGiaHan") %> / <%# Eval("GiaHanToiDa") %></td>
                <td class="phai">
                    <asp:LinkButton ID="btnGiaHan" runat="server" CssClass="btn btn-nho"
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
        Bạn đang không giữ tài liệu nào.
        <a href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu tài liệu</a>
    </asp:Panel>

    <p class="goi-y mt16 mb0">
        Bạn có thể trả tài liệu ở <strong>bất kỳ chi nhánh nào</strong>, không
        bắt buộc phải là nơi đã mượn.
    </p>
</div>

<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Lịch sử phiếu mượn</h2>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvPhieu" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Số phiếu">
                    <ItemTemplate><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoPhieu"))) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Ngày mượn">
                    <ItemTemplate><%# HienThi.Ngay(Eval("NgayMuon")) %></ItemTemplate>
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
                        <%# HienThi.NhanTrangThaiPhieu(Eval("TrangThai")) %>
                        <%# Convert.ToBoolean(Eval("CoQuaHan"))
                            ? " <span class=\"nhan nhan-do\">Có quá hạn</span>" : "" %>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Literal ID="ltPhanTrang" runat="server" />
</div>

</asp:Content>
