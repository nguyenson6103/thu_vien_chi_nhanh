<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLBanSao.aspx.cs" Inherits="WebApp.Admin.QLBanSao" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Kho bản sao</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-bansao">

<div class="adm-head">
    <div>
        <h1>Kho bản sao</h1>
        <p>Mỗi dòng là <strong>một cuốn sách vật lý</strong> có mã vạch riêng. Một đầu sách
           trong <a href="<%= ResolveUrl("~/Admin/QLTaiLieu.aspx") %>">Tài liệu</a> có thể
           có nhiều bản sao, nằm ở nhiều chi nhánh.</p>
    </div>
    <div class="hang-nut">
        <asp:Button ID="btnThem" runat="server" CssClass="btn btn-primary"
                    Text="Nhập kho" OnClick="btnThem_Click"
                    CausesValidation="false" />
    </div>
</div>

<asp:Panel ID="pnlLocTaiLieu" runat="server" Visible="false" CssClass="tb tb-tin">
    <span>
        Đang xem <strong>toàn bộ bản sao của một tài liệu</strong>:
        <asp:Literal ID="ltTenTaiLieu" runat="server" />.
        <asp:HyperLink ID="lnkBoLoc" runat="server" NavigateUrl="~/Admin/QLBanSao.aspx"
                       Text="Xem cả kho" />
    </span>
</asp:Panel>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="panel bs-form" DefaultButton="btnLuu">
    <div class="panel-head">
        <div>
            <h2>Nhập kho bản sao mới</h2>
            <p>Nhập vào: <asp:Literal ID="ltChiNhanhNhap" runat="server" /></p>
        </div>
    </div>

    <div class="panel-body">
        <div class="form-grid">
            <div class="o-nhom">
                <asp:Label ID="lblFormTaiLieu" runat="server" AssociatedControlID="ddlTaiLieu"
                           CssClass="nhan-o">Tài liệu *</asp:Label>
                <asp:DropDownList ID="ddlTaiLieu" runat="server" CssClass="o-chon" />
            </div>

            <div class="o-nhom">
                <asp:Label ID="lblMaVach" runat="server" AssociatedControlID="txtMaVach"
                           CssClass="nhan-o">Mã vạch *</asp:Label>
                <asp:TextBox ID="txtMaVach" runat="server" CssClass="o-nhap ma-vach"
                             MaxLength="30" placeholder="Ví dụ HN01.00021" />
                <asp:RequiredFieldValidator ID="vMaVach" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtMaVach" Display="Dynamic"
                                            ValidationGroup="bs"
                                            ErrorMessage="Nhập mã vạch dán trên cuốn sách." />
                <span class="goi-y">Chữ in hoa, số, dấu chấm và gạch ngang.</span>
            </div>

            <div class="o-nhom o-rong">
                <asp:Label ID="lblTinhTrang" runat="server" AssociatedControlID="txtTinhTrang"
                           CssClass="nhan-o">Tình trạng sách</asp:Label>
                <asp:TextBox ID="txtTinhTrang" runat="server" CssClass="o-nhap" MaxLength="100"
                             placeholder="Ví dụ: bìa hơi sờn, thiếu trang 12..." />
            </div>
        </div>

        <p class="ghi-chu mb0">
            <span>Nhập kho ghi luôn một sự kiện <strong>“Nhập kho”</strong> vào sổ sự
            kiện, nên cuốn sách có nhật ký ngay từ dòng đầu tiên. Không có màn hình
            nào sửa được mã vạch sau khi nhập — mã vạch là con số dán trên bìa.</span>
        </p>
    </div>

    <div class="panel-foot">
        <span>Trường có dấu * là bắt buộc.</span>
        <div class="hang-nut">
            <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoQua_Click" CausesValidation="false" />
            <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary"
                        Text="Nhập kho" OnClick="btnLuu_Click" ValidationGroup="bs" />
        </div>
    </div>
</asp:Panel>

<div class="panel">
    <%-- ==============================================================
         O LOC "Đang ở chi nhánh" LOC THEO VI TRI HIEN TAI, khong theo chi
         nhanh goc. Do la con so ma thu thu can: "toi dang giu bao nhieu
         cuon", ke ca sach cua noi khac dang nam tren ke cua toi.

         Muon biet "sach cua chi nhanh toi dang o dau" thi xem cot "Thuộc /
         Đang ở" trong bang duoi - hai chi nhanh khac nhau la mot cuon dang
         di xa nha.
         ============================================================== --%>
    <asp:Panel ID="pnlTim" runat="server" CssClass="toolbar" DefaultButton="btnTim">
        <div class="o-nhom grow o-tim-icon">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Mã vạch hoặc tiêu đề</asp:Label>
            <i class="ph ph-barcode" aria-hidden="true"></i>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap ma-vach"
                         MaxLength="100" placeholder="Ví dụ HN01.00003" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Đang ở chi nhánh</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <asp:ListItem Text="Trên kệ" Value="1" />
                <asp:ListItem Text="Đang cho mượn" Value="2" />
                <asp:ListItem Text="Đang luân chuyển" Value="3" />
                <asp:ListItem Text="Báo mất" Value="4" />
                <asp:ListItem Text="Đã thanh lý" Value="5" />
            </asp:DropDownList>
        </div>

        <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                    Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
    </asp:Panel>

    <div class="bang-cuon">
        <asp:GridView ID="gvBanSao" runat="server" CssClass="bang bs-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvBanSao_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Mã vạch">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkNhatKy" runat="server" CssClass="bs-mavach ma-vach dam"
                                       NavigateUrl='<%# "~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %>' />
                        <div class="nho mo nowrap">nhập <%# HienThi.Ngay(Eval("NgayNhap")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <div class="bs-dausach">
                            <i class="ph ph-book-open" aria-hidden="true"></i>
                            <div>
                                <a href='<%# ResolveUrl("~/Admin/QLBanSao.aspx?tl=" + Eval("MaTaiLieu")) %>'
                                   class="bs-ten" title="Xem mọi bản sao của đầu sách này"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></a>
                                <div class="nho mo">
                                    <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                                    · <%# HienThi.HoacGach(Eval("TinhTrang")) %>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <%-- COT NAY LA COT QUAN TRONG NHAT CUA DE 6.
                     Hai chi nhanh khac nhau tren cung mot dong nghia la cuon
                     sach dang khong o nha. --%>
                <asp:TemplateField HeaderText="Thuộc / Đang ở">
                    <ItemTemplate>
                        <div class="bs-vitri">
                            <%# ThuocVaDangO(Eval("TenChiNhanhGoc"), Eval("TenChiNhanhHienTai"),
                                             Eval("MaChiNhanhGoc"), Eval("MaChiNhanhHienTai")) %>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <%# HienThi.NhanTrangThaiBanSao(Eval("TrangThai")) %>
                        <div class="nho mo nowrap"><%# HienThi.ThoiGianTuongDoi(Eval("ThoiDiemCuoi")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <HeaderTemplate><span class="sr-only">Thao tác</span></HeaderTemplate>
                    <ItemTemplate>
                        <div class="acts">
                            <a class="act" href='<%# ResolveUrl("~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao")) %>'
                               title="Nhật ký di chuyển"><i class="ph ph-clock-counter-clockwise" aria-hidden="true"></i><span>Nhật ký</span></a>

                            <asp:LinkButton ID="btnMat" runat="server" CssClass="act act-do"
                                            CommandName="BaoMat"
                                            CommandArgument='<%# Eval("MaBanSao") %>'
                                            Visible='<%# XuLyDuoc(Eval("MaChiNhanhHienTai"), Eval("TrangThai")) %>'
                                            OnClientClick="return HoiThucHien('Ghi nhận bản sao này bị mất?');"><i class="ph ph-warning-circle" aria-hidden="true"></i><span>Báo mất</span></asp:LinkButton>

                            <asp:LinkButton ID="btnThanhLy" runat="server" CssClass="act"
                                            CommandName="ThanhLy"
                                            CommandArgument='<%# Eval("MaBanSao") %>'
                                            Visible='<%# XuLyDuoc(Eval("MaChiNhanhHienTai"), Eval("TrangThai")) %>'
                                            OnClientClick="return HoiThucHien('Thanh lý bản sao này? Sách sẽ không cho mượn được nữa.');"><i class="ph ph-archive" aria-hidden="true"></i><span>Thanh lý</span></asp:LinkButton>

                            <%-- KHONG CO NUT XOA O DAY, va do la ket luan chu
                                 khong phai thieu sot. Xem chu thich cua lop
                                 QLBanSao trong tep code-behind: sp_BanSao_Insert
                                 luon ghi mot su kien "Nhap kho", va
                                 sp_BanSao_Delete tu choi moi ban sao da co su
                                 kien - nen mot nut xoa se KHONG BAO GIO chay
                                 duoc. Duong ra dung la thanh ly. --%>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <strong>Không có bản sao nào khớp điều kiện lọc.</strong>
        Thử đổi chi nhánh, trạng thái hoặc xoá từ khoá.
    </asp:Panel>

    <div class="panel-foot">
        <span><asp:Literal ID="ltTongSo" runat="server" /></span>
        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
    </div>
</div>

<p class="ghi-chu">
    <span><strong>Báo mất</strong> và <strong>thanh lý</strong> là ghi thêm một
    sự kiện, không phải sửa dòng bản sao — nhật ký giữ nguyên mọi bước đã
    đi. Một bản sao <strong>không bao giờ bị xoá</strong>: nó đã có nhật ký
    lưu thông từ dòng nhập kho đầu tiên, và xoá nó là xoá luôn lịch sử của
    những phiếu mượn đã tham chiếu tới nó. Cuốn nhập sai hoặc không dùng
    nữa thì <strong>thanh lý</strong>.</span>
</p>

</div>
</asp:Content>
