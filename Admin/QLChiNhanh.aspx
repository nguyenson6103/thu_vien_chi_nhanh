<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLChiNhanh.aspx.cs" Inherits="WebApp.Admin.QLChiNhanh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Chi nhánh</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Chi nhánh</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="hang-nut">
        <asp:Button ID="btnThem" runat="server" CssClass="btn btn-primary"
                    Text="Thêm chi nhánh" OnClick="btnThem_Click"
                    CausesValidation="false" />
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="the" DefaultButton="btnLuu">
    <div class="the-dau">
        <h2 class="mb0"><asp:Literal ID="ltTieuDeForm" runat="server" /></h2>
    </div>

    <asp:HiddenField ID="hdnMa" runat="server" Value="0" />

    <div class="luoi luoi-2">
        <div class="o-nhom">
            <asp:Label ID="lblMaSo" runat="server" AssociatedControlID="txtMaSo"
                       CssClass="nhan-o">Mã số *</asp:Label>
            <asp:TextBox ID="txtMaSo" runat="server" CssClass="o-nhap ma-vach"
                         MaxLength="10" placeholder="Ví dụ HN03" />
            <asp:RequiredFieldValidator ID="vMaSo" runat="server" CssClass="loi-o"
                                        ControlToValidate="txtMaSo" Display="Dynamic"
                                        ValidationGroup="cn"
                                        ErrorMessage="Nhập mã số chi nhánh." />
            <%-- MA SO KHONG SUA DUOC SAU KHI TAO, va o nhap se bi khoa khi
                 sua. Ly do nam trong ChiNhanhBLL.Luu: ma so la tien to cua
                 ma vach da in tren tung cuon sach. --%>
            <span class="nho mo">Chữ in hoa và số. <strong>Không đổi được</strong>
                sau khi tạo, vì mã số là tiền tố của mã vạch đã in trên sách.</span>
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTen" runat="server" AssociatedControlID="txtTen"
                       CssClass="nhan-o">Tên chi nhánh *</asp:Label>
            <asp:TextBox ID="txtTen" runat="server" CssClass="o-nhap" MaxLength="150" />
            <asp:RequiredFieldValidator ID="vTen" runat="server" CssClass="loi-o"
                                        ControlToValidate="txtTen" Display="Dynamic"
                                        ValidationGroup="cn"
                                        ErrorMessage="Nhập tên chi nhánh." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblDienThoai" runat="server" AssociatedControlID="txtDienThoai"
                       CssClass="nhan-o">Điện thoại</asp:Label>
            <asp:TextBox ID="txtDienThoai" runat="server" CssClass="o-nhap" MaxLength="20" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblGio" runat="server" AssociatedControlID="txtGio"
                       CssClass="nhan-o">Giờ mở cửa</asp:Label>
            <asp:TextBox ID="txtGio" runat="server" CssClass="o-nhap" MaxLength="100"
                         placeholder="Ví dụ 8:00 – 20:00, thứ Hai đến thứ Bảy" />
        </div>
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblDiaChi" runat="server" AssociatedControlID="txtDiaChi"
                   CssClass="nhan-o">Địa chỉ *</asp:Label>
        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="o-nhap" MaxLength="300" />
        <asp:RequiredFieldValidator ID="vDiaChi" runat="server" CssClass="loi-o"
                                    ControlToValidate="txtDiaChi" Display="Dynamic"
                                    ValidationGroup="cn"
                                    ErrorMessage="Nhập địa chỉ chi nhánh." />
    </div>

    <div class="o-nhom">
        <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true"
                      Text="Đang hoạt động" />
        <span class="nho mo">Bỏ dấu này thì chi nhánh không nhận mượn – trả
            nữa, nhưng mọi phiếu và bản sao cũ vẫn nguyên.</span>
    </div>

    <div class="hang-nut">
        <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary" Text="Lưu"
                    OnClick="btnLuu_Click" ValidationGroup="cn" />
        <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                    OnClick="btnBoQua_Click" CausesValidation="false" />
    </div>
</asp:Panel>

<div class="the">
    <div class="bang-cuon">
        <asp:GridView ID="gvChiNhanh" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvChiNhanh_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Mã số">
                    <ItemTemplate><span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Chi nhánh">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkXem" runat="server"
                                       NavigateUrl='<%# "~/Pages/ChiTietChiNhanh.aspx?id=" + Eval("MaChiNhanh") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %>' />
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Liên hệ">
                    <ItemTemplate>
                        <%# HienThi.HoacGach(Eval("DienThoai")) %>
                        <div class="nho mo"><%# HienThi.HoacGach(Eval("GioMoCua")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trên kệ" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoTrenKe")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đang mượn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoDangMuon")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thủ thư" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoThuThu")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thẻ đã cấp" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoTheCap")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Hoạt động">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <asp:LinkButton ID="btnSua" runat="server" CssClass="btn btn-nho"
                                            CommandName="Sua"
                                            CommandArgument='<%# Eval("MaChiNhanh") %>'
                                            Text="Sửa" />

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="btn btn-nho btn-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaChiNhanh") %>'
                                            OnClientClick="return HoiXoa('chi nhánh này');"
                                            Text="Xoá" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <p class="goi-y mt16 mb0">
        Xoá một chi nhánh chỉ được khi nó <strong>chưa có bản sao, chưa có
        phiếu mượn, chưa cấp thẻ và chưa có tài khoản thủ thư nào</strong>.
        Chi nhánh đang chạy thì bỏ dấu “Đang hoạt động” — số liệu cũ vẫn tra
        cứu được, chỉ không nhận giao dịch mới.
    </p>
</div>

</asp:Content>
