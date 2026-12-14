<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="NhanTra.aspx.cs" Inherits="WebApp.Admin.NhanTra" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Nhận trả tài liệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Nhận trả tài liệu</h1>
        <span class="mo nho">Nhận tại: <asp:Literal ID="ltChiNhanh" runat="server" /></span>
    </div>

    <%-- ==============================================================
         MAN HINH TRUNG TAM CUA DE BAI.

         De bai: "Nguoi doc co the muon va tra tai lieu o cac chi nhanh
         khac nhau cua thu vien."

         Thu thu chi quet ma vach. He thong tu tra loi ba cau:
           - cuon nay dang o cho ai
           - no THUOC chi nhanh nao
           - va neu day KHONG phai nha cua no thi tu tao lenh luan chuyen
         Thu thu khong phai biet, khong phai nho, va khong phai tu tao
         lenh - de ho tu tao thi som muon se co nhung cuon nam lai vinh
         vien o chi nhanh khac.
         ============================================================== --%>
    <asp:Panel ID="pnlTim" runat="server" CssClass="o-hang" DefaultButton="btnTim">
        <div class="o-nhom">
            <asp:Label ID="lblMaVach" runat="server" AssociatedControlID="txtMaVach"
                       CssClass="nhan-o">Mã vạch bản sao</asp:Label>
            <asp:TextBox ID="txtMaVach" runat="server" CssClass="o-nhap ma-vach"
                         MaxLength="30" placeholder="Ví dụ HN01.00001" />
            <span class="goi-y">Quét mã vạch hoặc gõ tay rồi bấm Tra.</span>
        </div>
        <div class="o-nhom khong-gian">
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary" Text="Tra"
                        OnClick="btnTim_Click" CausesValidation="false" />
        </div>
    </asp:Panel>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlKetQua" runat="server" Visible="false">
    <div class="hai-cot">
        <div>
            <div class="the">
                <div class="the-dau">
                    <h2 class="mb0"><asp:Literal ID="ltTieuDe" runat="server" /></h2>
                    <asp:Literal ID="ltNhanTrangThai" runat="server" />
                </div>

                <table class="bang" style="font-size:14px;">
                    <tr><th style="width:170px;">Mã vạch</th>
                        <td><span class="ma-vach dam"><asp:Literal ID="ltMaVachHien" runat="server" /></span></td></tr>
                    <tr><th>Thuộc chi nhánh</th>
                        <td><asp:Literal ID="ltChiNhanhGoc" runat="server" /></td></tr>
                    <tr><th>Đang ở chi nhánh</th>
                        <td><asp:Literal ID="ltChiNhanhHienTai" runat="server" /></td></tr>
                    <tr><th>Người đang giữ</th>
                        <td><asp:Literal ID="ltNguoiGiu" runat="server" /></td></tr>
                    <tr><th>Hẹn trả</th>
                        <td><asp:Literal ID="ltHenTra" runat="server" /></td></tr>
                </table>

                <%-- Canh bao TRUOC KHI bam, khong phai sau khi bam.

                     Neu chi nhanh nay khong phai nha cua cuon sach thi viec
                     nhan tra se sinh them mot lenh luan chuyen. Thu thu can
                     biet dieu do truoc de chuan bi dong goi, chu khong phai
                     doc mot thong bao sau khi da xong. --%>
                <asp:Panel ID="pnlSeLuanChuyen" runat="server" Visible="false"
                           CssClass="tb tb-canh mt16">
                    <asp:Literal ID="ltSeLuanChuyen" runat="server" />
                </asp:Panel>

                <asp:Panel ID="pnlSeCoPhi" runat="server" Visible="false"
                           CssClass="tb tb-loi mt16">
                    <asp:Literal ID="ltSeCoPhi" runat="server" />
                </asp:Panel>

                <div class="o-nhom mt16">
                    <asp:Label ID="lblGhiChu" runat="server" AssociatedControlID="txtGhiChu"
                               CssClass="nhan-o">Ghi chú (không bắt buộc)</asp:Label>
                    <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" MaxLength="300"
                                 placeholder="Ví dụ: bìa bị bong, đọc giả báo mất trang 12..." />
                </div>

                <div class="hang-nut">
                    <asp:Button ID="btnNhanTra" runat="server" CssClass="btn btn-xanh"
                                Text="Nhận trả cuốn này" OnClick="btnNhanTra_Click"
                                CausesValidation="false" data-mot-lan="1" />

                    <asp:Button ID="btnBaoMat" runat="server" CssClass="btn btn-do"
                                Text="Ghi nhận bị mất" OnClick="btnBaoMat_Click"
                                CausesValidation="false"
                                OnClientClick="return HoiThucHien('Ghi nhận bản sao này bị mất? Hệ thống sẽ ghi phí làm mất tài liệu.');" />

                    <asp:HyperLink ID="lnkNhatKy" runat="server" CssClass="btn"
                                   Text="Xem nhật ký di chuyển" />
                </div>
            </div>
        </div>

        <aside>
            <div class="the">
                <div class="khoi-ben">
                    <h3>Nhật ký gần đây</h3>
                    <asp:Repeater ID="rptNhatKy" runat="server">
                        <HeaderTemplate><ul class="dong-thoi-gian"></HeaderTemplate>
                        <ItemTemplate>
                            <li class="<%# HienThi.LopSuKien(Eval("LoaiSuKien")) %>">
                                <strong><%# HienThi.TenSuKien(Eval("LoaiSuKien")) %></strong>
                                <div class="dtg-moc">
                                    <%# HienThi.NgayGio(Eval("ThoiDiem")) %>
                                    · <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %>
                                </div>
                            </li>
                        </ItemTemplate>
                        <FooterTemplate></ul></FooterTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </aside>
    </div>
</asp:Panel>

<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Đang cho mượn tại chi nhánh này</h2>
        <span class="mo nho"><asp:Literal ID="ltSoDangMuon" runat="server" /></span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvDangMuon" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvDangMuon_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Mã vạch">
                    <ItemTemplate><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>
                        <div class="nho mo">thuộc <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhGoc"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# HienThi.NhanTrangThaiBanSao(Eval("TrangThai")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:LinkButton ID="btnChon" runat="server" CssClass="btn btn-nho"
                                        CommandName="Chon"
                                        CommandArgument='<%# Eval("MaVach") %>'
                                        Text="Tra cuốn này" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongCoMuon" runat="server" Visible="false" CssClass="trong">
        Chi nhánh này hiện không có bản sao nào đang cho mượn.
    </asp:Panel>
</div>

</asp:Content>
