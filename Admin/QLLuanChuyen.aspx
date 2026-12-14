<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLLuanChuyen.aspx.cs" Inherits="WebApp.Admin.QLLuanChuyen" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Luân chuyển giữa các chi nhánh</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Luân chuyển giữa các chi nhánh</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <%-- ==============================================================
         MOT LENH, HAI DAU, HAI NGUOI BAM.

         "Gửi đi"  : chi nhánh ĐANG GIỮ sách bấm.
         "Nhận về" : chi nhánh ĐÍCH bấm.

         Cho mot nguoi bam ca hai thi con so "dang tren duong" tro thanh
         vo nghia, va khong ai biet cuon sach thuc su o dau. Phep chan
         nam trong LuanChuyenBLL; o day chi an/hien nut cho khoi bam vo ich.
         ============================================================== --%>
    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="ddlTrangThai_Changed">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <asp:ListItem Text="Chờ gửi" Value="1" />
                <asp:ListItem Text="Đang trên đường" Value="2" />
                <asp:ListItem Text="Đã nhận" Value="3" />
                <asp:ListItem Text="Đã huỷ" Value="4" />
            </asp:DropDownList>
        </div>

        <asp:Panel ID="pnlLocChiNhanh" runat="server" CssClass="o-nhom" Visible="false">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh liên quan</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="ddlTrangThai_Changed" />
        </asp:Panel>
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- ==================================================================
     TU TAO LENH DIEU SACH.

     Lenh tu dong chi lo mot chieu: dua sach VE NHA sau khi no duoc tra o
     chi nhanh khac. Chieu con lai - mot chi nhanh co luot dat truoc dang
     cho nhung het sach tren ke, trong khi chi nhanh khac con - thi may
     khong quyet dinh duoc nen dieu quyen nao, va phai co nguoi chon.

     Bieu mau nay chi hien voi THU THU: chi nhanh dang giu sach la ben
     phai dong goi va mang di. Quan tri vien khong thuoc chi nhanh nao
     nen khong co sach de dieu.
     ================================================================== --%>
<asp:Panel ID="pnlTao" runat="server" Visible="false" CssClass="the"
           DefaultButton="btnTao">
    <div class="the-dau">
        <h2 class="mb0">Điều một cuốn sang chi nhánh khác</h2>
        <span class="mo nho">Đang ở: <asp:Literal ID="ltChiNhanhToi" runat="server" /></span>
    </div>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblMaVach" runat="server" AssociatedControlID="txtMaVach"
                       CssClass="nhan-o">Mã vạch cuốn cần điều *</asp:Label>
            <asp:TextBox ID="txtMaVach" runat="server" CssClass="o-nhap ma-vach"
                         MaxLength="30" placeholder="Ví dụ HN01.00003" />
            <asp:RequiredFieldValidator ID="vMaVach" runat="server" CssClass="loi-o"
                                        ControlToValidate="txtMaVach" Display="Dynamic"
                                        ValidationGroup="lc"
                                        ErrorMessage="Nhập mã vạch cuốn cần điều." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblDen" runat="server" AssociatedControlID="ddlDen"
                       CssClass="nhan-o">Điều đến chi nhánh *</asp:Label>
            <asp:DropDownList ID="ddlDen" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom o-rong">
            <asp:Label ID="lblGhiChu" runat="server" AssociatedControlID="txtGhiChu"
                       CssClass="nhan-o">Lý do (không bắt buộc)</asp:Label>
            <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" MaxLength="300"
                         placeholder="Ví dụ: đáp ứng lượt đặt trước của thẻ HN02-000003" />
        </div>

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnTao" runat="server" CssClass="btn btn-primary"
                        Text="Tạo lệnh" OnClick="btnTao_Click" ValidationGroup="lc" />
        </div>
    </div>

    <p class="goi-y mb0">
        Cuốn sách phải <strong>đang trên kệ tại chi nhánh của bạn</strong> và
        chưa có lệnh nào đang mở. Tạo lệnh <em>chưa</em> làm sách rời kệ — nó
        vẫn cho mượn được cho đến khi có người bấm “Gửi đi”.
    </p>
</asp:Panel>

<div class="the">
    <div class="bang-cuon">
        <asp:GridView ID="gvLuanChuyen" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvLuanChuyen_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Bản sao">
                    <ItemTemplate>
                        <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span>
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Chặng">
                    <ItemTemplate>
                        <%# HienThi.MuiTen(Eval("TenChiNhanhTu"), Eval("TenChiNhanhDen")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiLuanChuyen(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Tạo">
                    <ItemTemplate>
                        <span class="nho"><%# HienThi.Ngay(Eval("NgayTao")) %></span>
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("NguoiTaoTen"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Số ngày" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# Eval("SoNgay") %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Ghi chú">
                    <ItemTemplate><span class="nho mo"><%# HienThi.TomTat(Eval("GhiChu"), 60) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <%-- Nut hien theo CA trang thai LAN chi nhanh cua
                                 nguoi dang dang nhap: xem ham NutGuiDuoc /
                                 NutNhanDuoc trong code-behind. --%>
                            <asp:LinkButton ID="btnGui" runat="server" CssClass="btn btn-nho"
                                            CommandName="GuiDi"
                                            CommandArgument='<%# Eval("MaLuanChuyen") %>'
                                            Visible='<%# NutGuiDuoc(Eval("TrangThai"), Eval("ChiNhanhTu")) %>'
                                            OnClientClick="return HoiThucHien('Xác nhận đã đóng gói và gửi đi?');"
                                            Text="Gửi đi" />

                            <asp:LinkButton ID="btnNhan" runat="server" CssClass="btn btn-nho btn-xanh"
                                            CommandName="NhanVe"
                                            CommandArgument='<%# Eval("MaLuanChuyen") %>'
                                            Visible='<%# NutNhanDuoc(Eval("TrangThai"), Eval("ChiNhanhDen")) %>'
                                            OnClientClick="return HoiThucHien('Xác nhận đã nhận được sách và lên kệ?');"
                                            Text="Nhận về" />

                            <asp:LinkButton ID="btnHuy" runat="server" CssClass="btn btn-nho"
                                            CommandName="Huy"
                                            CommandArgument='<%# Eval("MaLuanChuyen") %>'
                                            Visible='<%# NutHuyDuoc(Eval("TrangThai"), Eval("ChiNhanhTu")) %>'
                                            OnClientClick="return HoiThucHien('Huỷ lệnh luân chuyển này? Sách sẽ ở lại chi nhánh hiện tại.');"
                                            Text="Huỷ" />

                            <asp:HyperLink ID="lnkNhatKy" runat="server" CssClass="btn btn-nho"
                                           NavigateUrl='<%# "~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao") %>'
                                           Text="Nhật ký" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Không có lệnh luân chuyển nào khớp điều kiện lọc.
    </asp:Panel>

    <asp:Literal ID="ltPhanTrang" runat="server" />

    <p class="goi-y mt16 mb0">
        Lệnh luân chuyển được <strong>tạo tự động</strong> khi một cuốn được
        trả ở chi nhánh khác chi nhánh nó thuộc về. Chiều còn lại — điều một
        cuốn <em>đi</em> để đáp ứng lượt đặt trước ở nơi khác — thì thủ thư
        tự tạo bằng biểu mẫu ở đầu trang.
    </p>
</div>

</asp:Content>
