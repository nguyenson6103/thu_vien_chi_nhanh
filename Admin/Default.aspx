<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebApp.Admin._Default" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Bảng điều khiển</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-dash">

<div class="adm-head">
    <div>
        <h1>Bảng điều khiển</h1>
        <p class="db-phamvi"><span class="nhan-chinhanh"><asp:Literal ID="ltPhamVi" runat="server" /></span>
            <span>Những việc đang chờ xử lý tại quầy.</span></p>
    </div>
    <div class="hang-nut">
        <a class="btn btn-primary" href="<%= ResolveUrl("~/Admin/LapPhieu.aspx") %>"><i class="ph ph-plus-circle" aria-hidden="true"></i>Lập phiếu mượn</a>
        <a class="btn btn-soft" href="<%= ResolveUrl("~/Admin/NhanTra.aspx") %>"><i class="ph ph-arrow-u-up-left" aria-hidden="true"></i>Nhận trả tài liệu</a>
        <a class="btn" href="<%= ResolveUrl("~/Admin/QLBanSao.aspx") %>"><i class="ph ph-barcode" aria-hidden="true"></i>Tra mã vạch</a>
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
<div class="kpi-grid">
    <a class="kpi k-do" href="<%= ResolveUrl("~/Admin/QLPhieuMuon.aspx?qh=1") %>">
        <span class="kpi-ico"><i class="ph ph-warning-octagon" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltQuaHan" runat="server" /></span>
        <span class="kpi-label">tài liệu quá hạn chưa trả</span>
        <span class="kpi-sub">Liên hệ độc giả, nhắc trả</span>
    </a>
    <a class="kpi k-cam" href="<%= ResolveUrl("~/Admin/QLLuanChuyen.aspx?tt=1") %>">
        <span class="kpi-ico"><i class="ph ph-paper-plane-tilt" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltChoGui" runat="server" /></span>
        <span class="kpi-label">chờ gửi đi chi nhánh khác</span>
        <span class="kpi-sub">Đóng gói và gửi đi</span>
    </a>
    <a class="kpi k-lam" href="<%= ResolveUrl("~/Admin/QLLuanChuyen.aspx?tt=2") %>">
        <span class="kpi-ico"><i class="ph ph-truck" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltDangDi" runat="server" /></span>
        <span class="kpi-label">đang trên đường, chờ nhận về</span>
        <span class="kpi-sub">Xác nhận khi sách tới nơi</span>
    </a>
    <a class="kpi k-tim" href="<%= ResolveUrl("~/Admin/QLDatTruoc.aspx?tt=2") %>">
        <span class="kpi-ico"><i class="ph ph-bookmark-simple" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltDatSanSang" runat="server" /></span>
        <span class="kpi-label">đặt trước đã có sách, chờ đến lấy</span>
        <span class="kpi-sub">Sách đang được giữ tại quầy</span>
    </a>
</div>

<div class="db-grid">
    <div class="db-chinh">
        <section class="panel" aria-labelledby="dbQuaHan">
            <div class="panel-head">
                <div>
                    <h2 id="dbQuaHan">Quá hạn chưa trả</h2>
                    <p>Tám dòng trễ lâu nhất trong phạm vi của bạn.</p>
                </div>
                <a class="btn btn-nho" href="<%= ResolveUrl("~/Admin/QLPhieuMuon.aspx?qh=1") %>">Xem tất cả</a>
            </div>

            <div class="bang-cuon">
                <asp:GridView ID="gvQuaHan" runat="server" CssClass="bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderText="Độc giả">
                            <ItemTemplate>
                                <span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %></span>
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
                            <ItemTemplate><span class="db-ngay"><%# HienThi.Ngay(Eval("NgayHenTra")) %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Trễ">
                            <ItemTemplate><%# HienThi.NhanTre(Eval("SoNgayTre")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Liên lạc">
                            <ItemTemplate>
                                <span class="nho mono"><%# HienThi.HoacGach(Eval("DienThoai")) %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                            <ItemTemplate>
                                <a class="act" href='<%# ResolveUrl("~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu")) %>'
                                   title="Xem phiếu mượn"><i class="ph ph-file-text" aria-hidden="true"></i>Phiếu</a>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <asp:Panel ID="pnlKhongQuaHan" runat="server" Visible="false" CssClass="db-trong">
                <i class="ph ph-check-circle" aria-hidden="true"></i>
                <span>Không có tài liệu nào quá hạn.</span>
            </asp:Panel>
        </section>

        <section class="panel" aria-labelledby="dbLuanChuyen">
            <div class="panel-head">
                <div>
                    <h2 id="dbLuanChuyen">Luân chuyển đang chạy</h2>
                    <p>Sách đang rời chi nhánh gốc: chờ gửi hoặc đang trên đường.</p>
                </div>
                <a class="btn btn-nho" href="<%= ResolveUrl("~/Admin/QLLuanChuyen.aspx") %>">Xem tất cả</a>
            </div>

            <div class="bang-cuon">
                <asp:GridView ID="gvLuanChuyen" runat="server" CssClass="bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderText="Bản sao">
                            <ItemTemplate>
                                <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span>
                                <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Chặng">
                            <ItemTemplate><%# HienThi.MuiTen(Eval("TenChiNhanhTu"), Eval("TenChiNhanhDen")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Trạng thái">
                            <ItemTemplate><%# HienThi.NhanTrangThaiLuanChuyen(Eval("TrangThai")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Số ngày" HeaderStyle-CssClass="phai"
                                           ItemStyle-CssClass="phai">
                            <ItemTemplate><span class="db-so"><%# Eval("SoNgay") %></span></ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <asp:Panel ID="pnlKhongLuanChuyen" runat="server" Visible="false" CssClass="db-trong">
                <i class="ph ph-check-circle" aria-hidden="true"></i>
                <span>Không có lệnh luân chuyển nào đang chạy.</span>
            </asp:Panel>
        </section>

        <%-- Dat truoc da co sach: CUNG danh sach ma NapDatTruoc da doc de dem
             o so lieu ben tren - chi la hien ra thay vi bo di. --%>
        <section class="panel" aria-labelledby="dbDatTruoc">
            <div class="panel-head">
                <div>
                    <h2 id="dbDatTruoc">Đặt trước chờ đến lấy</h2>
                    <p>Sách đã về kệ và đang được giữ cho độc giả.</p>
                </div>
                <a class="btn btn-nho" href="<%= ResolveUrl("~/Admin/QLDatTruoc.aspx?tt=2") %>">Xem tất cả</a>
            </div>

            <asp:Repeater ID="rptDatTruoc" runat="server">
                <HeaderTemplate>
                    <div class="bang-cuon">
                    <table class="bang">
                        <thead><tr><th scope="col">Tài liệu</th><th scope="col">Độc giả</th><th scope="col">Nhận tại</th><th scope="col">Hạn</th></tr></thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></td>
                        <td><span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %></span>
                            <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div></td>
                        <td><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanhLay"))) %></td>
                        <td><span class="db-ngay"><%# HienThi.Ngay(Eval("NgayHetHieuLuc")) %></span></td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></div></FooterTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlKhongDatTruoc" runat="server" Visible="false" CssClass="db-trong">
                <i class="ph ph-check-circle" aria-hidden="true"></i>
                <span>Không có lượt đặt trước nào đang chờ đến lấy.</span>
            </asp:Panel>
        </section>
    </div>

    <aside class="db-ben">
        <%-- Tinh trang ban sao: con so lay tu sp_ThongKe_TongQuan (dung
             cac o "tren ke / dang cho muon" von da hien o day), khong them
             truy van nao. --%>
        <section class="panel" aria-labelledby="dbHeThong">
            <div class="panel-head">
                <div>
                    <h2 id="dbHeThong"><%= TieuDeKho %></h2>
                    <p><%= MoTaKho %></p>
                </div>
            </div>
            <div class="panel-body">
                <div class="db-donut">
                    <div id="dbBieuDo" class="db-bieudo" role="img"
                         aria-label="Biểu đồ tình trạng bản sao: trên kệ <%= HienThi.So(SoTrenKe) %>, đang cho mượn <%= HienThi.So(SoDangMuonBS) %>, đang luân chuyển <%= HienThi.So(SoLuanChuyenBS) %>, khác <%= HienThi.So(SoKhacBS) %>."></div>
                    <div class="db-donut-giua" aria-hidden="true">
                        <strong><asp:Literal ID="ltSoBanSao" runat="server" /></strong>
                        <span>bản sao</span>
                    </div>
                </div>

                <ul class="db-chu-giai">
                    <li><i class="db-cham c-ke" aria-hidden="true"></i><span>đang trên kệ</span><strong><asp:Literal ID="ltSoTrenKe" runat="server" /></strong></li>
                    <li><i class="db-cham c-muon" aria-hidden="true"></i><span>đang cho mượn</span><strong><asp:Literal ID="ltSoDangMuon" runat="server" /></strong></li>
                    <li><i class="db-cham c-lc" aria-hidden="true"></i><span>đang luân chuyển</span><strong><%= HienThi.So(SoLuanChuyenBS) %></strong></li>
                    <li><i class="db-cham c-khac" aria-hidden="true"></i><span>khác <small>(chưa nhập kho, đã mất, thanh lý)</small></span><strong><%= HienThi.So(SoKhacBS) %></strong></li>
                </ul>

                <dl class="db-so-lieu">
                    <div><dt><%= NhanOSoDau %></dt><dd><asp:Literal ID="ltSoChiNhanh" runat="server" /></dd></div>
                    <div><dt>đầu tài liệu</dt><dd><asp:Literal ID="ltSoTaiLieu" runat="server" /></dd></div>
                    <div><dt>thẻ đang dùng</dt><dd><asp:Literal ID="ltSoThe" runat="server" /></dd></div>
                    <div><dt>phí chưa thu</dt><dd><asp:Literal ID="ltPhiChuaThu" runat="server" /></dd></div>
                </dl>
            </div>
        </section>

        <%-- ==========================================================
             DOI SOAT BO DEM dat ngay tren man hinh dau tien thu thu mo.

             Bo dem ghi san co the lech ma khong co dau hieu gi: khong
             ngoai le, khong dong nao trong nhat ky, chi la hai con so
             khac nhau o hai man hinh. Dat phep doi soat o day nghia la
             mot cho lech se bi nhin thay ngay, chu khong am tham ton tai.

             rptLech bi AN khi danh sach rong (code-behind) - neu khong,
             HeaderTemplate "Co cho lech" van hien du khong lech gi.
             ========================================================== --%>
        <section class="panel" aria-labelledby="dbDoiSoat">
            <div class="panel-head">
                <div>
                    <h2 id="dbDoiSoat">Đối soát bộ đếm</h2>
                    <p>So bộ đếm ghi sẵn với dữ liệu gốc.</p>
                </div>
            </div>
            <div class="panel-body">
                <asp:Panel ID="pnlKhopHet" runat="server" Visible="false" CssClass="tb tb-ok mb0">
    <span>Không có chỗ lệch nào giữa bộ đếm ghi sẵn và dữ liệu gốc.</span>

                </asp:Panel>

                <asp:Repeater ID="rptLech" runat="server">
                    <HeaderTemplate>
                        <div class="tb tb-loi">Có chỗ lệch — cần kiểm tra:</div>
                        <ul class="db-lech">
                    </HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <span class="mono dam"><%# Eval("GiaTriLuu") %> ≠ <%# Eval("GiaTriDung") %></span>
                            <span class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("BoDem"))) %></span>
                            <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("Ten"))) %></div>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
            </div>
        </section>
    </aside>
</div>

</div>
</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
    <script src="<%= ResolveUrl("~/Static/lib/echarts/echarts.min.js") %>"></script>
    <script>
    (function () {
        var d = <%= DuLieuBanSaoJson %>;
        var el = document.getElementById('dbBieuDo');
        if (!d || !el || !window.echarts) return;
        var tong = 0;
        d.forEach(function (x) { tong += x.value; });
        if (tong <= 0) { el.parentNode.classList.add('db-donut-rong'); return; }

        var giam = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        var bd = echarts.init(el, null, { renderer: 'svg' });
        bd.setOption({
            animation: !giam,
            color: ['#218653', '#4277A0', '#A36A22', '#9FB3AA'],
            textStyle: { fontFamily: 'Be Vietnam Pro, system-ui, sans-serif' },
            tooltip: {
                trigger: 'item',
                formatter: function (p) { return p.marker + p.name + ': <b>' + p.value.toLocaleString('vi-VN') + '</b> (' + p.percent + '%)'; }
            },
            series: [{
                type: 'pie',
                radius: ['64%', '90%'],
                padAngle: 1.5,
                itemStyle: { borderRadius: 3, borderColor: '#fff', borderWidth: 2 },
                label: { show: false },
                labelLine: { show: false },
                emphasis: { scale: false },
                data: d
            }]
        });
        window.addEventListener('resize', function () { bd.resize(); });
    })();
    </script>
</asp:Content>
