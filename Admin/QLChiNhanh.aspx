<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLChiNhanh.aspx.cs" Inherits="WebApp.Admin.QLChiNhanh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Chi nhánh</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="pg-chinhanh">

<div class="adm-head">
    <div>
        <h1>Chi nhánh</h1>
        <p>Mạng lưới chi nhánh dùng chung một thẻ độc giả. Số liệu dưới đây lấy
           trực tiếp từ kho bản sao, phiếu mượn và tài khoản của từng nơi.</p>
    </div>
    <div class="hang-nut">
        <span class="nho mo"><asp:Literal ID="ltTongSo" runat="server" /></span>
        <asp:Button ID="btnThem" runat="server" CssClass="btn btn-primary"
                    Text="Thêm chi nhánh" OnClick="btnThem_Click"
                    CausesValidation="false" />
    </div>
</div>

<%-- The tong quan: cung danh sach ChiNhanhBLL.GetTongQuan() voi bang
     duoi, buoc them vao rptTongQuan trong code-behind. --%>
<asp:Repeater ID="rptTongQuan" runat="server">
    <HeaderTemplate><div class="cn-cards"></HeaderTemplate>
    <ItemTemplate>
        <article class="cn-card">
            <div class="cn-card-head">
                <span class="ma-cn"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span>
                <span class="cn-hd"><span class="nho mo">Hoạt động</span> <%# HienThi.NhanBat(Eval("KichHoat")) %></span>
            </div>
            <h2 class="cn-card-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></h2>
            <p class="cn-card-dc nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("DiaChi"))) %></p>
            <dl class="cn-so">
                <div><dt>Trên kệ</dt><dd><%# HienThi.So(Eval("SoTrenKe")) %></dd></div>
                <div><dt>Đang mượn</dt><dd><%# HienThi.So(Eval("SoDangMuon")) %></dd></div>
                <div><dt>Thủ thư</dt><dd><%# HienThi.So(Eval("SoThuThu")) %></dd></div>
                <div><dt>Thẻ đã cấp</dt><dd><%# HienThi.So(Eval("SoTheCap")) %></dd></div>
            </dl>
        </article>
    </ItemTemplate>
    <FooterTemplate></div></FooterTemplate>
</asp:Repeater>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="panel cn-form" DefaultButton="btnLuu">
    <div class="panel-head">
        <h2><asp:Literal ID="ltTieuDeForm" runat="server" /></h2>
    </div>

    <asp:HiddenField ID="hdnMa" runat="server" Value="0" />

    <div class="panel-body">
    <div class="form-grid">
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
            <span class="goi-y">Chữ in hoa và số. <strong>Không đổi được</strong>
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

    <div class="o-nhom o-rong">
        <asp:Label ID="lblDiaChi" runat="server" AssociatedControlID="txtDiaChi"
                   CssClass="nhan-o">Địa chỉ *</asp:Label>
        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="o-nhap" MaxLength="300" />
        <asp:RequiredFieldValidator ID="vDiaChi" runat="server" CssClass="loi-o"
                                    ControlToValidate="txtDiaChi" Display="Dynamic"
                                    ValidationGroup="cn"
                                    ErrorMessage="Nhập địa chỉ chi nhánh." />
    </div>

    <div class="o-nhom o-rong mb0">
        <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true" CssClass="o-tich"
                      Text="Đang hoạt động" />
        <span class="goi-y">Bỏ dấu này thì chi nhánh không nhận mượn – trả
            nữa, nhưng mọi phiếu và bản sao cũ vẫn nguyên.</span>
    </div>
    </div>
    </div>

    <div class="panel-foot">
        <span>Trường có dấu * là bắt buộc.</span>
        <div class="hang-nut">
            <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoQua_Click" CausesValidation="false" />
            <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary" Text="Lưu"
                        OnClick="btnLuu_Click" ValidationGroup="cn" />
        </div>
    </div>
</asp:Panel>

<div class="panel">
    <div class="panel-head">
        <h2>Danh sách chi nhánh</h2>
    </div>
    <div class="bang-cuon">
        <asp:GridView ID="gvChiNhanh" runat="server" CssClass="bang cn-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvChiNhanh_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Mã số">
                    <ItemTemplate><span class="ma-cn"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span></ItemTemplate>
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
                        <span class="nowrap"><%# HienThi.HoacGach(Eval("DienThoai")) %></span>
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

                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <HeaderTemplate><span class="sr-only">Thao tác</span></HeaderTemplate>
                    <ItemTemplate>
                        <div class="acts">
                            <asp:LinkButton ID="btnSua" runat="server" CssClass="act"
                                            CommandName="Sua"
                                            CommandArgument='<%# Eval("MaChiNhanh") %>'><i class="ph ph-pencil-simple" aria-hidden="true"></i><span>Sửa</span></asp:LinkButton>

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="act act-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaChiNhanh") %>'
                                            OnClientClick="return HoiXoa('chi nhánh này');"><i class="ph ph-trash" aria-hidden="true"></i><span>Xoá</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</div>

<p class="ghi-chu">
    <span>Xoá một chi nhánh chỉ được khi nó <strong>chưa có bản sao, chưa có
        phiếu mượn, chưa cấp thẻ và chưa có tài khoản thủ thư nào</strong>.
        Chi nhánh đang chạy thì bỏ dấu “Đang hoạt động” — số liệu cũ vẫn tra
        cứu được, chỉ không nhận giao dịch mới.</span>
</p>

</div>

</asp:Content>
