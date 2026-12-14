<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="ChiTietPhieu.aspx.cs" Inherits="WebApp.Admin.ChiTietPhieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan khong-in">
    <a href="<%= ResolveUrl("~/Admin/Default.aspx") %>">Khu nghiệp vụ</a>
    <span>/</span>
    <a href="<%= ResolveUrl("~/Admin/QLPhieuMuon.aspx") %>">Phiếu mượn</a>
    <span>/</span> <asp:Literal ID="ltSoPhieuDuong" runat="server" />
</div>

<asp:Panel ID="pnlMoi" runat="server" Visible="false" CssClass="tb tb-ok khong-in">
    Đã lập phiếu mượn. Có thể bấm <strong>In phiếu</strong> để đọc giả ký nhận.
</asp:Panel>
<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok khong-in">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi khong-in">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Phiếu mượn <span class="ma-vach"><asp:Literal ID="ltSoPhieu" runat="server" /></span></h1>
        <asp:Literal ID="ltNhanTrangThai" runat="server" />
    </div>

    <div class="luoi luoi-2">
        <table class="bang" style="font-size:14px;">
            <tr><th style="width:130px;">Đọc giả</th>
                <td><asp:Literal ID="ltDocGia" runat="server" /></td></tr>
            <tr><th>Số thẻ</th>
                <td><span class="ma-vach"><asp:Literal ID="ltSoThe" runat="server" /></span></td></tr>
            <tr><th>Mượn tại</th>
                <td><asp:Literal ID="ltChiNhanhMuon" runat="server" /></td></tr>
        </table>

        <table class="bang" style="font-size:14px;">
            <tr><th style="width:130px;">Ngày mượn</th>
                <td><asp:Literal ID="ltNgayMuon" runat="server" /></td></tr>
            <tr><th>Hẹn trả</th>
                <td><asp:Literal ID="ltHenTra" runat="server" /></td></tr>
            <tr><th>Số quyển</th>
                <td><asp:Literal ID="ltSoQuyen" runat="server" /></td></tr>
        </table>
    </div>

    <asp:Panel ID="pnlGhiChu" runat="server" Visible="false" CssClass="tb tb-tin">
        <strong>Ghi chú:</strong> <asp:Literal ID="ltGhiChu" runat="server" />
    </asp:Panel>
</div>

<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Tài liệu trong phiếu</h2>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvChiTiet" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvChiTiet_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Mã vạch">
                    <ItemTemplate><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>
                        <div class="nho mo">
                            <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                            · thuộc <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhGoc"))) %>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Hẹn trả">
                    <ItemTemplate>
                        <%# HienThi.Ngay(Eval("NgayHenTra")) %>
                        <div><%# HienThi.NhanTre(Eval("SoNgayTre")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Gia hạn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# Eval("SoLanGiaHan") %> / <%# Eval("GiaHanToiDa") %></ItemTemplate>
                </asp:TemplateField>

                <%-- ==================================================
                     COT "TRA TAI" - cot the hien nghiep vu cua de bai.

                     No co the KHAC cot "Muon tai" o dau phieu. Dat hai
                     cot canh nhau tren cung mot to phieu la cach ngan
                     nhat de nguoi cham bai thay duoc dieu de bai yeu cau.
                     ================================================== --%>
                <asp:TemplateField HeaderText="Trả tại">
                    <ItemTemplate>
                        <%# TraTai(Eval("TenChiNhanhTra"), Eval("NgayTra")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiChiTiet(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Phí" ItemStyle-CssClass="phai"
                                   HeaderStyle-CssClass="phai">
                    <ItemTemplate>
                        <%# NhanPhi(Eval("PhiTre"), Eval("DaThuPhi")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderStyle-CssClass="khong-in"
                                   ItemStyle-CssClass="khong-in">
                    <ItemTemplate>
                        <asp:LinkButton ID="btnNhanTra" runat="server" CssClass="btn btn-nho"
                                        CommandName="NhanTra"
                                        CommandArgument='<%# Eval("MaChiTiet") %>'
                                        Visible='<%# Convert.ToInt32(Eval("TrangThai")) == 1 %>'
                                        Text="Nhận trả" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <%-- Chu ky nguoi nhan - CHI HIEN KHI IN.
         Tren man hinh thi khoi nay vo nghia; tren to phieu giay thi no la
         thu duy nhat chung minh doc gia da nhan sach. --%>
    <div class="chi-in">
        <div style="display:flex;justify-content:space-between;margin-top:36px;">
            <div style="text-align:center;">
                Thủ thư<br /><br /><br />
                <asp:Literal ID="ltNguoiLap" runat="server" />
            </div>
            <div style="text-align:center;">
                Người nhận tài liệu<br /><br /><br />
                <asp:Literal ID="ltTenKy" runat="server" />
            </div>
        </div>
    </div>

    <div class="hang-nut mt16 khong-in">
        <a class="btn btn-primary" href="#" onclick="return InTrang();">In phiếu</a>
        <asp:HyperLink ID="lnkNhanTra" runat="server" CssClass="btn"
                       Text="Sang màn hình nhận trả" />
        <asp:Button ID="btnHuyPhieu" runat="server" CssClass="btn btn-do"
                    Text="Huỷ phiếu" OnClick="btnHuyPhieu_Click"
                    CausesValidation="false" Visible="false"
                    OnClientClick="return HoiThucHien('Huỷ phiếu này? Tài liệu sẽ được trả về kệ.');" />
    </div>
</div>

</asp:Content>
