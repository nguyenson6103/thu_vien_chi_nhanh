<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLLuanChuyen.aspx.cs" Inherits="WebApp.Admin.QLLuanChuyen" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Luân chuyển giữa các chi nhánh</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-luanchuyen">

<div class="adm-head">
    <div>
        <h1>Luân chuyển giữa các chi nhánh</h1>
        <p>Mỗi lệnh có hai đầu: chi nhánh đang giữ sách bấm “Gửi đi”, chi nhánh đích bấm “Nhận về”.</p>
    </div>
</div>

<%-- ==============================================================
     MOT LENH, HAI DAU, HAI NGUOI BAM.

     "Gửi đi"  : chi nhánh ĐANG GIỮ sách bấm.
     "Nhận về" : chi nhánh ĐÍCH bấm.

     Cho mot nguoi bam ca hai thi con so "dang tren duong" tro thanh
     vo nghia, va khong ai biet cuon sach thuc su o dau. Phep chan
     nam trong LuanChuyenBLL; o day chi an/hien nut cho khoi bam vo ich.

     Ba o KPI dem theo chi nhanh dang loc (bo qua o loc trang thai) bang
     chinh LuanChuyenBLL.GetPaged - khong them truy van moi.
     ============================================================== --%>
<div class="kpi-grid k3 lc-kpi">
    <a class="kpi k-cam" href="<%= DuongKpi(1) %>">
        <span class="kpi-ico"><i class="ph ph-package" aria-hidden="true"></i></span>
        <span class="kpi-value"><%= SoChoGui %></span>
        <span class="kpi-label">Chờ gửi</span>
        <span class="kpi-sub">Đã có lệnh, sách còn ở chi nhánh gửi</span>
    </a>
    <a class="kpi k-lam" href="<%= DuongKpi(2) %>">
        <span class="kpi-ico"><i class="ph ph-truck" aria-hidden="true"></i></span>
        <span class="kpi-value"><%= SoDangDi %></span>
        <span class="kpi-label">Đang vận chuyển</span>
        <span class="kpi-sub">Đã gửi đi, chi nhánh đích chưa nhận</span>
    </a>
    <a class="kpi k-xanh" href="<%= DuongKpi(3) %>">
        <span class="kpi-ico"><i class="ph ph-check-circle" aria-hidden="true"></i></span>
        <span class="kpi-value"><%= SoDaNhan %></span>
        <span class="kpi-label">Đã nhận</span>
        <span class="kpi-sub">Sách đã lên kệ tại chi nhánh đích</span>
    </a>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- ==================================================================
     TU TAO LENH DIEU SACH.

     Lenh tu dong chi lo mot chieu: dua sach VE NHA sau khi no duoc tra o
     chi nhanh khac. Chieu con lai - mot chi nhanh co luot dat truoc dang
     cho nhung het sach tren ke, trong khi chi nhanh khac con - thi may
     khong quyet dinh duoc nen dieu quyen nao, va phai co nguoi chon.

     Bieu mau nay chi hien voi THU THU: chi nhanh dang giu sach la ben
     phai dong goi va mang di. Quan tri vien khong thuoc chi nhanh nao
     nen khong co sach de dieu.
     ================================================================== --%>
<asp:Panel ID="pnlTao" runat="server" Visible="false" CssClass="panel lc-tao"
           DefaultButton="btnTao">
    <div class="panel-head">
        <div>
            <h2>Điều một cuốn sang chi nhánh khác</h2>
            <p>Quét hoặc gõ mã vạch, chọn chi nhánh đích rồi tạo lệnh.</p>
        </div>
        <span class="nhan-chinhanh">Đang ở: <asp:Literal ID="ltChiNhanhToi" runat="server" /></span>
    </div>

    <div class="panel-body">
        <div class="lc-tao-luoi">
            <div class="o-nhom">
                <asp:Label ID="lblMaVach" runat="server" AssociatedControlID="txtMaVach"
                           CssClass="nhan-o">Mã vạch cuốn cần điều *</asp:Label>
                <asp:TextBox ID="txtMaVach" runat="server" CssClass="o-nhap ma-vach"
                             MaxLength="30" placeholder="Ví dụ HN01.00003" />
                <asp:RequiredFieldValidator ID="vMaVach" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtMaVach" Display="Dynamic"
                                            ValidationGroup="lc"
                                            ErrorMessage="Nhập mã vạch cuốn cần điều." />
            </div>

            <span class="lc-tao-mui" aria-hidden="true"><i class="ph ph-arrow-right"></i></span>

            <div class="o-nhom">
                <asp:Label ID="lblDen" runat="server" AssociatedControlID="ddlDen"
                           CssClass="nhan-o">Điều đến chi nhánh *</asp:Label>
                <asp:DropDownList ID="ddlDen" runat="server" CssClass="o-chon" />
            </div>

            <div class="o-nhom lc-tao-lydo">
                <asp:Label ID="lblGhiChu" runat="server" AssociatedControlID="txtGhiChu"
                           CssClass="nhan-o">Lý do (không bắt buộc)</asp:Label>
                <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" MaxLength="300"
                             placeholder="Ví dụ: đáp ứng lượt đặt trước của thẻ HN02-000003" />
            </div>

            <div class="o-nhom lc-tao-nut">
                <asp:Button ID="btnTao" runat="server" CssClass="btn btn-primary"
                            Text="Tạo lệnh" OnClick="btnTao_Click" ValidationGroup="lc" />
            </div>
        </div>

        <p class="ghi-chu mb0">
            <span>Cuốn sách phải <strong>đang trên kệ tại chi nhánh của bạn</strong> và
            chưa có lệnh nào đang mở. Tạo lệnh <em>chưa</em> làm sách rời kệ — nó
            vẫn cho mượn được cho đến khi có người bấm “Gửi đi”.</span>
        </p>
    </div>
</asp:Panel>

<div class="panel lc-ds">
    <div class="toolbar">
        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="ddlTrangThai_Changed">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <asp:ListItem Text="Chờ gửi" Value="1" />
                <asp:ListItem Text="Đang trên đường" Value="2" />
                <asp:ListItem Text="Đã nhận" Value="3" />
                <asp:ListItem Text="Đã huỷ" Value="4" />
            </asp:DropDownList>
        </div>

        <asp:Panel ID="pnlLocChiNhanh" runat="server" CssClass="o-nhom grow" Visible="false">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh liên quan</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="ddlTrangThai_Changed" />
        </asp:Panel>

        <span class="lc-tong"><i class="ph ph-arrows-left-right" aria-hidden="true"></i>
            <asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="panel-head">
        <div>
            <h2>Danh sách lệnh</h2>
            <p>Thao tác Gửi đi / Nhận về / Huỷ nằm ở dạng bảng.</p>
        </div>
        <div class="tv-tabs" role="tablist" data-tabs="luanchuyen" aria-label="Cách xem">
            <button type="button" class="tv-tab" role="tab" aria-controls="lcBang">
                <i class="ph ph-table" aria-hidden="true"></i> Bảng</button>
            <button type="button" class="tv-tab" role="tab" aria-controls="lcBangKanban">
                <i class="ph ph-kanban" aria-hidden="true"></i> Theo trạng thái</button>
        </div>
    </div>

    <div id="lcBang" class="tv-tabpanel" role="tabpanel">
        <div class="bang-cuon">
            <asp:GridView ID="gvLuanChuyen" runat="server" CssClass="bang lc-bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true" OnRowCommand="gvLuanChuyen_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Bản sao">
                        <ItemTemplate>
                            <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span>
                            <div class="lc-tieude"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></div>
                            <div class="nho mo">Lệnh <span class="mono">#<%# Eval("MaLuanChuyen") %></span></div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Chặng">
                        <ItemTemplate>
                            <div class="lc-chang">
                                <span class="lc-chang-tu"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhTu"))) %></span>
                                <span class="lc-chang-den"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhDen"))) %></span>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate><%# HienThi.NhanTrangThaiLuanChuyen(Eval("TrangThai")) %></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Tạo">
                        <ItemTemplate>
                            <span class="nho"><%# HienThi.Ngay(Eval("NgayTao")) %></span>
                            <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("NguoiTaoTen"))) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Gửi / Nhận">
                        <ItemTemplate>
                            <dl class="lc-moc">
                                <dt>Gửi</dt><dd><%# HienThi.Ngay(Eval("NgayGui")) %></dd>
                                <dt>Nhận</dt><dd><%# HienThi.Ngay(Eval("NgayNhan")) %></dd>
                            </dl>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Số ngày" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="mono"><%# Eval("SoNgay") %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Ghi chú">
                        <ItemTemplate><span class="nho mo"><%# HienThi.TomTat(Eval("GhiChu"), 60) %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                        <ItemTemplate>
                            <div class="lc-nut">
                                <%-- Nut hien theo CA trang thai LAN chi nhanh cua
                                     nguoi dang dang nhap: xem ham NutGuiDuoc /
                                     NutNhanDuoc trong code-behind. --%>
                                <asp:LinkButton ID="btnGui" runat="server" CssClass="btn btn-nho btn-primary"
                                                CommandName="GuiDi"
                                                CommandArgument='<%# Eval("MaLuanChuyen") %>'
                                                Visible='<%# NutGuiDuoc(Eval("TrangThai"), Eval("ChiNhanhTu")) %>'
                                                OnClientClick="return HoiThucHien('Xác nhận đã đóng gói và gửi đi?');"><i class="ph ph-paper-plane-tilt" aria-hidden="true"></i> Gửi đi</asp:LinkButton>

                                <asp:LinkButton ID="btnNhan" runat="server" CssClass="btn btn-nho btn-xanh"
                                                CommandName="NhanVe"
                                                CommandArgument='<%# Eval("MaLuanChuyen") %>'
                                                Visible='<%# NutNhanDuoc(Eval("TrangThai"), Eval("ChiNhanhDen")) %>'
                                                OnClientClick="return HoiThucHien('Xác nhận đã nhận được sách và lên kệ?');"><i class="ph ph-tray-arrow-down" aria-hidden="true"></i> Nhận về</asp:LinkButton>

                                <asp:LinkButton ID="btnHuy" runat="server" CssClass="btn btn-nho btn-do"
                                                CommandName="Huy"
                                                CommandArgument='<%# Eval("MaLuanChuyen") %>'
                                                Visible='<%# NutHuyDuoc(Eval("TrangThai"), Eval("ChiNhanhTu")) %>'
                                                OnClientClick="return HoiThucHien('Huỷ lệnh luân chuyển này? Sách sẽ ở lại chi nhánh hiện tại.');"
                                                Text="Huỷ" />

                                <asp:HyperLink ID="lnkNhatKy" runat="server" CssClass="act"
                                               NavigateUrl='<%# "~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao") %>'
                                               Text="Nhật ký" />
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong lc-trong">
            <strong>Không có lệnh luân chuyển nào khớp điều kiện lọc.</strong>
            Đổi trạng thái hoặc chi nhánh ở thanh lọc phía trên.
        </asp:Panel>
    </div>

    <%-- Dang "theo trang thai" CHI LA CACH XEM KHAC cua chinh danh sach o
         bang (cung bo loc, cung trang). Khong keo-tha, khong nut thao tac:
         moi thao tac van nam o dang bang. Lenh da huy khong co cot rieng. --%>
    <div id="lcBangKanban" class="tv-tabpanel" role="tabpanel">
        <div class="lc-kb">
            <section class="lc-kb-cot kb-cam" aria-labelledby="kbH1">
                <h3 id="kbH1" class="lc-kb-dau"><i class="ph ph-package" aria-hidden="true"></i> Chờ gửi
                    <span class="lc-kb-dem"><%= KbChoGui %></span></h3>
                <asp:Repeater ID="rptKbChoGui" runat="server">
                    <ItemTemplate>
                        <article class="lc-kb-the">
                            <div class="lc-kb-ma"><span class="mono">#<%# Eval("MaLuanChuyen") %></span>
                                <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></div>
                            <p class="lc-kb-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></p>
                            <div class="lc-chang">
                                <span class="lc-chang-tu"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhTu"))) %></span>
                                <span class="lc-chang-den"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhDen"))) %></span>
                            </div>
                            <div class="lc-kb-chan">
                                <span>Tạo <%# HienThi.Ngay(Eval("NgayTao")) %></span>
                                <a href='<%# ResolveUrl("~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao")) %>'>Nhật ký</a>
                            </div>
                        </article>
                    </ItemTemplate>
                </asp:Repeater>
                <%= KbChoGui == 0 ? "<p class=\"lc-kb-trong\">Không có lệnh ở đây.</p>" : "" %>
            </section>

            <section class="lc-kb-cot kb-lam" aria-labelledby="kbH2">
                <h3 id="kbH2" class="lc-kb-dau"><i class="ph ph-truck" aria-hidden="true"></i> Đang trên đường
                    <span class="lc-kb-dem"><%= KbDangDi %></span></h3>
                <asp:Repeater ID="rptKbDangDi" runat="server">
                    <ItemTemplate>
                        <article class="lc-kb-the">
                            <div class="lc-kb-ma"><span class="mono">#<%# Eval("MaLuanChuyen") %></span>
                                <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></div>
                            <p class="lc-kb-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></p>
                            <div class="lc-chang">
                                <span class="lc-chang-tu"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhTu"))) %></span>
                                <span class="lc-chang-den"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhDen"))) %></span>
                            </div>
                            <div class="lc-kb-chan">
                                <span>Gửi <%# HienThi.Ngay(Eval("NgayGui")) %> · <%# Eval("SoNgay") %> ngày</span>
                                <a href='<%# ResolveUrl("~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao")) %>'>Nhật ký</a>
                            </div>
                        </article>
                    </ItemTemplate>
                </asp:Repeater>
                <%= KbDangDi == 0 ? "<p class=\"lc-kb-trong\">Không có lệnh ở đây.</p>" : "" %>
            </section>

            <section class="lc-kb-cot kb-xanh" aria-labelledby="kbH3">
                <h3 id="kbH3" class="lc-kb-dau"><i class="ph ph-check-circle" aria-hidden="true"></i> Đã nhận
                    <span class="lc-kb-dem"><%= KbDaNhan %></span></h3>
                <asp:Repeater ID="rptKbDaNhan" runat="server">
                    <ItemTemplate>
                        <article class="lc-kb-the">
                            <div class="lc-kb-ma"><span class="mono">#<%# Eval("MaLuanChuyen") %></span>
                                <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></div>
                            <p class="lc-kb-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></p>
                            <div class="lc-chang">
                                <span class="lc-chang-tu"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhTu"))) %></span>
                                <span class="lc-chang-den"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhDen"))) %></span>
                            </div>
                            <div class="lc-kb-chan">
                                <span>Nhận <%# HienThi.Ngay(Eval("NgayNhan")) %></span>
                                <a href='<%# ResolveUrl("~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao")) %>'>Nhật ký</a>
                            </div>
                        </article>
                    </ItemTemplate>
                </asp:Repeater>
                <%= KbDaNhan == 0 ? "<p class=\"lc-kb-trong\">Không có lệnh ở đây.</p>" : "" %>
            </section>
        </div>
    </div>

    <div class="panel-foot">
        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
        <p class="goi-y mb0">
            Lệnh luân chuyển được <strong>tạo tự động</strong> khi một cuốn được
            trả ở chi nhánh khác chi nhánh nó thuộc về. Chiều còn lại — điều một
            cuốn <em>đi</em> để đáp ứng lượt đặt trước ở nơi khác — thì thủ thư
            tự tạo bằng biểu mẫu ở đầu trang.
        </p>
    </div>
</div>

</div>
</asp:Content>
