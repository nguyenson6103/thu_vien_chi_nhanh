<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="TraCuu.aspx.cs" Inherits="WebApp.Pages.TraCuu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">
    <asp:Literal ID="ltTieuDeTrang" runat="server" /></asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-tracuu">

    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Tra cứu tài liệu</span>
        </nav>
        <h1>Tra cứu tài liệu</h1>
        <p class="lead">Một lần tìm trên kho của mọi chi nhánh. Chọn một chi nhánh để xem số bản còn trên kệ ngay tại đó.</p>
    </div>

    <%-- ==============================================================
         BO LOC.

         O "chi nhanh" la o dang chu y nhat: chon mot chi nhanh thi con
         so "con lai" cua tung dau tai lieu duoc dem RIENG tai chi nhanh
         do, chu khong phai tren toan he thong. Do la cau hoi that cua
         nguoi doc - "toi den chi nhanh gan nha thi co sach khong" - va
         la cau hoi chi mot he thong phan tan moi phai tra loi.

         pnlTraCuu: DefaultButton = btnLoc de bam Enter trong o tu khoa
         (hoac o chon) la loc, khong gui nham nut tim tren header.
         ============================================================== --%>
    <asp:Panel ID="pnlTraCuu" runat="server" DefaultButton="btnLoc" CssClass="tc-khung">

        <div class="tc-tim" role="search">
            <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="sr-only">Từ khoá</asp:Label>
            <asp:TextBox ID="txtTuKhoa" runat="server" MaxLength="200"
                         placeholder="Tên tài liệu, tác giả, nhà xuất bản hoặc ISBN" />
            <asp:Button ID="btnLoc" runat="server" CssClass="btn btn-primary" Text="Tìm"
                        OnClick="btnLoc_Click" CausesValidation="false" />
        </div>

        <div class="tc-bocuc">

            <aside class="tc-loc" aria-labelledby="hBoLoc">
                <button type="button" class="tc-loc-nut" aria-expanded="false" aria-controls="tcLocThan">
                    <i class="ph ph-funnel-simple" aria-hidden="true"></i>
                    <span>Bộ lọc</span>
                    <i class="ph ph-caret-down tc-loc-mui" aria-hidden="true"></i>
                </button>

                <div class="tc-loc-than" id="tcLocThan">
                    <h2 id="hBoLoc" class="tc-loc-tieude">Bộ lọc</h2>

                    <div class="o-nhom">
                        <asp:Label ID="lblLoai" runat="server" AssociatedControlID="ddlLoai"
                                   CssClass="nhan-o">Loại tài liệu</asp:Label>
                        <asp:DropDownList ID="ddlLoai" runat="server" CssClass="o-chon" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblChuDe" runat="server" AssociatedControlID="ddlChuDe"
                                   CssClass="nhan-o">Chủ đề</asp:Label>
                        <asp:DropDownList ID="ddlChuDe" runat="server" CssClass="o-chon" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblChiNhanh" runat="server" AssociatedControlID="ddlChiNhanh"
                                   CssClass="nhan-o">Có tại chi nhánh</asp:Label>
                        <asp:DropDownList ID="ddlChiNhanh" runat="server" CssClass="o-chon" />
                        <span class="goi-y">Số bản còn lại sẽ được đếm riêng tại chi nhánh bạn chọn.</span>
                    </div>

                    <div class="tc-tich">
                        <asp:CheckBox ID="chkConTrenKe" runat="server" Text=" Chỉ hiện tài liệu còn trên kệ" />
                    </div>

                    <div class="tc-loc-nut-hang">
                        <button type="button" class="btn btn-primary" data-bam="<%= btnLoc.ClientID %>">
                            <i class="ph ph-funnel" aria-hidden="true"></i>Áp dụng
                        </button>
                        <asp:Button ID="btnXoaLoc" runat="server" CssClass="btn" Text="Bỏ lọc"
                                    OnClick="btnXoaLoc_Click" CausesValidation="false" />
                    </div>
                </div>
            </aside>

            <section class="tc-kq" aria-labelledby="hKetQua">
                <div class="tc-kq-dau">
                    <h2 id="hKetQua" class="tc-tong"><asp:Literal ID="ltTongSo" runat="server" /></h2>
                    <div class="tc-che-do" role="group" aria-label="Kiểu hiển thị">
                        <button type="button" class="tc-che-do-nut" data-che-do="luoi" aria-pressed="true" title="Dạng lưới">
                            <i class="ph ph-squares-four" aria-hidden="true"></i><span class="sr-only">Dạng lưới</span>
                        </button>
                        <button type="button" class="tc-che-do-nut" data-che-do="ds" aria-pressed="false" title="Dạng danh sách">
                            <i class="ph ph-list" aria-hidden="true"></i><span class="sr-only">Dạng danh sách</span>
                        </button>
                    </div>
                </div>

                <asp:Repeater ID="rptKetQua" runat="server">
                    <HeaderTemplate><div class="tc-luoi" id="tcLuoi"></HeaderTemplate>
                    <ItemTemplate>
                        <a class="book tc-the" href='<%# HienThi.Duong("~/Pages/ChiTietTaiLieu.aspx") %>?id=<%# Eval("MaTaiLieu") %><%# LocTrenDiaChi() %>'>
                            <%# HienThi.Bia(Eval("AnhBia"), Eval("TieuDe"), Eval("TacGia"), Eval("TenLoai"), Eval("MaTaiLieu")) %>
                            <span class="book-body">
                                <span class="book-loai"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span>
                                <span class="book-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %></span>
                                <span class="book-tg">
                                    <%# HienThi.HoacGach(Eval("TacGia")) %><%# Eval("NamXuatBan") != null ? " · " + Eval("NamXuatBan") : "" %>
                                </span>
                                <span class="book-foot">
                                    <%# NhanConLai(Eval("SoTrenKe"), Eval("ChoMuonVeNha")) %>
                                    <span class="tc-xem">Xem chi tiết <i class="ph ph-arrow-right" aria-hidden="true"></i></span>
                                </span>
                            </span>
                        </a>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
                    <strong>Chưa có tài liệu phù hợp</strong>
                    <span><asp:Literal ID="ltTrong" runat="server" /></span>
                    <span class="nho">Thử từ khoá ngắn hơn, hoặc bấm “Bỏ lọc” để xem toàn bộ kho.</span>
                </asp:Panel>

                <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
            </section>
        </div>
    </asp:Panel>
</div>

</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
<script>
(function () {
    'use strict';
    var goc = document.querySelector('.pg-tracuu');
    if (!goc) return;

    // Nut "Ap dung" chi la loi tat: bam dung nut Tim (btnLoc) cua trang.
    Array.prototype.forEach.call(goc.querySelectorAll('[data-bam]'), function (n) {
        n.addEventListener('click', function () {
            var nut = document.getElementById(n.getAttribute('data-bam'));
            if (nut) nut.click();
        });
    });

    // Bo loc thu gon tren dien thoai (chi la trinh bay).
    var nutLoc = goc.querySelector('.tc-loc-nut');
    var loc = goc.querySelector('.tc-loc');
    if (nutLoc && loc) {
        nutLoc.addEventListener('click', function () {
            var mo = !loc.classList.contains('mo');
            loc.classList.toggle('mo', mo);
            nutLoc.setAttribute('aria-expanded', mo ? 'true' : 'false');
        });
    }

    // Luoi / danh sach: chi doi lop CSS tren khung ket qua, nho trong localStorage.
    var luoi = document.getElementById('tcLuoi');
    var nuts = goc.querySelectorAll('[data-che-do]');
    function dat(cheDo, luu) {
        if (luoi) luoi.classList.toggle('dang-ds', cheDo === 'ds');
        Array.prototype.forEach.call(nuts, function (n) {
            n.setAttribute('aria-pressed', n.getAttribute('data-che-do') === cheDo ? 'true' : 'false');
        });
        if (luu) { try { localStorage.setItem('tv-tracuu-che-do', cheDo); } catch (e) { } }
    }
    var daLuu = null;
    try { daLuu = localStorage.getItem('tv-tracuu-che-do'); } catch (e) { }
    dat(daLuu === 'ds' ? 'ds' : 'luoi', false);
    Array.prototype.forEach.call(nuts, function (n) {
        n.addEventListener('click', function () { dat(n.getAttribute('data-che-do'), true); });
    });
})();
</script>
</asp:Content>
