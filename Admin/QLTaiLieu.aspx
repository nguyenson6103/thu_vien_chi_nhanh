<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLTaiLieu.aspx.cs" Inherits="WebApp.Admin.QLTaiLieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tài liệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Tài liệu</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <%-- ==============================================================
         BIEN MUC LA DUNG CHUNG CHO CA HE THONG, khong thuoc chi nhanh
         nao. Mot cuon "Lập trình Web với ASP.NET" la MOT dong tai lieu;
         moi chi nhanh giu bao nhieu ban thi do la viec cua bang ban sao.

         Nen o day khong co o loc chi nhanh, va cung khong co phep chan
         theo chi nhanh: dong tai lieu khong co chi nhanh de chan.
         ============================================================== --%>
    <div class="o-hang">
        <div class="o-nhom o-rong">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Tiêu đề, tác giả hoặc ISBN</asp:Label>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" MaxLength="100" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblLoai" runat="server" AssociatedControlID="ddlLocLoai"
                       CssClass="nhan-o">Loại tài liệu</asp:Label>
            <asp:DropDownList ID="ddlLocLoai" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChuDe" runat="server" AssociatedControlID="ddlLocChuDe"
                       CssClass="nhan-o">Chủ đề</asp:Label>
            <asp:DropDownList ID="ddlLocChuDe" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                        Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
        </div>

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnThem" runat="server" CssClass="btn"
                        Text="Thêm tài liệu" OnClick="btnThem_Click"
                        CausesValidation="false" />
        </div>
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="the" DefaultButton="btnLuu">
    <div class="the-dau">
        <h2 class="mb0"><asp:Literal ID="ltTieuDeForm" runat="server" /></h2>
    </div>

    <asp:HiddenField ID="hdnMa" runat="server" Value="0" />

    <div class="luoi luoi-2">
        <div class="o-nhom">
            <asp:Label ID="lblTieuDe" runat="server" AssociatedControlID="txtTieuDe"
                       CssClass="nhan-o">Tiêu đề *</asp:Label>
            <asp:TextBox ID="txtTieuDe" runat="server" CssClass="o-nhap" MaxLength="250" />
            <asp:RequiredFieldValidator ID="vTieuDe" runat="server" CssClass="loi-o"
                                        ControlToValidate="txtTieuDe" Display="Dynamic"
                                        ValidationGroup="tl"
                                        ErrorMessage="Nhập tiêu đề tài liệu." />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTacGia" runat="server" AssociatedControlID="txtTacGia"
                       CssClass="nhan-o">Tác giả</asp:Label>
            <asp:TextBox ID="txtTacGia" runat="server" CssClass="o-nhap" MaxLength="200" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblISBN" runat="server" AssociatedControlID="txtISBN"
                       CssClass="nhan-o">Mã ISBN</asp:Label>
            <asp:TextBox ID="txtISBN" runat="server" CssClass="o-nhap ma-vach" MaxLength="20" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblNXB" runat="server" AssociatedControlID="txtNXB"
                       CssClass="nhan-o">Nhà xuất bản</asp:Label>
            <asp:TextBox ID="txtNXB" runat="server" CssClass="o-nhap" MaxLength="150" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblNam" runat="server" AssociatedControlID="txtNam"
                       CssClass="nhan-o">Năm xuất bản</asp:Label>
            <asp:TextBox ID="txtNam" runat="server" CssClass="o-nhap" MaxLength="4" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblFormLoai" runat="server" AssociatedControlID="ddlLoai"
                       CssClass="nhan-o">Loại tài liệu *</asp:Label>
            <asp:DropDownList ID="ddlLoai" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblFormChuDe" runat="server" AssociatedControlID="ddlChuDe"
                       CssClass="nhan-o">Chủ đề</asp:Label>
            <asp:DropDownList ID="ddlChuDe" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblBia" runat="server" AssociatedControlID="fuBia"
                       CssClass="nhan-o">Ảnh bìa (JPG/PNG, tối đa 2 MB)</asp:Label>
            <asp:FileUpload ID="fuBia" runat="server" CssClass="o-nhap" />
            <asp:Literal ID="ltBiaHienTai" runat="server" />
        </div>
    </div>

    <div class="o-nhom">
        <asp:Label ID="lblTomTat" runat="server" AssociatedControlID="txtTomTat"
                   CssClass="nhan-o">Tóm tắt</asp:Label>
        <%-- MaxLength PHAI KHOP muc cat cua TaiLieuBLL.Luu (1000 ky tu).
             De 2000 o day thi nguoi dung go 1500 ky tu, bam luu, he thong bao
             "da luu" va am tham cat mat 500 ky tu cuoi - mot loi khong ai
             phat hien ra cho den luc doc lai ban ghi. --%>
        <asp:TextBox ID="txtTomTat" runat="server" CssClass="o-nhap" TextMode="MultiLine"
                     Rows="4" MaxLength="1000" data-dem="demTomTat" />
        <span id="demTomTat" class="nho mo"></span>
    </div>

    <div class="o-nhom">
        <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true"
                      Text="Hiện trong tra cứu công khai" />
    </div>

    <div class="hang-nut">
        <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary" Text="Lưu"
                    OnClick="btnLuu_Click" ValidationGroup="tl" />
        <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                    OnClick="btnBoQua_Click" CausesValidation="false" />
    </div>
</asp:Panel>

<div class="the">
    <div class="bang-cuon">
        <asp:GridView ID="gvTaiLieu" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvTaiLieu_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkXem" runat="server" CssClass="dam"
                                       NavigateUrl='<%# "~/Pages/ChiTietTaiLieu.aspx?id=" + Eval("MaTaiLieu") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>' />
                        <div class="nho mo">
                            <%# Server.HtmlEncode(Convert.ToString(Eval("TacGia"))) %>
                            · <%# HienThi.HoacGach(Eval("NhaXuatBan")) %>
                            <%# HienThi.HoacGach(Eval("NamXuatBan")) %>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="ISBN">
                    <ItemTemplate><span class="ma-vach nho"><%# HienThi.HoacGach(Eval("MaISBN")) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Loại">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                        <div class="nho mo"><%# HienThi.HoacGach(Eval("TenChuDe")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Bản sao" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate>
                        <%# Eval("SoBanSao") %>
                        <div class="nho mo">kệ: <%# Eval("SoTrenKe") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Công khai">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <asp:HyperLink ID="lnkBanSao" runat="server" CssClass="btn btn-nho"
                                           NavigateUrl='<%# "~/Admin/QLBanSao.aspx?tl=" + Eval("MaTaiLieu") %>'
                                           Text="Bản sao" />

                            <%-- CommandName "Sua" va "Xoa" la gia tri nghiep vu,
                                 khong phai chu tieng Viet de doc - khong them
                                 dau vao chung. --%>
                            <asp:LinkButton ID="btnSua" runat="server" CssClass="btn btn-nho"
                                            CommandName="Sua"
                                            CommandArgument='<%# Eval("MaTaiLieu") %>'
                                            Text="Sửa" />

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="btn btn-nho btn-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaTaiLieu") %>'
                                            OnClientClick="return HoiXoa('tài liệu này');"
                                            Text="Xoá" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Không có tài liệu nào khớp điều kiện lọc.
    </asp:Panel>

    <asp:Literal ID="ltPhanTrang" runat="server" />

    <p class="goi-y mt16 mb0">
        Xoá một tài liệu chỉ được khi nó <strong>chưa có bản sao nào</strong>.
        Muốn ngừng cho mượn mà vẫn giữ lịch sử thì bỏ dấu “Hiện trong tra cứu
        công khai”.
    </p>
</div>

</asp:Content>
