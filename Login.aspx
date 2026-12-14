<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WebApp.Login" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đăng nhập</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-login">
    <div class="login-shell">

        <%-- Cot trai: minh hoa vector ke sach + cuon sach mo. Chi trang tri. --%>
        <div class="login-art">
            <svg class="login-svg" viewBox="0 0 420 340" aria-hidden="true" focusable="false">
                <circle cx="210" cy="178" r="146" fill="#C9E0D5" />
                <%-- Ke sach --%>
                <rect x="78" y="46" width="264" height="214" rx="14" fill="#fff" />
                <rect x="78" y="46" width="264" height="214" rx="14" fill="none" stroke="#17594F" stroke-width="3" />
                <line x1="80" y1="118" x2="340" y2="118" stroke="#17594F" stroke-width="3" />
                <line x1="80" y1="190" x2="340" y2="190" stroke="#17594F" stroke-width="3" />
                <%-- Tang 1 --%>
                <rect x="98" y="66" width="16" height="52" rx="3" fill="#17594F" />
                <rect x="117" y="74" width="14" height="44" rx="3" fill="#4277A0" />
                <rect x="134" y="62" width="18" height="56" rx="3" fill="#9FB3AA" />
                <rect x="155" y="70" width="12" height="48" rx="3" fill="#17594F" />
                <rect x="176" y="68" width="16" height="50" rx="3" fill="#2E6B57" transform="rotate(-12 184 118)" />
                <rect x="226" y="64" width="18" height="54" rx="3" fill="#4277A0" />
                <rect x="247" y="72" width="14" height="46" rx="3" fill="#E99578" />
                <rect x="264" y="60" width="18" height="58" rx="3" fill="#17594F" />
                <rect x="285" y="70" width="14" height="48" rx="3" fill="#9FB3AA" />
                <rect x="302" y="66" width="18" height="52" rx="3" fill="#2E6B57" />
                <%-- Tang 2 --%>
                <rect x="98" y="140" width="18" height="50" rx="3" fill="#4277A0" />
                <rect x="119" y="134" width="14" height="56" rx="3" fill="#17594F" />
                <rect x="136" y="144" width="16" height="46" rx="3" fill="#9FB3AA" />
                <rect x="155" y="138" width="18" height="52" rx="3" fill="#2E6B57" />
                <rect x="176" y="146" width="12" height="44" rx="3" fill="#17594F" />
                <rect x="250" y="142" width="16" height="48" rx="3" fill="#17594F" />
                <rect x="269" y="136" width="18" height="54" rx="3" fill="#4277A0" />
                <rect x="290" y="146" width="14" height="44" rx="3" fill="#9FB3AA" />
                <rect x="307" y="140" width="16" height="50" rx="3" fill="#2E6B57" />
                <%-- Chan ke --%>
                <rect x="96" y="210" width="228" height="10" rx="5" fill="#DDEDE5" />
                <%-- Cuon sach mo phia truoc --%>
                <path d="M118 262 q46 -22 92 0 v50 q-46 -20 -92 0 z" fill="#fff" stroke="#17594F" stroke-width="3" stroke-linejoin="round" />
                <path d="M302 262 q-46 -22 -92 0 v50 q46 -20 92 0 z" fill="#EAF4EF" stroke="#17594F" stroke-width="3" stroke-linejoin="round" />
                <g stroke="#9FB3AA" stroke-width="2.5" stroke-linecap="round">
                    <line x1="134" y1="270" x2="194" y2="266" />
                    <line x1="134" y1="282" x2="194" y2="278" />
                    <line x1="134" y1="294" x2="180" y2="291" />
                    <line x1="226" y1="266" x2="286" y2="270" />
                    <line x1="226" y1="278" x2="286" y2="282" />
                    <line x1="226" y1="290" x2="272" y2="293" />
                </g>
                <rect x="204" y="300" width="12" height="28" rx="3" fill="#E99578" />
                <circle cx="82" cy="96" r="7" fill="#E99578" />
                <circle cx="350" cy="232" r="5" fill="#17594F" />
            </svg>
            <div class="login-art-text">
                <p class="login-quote">Một thẻ, mượn và trả ở mọi chi nhánh.</p>
                <p class="login-sub">Sách mượn ở Hà Nội có thể trả tại Đà Nẵng hay TP. Hồ Chí Minh.</p>
            </div>
        </div>

        <%-- Cot phai: form dang nhap --%>
        <div class="login-main">
            <div class="login-form">
                <p class="eyebrow"><i class="ph ph-identification-card" aria-hidden="true"></i>Một thẻ – mọi chi nhánh</p>
                <h1>Đăng nhập</h1>
                <p class="login-lead">Chào mừng trở lại. Đăng nhập để mượn, gia hạn và đặt trước tài liệu.</p>

                <%-- Panel + DefaultButton: Enter trong o nhap bam nut Dang nhap,
                     khong bam nham nut "Tim" cua o tim tren header. --%>
                <asp:Panel ID="pnlFormVao" runat="server" DefaultButton="btnVao">
                <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
                    <asp:Literal ID="ltLoi" runat="server" />
                </asp:Panel>

                <asp:ValidationSummary ID="vsDangNhap" runat="server" ValidationGroup="vgVao"
                                       CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

                <div class="o-nhom">
                    <asp:Label ID="lblTen" runat="server" AssociatedControlID="txtTen"
                               CssClass="nhan-o">Tên đăng nhập</asp:Label>
                    <asp:TextBox ID="txtTen" runat="server" CssClass="o-nhap" MaxLength="50"
                                 autocomplete="username" placeholder="Nhập tên đăng nhập" />
                    <asp:RequiredFieldValidator ID="rfvTen" runat="server" ControlToValidate="txtTen"
                                                ValidationGroup="vgVao" Display="Dynamic"
                                                CssClass="loi-o" ErrorMessage="Vui lòng nhập tên đăng nhập." />
                </div>

                <div class="o-nhom">
                    <asp:Label ID="lblMatKhau" runat="server" AssociatedControlID="txtMatKhau"
                               CssClass="nhan-o">Mật khẩu</asp:Label>
                    <span class="pw-wrap">
                        <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap" TextMode="Password"
                                     MaxLength="100" autocomplete="current-password" placeholder="Nhập mật khẩu" />
                        <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtMatKhau.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                            <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                            <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
                        </button>
                    </span>
                    <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau"
                                                ValidationGroup="vgVao" Display="Dynamic"
                                                CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu." />
                </div>

                <div class="login-nho">
                    <asp:CheckBox ID="chkGhiNho" runat="server" CssClass="o-tich" Text=" Ghi nhớ đăng nhập trên máy này" />
                </div>

                <asp:Button ID="btnVao" runat="server" CssClass="btn btn-primary btn-lg btn-block" Text="Đăng nhập"
                            ValidationGroup="vgVao" OnClick="btnVao_Click" />
                </asp:Panel>

                <div class="login-hoac"><span>Chưa có thẻ độc giả?</span></div>
                <a class="btn btn-soft btn-block" href="<%= ResolveUrl("~/Register.aspx") %>"><i class="ph ph-user-plus" aria-hidden="true"></i>Đăng ký tài khoản</a>

                <p class="login-note">
                    <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
                    <span>Việc tra cứu danh mục và xem tài liệu đang có ở chi nhánh nào
                    <strong>không cần đăng nhập</strong>. Bạn chỉ cần đăng nhập khi muốn
                    đăng ký mượn, gia hạn hoặc đặt trước.
                    <a href="<%= ResolveUrl("~/Pages/TraCuu.aspx") %>">Tra cứu ngay</a></span>
                </p>
            </div>
        </div>
    </div>
</div>

</asp:Content>
