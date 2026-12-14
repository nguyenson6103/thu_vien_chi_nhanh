<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLTheDocGia.aspx.cs" Inherits="WebApp.Admin.QLTheDocGia" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Thẻ đọc giả</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Thẻ đọc giả</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="o-hang">
        <div class="o-nhom o-rong">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Số thẻ, tên, email hoặc điện thoại</asp:Label>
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

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                        Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
        </div>
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="the">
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
        <asp:GridView ID="gvThe" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvThe_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Số thẻ">
                    <ItemTemplate>
                        <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></span>
                        <div class="nho mo">cấp <%# HienThi.Ngay(Eval("NgayCap")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đọc giả">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("HoTen"))) %>
                        <div class="nho mo">
                            <%# HienThi.HoacGach(Eval("Email")) %>
                            · <%# HienThi.HoacGach(Eval("DienThoai")) %>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Chi nhánh cấp">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Hạn thẻ">
                    <ItemTemplate><%# HienThi.Ngay(Eval("NgayHetHan")) %></ItemTemplate>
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

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <%-- Ba nut duoi day CHI HIEN VOI THU THU CUA CHINH
                                 CHI NHANH CAP THE. Phep chan that nam trong
                                 TheDocGiaBLL - o day chi an nut cho khoi bam
                                 vo ich. --%>
                            <asp:HyperLink ID="lnkLap" runat="server" CssClass="btn btn-nho"
                                           NavigateUrl='<%# DuongLapPhieu(Eval("SoThe")) %>'
                                           Text="Lập phiếu" />

                            <asp:LinkButton ID="btnGiaHan" runat="server" CssClass="btn btn-nho btn-xanh"
                                            CommandName="GiaHan"
                                            CommandArgument='<%# Eval("MaThe") %>'
                                            Visible='<%# SuaDuoc(Eval("MaChiNhanhCap")) %>'
                                            OnClientClick="return HoiThucHien('Gia hạn thẻ này theo số tháng trong tham số hệ thống?');"
                                            Text="Gia hạn" />

                            <asp:LinkButton ID="btnKhoa" runat="server" CssClass="btn btn-nho btn-do"
                                            CommandName="Khoa"
                                            CommandArgument='<%# Eval("MaThe") %>'
                                            Visible='<%# SuaDuoc(Eval("MaChiNhanhCap")) && Convert.ToInt32(Eval("TrangThai")) == 1 %>'
                                            OnClientClick="return HoiThucHien('Tạm khoá thẻ này? Sách đang mượn vẫn phải trả như thường.');"
                                            Text="Khoá" />

                            <asp:LinkButton ID="btnMo" runat="server" CssClass="btn btn-nho"
                                            CommandName="Mo"
                                            CommandArgument='<%# Eval("MaThe") %>'
                                            Visible='<%# SuaDuoc(Eval("MaChiNhanhCap")) && Convert.ToInt32(Eval("TrangThai")) == 2 %>'
                                            Text="Mở lại" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Không có thẻ đọc giả nào khớp điều kiện lọc.
    </asp:Panel>

    <asp:Literal ID="ltPhanTrang" runat="server" />

    <p class="goi-y mt16 mb0">
        Thẻ đọc giả được cấp <strong>tự động</strong> khi một tài khoản đăng ký
        trên trang công khai — xem <code>sp_User_DangKy</code>. Màn hình này
        không cấp thẻ mới, chỉ khoá, mở lại và gia hạn.
    </p>
</div>

</asp:Content>
