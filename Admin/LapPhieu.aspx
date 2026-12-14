<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="LapPhieu.aspx.cs" Inherits="WebApp.Admin.LapPhieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Lập phiếu mượn</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-lapphieu">

<div class="adm-head">
    <div>
        <h1>Lập phiếu mượn</h1>
        <p>Tại: <span class="dam"><asp:Literal ID="ltChiNhanh" runat="server" /></span></p>
    </div>
    <%-- Chi la trinh bay: buoc nao dang lam suy ra bang CSS (:has) tu
         chinh nhung khoi dang hien tren trang. --%>
    <ol class="lp-buoc" aria-label="Các bước lập phiếu">
        <li class="b-1"><span class="lp-buoc-so">1</span>Độc giả</li>
        <li class="b-2"><span class="lp-buoc-so">2</span>Tài liệu</li>
        <li class="b-3"><span class="lp-buoc-so">3</span>Xác nhận</li>
    </ol>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <span><asp:Literal ID="ltOk" runat="server" /></span>

</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <span><asp:Literal ID="ltLoi" runat="server" /></span>

</asp:Panel>

<div class="lp-grid">

    <section class="panel lp-tra" aria-labelledby="lpTraThe">
        <div class="panel-head">
            <div>
                <h2 id="lpTraThe"><span class="lp-so">1</span>Thẻ độc giả</h2>
                <p>Quét thẻ hoặc gõ số thẻ rồi nhấn Enter.</p>
            </div>
        </div>
        <div class="panel-body">
            <asp:Panel ID="pnlTimThe" runat="server" CssClass="lp-quet" DefaultButton="btnTimThe">
                <div class="o-nhom khong-gian">
                    <asp:Label ID="lblSoThe" runat="server" AssociatedControlID="txtSoThe"
                               CssClass="nhan-o">Số thẻ độc giả</asp:Label>
                    <span class="lp-o-quet">
                        <i class="ph ph-identification-card" aria-hidden="true"></i>
                        <asp:TextBox ID="txtSoThe" runat="server" CssClass="o-nhap ma-vach"
                                     MaxLength="20" placeholder="Ví dụ HN01-000007" autocomplete="off" />
                    </span>
                </div>
                <asp:Button ID="btnTimThe" runat="server" CssClass="btn btn-primary"
                            Text="Tra thẻ" OnClick="btnTimThe_Click" CausesValidation="false" />
            </asp:Panel>
        </div>
    </section>

    <asp:Panel ID="pnlThe" runat="server" Visible="false" CssClass="lp-than">

        <section class="panel lp-docgia" aria-labelledby="lpDocGia">
            <div class="panel-head">
                <h2 id="lpDocGia"><i class="ph ph-user-circle" aria-hidden="true"></i><asp:Literal ID="ltTenDocGia" runat="server" /></h2>
                <asp:Literal ID="ltNhanThe" runat="server" />
            </div>
            <div class="panel-body">
                <dl class="lp-the">
                    <div><dt>Số thẻ</dt>
                        <dd><span class="ma-vach dam"><asp:Literal ID="ltSoTheHien" runat="server" /></span></dd></div>
                    <div><dt>Chi nhánh cấp thẻ</dt>
                        <dd><asp:Literal ID="ltChiNhanhCap" runat="server" /></dd></div>
                    <div><dt>Hạn thẻ</dt>
                        <dd><asp:Literal ID="ltHanThe" runat="server" /></dd></div>
                    <div><dt>Đang giữ</dt>
                        <dd><asp:Literal ID="ltDangGiu" runat="server" /></dd></div>
                </dl>

                <%-- Ba ly do tu choi hien NGAY TREN MAN HINH, truoc khi thu thu chon
                     sach. Neu de thu tuc tu choi sau khi da chon xong thi thu thu
                     phai lam lai tu dau, va nguoi doc dung cho o quay. --%>
                <asp:Panel ID="pnlCanhBao" runat="server" Visible="false" CssClass="tb tb-loi mt16 mb0">
    <span><asp:Literal ID="ltCanhBao" runat="server" /></span>

                </asp:Panel>
                <p class="lp-du-dk"><i class="ph ph-check-circle" aria-hidden="true"></i>Kiểm tra trước: không thấy lý do từ chối nào.</p>
            </div>
        </section>

        <section class="panel lp-tailieu" aria-labelledby="lpTaiLieu">
            <div class="panel-head">
                <div>
                    <h2 id="lpTaiLieu"><span class="lp-so">2</span>Chọn tài liệu trên kệ</h2>
                    <p>Chỉ hiện bản sao đang trên kệ tại chi nhánh này.</p>
                </div>
                <span class="nhan nhan-xam" data-so-chon="bansao">Chưa chọn quyển nào</span>
            </div>

            <asp:Panel ID="pnlTimSach" runat="server" CssClass="toolbar lp-tim" DefaultButton="btnTimSach">
                <div class="o-nhom grow o-tim-icon">
                    <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                               CssClass="nhan-o">Tìm theo mã vạch hoặc tên tài liệu</asp:Label>
                    <i class="ph ph-barcode" aria-hidden="true"></i>
                    <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" MaxLength="200" autocomplete="off" />
                </div>
                <asp:Button ID="btnTimSach" runat="server" CssClass="btn" Text="Tìm"
                            OnClick="btnTimSach_Click" CausesValidation="false" />
            </asp:Panel>

            <%-- ==========================================================
                 CHI HIEN BAN SAO DANG TREN KE TAI CHINH CHI NHANH NAY.

                 Do la dieu kien so 5 cua sp_PhieuMuon_LapPhieu, va la dieu
                 kien rieng cua he thong phan tan: mot cuon dang nam vat ly o
                 chi nhanh khac thi khong the giao cho nguoi doc dang dung
                 truoc mat.

                 Man hinh chi hien nhung cuon HOP LE la de tien; thu tuc o
                 CSDL kiem lai lan nua, vi mot yeu cau POST viet tay khong di
                 qua danh sach nay.
                 ========================================================== --%>
            <div class="bang-cuon">
                <asp:GridView ID="gvTrenKe" runat="server" CssClass="bang lp-bang"
                              AutoGenerateColumns="false" GridLines="None"
                              UseAccessibleHeader="true">
                    <Columns>
                        <asp:TemplateField HeaderStyle-CssClass="lp-chon" ItemStyle-CssClass="lp-chon">
                            <HeaderTemplate>
                                <input type="checkbox" data-chon-tatca="bansao"
                                       title="Chọn tất cả" aria-label="Chọn tất cả" />
                            </HeaderTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkChon" runat="server"
                                              data-nhom="bansao" />
                                <asp:HiddenField ID="hdnMaBanSao" runat="server"
                                                 Value='<%# Eval("MaBanSao") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>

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

                        <asp:TemplateField HeaderText="Hạn trả dự kiến">
                            <ItemTemplate><%# HanTraDuKien(Eval("MaLoai")) %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Ghi chú">
                            <ItemTemplate>
                                <%# NhanKhachO(Eval("MaChiNhanhGoc")) %>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <asp:Panel ID="pnlKheTrong" runat="server" Visible="false" CssClass="trong lp-trong">
                <strong>Không có bản sao phù hợp</strong>
                Không có bản sao nào trên kệ khớp với từ khoá.
            </asp:Panel>
        </section>

        <aside class="panel lp-side" aria-labelledby="lpTomTat">
            <div class="panel-head">
                <h2 id="lpTomTat"><span class="lp-so">3</span>Tóm tắt phiếu</h2>
            </div>
            <div class="panel-body">
                <dl class="lp-tomtat">
                    <div><dt>Chi nhánh lập phiếu</dt><dd><%= TenChiNhanhLam %></dd></div>
                    <div><dt>Số tài liệu</dt><dd><strong class="lp-dem" id="lpDem">0</strong> quyển</dd></div>
                    <div><dt>Hạn trả của phiếu</dt><dd><strong class="lp-han" id="lpHan">—</strong></dd></div>
                </dl>
                <p class="goi-y">Hạn chung lấy theo loại tài liệu ngắn ngày nhất trong phiếu; mỗi quyển vẫn giữ hạn riêng.</p>

                <div class="o-nhom">
                    <asp:Label ID="lblGhiChu" runat="server" AssociatedControlID="txtGhiChu"
                               CssClass="nhan-o">Ghi chú phiếu (không bắt buộc)</asp:Label>
                    <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" MaxLength="300" data-enter="khong-gui" />
                </div>

                <div class="lp-nut">
                    <asp:Button ID="btnLap" runat="server" CssClass="btn btn-primary btn-lg btn-block"
                                Text="Lập phiếu mượn" OnClick="btnLap_Click"
                                CausesValidation="false" data-mot-lan="1" />
                    <asp:Button ID="btnBoQua" runat="server" CssClass="btn btn-block" Text="Bỏ qua"
                                OnClick="btnBoQua_Click" CausesValidation="false" />
                </div>
            </div>
        </aside>
    </asp:Panel>

    <%-- Khung ben khi chua tra the: giu cho bo cuc khong nhay. --%>
    <aside class="panel lp-side-cho" aria-hidden="true">
        <div class="panel-head"><h2><span class="lp-so">3</span>Tóm tắt phiếu</h2></div>
        <div class="panel-body">
            <dl class="lp-tomtat">
                <div><dt>Chi nhánh lập phiếu</dt><dd><%= TenChiNhanhLam %></dd></div>
                <div><dt>Số tài liệu</dt><dd>—</dd></div>
                <div><dt>Hạn trả của phiếu</dt><dd>—</dd></div>
            </dl>
            <p class="goi-y">Tra thẻ độc giả để bắt đầu.</p>
        </div>
    </aside>
</div>

</div>
</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
<script>
/* Chi la tien loi o quay - moi phep kiem van nam o sp_PhieuMuon_LapPhieu.
   - asp:CheckBox dat data-nhom len the <span> boc ngoai, nen site.js dem
     khong ra; o day dem lai tu cac o tich that trong bang.
   - Tom tat: so quyen da chon + han tra som nhat (theo loai tai lieu).
   - Dat con tro: chua co the -> o so the; da co the -> o tim tai lieu. */
(function () {
    var bang = document.getElementById('<%= gvTrenKe.ClientID %>');
    function oTich() {
        return bang ? Array.prototype.slice.call(bang.querySelectorAll('tbody input[type="checkbox"]:not([data-chon-tatca])')) : [];
    }
    function capNhat() {
        var chon = oTich().filter(function (o) { return o.checked; });
        var dem = document.getElementById('lpDem'), han = document.getElementById('lpHan');
        var nhan = document.querySelector('[data-so-chon="bansao"]');
        if (dem) dem.textContent = chon.length;
        if (nhan) {
            nhan.textContent = chon.length > 0 ? ('Đã chọn ' + chon.length + ' quyển') : 'Chưa chọn quyển nào';
            nhan.className = 'nhan ' + (chon.length > 0 ? 'nhan-xanh' : 'nhan-xam');
        }
        var minNgay = null, minChu = '—';
        chon.forEach(function (o) {
            var tr = o.closest('tr'), h = tr && tr.querySelector('[data-han]');
            if (!h) return;
            var v = h.getAttribute('data-han');
            if (minNgay === null || v < minNgay) { minNgay = v; minChu = h.textContent.trim(); }
        });
        if (han) han.textContent = minChu;
        oTich().forEach(function (o) { var tr = o.closest('tr'); if (tr) tr.classList.toggle('lp-da-chon', o.checked); });
    }
    if (bang) {
        bang.addEventListener('change', function (e) {
            var t = e.target;
            if (t && t.hasAttribute && t.hasAttribute('data-chon-tatca')) {
                oTich().forEach(function (o) { o.checked = t.checked; });
            }
            window.setTimeout(capNhat, 0);   // sau site.js, de so dem khong bi ghi de
        });
        capNhat();
    }
    var oThe = document.getElementById('<%= txtSoThe.ClientID %>');
    var oTim = document.getElementById('<%= txtTuKhoa.ClientID %>');
    if (document.querySelector('.lp-tailieu') && oTim) {
        try { oTim.focus({ preventScroll: true }); } catch (e) { oTim.focus(); }
    } else if (oThe) { oThe.focus(); oThe.select(); }
})();
</script>
</asp:Content>
