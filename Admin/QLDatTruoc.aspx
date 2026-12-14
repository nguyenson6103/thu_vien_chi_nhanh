<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLDatTruoc.aspx.cs" Inherits="WebApp.Admin.QLDatTruoc" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đặt trước</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Lượt đặt trước</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh nhận sách</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="Loc_Changed" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="Loc_Changed">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <%-- Thu tu gia tri PHAI khop HienThi.NhanTrangThaiDatTruoc:
                     1 dang cho, 2 da co sach, 3 da thanh phieu, 4 het hieu
                     luc, 5 da huy. Dao 4 va 5 thi o loc va nhan hien tren
                     bang se noi hai chuyen khac nhau ma khong bao loi. --%>
                <asp:ListItem Text="Đang chờ" Value="1" />
                <asp:ListItem Text="Đã có sách" Value="2" />
                <asp:ListItem Text="Đã thành phiếu mượn" Value="3" />
                <asp:ListItem Text="Hết hiệu lực" Value="4" />
                <asp:ListItem Text="Đã huỷ" Value="5" />
            </asp:DropDownList>
        </div>

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnQuet" runat="server" CssClass="btn btn-primary"
                        Text="Quét sách sẵn sàng" OnClick="btnQuet_Click"
                        CausesValidation="false"
                        OnClientClick="return HoiThucHien('Quét lại các lượt đặt trước và đánh dấu lượt nào đã có sách trên kệ?');" />
        </div>
    </div>

    <%-- ==============================================================
         NUT "QUET SACH SAN SANG" LAM GI:

         Mot luot dat truoc chuyen tu "dang cho" sang "da co sach" khi chi
         nhanh nhan co it nhat mot ban sao tren ke. Su kien lam dieu do xay
         ra la mot cuon sach VE KE - nhan tra hoac nhan luan chuyen - chu
         khong phai mot hanh dong tren man hinh nay.

         sp_DatTruoc_CapNhatSanSang quet lai va danh dau theo THU TU DAT
         (ai dat truoc duoc truoc). Nut nay de thu thu chay tay khi can;
         he thong khong co bo lap lich, va do la mot han che that cua bai
         nay chu khong phai mot thiet ke.
         ============================================================== --%>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="the">
    <div class="bang-cuon">
        <asp:GridView ID="gvDatTruoc" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvDatTruoc_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Thứ tự" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><span class="dam"><%# Eval("ViTri") %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkTaiLieu" runat="server"
                                       NavigateUrl='<%# "~/Pages/ChiTietTaiLieu.aspx?id=" + Eval("MaTaiLieu") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>' />
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TacGia"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đọc giả">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %>
                        <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Nhận tại">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhLay"))) %>
                        <div class="nho mo">trên kệ: <%# Eval("SoTrenKeChiNhanhLay") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đặt ngày">
                    <ItemTemplate>
                        <%# HienThi.Ngay(Eval("NgayDat")) %>
                        <div class="nho mo">hạn <%# HienThi.Ngay(Eval("NgayHetHieuLuc")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <%# HienThi.NhanTrangThaiDatTruoc(Eval("TrangThai")) %>
                        <%# NhanThieuSach(Eval("TrangThai"), Eval("SoTrenKeChiNhanhLay")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <%-- "Lap phieu" mo san man hinh lap phieu kem so
                                 the, de thu thu khong phai go lai. --%>
                            <asp:HyperLink ID="lnkLap" runat="server" CssClass="btn btn-nho btn-xanh"
                                           NavigateUrl='<%# DuongLapPhieu(Eval("SoThe")) %>'
                                           Visible='<%# Convert.ToInt32(Eval("TrangThai")) == 2 %>'
                                           Text="Lập phiếu" />

                            <asp:LinkButton ID="btnHuy" runat="server" CssClass="btn btn-nho"
                                            CommandName="Huy"
                                            CommandArgument='<%# Eval("MaDatTruoc") %>'
                                            Visible='<%# HuyDuoc(Eval("TrangThai")) %>'
                                            OnClientClick="return HoiThucHien('Huỷ lượt đặt trước này?');"
                                            Text="Huỷ" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Không có lượt đặt trước nào khớp điều kiện lọc.
    </asp:Panel>

    <asp:Literal ID="ltPhanTrang" runat="server" />
</div>

</asp:Content>
