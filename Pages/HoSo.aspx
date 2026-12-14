<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="HoSo.aspx.cs" Inherits="WebApp.Pages.HoSo" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Hồ sơ cá nhân</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Hồ sơ cá nhân
</div>

<div class="the" style="max-width:680px;">
    <div class="the-dau">
        <h1 class="mb0">Hồ sơ cá nhân</h1>
        <asp:Literal ID="ltVaiTro" runat="server" />
    </div>

    <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
        <asp:Literal ID="ltOk" runat="server" />
    </asp:Panel>
    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <asp:Literal ID="ltLoi" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary ID="vsHoSo" runat="server" ValidationGroup="vgHoSo"
                           CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

    <%-- Ten dang nhap KHONG SUA DUOC.
         No la ten dinh danh trong ve xac thuc va trong moi ban ghi nhat ky
         nghiep vu; doi duoc thi lich su "ai lam viec nay" tro nen kho doi
         chieu. Hien duoi dang chu thuong, khong phai o nhap. --%>
    <div class="o-nhom">
        <span class="nhan-o">Tên đăng nhập</span>
        <p class="mb0"><strong><asp:Literal ID="ltUsername" runat="server" /></strong>
            <span class="goi-y">(không đổi được)</span></p>
    </div>

    <asp:Panel ID="pnlThongTinThe" runat="server" Visible="false" CssClass="tb tb-tin">
        Số thẻ đọc giả: <strong><asp:Literal ID="ltSoThe" runat="server" /></strong>
        · <a href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>">Xem thẻ của tôi</a>
    </asp:Panel>

    <asp:Panel ID="pnlThongTinChiNhanh" runat="server" Visible="false" CssClass="tb tb-tin">
        Bạn là thủ thư của chi nhánh
        <strong><asp:Literal ID="ltChiNhanh" runat="server" /></strong>.
        Mọi thao tác nghiệp vụ của bạn gắn với chi nhánh này.
    </asp:Panel>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblHoTen" runat="server" AssociatedControlID="txtHoTen"
                       CssClass="nhan-o">Họ và tên</asp:Label>
            <asp:TextBox ID="txtHoTen" runat="server" CssClass="o-nhap" MaxLength="100" />
            <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                                        ValidationGroup="vgHoSo" Display="Dynamic"
                                        CssClass="loi-o" ErrorMessage="Vui lòng nhập họ tên." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblNgaySinh" runat="server" AssociatedControlID="txtNgaySinh"
                       CssClass="nhan-o">Ngày sinh</asp:Label>
            <asp:TextBox ID="txtNgaySinh" runat="server" CssClass="o-nhap" MaxLength="10"
                         placeholder="dd/mm/yyyy" />
        </div>
    </div>

    <div class="o-hang">
        <div class="o-nhom">
            <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail"
                       CssClass="nhan-o">Email</asp:Label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="o-nhap" TextMode="Email"
                         MaxLength="100" />
            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                                            ValidationGroup="vgHoSo" Display="Dynamic"
                                            CssClass="loi-o"
                                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                            ErrorMessage="Địa chỉ email không hợp lệ." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblDienThoai" runat="server" AssociatedControlID="txtDienThoai"
                       CssClass="nhan-o">Điện thoại</asp:Label>
            <asp:TextBox ID="txtDienThoai" runat="server" CssClass="o-nhap" MaxLength="20" />
            <asp:RegularExpressionValidator ID="revDienThoai" runat="server"
                                            ControlToValidate="txtDienThoai"
                                            ValidationGroup="vgHoSo" Display="Dynamic"
                                            CssClass="loi-o" ValidationExpression="^0\d{9}$"
                                            ErrorMessage="Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0." />
            <span class="goi-y">Thủ thư dùng số này để nhắc trả tài liệu quá hạn.</span>
        </div>
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblDiaChi" runat="server" AssociatedControlID="txtDiaChi"
                   CssClass="nhan-o">Địa chỉ</asp:Label>
        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="o-nhap" MaxLength="300" />
    </div>

    <div class="hang-nut mt16">
        <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary" Text="Lưu hồ sơ"
                    ValidationGroup="vgHoSo" OnClick="btnLuu_Click" />
        <a class="btn" href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>">Đổi mật khẩu</a>
    </div>
</div>

</asp:Content>
