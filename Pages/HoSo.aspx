<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="HoSo.aspx.cs" Inherits="WebApp.Pages.HoSo" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Hồ sơ cá nhân</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-reader pg-hoso">
    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Hồ sơ cá nhân</span>
        </nav>
        <h1>Hồ sơ cá nhân</h1>
        <p class="lead">Cập nhật họ tên và thông tin liên hệ của tài khoản.</p>
    </div>

    <%-- Trang nay dung chung cho thu thu / quan tri: chi doc gia (co the)
         moi thay dieu huong "Thu vien cua toi". --%>
    <% if (WebApp.Helpers.AuthGuard.CurrentMaThe > 0) { %>
    <nav class="my-nav" aria-label="Thư viện của tôi">
        <a href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>"><i class="ph ph-identification-card" aria-hidden="true"></i>Thẻ của tôi</a>
        <a href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>"><i class="ph ph-file-text" aria-hidden="true"></i>Phiếu mượn</a>
        <a href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>"><i class="ph ph-bookmark-simple" aria-hidden="true"></i>Đặt trước</a>
        <a class="dang" aria-current="page" href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>"><i class="ph ph-user-circle" aria-hidden="true"></i>Hồ sơ cá nhân</a>
        <a href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>"><i class="ph ph-key" aria-hidden="true"></i>Đổi mật khẩu</a>
    </nav>
    <% } %>

    <div class="hoso-grid">
        <%-- ======== Tai khoan (chi doc) ======== --%>
        <aside class="the hoso-tk" aria-labelledby="hTaiKhoan">
            <span class="hoso-ico"><i class="ph ph-user-circle" aria-hidden="true"></i></span>
            <h2 id="hTaiKhoan" class="sr-only">Tài khoản</h2>

            <%-- Ten dang nhap KHONG SUA DUOC.
                 No la ten dinh danh trong ve xac thuc va trong moi ban ghi nhat ky
                 nghiep vu; doi duoc thi lich su "ai lam viec nay" tro nen kho doi
                 chieu. Hien duoi dang chu thuong, khong phai o nhap. --%>
            <span class="nhan-o">Tên đăng nhập</span>
            <p class="hoso-user"><strong class="mono"><asp:Literal ID="ltUsername" runat="server" /></strong>
                <span class="goi-y">(không đổi được)</span></p>
            <div class="hoso-vaitro"><asp:Literal ID="ltVaiTro" runat="server" /></div>

            <asp:Panel ID="pnlThongTinThe" runat="server" Visible="false" CssClass="hoso-the">
                <span class="hoso-the-nhan">Số thẻ độc giả</span>
                <strong class="ma-vach dam"><asp:Literal ID="ltSoThe" runat="server" /></strong>
                <a href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>">Xem thẻ của tôi <i class="ph ph-arrow-right" aria-hidden="true"></i></a>
            </asp:Panel>

            <asp:Panel ID="pnlThongTinChiNhanh" runat="server" Visible="false" CssClass="tb tb-tin mb0">
                <span>Bạn là thủ thư của chi nhánh
                <strong><asp:Literal ID="ltChiNhanh" runat="server" /></strong>.
                Mọi thao tác nghiệp vụ của bạn gắn với chi nhánh này.</span>
            </asp:Panel>
        </aside>

        <%-- ======== Form ho so ======== --%>
        <section class="the hoso-form" aria-labelledby="hThongTin">
            <div class="the-dau">
                <h2 id="hThongTin">Thông tin cá nhân</h2>
            </div>

            <asp:Panel ID="pnlFormHoSo" runat="server" DefaultButton="btnLuu">
                <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
                    <span><asp:Literal ID="ltOk" runat="server" /></span>
                </asp:Panel>
                <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
                    <span><asp:Literal ID="ltLoi" runat="server" /></span>
                </asp:Panel>

                <asp:ValidationSummary ID="vsHoSo" runat="server" ValidationGroup="vgHoSo"
                                       CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

                <div class="form-grid">
                    <div class="o-nhom">
                        <asp:Label ID="lblHoTen" runat="server" AssociatedControlID="txtHoTen"
                                   CssClass="nhan-o">Họ và tên</asp:Label>
                        <asp:TextBox ID="txtHoTen" runat="server" CssClass="o-nhap" MaxLength="100" autocomplete="name" />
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

                    <div class="o-nhom">
                        <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail"
                                   CssClass="nhan-o">Email</asp:Label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="o-nhap" TextMode="Email"
                                     MaxLength="100" autocomplete="email" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                                                        ValidationGroup="vgHoSo" Display="Dynamic"
                                                        CssClass="loi-o"
                                                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                                        ErrorMessage="Địa chỉ email không hợp lệ." />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblDienThoai" runat="server" AssociatedControlID="txtDienThoai"
                                   CssClass="nhan-o">Điện thoại</asp:Label>
                        <asp:TextBox ID="txtDienThoai" runat="server" CssClass="o-nhap" MaxLength="20"
                                     autocomplete="tel" inputmode="tel" />
                        <asp:RegularExpressionValidator ID="revDienThoai" runat="server"
                                                        ControlToValidate="txtDienThoai"
                                                        ValidationGroup="vgHoSo" Display="Dynamic"
                                                        CssClass="loi-o" ValidationExpression="^0\d{9}$"
                                                        ErrorMessage="Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0." />
                        <span class="goi-y">Thủ thư dùng số này để nhắc trả tài liệu quá hạn.</span>
                    </div>

                    <div class="o-nhom o-rong">
                        <asp:Label ID="lblDiaChi" runat="server" AssociatedControlID="txtDiaChi"
                                   CssClass="nhan-o">Địa chỉ</asp:Label>
                        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="o-nhap" MaxLength="300" autocomplete="street-address" />
                    </div>
                </div>

                <div class="hang-nut hoso-nut">
                    <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary" Text="Lưu hồ sơ"
                                ValidationGroup="vgHoSo" OnClick="btnLuu_Click" />
                    <a class="btn" href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>"><i class="ph ph-key" aria-hidden="true"></i>Đổi mật khẩu</a>
                </div>
            </asp:Panel>
        </section>
    </div>
</div>

</asp:Content>
