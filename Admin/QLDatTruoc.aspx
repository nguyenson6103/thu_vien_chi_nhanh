<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLDatTruoc.aspx.cs" Inherits="WebApp.Admin.QLDatTruoc" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Đặt trước</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-dattruoc">

<div class="adm-head">
    <div>
        <h1>Lượt đặt trước</h1>
        <p>Hàng đợi theo thứ tự đặt: ai đặt trước được gọi trước, tại chi nhánh độc giả chọn nhận sách.</p>
    </div>
    <div class="hang-nut">
        <asp:Button ID="btnQuet" runat="server" CssClass="btn btn-primary"
                    Text="Quét sách sẵn sàng" OnClick="btnQuet_Click"
                    CausesValidation="false"
                    OnClientClick="return HoiThucHien('Quét lại các lượt đặt trước và đánh dấu lượt nào đã có sách trên kệ?');" />
    </div>
</div>

<%-- ==============================================================
     NUT "QUET SACH SAN SANG" LAM GI:

     Mot luot dat truoc chuyen tu "dang cho" sang "da co sach" khi chi
     nhanh nhan co it nhat mot ban sao tren ke. Su kien lam dieu do xay
     ra la mot cuon sach VE KE - nhan tra hoac nhan luan chuyen - chu
     khong phai mot hanh dong tren man hinh nay.

     sp_DatTruoc_CapNhatSanSang quet lai va danh dau theo THU TU DAT
     (ai dat truoc duoc truoc). Nut nay de thu thu chay tay khi can;
     he thong khong co bo lap lich, va do la mot han che that cua bai
     nay chu khong phai mot thiet ke.

     Ba o KPI dem theo chi nhanh dang loc bang chinh DatTruocBLL.GetPaged
     (chi lay tongSo) - khong them truy van moi.
     ============================================================== --%>
<div class="kpi-grid k3 dt-kpi">
    <a class="kpi k-xanh dt-kpi-san" href="<%= DuongKpi(2) %>">
        <span class="kpi-ico"><i class="ph ph-bell-ringing" aria-hidden="true"></i></span>
        <span class="kpi-value"><%= SoCoSach %></span>
        <span class="kpi-label">Đã có sách, mời đến lấy</span>
        <span class="kpi-sub">Cần báo độc giả đến chi nhánh nhận</span>
    </a>
    <a class="kpi k-tim" href="<%= DuongKpi(1) %>">
        <span class="kpi-ico"><i class="ph ph-hourglass" aria-hidden="true"></i></span>
        <span class="kpi-value"><%= SoDangCho %></span>
        <span class="kpi-label">Đang chờ</span>
        <span class="kpi-sub">Chưa đến lượt hoặc chưa có cuốn trên kệ</span>
    </a>
    <a class="kpi k-lam" href="<%= DuongKpi(3) %>">
        <span class="kpi-ico"><i class="ph ph-clipboard-text" aria-hidden="true"></i></span>
        <span class="kpi-value"><%= SoThanhPhieu %></span>
        <span class="kpi-label">Đã thành phiếu mượn</span>
        <span class="kpi-sub">Độc giả đã đến lấy sách</span>
    </a>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- Khu "mời đến lấy": cac luot DA CO SACH theo chi nhanh dang loc, de
     thu thu goi nguoi doc. Chi hien khi o loc trang thai la "Tat ca" va
     co it nhat mot luot; loc "Da co sach" thi bang ben duoi da la danh
     sach nay. Lien he lay tu chinh ban ghi dat truoc. --%>
<asp:PlaceHolder ID="phSanSang" runat="server" Visible="false">
<section class="dt-san" aria-labelledby="dtSanH">
    <div class="dt-san-dau">
        <h2 id="dtSanH"><i class="ph ph-bell-ringing" aria-hidden="true"></i> Đã có sách, mời đến lấy</h2>
        <a class="act" href="<%= DuongKpi(2) %>">Xem tất cả <i class="ph ph-arrow-right" aria-hidden="true"></i></a>
    </div>
    <div class="dt-san-luoi">
        <asp:Repeater ID="rptSanSang" runat="server">
            <ItemTemplate>
                <article class="dt-san-the">
                    <%# HienThi.Bia(null, Eval("TieuDe"), null, null, Eval("MaTaiLieu"), true) %>
                    <div class="dt-san-noi">
                        <p class="dt-san-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></p>
                        <p class="dt-san-dg"><%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %>
                            <span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></span></p>
                        <p class="dt-san-lh"><%# LienHe(Eval("DienThoai"), Eval("Email")) %></p>
                        <p class="dt-san-han"><i class="ph ph-map-pin" aria-hidden="true"></i>
                            <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhLay"))) %>
                            · hạn <strong><%# HienThi.Ngay(Eval("NgayHetHieuLuc")) %></strong></p>
                        <a class="btn btn-nho btn-xanh" href='<%# ResolveUrl(DuongLapPhieu(Eval("SoThe"))) %>'>Lập phiếu</a>
                    </div>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</section>
</asp:PlaceHolder>

<div class="panel">
    <div class="toolbar">
        <div class="o-nhom grow">
            <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                       CssClass="nhan-o">Chi nhánh nhận sách</asp:Label>
            <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="Loc_Changed" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblTrangThai" runat="server" AssociatedControlID="ddlTrangThai"
                       CssClass="nhan-o">Trạng thái</asp:Label>
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-chon"
                              AutoPostBack="true" OnSelectedIndexChanged="Loc_Changed">
                <asp:ListItem Text="— Tất cả —" Value="0" />
                <%-- Thu tu gia tri PHAI khop HienThi.NhanTrangThaiDatTruoc:
                     1 dang cho, 2 da co sach, 3 da thanh phieu, 4 het hieu
                     luc, 5 da huy. Dao 4 va 5 thi o loc va nhan hien tren
                     bang se noi hai chuyen khac nhau ma khong bao loi. --%>
                <asp:ListItem Text="Đang chờ" Value="1" />
                <asp:ListItem Text="Đã có sách" Value="2" />
                <asp:ListItem Text="Đã thành phiếu mượn" Value="3" />
                <asp:ListItem Text="Hết hiệu lực" Value="4" />
                <asp:ListItem Text="Đã huỷ" Value="5" />
            </asp:DropDownList>
        </div>

        <span class="dt-tong"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvDatTruoc" runat="server" CssClass="bang dt-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvDatTruoc_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Thứ tự" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><span class="dt-thutu"><%# ThuTu(Eval("ViTri")) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <div class="dt-tl">
                            <%# HienThi.Bia(null, Eval("TieuDe"), Eval("TacGia"), null, Eval("MaTaiLieu"), true) %>
                            <div>
                                <asp:HyperLink ID="lnkTaiLieu" runat="server"
                                               NavigateUrl='<%# "~/Pages/ChiTietTaiLieu.aspx?id=" + Eval("MaTaiLieu") %>'
                                               Text='<%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>' />
                                <div class="nho mo dt-tg"><%# Server.HtmlEncode(Convert.ToString(Eval("TacGia"))) %></div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Độc giả">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %>
                        <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Nhận tại">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhLay"))) %>
                        <div class="nho mo">trên kệ: <%# Eval("SoTrenKeChiNhanhLay") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đặt ngày">
                    <ItemTemplate>
                        <span class="nowrap"><%# HienThi.Ngay(Eval("NgayDat")) %></span>
                        <div class="nho mo nowrap">hạn <%# HienThi.Ngay(Eval("NgayHetHieuLuc")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <%# Convert.ToInt32(Eval("TrangThai")) == 2 ? "<span class=\"dt-dau-san\" hidden></span>" : "" %>
                        <%# HienThi.NhanTrangThaiDatTruoc(Eval("TrangThai")) %>
                        <%# NhanThieuSach(Eval("TrangThai"), Eval("SoTrenKeChiNhanhLay")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <ItemTemplate>
                        <div class="hang-nut dt-nut">
                            <%-- "Lap phieu" mo san man hinh lap phieu kem so
                                 the, de thu thu khong phai go lai. --%>
                            <asp:HyperLink ID="lnkLap" runat="server" CssClass="btn btn-nho btn-xanh"
                                           NavigateUrl='<%# DuongLapPhieu(Eval("SoThe")) %>'
                                           Visible='<%# Convert.ToInt32(Eval("TrangThai")) == 2 %>'
                                           Text="Lập phiếu" />

                            <asp:LinkButton ID="btnHuy" runat="server" CssClass="btn btn-nho btn-do"
                                            CommandName="Huy"
                                            CommandArgument='<%# Eval("MaDatTruoc") %>'
                                            Visible='<%# HuyDuoc(Eval("TrangThai")) %>'
                                            OnClientClick="return HoiThucHien('Huỷ lượt đặt trước này?');"
                                            Text="Huỷ" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong dt-trong">
        <strong>Không có lượt đặt trước nào khớp điều kiện lọc.</strong>
        Thử chọn chi nhánh hoặc trạng thái khác.
    </asp:Panel>

    <div class="panel-foot">
        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
    </div>
</div>

</div>
</asp:Content>
