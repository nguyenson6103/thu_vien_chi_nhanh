<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="DoiMatKhau.aspx.cs" Inherits="WebApp.Pages.DoiMatKhau" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đổi mật khẩu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-reader pg-doimk">
    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>">Hồ sơ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Đổi mật khẩu</span>
        </nav>
    </div>

    <%-- Trang dung chung cho moi vai tro: chi doc gia moi thay dieu huong
         "Thu vien cua toi". --%>
    <% if (WebApp.Helpers.AuthGuard.CurrentMaThe > 0) { %>
    <nav class="my-nav" aria-label="Thư viện của tôi">
        <a href="<%= ResolveUrl("~/Pages/TheCuaToi.aspx") %>"><i class="ph ph-identification-card" aria-hidden="true"></i>Thẻ của tôi</a>
        <a href="<%= ResolveUrl("~/Pages/PhieuCuaToi.aspx") %>"><i class="ph ph-file-text" aria-hidden="true"></i>Phiếu mượn</a>
        <a href="<%= ResolveUrl("~/Pages/DatTruocCuaToi.aspx") %>"><i class="ph ph-bookmark-simple" aria-hidden="true"></i>Đặt trước</a>
        <a href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>"><i class="ph ph-user-circle" aria-hidden="true"></i>Hồ sơ cá nhân</a>
        <a class="dang" aria-current="page" href="<%= ResolveUrl("~/Pages/DoiMatKhau.aspx") %>"><i class="ph ph-key" aria-hidden="true"></i>Đổi mật khẩu</a>
    </nav>
    <% } %>

<div class="mk-card">
    <div class="mk-head">
        <span class="mk-ico"><i class="ph ph-lock-key" aria-hidden="true"></i></span>
        <h1>Đổi mật khẩu</h1>
        <p>Nhập mật khẩu hiện tại rồi chọn một mật khẩu mới.</p>
    </div>

    <%-- Panel + DefaultButton: Enter trong o nhap bam nut Doi mat khau, khong
         bam nham nut "Tim" cua o tim tren header. --%>
    <asp:Panel ID="pnlFormDoiMK" runat="server" DefaultButton="btnDoi">
    <asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
        <span><asp:Literal ID="ltOk" runat="server" /></span>
    </asp:Panel>
    <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
        <span><asp:Literal ID="ltLoi" runat="server" /></span>
    </asp:Panel>

    <asp:ValidationSummary ID="vsDoiMK" runat="server" ValidationGroup="vgDoiMK"
                           CssClass="tb tb-loi" HeaderText="Vui lòng kiểm tra lại:" />

    <div class="o-nhom">
        <asp:Label ID="lblCu" runat="server" AssociatedControlID="txtCu"
                   CssClass="nhan-o">Mật khẩu hiện tại</asp:Label>
        <span class="pw-wrap">
            <asp:TextBox ID="txtCu" runat="server" CssClass="o-nhap" TextMode="Password"
                         MaxLength="100" autocomplete="current-password" />
            <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtCu.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
            </button>
        </span>
        <asp:RequiredFieldValidator ID="rfvCu" runat="server" ControlToValidate="txtCu"
                                    ValidationGroup="vgDoiMK" Display="Dynamic"
                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu hiện tại." />
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblMoi" runat="server" AssociatedControlID="txtMoi"
                   CssClass="nhan-o">Mật khẩu mới</asp:Label>
        <span class="pw-wrap">
            <asp:TextBox ID="txtMoi" runat="server" CssClass="o-nhap" TextMode="Password"
                         MaxLength="100" autocomplete="new-password" />
            <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtMoi.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
            </button>
        </span>
        <span class="goi-y"><i class="ph ph-info" aria-hidden="true"></i> Tối thiểu 6 ký tự, có cả chữ và số.</span>
        <asp:RequiredFieldValidator ID="rfvMoi" runat="server" ControlToValidate="txtMoi"
                                    ValidationGroup="vgDoiMK" Display="Dynamic"
                                    CssClass="loi-o" ErrorMessage="Vui lòng nhập mật khẩu mới." />
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblNhacLai" runat="server" AssociatedControlID="txtNhacLai"
                   CssClass="nhan-o">Nhắc lại mật khẩu mới</asp:Label>
        <span class="pw-wrap">
            <asp:TextBox ID="txtNhacLai" runat="server" CssClass="o-nhap" TextMode="Password"
                         MaxLength="100" autocomplete="new-password" />
            <button type="button" class="pw-toggle" data-hien-matkhau="<%= txtNhacLai.ClientID %>" aria-label="Hiện mật khẩu" aria-pressed="false">
                <svg class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8Z"/><circle cx="12" cy="12" r="3"/></svg>
                <svg class="icon-eye-off" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 0 1-4.24-4.24"/><path d="M6.61 6.61A18.5 18.5 0 0 0 1 12s4 8 11 8a9.77 9.77 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>
            </button>
        </span>
        <asp:CompareValidator ID="cvMoi" runat="server" ControlToValidate="txtNhacLai"
                              ControlToCompare="txtMoi" ValidationGroup="vgDoiMK"
                              Display="Dynamic" CssClass="loi-o"
                              ErrorMessage="Hai mật khẩu mới không giống nhau." />
    </div>

    <div class="mk-nut">
        <asp:Button ID="btnDoi" runat="server" CssClass="btn btn-primary btn-lg btn-block" Text="Đổi mật khẩu"
                    ValidationGroup="vgDoiMK" OnClick="btnDoi_Click" />
        <a class="btn btn-ghost btn-block" href="<%= ResolveUrl("~/Pages/HoSo.aspx") %>"><i class="ph ph-arrow-left" aria-hidden="true"></i>Quay lại</a>
    </div>
    </asp:Panel>

    <p class="mk-note"><i class="ph ph-shield-check" aria-hidden="true"></i><span>
        Mật khẩu của bạn được mã hóa một chiều trước khi lưu — hệ thống
        không lưu trữ mật khẩu gốc ở bất kỳ đâu.</span>
    </p>
</div>
</div>

</asp:Content>
