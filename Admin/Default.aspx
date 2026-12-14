<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebApp.Admin._Default" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Bảng điều khiển</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Bảng điều khiển</h1>
        <span class="mo nho"><asp:Literal ID="ltPhamVi" runat="server" /></span>
    </div>

    <div class="hang-nut">
        <a class="btn btn-primary" href="<%= ResolveUrl("~/Admin/LapPhieu.aspx") %>">Lập phiếu mượn</a>
        <a class="btn btn-xanh" href="<%= ResolveUrl("~/Admin/NhanTra.aspx") %>">Nhận trả tài liệu</a>
        <a class="btn" href="<%= ResolveUrl("~/Admin/QLBanSao.aspx") %>">Tra mã vạch</a>
    </div>
</div>

<%-- ==================================================================
     BON VIEC CAN LAM. Day khong phai bang thong ke - day la danh sach
     viec, va moi o dan thang toi man hinh xu ly.

     O "cho gui di" va "dang tren duong" la hai o rieng cua de tai nay:
     chung dem nhung cuon sach dang khong o nha. Neu khong ai nhin hai o
     do thi sach se nam lai vinh vien o chi nhanh khac, va danh muc van
     bao chung "co san" - chi la o mot noi ma khong ai ngo.
     ================================================================== --%>
<div class="luoi luoi-4">
    <a class="o-so do" href="<%= ResolveUrl("~/Admin/QLPhieuMuon.aspx?quahan=1") %>">
        <div class="con-so"><asp:Literal ID="ltQuaHan" runat="server" /></div>
        <div class="nhan-so">tài liệu quá hạn chưa trả</div>
    </a>
    <a class="o-so cam" href="<%= ResolveUrl("~/Admin/QLLuanChuyen.aspx?tt=1") %>">
        <div class="con-so"><asp:Literal ID="ltChoGui" runat="server" /></div>
        <div class="nhan-so">chờ gửi đi chi nhánh khác</div>
    </a>
    <a class="o-so" href="<%= ResolveUrl("~/Admin/QLLuanChuyen.aspx?tt=2") %>">
        <div class="con-so"><asp:Literal ID="ltDangDi" runat="server" /></div>
        <div class="nhan-so">đang trên đường, chờ nhận về</div>
    </a>
    <a class="o-so tim" href="<%= ResolveUrl("~/Admin/QLDatTruoc.aspx?tt=2") %>">
        <div class="con-so"><asp:Literal ID="ltDatSanSang" runat="server" /></div>
        <div class="nhan-so">đặt trước đã có sách, chờ đến lấy</div>
    </a>
</div>

<div class="hai-cot">
    <div>
        <div class="the">
            <div class="the-dau">
                <h2 class="mb0">Quá hạn chưa trả</h2>
                <a class="btn btn-nho" href="<%= ResolveUrl("~/Admin/QLPhieuMuon.aspx?quahan=1") %>">Xem tất cả</a>
            </div>

            <div class="bang-cuon">
                <asp:GridView ID="gvQuaHan" runat="server" CssClass="bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderText="Đọc giả">
                            <ItemTemplate>
                                <%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %>
                                <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Tài liệu">
                            <ItemTemplate>
                                <%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>
                                <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Hẹn trả">
                            <ItemTemplate><%# HienThi.Ngay(Eval("NgayHenTra")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Trễ" HeaderStyle-CssClass="giua"
                                           ItemStyle-CssClass="giua">
                            <ItemTemplate><%# HienThi.NhanTre(Eval("SoNgayTre")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Liên lạc">
                            <ItemTemplate>
                                <span class="nho"><%# HienThi.HoacGach(Eval("DienThoai")) %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <asp:Panel ID="pnlKhongQuaHan" runat="server" Visible="false" CssClass="trong">
                Không có tài liệu nào quá hạn.
            </asp:Panel>
        </div>

        <div class="the">
            <div class="the-dau">
                <h2 class="mb0">Luân chuyển đang chạy</h2>
                <a class="btn btn-nho" href="<%= ResolveUrl("~/Admin/QLLuanChuyen.aspx") %>">Xem tất cả</a>
            </div>

            <div class="bang-cuon">
                <asp:GridView ID="gvLuanChuyen" runat="server" CssClass="bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderText="Bản sao">
                            <ItemTemplate>
                                <span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span>
                                <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Chặng">
                            <ItemTemplate><%# HienThi.MuiTen(Eval("TenChiNhanhTu"), Eval("TenChiNhanhDen")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Trạng thái">
                            <ItemTemplate><%# HienThi.NhanTrangThaiLuanChuyen(Eval("TrangThai")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Số ngày" HeaderStyle-CssClass="giua"
                                           ItemStyle-CssClass="giua">
                            <ItemTemplate><%# Eval("SoNgay") %></ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <asp:Panel ID="pnlKhongLuanChuyen" runat="server" Visible="false" CssClass="trong">
                Không có lệnh luân chuyển nào đang chạy.
            </asp:Panel>
        </div>
    </div>

    <aside>
        <div class="the">
            <div class="khoi-ben">
                <h3>Toàn hệ thống</h3>
                <ul class="ds-ben">
                    <li><span class="so"><asp:Literal ID="ltSoChiNhanh" runat="server" /></span> chi nhánh</li>
                    <li><span class="so"><asp:Literal ID="ltSoTaiLieu" runat="server" /></span> đầu tài liệu</li>
                    <li><span class="so"><asp:Literal ID="ltSoBanSao" runat="server" /></span> bản sao</li>
                    <li><span class="so"><asp:Literal ID="ltSoTrenKe" runat="server" /></span> đang trên kệ</li>
                    <li><span class="so"><asp:Literal ID="ltSoDangMuon" runat="server" /></span> đang cho mượn</li>
                    <li><span class="so"><asp:Literal ID="ltSoThe" runat="server" /></span> thẻ đang dùng</li>
                    <li><span class="so"><asp:Literal ID="ltPhiChuaThu" runat="server" /></span> phí chưa thu</li>
                </ul>
            </div>
        </div>

        <%-- ==========================================================
             DOI SOAT BO DEM dat ngay tren man hinh dau tien thu thu mo.

             Bo dem ghi san co the lech ma khong co dau hieu gi: khong
             ngoai le, khong dong nao trong nhat ky, chi la hai con so
             khac nhau o hai man hinh. Dat phep doi soat o day nghia la
             mot cho lech se bi nhin thay ngay, chu khong am tham ton tai.
             ========================================================== --%>
        <div class="the">
            <div class="khoi-ben">
                <h3>Đối soát bộ đếm</h3>
                <asp:Panel ID="pnlKhopHet" runat="server" Visible="false" CssClass="tb tb-ok mb0">
                    Không có chỗ lệch nào giữa bộ đếm ghi sẵn và dữ liệu gốc.
                </asp:Panel>

                <asp:Repeater ID="rptLech" runat="server">
                    <HeaderTemplate>
                        <div class="tb tb-loi">Có chỗ lệch — cần kiểm tra:</div>
                        <ul class="ds-ben">
                    </HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <span class="so"><%# Eval("GiaTriLuu") %> ≠ <%# Eval("GiaTriDung") %></span>
                            <span class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("BoDem"))) %></span>
                            <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("Ten"))) %></div>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
            </div>
        </div>
    </aside>
</div>

</asp:Content>
