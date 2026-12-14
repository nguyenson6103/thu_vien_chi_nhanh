<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WebApp.Register" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đăng ký thẻ độc giả</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-dangky">
    <div class="dk-card">
        <div class="dk-head">
            <span class="dk-ico"><i class="ph ph-identification-card" aria-hidden="true"></i></span>
            <div>
                <h1>Đăng ký thẻ độc giả</h1>
                <p>Một tài khoản sử dụng tại mọi chi nhánh.</p>
            </div>
        </div>

        <%-- Panel + DefaultButton: Enter trong o nhap bam nut Dang ky, khong
             bam nham nut "Tim" cua o tim tren header. --%>
        <asp:Panel ID="pnlFormDangKy" runat="server" DefaultButton="btnTao" CssClass="dk-body">

            <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
                <asp:Literal ID="ltLoi" runat="server" />
            </asp:Panel>

            <asp:ValidationSummary ID="vsDangKy" runat="server" ValidationGroup="vgDangKy"
                                   CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

            <%-- ============ 01. Thong tin tai khoan ============ --%>
            <section class="form-section" aria-labelledby="hDk1">
                <h2 class="form-section-title" id="hDk1"><span class="so-buoc">01</span>Thông tin tài khoản</h2>
                <div class="form-grid">
                    <div class="o-nhom">
                        <asp:Label ID="lblTen" runat="server" AssociatedControlID="txtTen"
                                   CssClass="nhan-o">Tên đăng nhập</asp:Label>
                        <asp:TextBox ID="txtTen" runat="server" CssClass="o-nhap" MaxLength="50"
                                     autocomplete="username" placeholder="Ví dụ: nguyen_an" />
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
                        <asp:TextBox ID="txtHoTen" runat="server" CssClass="o-nhap" MaxLength="100"
                                     autocomplete="name" placeholder="Họ và tên đầy đủ" />
                        <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                                                    ValidationGroup="vgDangKy" Display="Dynamic"
                                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập họ tên." />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblMatKhau" runat="server" AssociatedControlID="txtMatKhau"
                                   CssClass="nhan-o">Mật khẩu</asp:Label>
                        <span class="pw-wrap">
                            <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap" TextMode="Password"
                                         MaxLength="100" autocomplete="new-password" />
                            <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtMatKhau.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                                <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                                <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                            </button>
                        </span>
                        <span class="goi-y"><i class="ph ph-info" aria-hidden="true"></i> Tối thiểu 6 ký tự, có cả chữ và số.</span>
                        <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau"
                                                    ValidationGroup="vgDangKy" Display="Dynamic"
                                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu." />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblNhacLai" runat="server" AssociatedControlID="txtNhacLai"
                                   CssClass="nhan-o">Nhắc lại mật khẩu</asp:Label>
                        <span class="pw-wrap">
                            <asp:TextBox ID="txtNhacLai" runat="server" CssClass="o-nhap" TextMode="Password"
                                         MaxLength="100" autocomplete="new-password" />
                            <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtNhacLai.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                                <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                                <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                            </button>
                        </span>
                        <asp:CompareValidator ID="cvMatKhau" runat="server" ControlToValidate="txtNhacLai"
                                              ControlToCompare="txtMatKhau" ValidationGroup="vgDangKy"
                                              Display="Dynamic" CssClass="loi-o"
                                              ErrorMessage="Hai mật khẩu không giống nhau." />
                    </div>
                </div>
            </section>

            <%-- ============ 02. Thong tin ca nhan ============ --%>
            <section class="form-section" aria-labelledby="hDk2">
                <h2 class="form-section-title" id="hDk2"><span class="so-buoc">02</span>Thông tin cá nhân</h2>
                <div class="form-grid">
                    <div class="o-nhom">
                        <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail"
                                   CssClass="nhan-o">Email (không bắt buộc)</asp:Label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="o-nhap" TextMode="Email"
                                     MaxLength="100" autocomplete="email" placeholder="ten@vidu.vn" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                                                        ValidationGroup="vgDangKy" Display="Dynamic"
                                                        CssClass="loi-o"
                                                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                                        ErrorMessage="Địa chỉ email không hợp lệ." />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblDienThoai" runat="server" AssociatedControlID="txtDienThoai"
                                   CssClass="nhan-o">Điện thoại (không bắt buộc)</asp:Label>
                        <asp:TextBox ID="txtDienThoai" runat="server" CssClass="o-nhap" MaxLength="20"
                                     autocomplete="tel" inputmode="tel" placeholder="10 chữ số, bắt đầu bằng 0" />
                        <asp:RegularExpressionValidator ID="revDienThoai" runat="server"
                                                        ControlToValidate="txtDienThoai"
                                                        ValidationGroup="vgDangKy" Display="Dynamic"
                                                        CssClass="loi-o"
                                                        ValidationExpression="^0\d{9}$"
                                                        ErrorMessage="Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0." />
                    </div>

                    <div class="o-nhom o-rong">
                        <asp:Label ID="lblDiaChi" runat="server" AssociatedControlID="txtDiaChi"
                                   CssClass="nhan-o">Địa chỉ (không bắt buộc)</asp:Label>
                        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="o-nhap" MaxLength="300"
                                     autocomplete="street-address" placeholder="Số nhà, đường, phường/xã, tỉnh/thành" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblNgaySinh" runat="server" AssociatedControlID="txtNgaySinh"
                                   CssClass="nhan-o">Ngày sinh (không bắt buộc)</asp:Label>
                        <asp:TextBox ID="txtNgaySinh" runat="server" CssClass="o-nhap" MaxLength="10"
                                     placeholder="dd/mm/yyyy" />
                        <span class="goi-y">Dạng ngày/tháng/năm, ví dụ 09/01/1998.</span>
                    </div>
                </div>
            </section>

            <%-- ============ 03. Chi nhanh cap the ============
                 Chi nhanh dang ky quyet dinh TIEN TO CUA SO THE (vi du HN01-000007),
                 nen phai chon ngay khi dang ky. The van dung duoc o moi chi nhanh. --%>
            <section class="form-section" aria-labelledby="hDk3">
                <h2 class="form-section-title" id="hDk3"><span class="so-buoc">03</span>Chi nhánh cấp thẻ</h2>
                <div class="form-grid">
                    <div class="o-nhom">
                        <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                                   CssClass="nhan-o">Chi nhánh làm thẻ</asp:Label>
                        <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
                        <span class="goi-y">Thẻ dùng được ở mọi chi nhánh, đây chỉ là nơi cấp thẻ.</span>
                    </div>
                </div>

                <div class="one-card dk-note">
                    <span class="one-card-ico"><i class="ph ph-buildings" aria-hidden="true"></i></span>
                    <div>
                        <strong>Một thẻ cho mọi chi nhánh</strong>
                        <p>Đăng ký xong bạn được cấp ngay một thẻ độc giả dùng được ở
                        mọi chi nhánh của hệ thống — mượn ở chi nhánh này, trả ở chi
                        nhánh khác đều được.</p>
                    </div>
                </div>
            </section>

            <div class="dk-foot">
                <asp:Button ID="btnTao" runat="server" CssClass="btn btn-primary btn-lg btn-block"
                            Text="Đăng ký" ValidationGroup="vgDangKy" OnClick="btnTao_Click"
                            data-mot-lan="1" />
                <p class="dk-login">
                    <i class="ph ph-sign-in" aria-hidden="true"></i>
                    <a href="<%= ResolveUrl("~/Login.aspx") %>">Đã có tài khoản</a>
                </p>
            </div>
        </asp:Panel>
    </div>
</div>

</asp:Content>
