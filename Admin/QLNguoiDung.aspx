<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLNguoiDung.aspx.cs" Inherits="WebApp.Admin.QLNguoiDung" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tài khoản</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-nguoidung">

<div class="adm-head">
    <div>
        <h1>Tài khoản</h1>
        <p>Vai trò, chi nhánh và quyền đăng nhập của người dùng. Hồ sơ cá nhân do chính người dùng tự sửa.</p>
    </div>
    <div class="hang-nut">
        <asp:Button ID="btnThem" runat="server" CssClass="btn btn-primary"
                    Text="Thêm tài khoản" OnClick="btnThem_Click"
                    CausesValidation="false" />
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="nd-luoi<%= pnlForm.Visible || pnlDatLai.Visible ? " co-form" : "" %>">

<%-- ==================================================================
     BIEU MAU NAY CHI THEM MOI, KHONG SUA HO SO NGUOI KHAC.

     Ho ten, email, dien thoai la thong tin CUA NGUOI DUNG; ho tu sua o
     trang Hồ sơ. Quan tri vien chi doi nhung thu thuoc ve quyen han:
     vai tro, chi nhanh, khoa/mo, dat lai mat khau. Gop ca hai vao mot
     bieu mau se cho quan tri vien sua ten nguoi khac ma khong co dau vet.
     ================================================================== --%>
<div class="nd-ben">
<asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="panel nd-form" DefaultButton="btnLuu">
    <div class="panel-head">
        <div>
            <h2>Thêm tài khoản</h2>
            <p>Các trường có dấu * là bắt buộc.</p>
        </div>
    </div>

    <div class="panel-body">
        <div class="form-section">
            <h3 class="form-section-title"><i class="ph ph-key" aria-hidden="true"></i>Đăng nhập</h3>

            <div class="o-nhom">
                <asp:Label ID="lblTen" runat="server" AssociatedControlID="txtTen"
                           CssClass="nhan-o">Tên đăng nhập *</asp:Label>
                <asp:TextBox ID="txtTen" runat="server" CssClass="o-nhap ma-vach" MaxLength="50"
                             autocomplete="off" />
                <asp:RequiredFieldValidator ID="vTen" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtTen" Display="Dynamic"
                                            ValidationGroup="nd"
                                            ErrorMessage="Nhập tên đăng nhập." />
                <span class="nho mo">3–50 ký tự, chỉ chữ không dấu, số và gạch dưới.</span>
            </div>

            <div class="o-nhom">
                <asp:Label ID="lblMatKhau" runat="server" AssociatedControlID="txtMatKhau"
                           CssClass="nhan-o">Mật khẩu *</asp:Label>
                <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap"
                             TextMode="Password" MaxLength="100" autocomplete="new-password" />
                <asp:RequiredFieldValidator ID="vMatKhau" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtMatKhau" Display="Dynamic"
                                            ValidationGroup="nd"
                                            ErrorMessage="Nhập mật khẩu ban đầu." />
                <span class="nho mo">Tối thiểu 6 ký tự, phải có cả chữ lẫn số.</span>
            </div>
        </div>

        <div class="form-section">
            <h3 class="form-section-title"><i class="ph ph-user" aria-hidden="true"></i>Người dùng</h3>

            <div class="o-nhom">
                <asp:Label ID="lblHoTen" runat="server" AssociatedControlID="txtHoTen"
                           CssClass="nhan-o">Họ tên *</asp:Label>
                <asp:TextBox ID="txtHoTen" runat="server" CssClass="o-nhap" MaxLength="100" />
                <asp:RequiredFieldValidator ID="vHoTen" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtHoTen" Display="Dynamic"
                                            ValidationGroup="nd"
                                            ErrorMessage="Nhập họ tên." />
            </div>

            <div class="form-grid">
                <div class="o-nhom">
                    <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail"
                               CssClass="nhan-o">Email</asp:Label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="o-nhap"
                                 TextMode="Email" MaxLength="150" />
                </div>

                <div class="o-nhom">
                    <asp:Label ID="lblDienThoai" runat="server" AssociatedControlID="txtDienThoai"
                               CssClass="nhan-o">Điện thoại</asp:Label>
                    <asp:TextBox ID="txtDienThoai" runat="server" CssClass="o-nhap" MaxLength="20" />
                </div>
            </div>
        </div>

        <div class="form-section">
            <h3 class="form-section-title"><i class="ph ph-shield-check" aria-hidden="true"></i>Quyền hạn</h3>

            <div class="o-nhom">
                <asp:Label ID="lblFormVaiTro" runat="server" AssociatedControlID="ddlVaiTro"
                           CssClass="nhan-o">Vai trò *</asp:Label>
                <asp:DropDownList ID="ddlVaiTro" runat="server" CssClass="o-chon"
                                  AutoPostBack="true" OnSelectedIndexChanged="ddlVaiTro_Changed">
                    <asp:ListItem Text="Thủ thư" Value="ThuThu" />
                    <asp:ListItem Text="Quản trị viên" Value="Admin" />
                    <asp:ListItem Text="Độc giả" Value="DocGia" />
                </asp:DropDownList>
            </div>

            <asp:Panel ID="pnlFormChiNhanh" runat="server" CssClass="o-nhom">
                <asp:Label ID="lblFormChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                           CssClass="nhan-o">Chi nhánh *</asp:Label>
                <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
                <span class="nho mo">Thủ thư <strong>bắt buộc</strong> thuộc một chi
                    nhánh: mọi phép chặn phạm vi đều dựa vào con số này.</span>
            </asp:Panel>

            <div class="o-nhom">
                <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true" CssClass="o-tich"
                              Text="Cho phép đăng nhập" />
            </div>
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary"
                        Text="Tạo tài khoản" OnClick="btnLuu_Click" ValidationGroup="nd" />
            <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoQua_Click" CausesValidation="false" />
        </div>

        <p class="ghi-chu mb0">
            <span>Tạo tài khoản vai trò <strong>Độc giả</strong> thì hệ thống cấp thẻ độc
            giả luôn, giống như khi người đọc tự đăng ký trên trang công khai.</span>
        </p>
    </div>
</asp:Panel>

<asp:Panel ID="pnlDatLai" runat="server" Visible="false" CssClass="panel nd-datlai"
           DefaultButton="btnDatLaiLuu">
    <div class="panel-head">
        <div>
            <h2>Đặt lại mật khẩu: <span class="ma-vach"><asp:Literal ID="ltTenDatLai" runat="server" /></span></h2>
            <p>Mật khẩu cũ không được hiển thị và không thể xem lại.</p>
        </div>
    </div>

    <div class="panel-body">
        <asp:HiddenField ID="hdnMaDatLai" runat="server" Value="0" />

        <div class="o-nhom">
            <asp:Label ID="lblMkMoi" runat="server" AssociatedControlID="txtMkMoi"
                       CssClass="nhan-o">Mật khẩu mới *</asp:Label>
            <asp:TextBox ID="txtMkMoi" runat="server" CssClass="o-nhap" TextMode="Password"
                         MaxLength="100" autocomplete="new-password" />
            <asp:RequiredFieldValidator ID="vMkMoi" runat="server" CssClass="loi-o"
                                        ControlToValidate="txtMkMoi" Display="Dynamic"
                                        ValidationGroup="dl"
                                        ErrorMessage="Nhập mật khẩu mới." />
            <span class="nho mo">Tối thiểu 6 ký tự, phải có cả chữ lẫn số. Hãy nhắc
                người dùng tự đổi lại sau khi đăng nhập được.</span>
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnDatLaiLuu" runat="server" CssClass="btn btn-primary"
                        Text="Đặt lại" OnClick="btnDatLaiLuu_Click" ValidationGroup="dl" />
            <asp:Button ID="btnDatLaiBo" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnDatLaiBo_Click" CausesValidation="false" />
        </div>
    </div>
</asp:Panel>
</div>

<section class="panel nd-ds">
    <%-- Enter trong o tim bam dung nut Tim (khong nham sang "Thêm tài khoản"). --%>
    <asp:Panel ID="pnlLoc" runat="server" CssClass="toolbar" DefaultButton="btnTim" role="search">
        <div class="o-nhom grow o-tim-icon">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Tên đăng nhập, họ tên hoặc email</asp:Label>
            <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" MaxLength="100" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblVaiTro" runat="server" AssociatedControlID="ddlLocVaiTro"
                       CssClass="nhan-o">Vai trò</asp:Label>
            <asp:DropDownList ID="ddlLocVaiTro" runat="server" CssClass="o-chon">
                <asp:ListItem Text="— Tất cả —" Value="" />
                <asp:ListItem Text="Quản trị viên" Value="Admin" />
                <asp:ListItem Text="Thủ thư" Value="ThuThu" />
                <asp:ListItem Text="Độc giả" Value="DocGia" />
            </asp:DropDownList>
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlLocChiNhanh"
                       CssClass="nhan-o">Chi nhánh</asp:Label>
            <asp:DropDownList ID="ddlLocChiNhanh" runat="server" CssClass="o-chon" />
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-soft"
                        Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
        </div>
    </asp:Panel>

    <div class="panel-sub">
        <span class="nho mo"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvUser" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvUser_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Tài khoản">
                    <ItemTemplate>
                        <span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></span>
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("HoTen"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Liên hệ">
                    <ItemTemplate>
                        <span class="nho"><%# HienThi.HoacGach(Eval("Email")) %></span>
                        <div class="nho mo"><%# HienThi.HoacGach(Eval("DienThoai")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Vai trò">
                    <ItemTemplate><%# HienThi.TenVaiTro(Eval("VaiTro")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Chi nhánh">
                    <ItemTemplate><%# HienThi.HoacGach(Eval("TenChiNhanh")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thẻ độc giả">
                    <ItemTemplate><%# NhanThe(Eval("MaThe"), Eval("SoThe")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đăng nhập được">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thao tác" HeaderStyle-CssClass="td-acts"
                                   ItemStyle-CssClass="td-acts">
                    <ItemTemplate>
                        <div class="acts">
                            <%-- BON NUT NAY AN VOI CHINH TAI KHOAN DANG DANG
                                 NHAP. Tu khoa minh lai la tu day minh ra khoi
                                 he thong; tu ha vai tro minh xuong la mat luon
                                 duong vao man hinh nay. --%>
                            <asp:LinkButton ID="btnKhoa" runat="server" CssClass="act act-do"
                                            CommandName="Khoa"
                                            CommandArgument='<%# Eval("UserID") %>'
                                            Visible='<%# KhongPhaiToi(Eval("UserID")) && Convert.ToBoolean(Eval("KichHoat")) %>'
                                            OnClientClick="return HoiThucHien('Khoá tài khoản này? Người dùng sẽ không đăng nhập được nữa.');"
                                            ToolTip="Khoá tài khoản"><i class="ph ph-lock" aria-hidden="true"></i>Khoá</asp:LinkButton>

                            <asp:LinkButton ID="btnMo" runat="server" CssClass="act"
                                            CommandName="Mo"
                                            CommandArgument='<%# Eval("UserID") %>'
                                            Visible='<%# KhongPhaiToi(Eval("UserID")) && !Convert.ToBoolean(Eval("KichHoat")) %>'
                                            ToolTip="Mở lại tài khoản"><i class="ph ph-lock-open" aria-hidden="true"></i>Mở lại</asp:LinkButton>

                            <asp:LinkButton ID="btnDatLai" runat="server" CssClass="act"
                                            CommandName="DatLai"
                                            CommandArgument='<%# Eval("UserID") %>'
                                            ToolTip="Đặt lại mật khẩu" aria-label="Đặt lại mật khẩu"><i class="ph ph-key" aria-hidden="true"></i></asp:LinkButton>

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="act act-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("UserID") %>'
                                            Visible='<%# KhongPhaiToi(Eval("UserID")) %>'
                                            OnClientClick="return HoiXoa('tài khoản này');"
                                            ToolTip="Xoá tài khoản" aria-label="Xoá"><i class="ph ph-trash" aria-hidden="true"></i></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong nd-trong">
        <strong>Không có tài khoản nào khớp điều kiện lọc.</strong>
        Thử bỏ bớt từ khoá hoặc chọn “Tất cả” vai trò.
    </asp:Panel>

    <div class="panel-foot nd-foot">
        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
        <p class="ghi-chu mb0">
            <span>Xoá một tài khoản chỉ được khi tài khoản đó <strong>chưa từng mượn
            sách và chưa từng ghi sự kiện nào</strong>. Tài khoản đã có lịch sử thì
            <strong>khoá</strong> — xoá nó sẽ xoá luôn dấu vết ai đã làm những việc
            cũ.</span>
        </p>
    </div>
</section>


</div>

</div>
</asp:Content>
