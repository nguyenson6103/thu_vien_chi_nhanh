<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="ChiTietPhieu.aspx.cs" Inherits="WebApp.Admin.ChiTietPhieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-ctphieu">

<nav class="duong-dan khong-in" aria-label="Đường dẫn">
    <a href="<%= ResolveUrl("~/Admin/Default.aspx") %>">Khu nghiệp vụ</a>
    <i class="ph ph-caret-right" aria-hidden="true"></i>
    <a href="<%= ResolveUrl("~/Admin/QLPhieuMuon.aspx") %>">Phiếu mượn</a>
    <i class="ph ph-caret-right" aria-hidden="true"></i>
    <span class="mono"><asp:Literal ID="ltSoPhieuDuong" runat="server" /></span>
</nav>

<asp:Panel ID="pnlMoi" runat="server" Visible="false" CssClass="tb tb-ok khong-in">
    <span>Đã lập phiếu mượn. Có thể bấm <strong>In phiếu</strong> để độc giả ký nhận.</span>

</asp:Panel>
<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok khong-in">
    <span><asp:Literal ID="ltOk" runat="server" /></span>

</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi khong-in">
    <span><asp:Literal ID="ltLoi" runat="server" /></span>

</asp:Panel>

<section class="panel ct-dau">
    <div class="ct-dau-hang">
        <div>
            <p class="ct-nhan-dau">Phiếu mượn</p>
            <h1><span class="ma-vach"><asp:Literal ID="ltSoPhieu" runat="server" /></span></h1>
            <div class="ct-trangthai"><asp:Literal ID="ltNhanTrangThai" runat="server" /></div>
        </div>
        <div class="hang-nut khong-in">
            <a class="btn btn-primary" href="#" onclick="return InTrang();"><i class="ph ph-printer" aria-hidden="true"></i>In phiếu</a>
            <asp:HyperLink ID="lnkNhanTra" runat="server" CssClass="btn"
                           Text="Sang màn hình nhận trả" />
            <asp:Button ID="btnHuyPhieu" runat="server" CssClass="btn btn-do"
                        Text="Huỷ phiếu" OnClick="btnHuyPhieu_Click"
                        CausesValidation="false" Visible="false"
                        OnClientClick="return HoiThucHien('Huỷ phiếu này? Tài liệu sẽ được trả về kệ.');" />
        </div>
    </div>

    <dl class="ct-tomtat">
        <div><dt>Độc giả</dt>
            <dd class="dam"><asp:Literal ID="ltDocGia" runat="server" /></dd></div>
        <div><dt>Số thẻ</dt>
            <dd><span class="ma-vach"><asp:Literal ID="ltSoThe" runat="server" /></span></dd></div>
        <div><dt>Mượn tại</dt>
            <dd><asp:Literal ID="ltChiNhanhMuon" runat="server" /></dd></div>
        <div><dt>Ngày mượn</dt>
            <dd><asp:Literal ID="ltNgayMuon" runat="server" /></dd></div>
        <div><dt>Hẹn trả</dt>
            <dd><asp:Literal ID="ltHenTra" runat="server" /></dd></div>
        <div><dt>Số quyển</dt>
            <dd><asp:Literal ID="ltSoQuyen" runat="server" /></dd></div>
    </dl>

    <asp:Panel ID="pnlGhiChu" runat="server" Visible="false" CssClass="tb tb-tin ct-ghichu">
        <span><strong>Ghi chú:</strong> <asp:Literal ID="ltGhiChu" runat="server" /></span>
    </asp:Panel>
</section>

<div class="ct-grid">
    <section class="panel ct-dong" aria-labelledby="ctTaiLieu">
        <div class="panel-head">
            <h2 id="ctTaiLieu">Tài liệu trong phiếu</h2>
        </div>

        <div class="bang-cuon">
            <asp:GridView ID="gvChiTiet" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true" OnRowCommand="gvChiTiet_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Mã vạch">
                        <ItemTemplate><span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Tài liệu">
                        <ItemTemplate>
                            <%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>
                            <div class="nho mo">
                                <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                                · thuộc <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhGoc"))) %>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Hẹn trả">
                        <ItemTemplate>
                            <span class="ct-ngay"><%# HienThi.Ngay(Eval("NgayHenTra")) %></span>
                            <div><%# HienThi.NhanTre(Eval("SoNgayTre")) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Gia hạn" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="mono"><%# Eval("SoLanGiaHan") %> / <%# Eval("GiaHanToiDa") %></span></ItemTemplate>
                    </asp:TemplateField>

                    <%-- ==================================================
                         COT "TRA TAI" - cot the hien nghiep vu cua de bai.

                         No co the KHAC cot "Muon tai" o dau phieu. Dat hai
                         cot canh nhau tren cung mot to phieu la cach ngan
                         nhat de nguoi cham bai thay duoc dieu de bai yeu cau.
                         ================================================== --%>
                    <asp:TemplateField HeaderText="Trả tại">
                        <ItemTemplate>
                            <%# TraTai(Eval("TenChiNhanhTra"), Eval("NgayTra")) %>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate><%# HienThi.NhanTrangThaiChiTiet(Eval("TrangThai")) %></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Phí" ItemStyle-CssClass="phai"
                                       HeaderStyle-CssClass="phai">
                        <ItemTemplate>
                            <%# NhanPhi(Eval("PhiTre"), Eval("DaThuPhi")) %>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderStyle-CssClass="khong-in td-acts"
                                       ItemStyle-CssClass="khong-in td-acts">
                        <ItemTemplate>
                            <asp:LinkButton ID="btnNhanTra" runat="server" CssClass="btn btn-nho btn-soft"
                                            CommandName="NhanTra"
                                            CommandArgument='<%# Eval("MaChiTiet") %>'
                                            Visible='<%# Convert.ToInt32(Eval("TrangThai")) == 1 %>'
                                            Text="Nhận trả" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <%-- Chu ky nguoi nhan - CHI HIEN KHI IN.
             Tren man hinh thi khoi nay vo nghia; tren to phieu giay thi no la
             thu duy nhat chung minh doc gia da nhan sach. --%>
        <div class="chi-in">
            <div class="ct-ky">
                <div>
                    Thủ thư<br /><br /><br />
                    <asp:Literal ID="ltNguoiLap" runat="server" />
                </div>
                <div>
                    Người nhận tài liệu<br /><br /><br />
                    <asp:Literal ID="ltTenKy" runat="server" />
                </div>
            </div>
        </div>
    </section>

    <%-- Dien bien phieu: dung lai ngay muon va ngay tra / noi tra cua tung
         dong vua doc o tren - khong co bang lich su rieng nao. --%>
    <aside class="panel ct-dienbien khong-in" aria-labelledby="ctDienBien">
        <div class="panel-head">
            <h2 id="ctDienBien"><i class="ph ph-clock-counter-clockwise" aria-hidden="true"></i>Diễn biến phiếu</h2>
        </div>
        <div class="panel-body">
            <ul class="dong-thoi-gian">
                <li class="sk-lam">
                    <strong>Lập phiếu, cho mượn</strong>
                    <div class="dtg-moc"><%= DienBienNgayMuon %> · <%= DienBienNoiMuon %></div>
                </li>
                <asp:Repeater ID="rptDienBien" runat="server">
                    <ItemTemplate>
                        <li class="<%# Convert.ToInt32(Eval("TrangThai")) == 3 ? "sk-do" : "sk-xanh" %>">
                            <strong><%# Convert.ToInt32(Eval("TrangThai")) == 3 ? "Báo mất" : "Nhận trả" %>
                                <span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></strong>
                            <asp:PlaceHolder runat="server" Visible='<%# Eval("NgayTra") != null %>'><div class="dtg-moc"><%# HienThi.Ngay(Eval("NgayTra")) %> · <%# HienThi.HoacGach(Eval("TenChiNhanhTra")) %></div></asp:PlaceHolder>
                        </li>
                    </ItemTemplate>
                </asp:Repeater>
            </ul>
        </div>
    </aside>
</div>

</div>
</asp:Content>
