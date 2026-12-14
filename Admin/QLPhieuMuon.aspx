<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLPhieuMuon.aspx.cs" Inherits="WebApp.Admin.QLPhieuMuon" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Phiếu mượn</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-phieumuon">

<div class="adm-head">
    <div>
        <h1>Phiếu mượn</h1>
        <p>Tra cứu phiếu của mọi chi nhánh — phiếu lập ở nơi này có thể được trả ở nơi khác.</p>
    </div>
    <div class="hang-nut">
        <a class="btn btn-primary" href="<%= ResolveUrl("~/Admin/LapPhieu.aspx") %>"><i class="ph ph-plus-circle" aria-hidden="true"></i>Lập phiếu mượn</a>
    </div>
</div>

<section class="panel">
    <%-- ==============================================================
         O CHON CHI NHANH HIEN VOI CA THU THU, khong chi voi quan tri.

         Day khong phai mot lo hong: nghiep vu trung tam cua de bai la
         mot phieu lap o chi nhanh nay co the duoc TRA o chi nhanh khac.
         Khoa thu thu vao dung chi nhanh cua ho nghia la khi doc gia mang
         sach den quay, thu thu khong tra cuu duoc to phieu ma ho dang
         cam tren tay.

         XEM DUOC KHONG CO NGHIA LA SUA DUOC. Moi hanh dong - nhan tra,
         huy phieu - deu bi chan theo pham vi chi nhanh trong
         PhieuMuonBLL, khong phai o day.
         ============================================================== --%>
    <div class="toolbar pm-loc" role="search">
        <div class="o-nhom grow o-tim-icon">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Số phiếu, số thẻ hoặc tên độc giả</asp:Label>
            <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap"
                         MaxLength="100" placeholder="Ví dụ PM20260911-0001" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh lập phiếu</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <asp:ListItem Text="Chờ lấy" Value="1" />
                <asp:ListItem Text="Đang mượn" Value="2" />
                <asp:ListItem Text="Đã trả hết" Value="3" />
                <asp:ListItem Text="Đã huỷ" Value="4" />
            </asp:DropDownList>
        </div>

        <div class="pm-qh">
            <asp:CheckBox ID="chkQuaHan" runat="server" Text="Chỉ phiếu quá hạn" CssClass="o-tich" />
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                        Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="pm-tong"><asp:Literal ID="ltTongSo" runat="server" /></div>

    <div class="bang-cuon">
        <asp:GridView ID="gvPhieu" runat="server" CssClass="bang pm-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Số phiếu">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkPhieu" runat="server" CssClass="ma-vach dam pm-so"
                                       NavigateUrl='<%# "~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("SoPhieu"))) %>' />
                        <div class="nho mo"><%# HienThi.Ngay(Eval("NgayMuon")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Độc giả">
                    <ItemTemplate>
                        <span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %></span>
                        <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Lập tại">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhMuon"))) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Hẹn trả">
                    <ItemTemplate>
                        <span class="pm-ngay"><%# HienThi.Ngay(Eval("NgayHenTra")) %></span>
                        <div><%# NhanQuaHan(Eval("CoQuaHan")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Quyển" HeaderStyle-CssClass="phai"
                                   ItemStyle-CssClass="phai">
                    <ItemTemplate>
                        <span class="pm-so-quyen"><%# Eval("SoQuyen") %></span>
                        <div class="nho mo">còn <%# Eval("SoChuaTra") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiPhieu(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkXem" runat="server" CssClass="act"
                                       NavigateUrl='<%# "~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu") %>'
                                       Text="Xem" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong pm-trong">
        <strong>Không tìm thấy phiếu</strong>
        Không có phiếu mượn nào khớp điều kiện lọc.
    </asp:Panel>

    <div class="panel-foot pm-foot"><nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav></div>
</section>

</div>
</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
<script>
    /* Enter trong o tu khoa bam dung nut Tim (ui.js doc data-enter). */
    (function () {
        var o = document.getElementById('<%= txtTuKhoa.ClientID %>');
        if (o) o.setAttribute('data-enter', '<%= btnTim.ClientID %>');
    })();
</script>
</asp:Content>
