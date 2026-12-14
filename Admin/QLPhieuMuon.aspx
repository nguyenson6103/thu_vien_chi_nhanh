<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLPhieuMuon.aspx.cs" Inherits="WebApp.Admin.QLPhieuMuon" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Phiếu mượn</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Phiếu mượn</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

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
    <div class="o-hang">
        <div class="o-nhom o-rong">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Số phiếu, số thẻ hoặc tên đọc giả</asp:Label>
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

        <div class="o-nhom khong-gian">
            <asp:CheckBox ID="chkQuaHan" runat="server" Text="Chỉ phiếu quá hạn" />
        </div>

        <div class="o-nhom khong-gian">
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                        Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
        </div>
    </div>
</div>

<div class="the">
    <div class="bang-cuon">
        <asp:GridView ID="gvPhieu" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Số phiếu">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkPhieu" runat="server" CssClass="ma-vach dam"
                                       NavigateUrl='<%# "~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("SoPhieu"))) %>' />
                        <div class="nho mo"><%# HienThi.Ngay(Eval("NgayMuon")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đọc giả">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %>
                        <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Lập tại">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhMuon"))) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Hẹn trả">
                    <ItemTemplate>
                        <%# HienThi.Ngay(Eval("NgayHenTra")) %>
                        <div><%# NhanQuaHan(Eval("CoQuaHan")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Quyển" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate>
                        <%# Eval("SoQuyen") %>
                        <div class="nho mo">còn <%# Eval("SoChuaTra") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiPhieu(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkXem" runat="server" CssClass="btn btn-nho"
                                       NavigateUrl='<%# "~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu") %>'
                                       Text="Xem" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Không có phiếu mượn nào khớp điều kiện lọc.
    </asp:Panel>

    <asp:Literal ID="ltPhanTrang" runat="server" />
</div>

</asp:Content>
