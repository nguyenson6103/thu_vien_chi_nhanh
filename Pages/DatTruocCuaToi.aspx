<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="DatTruocCuaToi.aspx.cs" Inherits="WebApp.Pages.DatTruocCuaToi" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tài liệu tôi đặt trước</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Đặt trước
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Tài liệu tôi đặt trước</h1>
        <a class="btn btn-nho" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu thêm</a>
    </div>

    <asp:Repeater ID="rptDatTruoc" runat="server" OnItemCommand="rptDatTruoc_ItemCommand">
        <HeaderTemplate>
            <div class="bang-cuon">
            <table class="bang">
                <thead><tr>
                    <th>Tài liệu</th>
                    <th>Đến lấy tại</th>
                    <th>Ngày đặt</th>
                    <th>Hiệu lực đến</th>
                    <th class="giua">Hàng đợi</th>
                    <th>Trạng thái</th>
                    <th></th>
                </tr></thead>
                <tbody>
        </HeaderTemplate>

        <ItemTemplate>
            <tr>
                <td>
                    <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                    <div class="nho mo"><%# HienThi.HoacGach(Eval("TacGia")) %></div>
                </td>
                <td class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhLay"))) %></td>
                <td class="nho"><%# HienThi.Ngay(Eval("NgayDat")) %></td>
                <td class="nho"><%# HienThi.Ngay(Eval("NgayHetHieuLuc")) %></td>

                <%-- Vi tri trong hang doi CHI co y nghia khi luot dat con
                     dang cho. Voi luot da co sach hoac da thanh phieu thi
                     con so do la rac, nen an di. --%>
                <td class="giua nho">
                    <%# Convert.ToInt32(Eval("TrangThai")) == 1
                        ? "thứ " + Eval("ViTri") : "—" %>
                </td>

                <td>
                    <%# HienThi.NhanTrangThaiDatTruoc(Eval("TrangThai")) %>
                    <div class="nho mo"><%# GoiYSanSang(Eval("TrangThai"), Eval("SoTrenKeChiNhanhLay")) %></div>
                </td>

                <td class="phai">
                    <%-- Nut Huy chi hien khi luot dat CON HUY DUOC (dang cho
                         hoac da co sach). Voi luot da thanh phieu muon thi
                         viec can lam la den lay sach, khong phai huy. --%>
                    <asp:LinkButton ID="btnHuy" runat="server" CssClass="btn btn-nho"
                                    CommandName="Huy"
                                    CommandArgument='<%# Eval("MaDatTruoc") %>'
                                    Visible='<%# Convert.ToInt32(Eval("TrangThai")) == 1
                                                 || Convert.ToInt32(Eval("TrangThai")) == 2 %>'
                                    OnClientClick="return HoiThucHien('Huỷ lượt đặt trước này?');"
                                    Text="Huỷ" />
                </td>
            </tr>
        </ItemTemplate>

        <FooterTemplate></tbody></table></div></FooterTemplate>
    </asp:Repeater>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Bạn chưa đặt trước tài liệu nào.
        <a href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu tài liệu</a>
    </asp:Panel>

    <p class="goi-y mt16 mb0">
        Khi tài liệu có ở chi nhánh bạn chọn, trạng thái sẽ đổi thành
        <em>“Đã có sách, mời đến lấy”</em>. Nếu chi nhánh đó chưa có, thủ thư
        sẽ điều sách từ chi nhánh khác về.
    </p>
</div>

</asp:Content>
