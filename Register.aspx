<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WebApp.Register" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đăng ký thẻ đọc giả</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the" style="max-width:620px;margin:24px auto;">
    <div class="the-dau">
        <h1 class="mb0">Đăng ký thẻ đọc giả</h1>
    </div>

    <p class="mo">
        Đăng ký xong bạn được cấp ngay một <strong>thẻ đọc giả</strong> dùng
        được ở <strong>mọi chi nhánh</strong> của hệ thống — mượn ở chi nhánh
        này, trả ở chi nhánh khác đều được.
    </p>

    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <asp:Literal ID="ltLoi" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="vsDangKy" runat="server" ValidationGroup="vgDangKy"
                           CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblTen" runat="server" AssociatedControlID="txtTen"
                       CssClass="nhan-o">Tên đăng nhập</asp:Label>
            <asp:TextBox ID="txtTen" runat="server" CssClass="o-nhap" MaxLength="50"
                         autocomplete="username" />
            <asp:RequiredFieldValidator ID="rfvTen" runat="server" ControlToValidate="txtTen"
                                        ValidationGroup="vgDangKy" Display="Dynamic"
                                        CssClass="loi-o" ErrorMessage="Vui lòng nhập tên đăng nhập." />
            <asp:RegularExpressionValidator ID="revTen" runat="server" ControlToValidate="txtTen"
                                            ValidationGroup="vgDangKy" Display="Dynamic"
                                            CssClass="loi-o"
                                            ValidationExpression="^[a-zA-Z0-9_]{3,50}$"
                                            ErrorMessage="Tên đăng nhập chỉ gồm chữ, số và dấu gạch dưới, từ 3 đến 50 ký tự." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblHoTen" runat="server" AssociatedControlID="txtHoTen"
                       CssClass="nhan-o">Họ và tên</asp:Label>
            <asp:TextBox ID="txtHoTen" runat="server" CssClass="o-nhap" MaxLength="100" />
            <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                                        ValidationGroup="vgDangKy" Display="Dynamic"
                                        CssClass="loi-o" ErrorMessage="Vui lòng nhập họ tên." />
        </div>
    </div>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblMatKhau" runat="server" AssociatedControlID="txtMatKhau"
                       CssClass="nhan-o">Mật khẩu</asp:Label>
            <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap" TextMode="Password"
                         MaxLength="100" autocomplete="new-password" />
            <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau"
                                        ValidationGroup="vgDangKy" Display="Dynamic"
                                        CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu." />
            <span class="goi-y">Tối thiểu 6 ký tự, có cả chữ và số.</span>
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblNhacLai" runat="server" AssociatedControlID="txtNhacLai"
                       CssClass="nhan-o">Nhắc lại mật khẩu</asp:Label>
            <asp:TextBox ID="txtNhacLai" runat="server" CssClass="o-nhap" TextMode="Password"
                         MaxLength="100" autocomplete="new-password" />
            <asp:CompareValidator ID="cvMatKhau" runat="server" ControlToValidate="txtNhacLai"
                                  ControlToCompare="txtMatKhau" ValidationGroup="vgDangKy"
                                  Display="Dynamic" CssClass="loi-o"
                                  ErrorMessage="Hai mật khẩu không giống nhau." />
        </div>
    </div>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail"
                       CssClass="nhan-o">Email (không bắt buộc)</asp:Label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="o-nhap" TextMode="Email"
                         MaxLength="100" />
            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                                            ValidationGroup="vgDangKy" Display="Dynamic"
                                            CssClass="loi-o"
                                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                            ErrorMessage="Địa chỉ email không hợp lệ." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblDienThoai" runat="server" AssociatedControlID="txtDienThoai"
                       CssClass="nhan-o">Điện thoại (không bắt buộc)</asp:Label>
            <asp:TextBox ID="txtDienThoai" runat="server" CssClass="o-nhap" MaxLength="20" />
            <asp:RegularExpressionValidator ID="revDienThoai" runat="server"
                                            ControlToValidate="txtDienThoai"
                                            ValidationGroup="vgDangKy" Display="Dynamic"
                                            CssClass="loi-o"
                                            ValidationExpression="^0\d{9}$"
                                            ErrorMessage="Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0." />
        </div>
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblDiaChi" runat="server" AssociatedControlID="txtDiaChi"
                   CssClass="nhan-o">Địa chỉ (không bắt buộc)</asp:Label>
        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="o-nhap" MaxLength="300" />
    </div>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblNgaySinh" runat="server" AssociatedControlID="txtNgaySinh"
                       CssClass="nhan-o">Ngày sinh (không bắt buộc)</asp:Label>
            <asp:TextBox ID="txtNgaySinh" runat="server" CssClass="o-nhap" MaxLength="10"
                         placeholder="dd/mm/yyyy" />
            <span class="goi-y">Dạng ngày/tháng/năm, ví dụ 09/01/1998.</span>
        </div>

        <%-- Chi nhanh dang ky quyet dinh TIEN TO CUA SO THE (vi du HN01-000007),
             nen phai chon ngay khi dang ky. The van dung duoc o moi chi nhanh. --%>
        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh làm thẻ</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
            <span class="goi-y">Thẻ dùng được ở mọi chi nhánh, đây chỉ là nơi cấp thẻ.</span>
        </div>
    </div>

    <div class="hang-nut mt16">
        <asp:Button ID="btnTao" runat="server" CssClass="btn btn-primary"
                    Text="Đăng ký" ValidationGroup="vgDangKy" OnClick="btnTao_Click"
                    data-mot-lan="1" />
        <a class="btn" href="<%= ResolveUrl("~/Login.aspx") %>">Đã có tài khoản</a>
    </div>
</div>

</asp:Content>
