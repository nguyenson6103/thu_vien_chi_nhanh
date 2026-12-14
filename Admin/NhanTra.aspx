<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="NhanTra.aspx.cs" Inherits="WebApp.Admin.NhanTra" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Nhận trả tài liệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-nhantra">

<div class="adm-head">
    <div>
        <h1>Nhận trả tài liệu</h1>
        <p>Nhận tại: <span class="dam"><asp:Literal ID="ltChiNhanh" runat="server" /></span></p>
    </div>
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
<asp:Panel ID="pnlTim" runat="server" CssClass="nt-quet" DefaultButton="btnTim">
    <div class="o-nhom khong-gian">
        <asp:Label ID="lblMaVach" runat="server" AssociatedControlID="txtMaVach"
                   CssClass="nhan-o">Mã vạch bản sao</asp:Label>
        <div class="nt-quet-hang">
            <span class="nt-o">
                <i class="ph ph-barcode" aria-hidden="true"></i>
                <asp:TextBox ID="txtMaVach" runat="server" CssClass="o-nhap ma-vach"
                             MaxLength="30" placeholder="Ví dụ HN01.00001" autocomplete="off" />
            </span>
            <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary btn-lg" Text="Tra"
                        OnClick="btnTim_Click" CausesValidation="false" />
        </div>
        <span class="goi-y">Quét mã vạch hoặc gõ tay rồi bấm Tra.</span>
    </div>
</asp:Panel>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <span><asp:Literal ID="ltOk" runat="server" /></span>

</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <span><asp:Literal ID="ltLoi" runat="server" /></span>

</asp:Panel>

<asp:Panel ID="pnlKetQua" runat="server" Visible="false" CssClass="nt-grid">
    <section class="panel nt-kq" aria-labelledby="ntTieuDe">
        <div class="panel-head">
            <div>
                <p class="nt-nhan-dau">Bản sao vừa tra</p>
                <h2 id="ntTieuDe"><asp:Literal ID="ltTieuDe" runat="server" /></h2>
            </div>
            <asp:Literal ID="ltNhanTrangThai" runat="server" />
        </div>
        <div class="panel-body">
            <dl class="nt-thongtin">
                <div><dt>Mã vạch</dt>
                    <dd><span class="ma-vach dam"><asp:Literal ID="ltMaVachHien" runat="server" /></span></dd></div>
                <div><dt>Người đang giữ</dt>
                    <dd><asp:Literal ID="ltNguoiGiu" runat="server" /></dd></div>
                <div><dt>Phiếu</dt>
                    <dd><asp:Literal ID="ltSoPhieu" runat="server" /></dd></div>
                <div><dt>Hẹn trả</dt>
                    <dd><asp:Literal ID="ltHenTra" runat="server" /></dd></div>
                <div><dt>Thuộc chi nhánh</dt>
                    <dd><asp:Literal ID="ltChiNhanhGoc" runat="server" /></dd></div>
                <div><dt>Đang ở chi nhánh</dt>
                    <dd><asp:Literal ID="ltChiNhanhHienTai" runat="server" /></dd></div>
                <div><dt>Mượn tại</dt>
                    <dd><asp:Literal ID="ltChiNhanhMuon" runat="server" /></dd></div>
                <div><dt>Nhận trả tại</dt>
                    <dd><%= TenChiNhanhLam %></dd></div>
            </dl>

            <%-- Canh bao TRUOC KHI bam, khong phai sau khi bam.

                 Neu chi nhanh nay khong phai nha cua cuon sach thi viec
                 nhan tra se sinh them mot lenh luan chuyen. Thu thu can
                 biet dieu do truoc de chuan bi dong goi, chu khong phai
                 doc mot thong bao sau khi da xong. --%>
            <asp:Panel ID="pnlSeLuanChuyen" runat="server" Visible="false"
                       CssClass="tb tb-canh mt16">
    <span><asp:Literal ID="ltSeLuanChuyen" runat="server" /></span>

            </asp:Panel>

            <asp:Panel ID="pnlSeCoPhi" runat="server" Visible="false"
                       CssClass="tb tb-loi mt16">
    <span><asp:Literal ID="ltSeCoPhi" runat="server" /></span>

            </asp:Panel>

            <div class="o-nhom mt16">
                <asp:Label ID="lblGhiChu" runat="server" AssociatedControlID="txtGhiChu"
                           CssClass="nhan-o">Ghi chú (không bắt buộc)</asp:Label>
                <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" MaxLength="300"
                             placeholder="Ví dụ: bìa bị bong, độc giả báo mất trang 12..."
                             data-enter="khong-gui" />
            </div>
        </div>
        <div class="panel-foot nt-nut">
            <div class="hang-nut">
                <asp:Button ID="btnNhanTra" runat="server" CssClass="btn btn-primary btn-lg"
                            Text="Nhận trả cuốn này" OnClick="btnNhanTra_Click"
                            CausesValidation="false" data-mot-lan="1" />
                <asp:HyperLink ID="lnkNhatKy" runat="server" CssClass="btn"
                               Text="Xem nhật ký di chuyển" />
            </div>
            <asp:Button ID="btnBaoMat" runat="server" CssClass="btn btn-do"
                        Text="Ghi nhận bị mất" OnClick="btnBaoMat_Click"
                        CausesValidation="false"
                        OnClientClick="return HoiThucHien('Ghi nhận bản sao này bị mất? Hệ thống sẽ ghi phí làm mất tài liệu.');" />
        </div>
    </section>

    <aside class="panel nt-nhatky" aria-labelledby="ntNhatKy">
        <div class="panel-head">
            <h2 id="ntNhatKy"><i class="ph ph-clock-counter-clockwise" aria-hidden="true"></i>Nhật ký gần đây</h2>
        </div>
        <div class="panel-body">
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
    </aside>
</asp:Panel>

<section class="panel nt-dangmuon" aria-labelledby="ntDangMuon">
    <div class="panel-head">
        <div>
            <h2 id="ntDangMuon">Đang cho mượn tại chi nhánh này</h2>
            <p>Bấm “Tra cuốn này” khi không quét được mã vạch.</p>
        </div>
        <span class="nhan nhan-lam"><asp:Literal ID="ltSoDangMuon" runat="server" /></span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvDangMuon" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvDangMuon_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Mã vạch">
                    <ItemTemplate><span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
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
                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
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

    <asp:Panel ID="pnlKhongCoMuon" runat="server" Visible="false" CssClass="trong nt-trong">
        Chi nhánh này hiện không có bản sao nào đang cho mượn.
    </asp:Panel>
</section>

</div>
</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
<script>
/* Quet lien tuc: sau moi lan tai trang con tro quay ve o ma vach va boi den
   noi dung cu, de lan quet sau ghi de len. Enter trong o nay chi bam "Tra"
   (Panel DefaultButton) - khong bao gio tu nhan tra. */
(function () {
    var o = document.getElementById('<%= txtMaVach.ClientID %>');
    if (!o) return;
    try { o.focus({ preventScroll: true }); } catch (e) { o.focus(); }
    o.select();
})();
</script>
</asp:Content>
