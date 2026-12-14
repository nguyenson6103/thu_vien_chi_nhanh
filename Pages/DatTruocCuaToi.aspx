<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="DatTruocCuaToi.aspx.cs" Inherits="WebApp.Pages.DatTruocCuaToi" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tài liệu tôi đặt trước</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-reader pg-dattruoc">
    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Đặt trước</span>
        </nav>
        <div class="page-head-row">
            <div>
                <h1>Tài liệu tôi đặt trước</h1>
                <p class="lead">Theo dõi lượt giữ chỗ của bạn và chi nhánh sẽ đến lấy sách.</p>
            </div>
            <a class="btn" href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>"><i class="ph ph-magnifying-glass" aria-hidden="true"></i>Tra cứu thêm</a>
        </div>
    </div>

    <nav class="my-nav" aria-label="Thư viện của tôi">
        <a href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>"><i class="ph ph-identification-card" aria-hidden="true"></i>Thẻ của tôi</a>
        <a href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>"><i class="ph ph-file-text" aria-hidden="true"></i>Phiếu mượn</a>
        <a class="dang" aria-current="page" href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>"><i class="ph ph-bookmark-simple" aria-hidden="true"></i>Đặt trước</a>
        <a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>"><i class="ph ph-user-circle" aria-hidden="true"></i>Hồ sơ cá nhân</a>
        <a href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>"><i class="ph ph-key" aria-hidden="true"></i>Đổi mật khẩu</a>
    </nav>

    <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
        <span><asp:Literal ID="ltOk" runat="server" /></span>
    </asp:Panel>
    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <span><asp:Literal ID="ltLoi" runat="server" /></span>
    </asp:Panel>

    <section class="the rd-section" aria-label="Danh sách đặt trước">
        <asp:Repeater ID="rptDatTruoc" runat="server" OnItemCommand="rptDatTruoc_ItemCommand">
            <HeaderTemplate>
                <div class="bang-cuon lien">
                <table class="bang bang-the">
                    <thead><tr>
                        <th>Tài liệu</th>
                        <th>Đến lấy tại</th>
                        <th>Ngày đặt</th>
                        <th>Hiệu lực đến</th>
                        <th class="giua">Hàng đợi</th>
                        <th>Trạng thái</th>
                        <th><span class="sr-only">Thao tác</span></th>
                    </tr></thead>
                    <tbody>
            </HeaderTemplate>

            <ItemTemplate>
                <tr>
                    <td data-label="Tài liệu">
                        <span class="rd-tl">
                            <%# HienThi.Bia(Eval("AnhBia"), Eval("TieuDe"), Eval("TacGia"), null, Eval("MaTaiLieu"), true) %>
                            <span>
                                <a href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %>'><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                                <span class="nho mo rd-loai"><%# HienThi.HoacGach(Eval("TacGia")) %></span>
                            </span>
                        </span>
                    </td>
                    <td data-label="Đến lấy tại" class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhLay"))) %></td>
                    <td data-label="Ngày đặt" class="nho"><span class="mono"><%# HienThi.Ngay(Eval("NgayDat")) %></span></td>
                    <td data-label="Hiệu lực đến" class="nho"><span class="mono"><%# HienThi.Ngay(Eval("NgayHetHieuLuc")) %></span></td>

                    <%-- Vi tri trong hang doi CHI co y nghia khi luot dat con
                         dang cho. Voi luot da co sach hoac da thanh phieu thi
                         con so do la rac, nen an di. --%>
                    <td data-label="Hàng đợi" class="giua nho">
                        <%# Convert.ToInt32(Eval("TrangThai")) == 1
                            ? "thứ " + Eval("ViTri") : "—" %>
                    </td>

                    <td data-label="Trạng thái">
                        <span class="rd-tt">
                            <%# HienThi.NhanTrangThaiDatTruoc(Eval("TrangThai")) %>
                            <span class="nho mo rd-goiy"><%# GoiYSanSang(Eval("TrangThai"), Eval("SoTrenKeChiNhanhLay")) %></span>
                        </span>
                    </td>

                    <td class="phai rd-tac">
                        <%-- Nut Huy chi hien khi luot dat CON HUY DUOC (dang cho
                             hoac da co sach). Voi luot da thanh phieu muon thi
                             viec can lam la den lay sach, khong phai huy. --%>
                        <asp:LinkButton ID="btnHuy" runat="server" CssClass="btn btn-do btn-nho"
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
            <strong>Bạn chưa đặt trước tài liệu nào.</strong>
            <a href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu tài liệu</a>
        </asp:Panel>

        <p class="rd-ghichu">
            <i class="ph ph-info" aria-hidden="true"></i>
            <span>Khi tài liệu có ở chi nhánh bạn chọn, trạng thái sẽ đổi thành
            <em>“Đã có sách, mời đến lấy”</em>. Nếu chi nhánh đó chưa có, thủ thư
            sẽ điều sách từ chi nhánh khác về.</span>
        </p>
    </section>
</div>

</asp:Content>
