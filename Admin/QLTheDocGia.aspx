<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLTheDocGia.aspx.cs" Inherits="WebApp.Admin.QLTheDocGia" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Thẻ độc giả</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="pg-thedocgia">

<div class="adm-head">
    <div>
        <h1>Thẻ độc giả</h1>
        <p>Một thẻ dùng được ở mọi chi nhánh. Khoá, mở lại và gia hạn chỉ do thủ
           thư của chi nhánh đã cấp thẻ thực hiện.</p>
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="panel">
    <asp:Panel ID="pnlTim" runat="server" CssClass="toolbar" DefaultButton="btnTim">
        <div class="o-nhom grow o-tim-icon">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Số thẻ, tên, email hoặc điện thoại</asp:Label>
            <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap"
                         MaxLength="100" placeholder="Ví dụ HN01-000006" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh cấp thẻ</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <asp:ListItem Text="Đang dùng" Value="1" />
                <asp:ListItem Text="Tạm khoá" Value="2" />
                <asp:ListItem Text="Hết hạn" Value="3" />
            </asp:DropDownList>
        </div>

        <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                    Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
    </asp:Panel>

    <%-- ==============================================================
         HAI COT NOI HAI CHUYEN KHAC NHAU, va can ca hai:

         "Trạng thái" la con so LUU trong tblTheDocGia.
         "Dùng được"  la ket qua cua fn_TheConHieuLuc - tinh ca han the VA
                      viec tai khoan co bi khoa hay khong.

         Mot the co the o trang thai "Đang dùng" ma van khong dung duoc, vi
         da qua ngay het han hoac tai khoan bi khoa. Hien mot cot thoi thi
         thu thu se noi voi doc gia mot cau sai.
         ============================================================== --%>
    <div class="bang-cuon">
        <asp:GridView ID="gvThe" runat="server" CssClass="bang the-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvThe_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Số thẻ">
                    <ItemTemplate>
                        <span class="ma-vach dam nowrap"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></span>
                        <div class="nho mo nowrap">cấp <%# HienThi.Ngay(Eval("NgayCap")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Độc giả">
                    <ItemTemplate>
                        <span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("HoTen"))) %></span>
                        <div class="nho mo the-lienhe">
                            <%# HienThi.HoacGach(Eval("Email")) %>
                            · <%# HienThi.HoacGach(Eval("DienThoai")) %>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Chi nhánh cấp">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Hạn thẻ">
                    <ItemTemplate><span class="nowrap"><%# HienThi.Ngay(Eval("NgayHetHan")) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đang giữ" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# Eval("SoDangMuon") %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiThe(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Dùng được">
                    <ItemTemplate>
                        <%# HienThi.NhanTheConHieuLuc(Eval("ConHieuLuc")) %>
                        <%# NhanTaiKhoanKhoa(Eval("TaiKhoanMo")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <HeaderTemplate><span class="sr-only">Thao tác</span></HeaderTemplate>
                    <ItemTemplate>
                        <div class="acts">
                            <%-- Ba nut duoi day CHI HIEN VOI THU THU CUA CHINH
                                 CHI NHANH CAP THE. Phep chan that nam trong
                                 TheDocGiaBLL - o day chi an nut cho khoi bam
                                 vo ich. --%>
                            <asp:HyperLink ID="lnkLap" runat="server" ToolTip="Lập phiếu" CssClass="act"
                                           NavigateUrl='<%# DuongLapPhieu(Eval("SoThe")) %>'><i class="ph ph-file-text" aria-hidden="true"></i><span>Lập phiếu</span></asp:HyperLink>

                            <asp:LinkButton ID="btnGiaHan" runat="server" ToolTip="Gia hạn" CssClass="act"
                                            CommandName="GiaHan"
                                            CommandArgument='<%# Eval("MaThe") %>'
                                            Visible='<%# SuaDuoc(Eval("MaChiNhanhCap")) %>'
                                            OnClientClick="return HoiThucHien('Gia hạn thẻ này theo số tháng trong tham số hệ thống?');"><i class="ph ph-calendar-plus" aria-hidden="true"></i><span>Gia hạn</span></asp:LinkButton>

                            <asp:LinkButton ID="btnKhoa" runat="server" ToolTip="Khoá" CssClass="act act-do"
                                            CommandName="Khoa"
                                            CommandArgument='<%# Eval("MaThe") %>'
                                            Visible='<%# SuaDuoc(Eval("MaChiNhanhCap")) && Convert.ToInt32(Eval("TrangThai")) == 1 %>'
                                            OnClientClick="return HoiThucHien('Tạm khoá thẻ này? Sách đang mượn vẫn phải trả như thường.');"><i class="ph ph-lock-simple" aria-hidden="true"></i><span>Khoá</span></asp:LinkButton>

                            <asp:LinkButton ID="btnMo" runat="server" ToolTip="Mở lại" CssClass="act"
                                            CommandName="Mo"
                                            CommandArgument='<%# Eval("MaThe") %>'
                                            Visible='<%# SuaDuoc(Eval("MaChiNhanhCap")) && Convert.ToInt32(Eval("TrangThai")) == 2 %>'><i class="ph ph-lock-simple-open" aria-hidden="true"></i><span>Mở lại</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <strong>Không có thẻ độc giả nào khớp điều kiện lọc.</strong>
        Thử tìm theo số thẻ đầy đủ hoặc bỏ bớt bộ lọc.
    </asp:Panel>

    <div class="panel-foot">
        <span><asp:Literal ID="ltTongSo" runat="server" /></span>
        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
    </div>
</div>

<p class="ghi-chu">
    <span>Thẻ độc giả được cấp <strong>tự động</strong> khi một tài khoản đăng ký
        trên trang công khai — xem <code>sp_User_DangKy</code>. Màn hình này
        không cấp thẻ mới, chỉ khoá, mở lại và gia hạn.</span>
</p>

</div>

</asp:Content>
