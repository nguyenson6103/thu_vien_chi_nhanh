<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="BaoCao.aspx.cs" Inherits="WebApp.Admin.BaoCao" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Báo cáo</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-baocao">

<div class="adm-head">
    <div>
        <h1>Báo cáo</h1>
        <p>Tồn kho, lưu thông, luân chuyển và công nợ của cả mạng lưới chi nhánh.</p>
    </div>
    <span class="bc-luc"><i class="ph ph-clock" aria-hidden="true"></i>Số liệu tính tại <asp:Literal ID="ltLuc" runat="server" /></span>
</div>

<div class="kpi-grid bc-kpi">
    <div class="kpi">
        <span class="kpi-ico"><i class="ph ph-buildings" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoChiNhanh" runat="server" /></span>
        <span class="kpi-label">chi nhánh</span>
    </div>
    <div class="kpi">
        <span class="kpi-ico"><i class="ph ph-books" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoTaiLieu" runat="server" /></span>
        <span class="kpi-label">đầu sách trong biên mục</span>
    </div>
    <div class="kpi k-xanh">
        <span class="kpi-ico"><i class="ph ph-check-circle" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoTrenKe" runat="server" /></span>
        <span class="kpi-label">bản sao đang trên kệ</span>
    </div>
    <div class="kpi k-lam">
        <span class="kpi-ico"><i class="ph ph-book-open" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoDangMuon" runat="server" /></span>
        <span class="kpi-label">bản sao đang cho mượn</span>
    </div>

    <div class="kpi k-lam">
        <span class="kpi-ico"><i class="ph ph-arrows-left-right" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoLuanChuyen" runat="server" /></span>
        <span class="kpi-label">đang trên đường giữa các chi nhánh</span>
    </div>
    <div class="kpi k-do">
        <span class="kpi-ico"><i class="ph ph-warning-circle" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoQuaHan" runat="server" /></span>
        <span class="kpi-label">lượt quá hạn chưa trả</span>
    </div>
    <div class="kpi k-tim">
        <span class="kpi-ico"><i class="ph ph-calendar-check" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltSoDatTruoc" runat="server" /></span>
        <span class="kpi-label">lượt đặt trước đang chờ</span>
    </div>
    <div class="kpi k-cam">
        <span class="kpi-ico"><i class="ph ph-coins" aria-hidden="true"></i></span>
        <span class="kpi-value"><asp:Literal ID="ltPhiChuaThu" runat="server" /></span>
        <span class="kpi-label">phí chưa thu</span>
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- ================================================== doi soat bo dem --%>
<section class="panel" id="doi-soat">
    <div class="panel-head">
        <div>
            <h2>Đối soát bộ đếm</h2>
            <p>Phép kiểm tính nhất quán giữa các bộ đếm ghi sẵn và sổ sự kiện.</p>
        </div>
        <asp:Literal ID="ltNhanDoiSoat" runat="server" />
    </div>

    <%-- ==================================================================
         PHAN NAY KHONG PHAI THONG KE - NO LA MOT PHEP KIEM.

         He thong nay suy ra vi tri va trang thai ban sao tu so su kien
         (fn_ViTriBanSao), nen ve nguyen tac khong the co chuyen "cot noi mot
         dang, su kien noi mot dang". Thu tuc sp_ThongKe_KiemTraBoDem doi
         soat lai chinh dieu do, tren bon nhanh:

           1. tblTaiLieu.SoBanSao      <-> so ban sao dem that
           2. ChiTietMuon vs SuKien    <-> ban sao bao dang cho muon nhung
                                           khong co dong chi tiet nao dang mo
           3. PhieuMuon.TrangThai      <-> phieu bao da tra het nhung con dong
                                           chi tiet chua tra
           4. LuanChuyen vs ViTri      <-> lenh dang tren duong nhung ban sao
                                           khong o trang thai luan chuyen

         Bang nay RONG la ket qua dung. Co dong nao la co mot cho lech, va
         dong do noi ro lech o bo dem nao, cua ai, luu bao nhieu so voi dung
         bao nhieu - du de sua, khong phai du de doan.
         ================================================================== --%>
    <asp:Panel ID="pnlKhopHet" runat="server" Visible="false" CssClass="panel-body">
        <div class="tb tb-ok mb0">
            <span>Không có chỗ lệch nào. Bốn phép đối soát — số bản sao ghi sẵn của từng
            đầu sách, bản sao “đang cho mượn” so với dòng chi tiết mượn đang mở,
            trạng thái phiếu so với các dòng chi tiết của nó, và lệnh luân chuyển
            đang trên đường so với vị trí bản sao — đều khớp với sổ sự kiện.</span>
        </div>
    </asp:Panel>

    <asp:Panel ID="pnlCoLech" runat="server" Visible="false">
        <div class="panel-body bc-lech-tb">
            <div class="tb tb-loi mb0">
                <span><strong>Có chỗ lệch dữ liệu.</strong> Mỗi dòng dưới đây là một bộ
                đếm nói khác sổ sự kiện. Hãy xem nhật ký của bản sao hoặc thẻ liên
                quan trước khi sửa bất cứ thứ gì.</span>
            </div>
        </div>

        <div class="bang-cuon bc-bang">
            <asp:GridView ID="gvLech" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true">
                <Columns>
                    <asp:TemplateField HeaderText="Bộ đếm">
                        <ItemTemplate><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("BoDem"))) %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Đối tượng">
                        <ItemTemplate>
                            <%# Server.HtmlEncode(Convert.ToString(Eval("Ten"))) %>
                            <div class="nho mo">mã <span class="mono"><%# Eval("Ma") %></span></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Đang lưu" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dam"><%# Eval("GiaTriLuu") %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Đúng ra phải là" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dam"><%# Eval("GiaTriDung") %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Lệch" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><%# Lech(Eval("GiaTriLuu"), Eval("GiaTriDung")) %></ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </asp:Panel>
</section>

<%-- ==================================================== theo chi nhanh --%>
<section class="panel">
    <div class="panel-head">
        <div>
            <h2>Theo chi nhánh</h2>
            <p>Tồn kho và lưu thông của từng chi nhánh.</p>
        </div>
    </div>

    <div class="panel-body bc-bieudo-2">
        <figure class="bc-bieudo">
            <figcaption>Bản sao: trên kệ và đang mượn</figcaption>
            <div class="bc-chart" id="bcChiNhanhKho" role="img" aria-label="Biểu đồ cột chồng số bản sao trên kệ và đang mượn của từng chi nhánh. Số liệu chi tiết ở bảng bên dưới."></div>
        </figure>
        <figure class="bc-bieudo">
            <figcaption>Phiếu đã lập, quá hạn và nhận trả hộ</figcaption>
            <div class="bc-chart" id="bcChiNhanhLuu" role="img" aria-label="Biểu đồ cột số phiếu đã lập, số lượt quá hạn và số lượt nhận trả hộ của từng chi nhánh. Số liệu chi tiết ở bảng bên dưới."></div>
        </figure>
    </div>

    <div class="bang-cuon bc-bang">
        <asp:GridView ID="gvChiNhanh" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Chi nhánh">
                    <ItemTemplate>
                        <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("MaSo"))) %></span>
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChiNhanh"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trên kệ" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoTrenKe")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Đang mượn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoDangMuon")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Phiếu đã lập" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoPhieu")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Quá hạn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoQuaHan")) %></ItemTemplate>
                </asp:TemplateField>

                <%-- COT NAY DO CHINH DE 6 SINH RA: so luot chi nhanh nay nhan
                     tra ho mot cuon THUOC CHI NHANH KHAC. Con so cao nghia la
                     chi nhanh do dang ganh viec dong goi va gui sach ve. --%>
                <asp:TemplateField HeaderText="Nhận trả hộ" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><span class="dam"><%# HienThi.So(Eval("SoNhanTraHo")) %></span></ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <div class="panel-foot">
        <p class="ghi-chu mb0">
            <span><strong>Nhận trả hộ</strong> đếm số lượt chi nhánh đó nhận trả một cuốn
            thuộc chi nhánh khác. Mỗi lượt như vậy sinh ra một lệnh luân chuyển, nên
            cột này chính là khối lượng việc mà mô hình “mượn ở đâu, trả ở đâu cũng
            được” tạo ra cho từng chi nhánh.</span>
        </p>
    </div>
</section>

<%-- ================================================ luong luan chuyen --%>
<section class="panel">
    <div class="panel-head">
        <div>
            <h2>Luồng luân chuyển giữa các chi nhánh</h2>
            <p>Số lệnh theo từng chặng, chia theo kết quả.</p>
        </div>
    </div>

    <div class="panel-body bc-luong-body">
        <figure class="bc-bieudo">
            <figcaption>Lệnh luân chuyển theo chặng</figcaption>
            <div class="bc-chart" id="bcLuong" role="img" aria-label="Biểu đồ thanh ngang số lệnh luân chuyển của từng chặng, chia thành hoàn tất, đang chạy và đã huỷ. Số liệu chi tiết ở bảng bên dưới."></div>
        </figure>
    </div>

    <div class="bang-cuon bc-bang">
        <asp:GridView ID="gvLuong" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Chặng">
                    <ItemTemplate><%# HienThi.MuiTen(Eval("TuMaSo"), Eval("DenMaSo")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Từ / đến">
                    <ItemTemplate>
                        <span class="nho"><%# Server.HtmlEncode(Convert.ToString(Eval("TuTen"))) %></span>
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("DenTen"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Số lệnh" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoLan")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Hoàn tất" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoHoanTat")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Đang chạy" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoDangChay")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Ngày trung bình" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# NgayTrungBinh(Eval("SoNgayTrungBinh"), Eval("SoHoanTat")) %></ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongLuong" runat="server" Visible="false" CssClass="panel-body">
        <div class="trong">
            <strong>Chưa có lệnh luân chuyển nào giữa các chi nhánh.</strong>
        </div>
    </asp:Panel>
</section>

<%-- ======================================================== qua han --%>
<section class="panel">
    <div class="panel-head">
        <div>
            <h2>Sách quá hạn chưa trả</h2>
            <p><asp:Literal ID="ltSoQuaHanBang" runat="server" /></p>
        </div>
    </div>

    <div class="bang-cuon bc-bang">
        <asp:GridView ID="gvQuaHan" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true">
            <Columns>
                <asp:TemplateField HeaderText="Bản sao">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkNhatKy" runat="server" CssClass="ma-vach dam"
                                       NavigateUrl='<%# "~/Admin/NhatKyBanSao.aspx?id=" + Eval("MaBanSao") %>'
                                       Text='<%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %>' />
                        <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Độc giả">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenDocGia"))) %>
                        <div class="nho mo ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("SoThe"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Liên hệ">
                    <ItemTemplate>
                        <span class="nho"><%# HienThi.HoacGach(Eval("Email")) %></span>
                        <div class="nho mo"><%# HienThi.HoacGach(Eval("DienThoai")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Hẹn trả">
                    <ItemTemplate><%# HienThi.Ngay(Eval("NgayHenTra")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trễ">
                    <ItemTemplate><%# HienThi.NhanTre(Eval("SoNgayTre")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Phiếu" HeaderStyle-CssClass="td-acts"
                                   ItemStyle-CssClass="td-acts">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkPhieu" runat="server" CssClass="act"
                                       NavigateUrl='<%# "~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu") %>'
                                       Text="Xem phiếu" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongQuaHan" runat="server" Visible="false" CssClass="panel-body">
        <div class="trong">
            <strong>Không có cuốn nào quá hạn.</strong>
        </div>
    </asp:Panel>
</section>

<%-- ======================================================== phi tre --%>
<section class="panel">
    <div class="panel-head">
        <div>
            <h2>Phí chưa thu</h2>
            <p><asp:Literal ID="ltTongPhi" runat="server" /></p>
        </div>
    </div>

    <div class="bang-cuon bc-bang">
        <asp:GridView ID="gvPhi" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvPhi_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Độc giả">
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
                <asp:TemplateField HeaderText="Lý do">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("LyDo"))) %>
                        <div class="nho mo">phiếu <span class="mono"><%# Server.HtmlEncode(Convert.ToString(Eval("SoPhieu"))) %></span></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Số tiền" HeaderStyle-CssClass="phai"
                                   ItemStyle-CssClass="phai">
                    <ItemTemplate><span class="dam bc-tien"><%# HienThi.SoTien(Eval("SoTien")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <ItemTemplate>
                        <asp:LinkButton ID="btnThu" runat="server" CssClass="btn btn-nho btn-soft"
                                        CommandName="Thu"
                                        CommandArgument='<%# Eval("MaPhi") %>'
                                        OnClientClick="return HoiThucHien('Xác nhận đã thu khoản phí này bằng tiền mặt tại quầy?');"
                                        Text="Đã thu" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongPhi" runat="server" Visible="false" CssClass="panel-body">
        <div class="trong">
            <strong>Không còn khoản phí nào chưa thu.</strong>
        </div>
    </asp:Panel>

    <nav class="phan-trang bc-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrangPhi" runat="server" /></nav>
</section>

<%-- ================================================== sach muon nhieu --%>
<section class="panel">
    <div class="panel-head">
        <div>
            <h2>Mười đầu sách được mượn nhiều nhất</h2>
            <p>Tính trên toàn bộ lượt mượn của mọi chi nhánh.</p>
        </div>
    </div>

    <div class="bc-top">
        <figure class="bc-bieudo bc-top-chart">
            <figcaption>Lượt mượn</figcaption>
            <div class="bc-chart bc-chart-cao" id="bcMuonNhieu" role="img" aria-label="Biểu đồ thanh ngang lượt mượn của mười đầu sách được mượn nhiều nhất. Số liệu chi tiết ở bảng bên cạnh."></div>
        </figure>

        <div class="bang-cuon bc-bang">
            <asp:GridView ID="gvMuonNhieu" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true">
                <Columns>
                    <asp:TemplateField HeaderText="Tài liệu">
                        <ItemTemplate>
                            <asp:HyperLink ID="lnkXem" runat="server" CssClass="dam"
                                           NavigateUrl='<%# "~/Pages/ChiTietTaiLieu.aspx?id=" + Eval("MaTaiLieu") %>'
                                           Text='<%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>' />
                            <div class="nho mo"><%# Server.HtmlEncode(Convert.ToString(Eval("TacGia"))) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Loại">
                        <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Bản sao" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><%# Eval("SoBanSao") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Lượt mượn" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dam"><%# Eval("SoLanMuon") %></span></ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <asp:Panel ID="pnlKhongMuon" runat="server" Visible="false" CssClass="panel-body">
        <div class="trong">
            <strong>Chưa có lượt mượn nào.</strong>
        </div>
    </asp:Panel>
</section>

</div>
</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
<script src="<%= ResolveUrl("~/Static/lib/echarts/echarts.min.js") %>"></script>
<script>
/* Bieu do bao cao: CHI dung du lieu code-behind da nap cho cac bang ben duoi
   (JsonChiNhanh / JsonLuong / JsonMuonNhieu). Khong co du lieu thi khong ve,
   va an khung bieu do - bang ben duoi van la nguon so lieu day du. */
(function () {
    if (!window.echarts) return;
    var duLieu = {
        chiNhanh: <%= JsonChiNhanh %>,
        luong: <%= JsonLuong %>,
        muonNhieu: <%= JsonMuonNhieu %>
    };
    var M = { primary: '#17594F', accent: '#E99578', info: '#4277A0', warning: '#A36A22',
              danger: '#B54747', success: '#218653', neutral: '#9FB3AA' };
    var giam = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var font = '"Be Vietnam Pro", system-ui, sans-serif';
    var so = function (v) { return Number(v || 0).toLocaleString('vi-VN'); };
    var bieuDo = [];

    function nen(extra) {
        var o = {
            animation: !giam,
            textStyle: { fontFamily: font, color: '#203B35' },
            grid: { left: 8, right: 16, top: 40, bottom: 8, containLabel: true },
            legend: { top: 0, left: 0, icon: 'roundRect', itemWidth: 12, itemHeight: 12,
                      textStyle: { color: '#607A70', fontSize: 12.5 } },
            tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, confine: true,
                       backgroundColor: '#fff', borderColor: '#DFE7E2', textStyle: { color: '#203B35', fontSize: 13 },
                       valueFormatter: so }
        };
        for (var k in extra) o[k] = extra[k];
        return o;
    }
    var trucSo = { type: 'value', minInterval: 1, axisLabel: { color: '#607A70', formatter: so },
                   splitLine: { lineStyle: { color: '#EDF1EF' } } };
    var trucDm = function (ds) {
        return { type: 'category', data: ds, axisTick: { show: false },
                 axisLine: { lineStyle: { color: '#C9D6CF' } },
                 axisLabel: { color: '#203B35', fontFamily: '"JetBrains Mono", monospace', fontSize: 12 } };
    };
    function cot(ten, mau, dl, chong) {
        return { name: ten, type: 'bar', stack: chong || undefined, data: dl, barMaxWidth: 28,
                 itemStyle: { color: mau, borderRadius: chong ? 0 : [4, 4, 0, 0] }, emphasis: { focus: 'series' } };
    }
    function ve(id, ds, opt) {
        var el = document.getElementById(id);
        if (!el) return;
        var khung = el.closest('figure');
        if (!ds || !ds.length) { if (khung) khung.hidden = true; return; }
        var c = echarts.init(el, null, { renderer: 'svg' });
        c.setOption(opt);
        bieuDo.push(c);
    }

    // 1-2. Theo chi nhanh
    var cn = duLieu.chiNhanh;
    var tenCn = cn.map(function (x) { return x.ma; });
    var tipCn = function (ps) {
        var x = cn[ps[0].dataIndex];
        return '<strong>' + x.ma + '</strong> · ' + echarts.format.encodeHTML(x.ten) + '<br>' +
            ps.map(function (p) { return p.marker + p.seriesName + ': <strong>' + so(p.value) + '</strong>'; }).join('<br>');
    };
    ve('bcChiNhanhKho', cn, nen({
        tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, confine: true, formatter: tipCn,
                   backgroundColor: '#fff', borderColor: '#DFE7E2', textStyle: { color: '#203B35', fontSize: 13 } },
        xAxis: trucDm(tenCn), yAxis: trucSo,
        series: [
            cot('Trên kệ', M.primary, cn.map(function (x) { return x.trenKe; }), 'kho'),
            cot('Đang mượn', M.info, cn.map(function (x) { return x.dangMuon; }), 'kho')
        ]
    }));
    ve('bcChiNhanhLuu', cn, nen({
        tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, confine: true, formatter: tipCn,
                   backgroundColor: '#fff', borderColor: '#DFE7E2', textStyle: { color: '#203B35', fontSize: 13 } },
        xAxis: trucDm(tenCn), yAxis: trucSo,
        series: [
            cot('Phiếu đã lập', M.primary, cn.map(function (x) { return x.phieu; })),
            cot('Quá hạn', M.danger, cn.map(function (x) { return x.quaHan; })),
            cot('Nhận trả hộ', M.accent, cn.map(function (x) { return x.traHo; }))
        ]
    }));

    // 3. Luong luan chuyen (thanh ngang, chong: hoan tat + dang chay + da huy = so lenh)
    var lg = duLieu.luong.slice().reverse();
    var elLuong = document.getElementById('bcLuong');
    if (elLuong && lg.length) elLuong.style.height = Math.max(220, 60 + lg.length * 34) + 'px';
    ve('bcLuong', lg, nen({
        tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, confine: true,
                   backgroundColor: '#fff', borderColor: '#DFE7E2', textStyle: { color: '#203B35', fontSize: 13 },
                   formatter: function (ps) {
                       var x = lg[ps[0].dataIndex];
                       return '<strong>' + x.tu + ' → ' + x.den + '</strong><br><span class="bc-tip-mo">' +
                           echarts.format.encodeHTML(x.tuTen) + ' → ' + echarts.format.encodeHTML(x.denTen) + '</span><br>' +
                           ps.map(function (p) { return p.marker + p.seriesName + ': <strong>' + so(p.value) + '</strong>'; }).join('<br>');
                   } },
        xAxis: trucSo,
        yAxis: trucDm(lg.map(function (x) { return x.tu + ' → ' + x.den; })),
        series: [
            cot('Hoàn tất', M.success, lg.map(function (x) { return x.hoanTat; }), 'lc'),
            cot('Đang chạy', M.info, lg.map(function (x) { return x.dangChay; }), 'lc'),
            cot('Đã huỷ', M.neutral, lg.map(function (x) { return x.daHuy; }), 'lc')
        ]
    }));

    // 4. Muoi dau sach muon nhieu nhat
    var mn = duLieu.muonNhieu.slice().reverse();
    ve('bcMuonNhieu', mn, nen({
        legend: { show: false },
        grid: { left: 8, right: 36, top: 8, bottom: 8, containLabel: true },
        xAxis: trucSo,
        yAxis: { type: 'category', data: mn.map(function (x) { return x.ten; }), axisTick: { show: false },
                 axisLine: { lineStyle: { color: '#C9D6CF' } },
                 axisLabel: { color: '#203B35', fontSize: 12, width: 170, overflow: 'truncate' } },
        series: [{ name: 'Lượt mượn', type: 'bar', data: mn.map(function (x) { return x.luot; }), barMaxWidth: 18,
                   itemStyle: { color: M.primary, borderRadius: [0, 4, 4, 0] },
                   label: { show: true, position: 'right', color: '#203B35', fontSize: 12, formatter: function (p) { return so(p.value); } } }]
    }));

    var hen;
    window.addEventListener('resize', function () {
        clearTimeout(hen);
        hen = setTimeout(function () { bieuDo.forEach(function (c) { c.resize(); }); }, 120);
    });
})();
</script>
</asp:Content>
