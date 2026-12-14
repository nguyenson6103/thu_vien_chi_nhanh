<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="HuongDan.aspx.cs" Inherits="WebApp.Pages.HuongDan" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Hướng dẫn sử dụng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="tv-container pg-huongdan">

    <div class="page-head">
        <nav class="crumb" aria-label="Đường dẫn">
            <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
            <i class="ph ph-caret-right" aria-hidden="true"></i>
            <span>Hướng dẫn sử dụng</span>
        </nav>
        <h1>Hướng dẫn sử dụng</h1>
        <p class="lead">Mượn, trả, đặt trước và gia hạn trong hệ thống nhiều chi nhánh. Mọi con số trên trang này lấy trực tiếp từ quy định hiện hành của thư viện.</p>
    </div>

    <div class="hd-bocuc">
    <article class="hd-noidung prose">
        <h2 id="muon-tra">Mượn ở một chi nhánh, trả ở chi nhánh khác</h2>
        <p>
            Hệ thống gồm nhiều chi nhánh ở các địa điểm khác nhau. Thẻ độc giả của bạn được cấp tại một chi nhánh nhưng
            <strong>dùng được ở mọi chi nhánh</strong>.
        </p>
        <p>
            Bạn có thể mượn tài liệu ở chi nhánh này và
            <strong>trả ở chi nhánh khác</strong>. Khi đó hệ thống tự tạo
            một lệnh luân chuyển để đưa sách về chi nhánh mà nó thuộc về —
            bạn không phải làm gì thêm.
        </p>

        <h2 id="tra-cuu">Tra cứu tài liệu</h2>
        <p>
            Việc tra cứu <strong>không cần đăng nhập</strong>. Bạn tìm theo
            tên tài liệu, tác giả, nhà xuất bản hoặc mã ISBN, và lọc thêm
            theo loại, chủ đề hoặc <strong>chi nhánh</strong>.
        </p>
        <p>
            Khi chọn một chi nhánh cụ thể, con số còn lại của từng tài liệu
            được đếm <em>riêng tại chi nhánh đó</em> — đúng câu hỏi thực tế
            là đến chi nhánh gần nhà thì có sách hay không.
        </p>

        <h2 id="dang-ky">Đăng ký mượn và gia hạn</h2>
        <ol>
            <li>Đăng nhập, mở trang chi tiết tài liệu.</li>
            <li>Chọn chi nhánh bạn muốn đến lấy rồi bấm <em>Đặt trước</em>.</li>
            <li>
                Khi tài liệu có ở chi nhánh đó, trạng thái đổi thành
                <em>Đã có sách, mời đến lấy</em>. Nếu chưa có, thủ thư sẽ
                điều sách từ chi nhánh khác về.
            </li>
            <li>
                Mang thẻ đến nhận. Muốn giữ thêm thì vào
                <em>Phiếu mượn của tôi</em> và bấm <em>Gia hạn</em>.
            </li>
        </ol>

        <h2 id="tu-choi">Những trường hợp hệ thống từ chối</h2>
        <div class="bang-cuon">
            <table class="bang">
                <thead><tr><th>Tình huống</th><th>Lý do</th></tr></thead>
                <tbody>
                    <tr><td>Không mượn thêm được</td>
                        <td>Đang có tài liệu quá hạn, hoặc đã đủ hạn mức số quyển</td></tr>
                    <tr><td>Không gia hạn được</td>
                        <td>Đã hết số lần gia hạn của loại tài liệu, tài liệu đã quá hạn,
                            hoặc <strong>có người khác đang đặt trước</strong></td></tr>
                    <tr><td>Không mượn về nhà được</td>
                        <td>Tài liệu thuộc loại chỉ đọc tại chỗ, ví dụ báo</td></tr>
                    <tr><td>Thẻ không dùng được</td>
                        <td>Thẻ hết hạn hoặc đang bị tạm khoá</td></tr>
                </tbody>
            </table>
        </div>
    </article>

    <aside class="hd-ben">
        <nav class="side-card hd-muc" aria-labelledby="hMucLuc">
            <h2 id="hMucLuc">Trên trang này</h2>
            <ol>
                <li><a href="#muon-tra">Mượn ở một chi nhánh, trả ở chi nhánh khác</a></li>
                <li><a href="#tra-cuu">Tra cứu tài liệu</a></li>
                <li><a href="#dang-ky">Đăng ký mượn và gia hạn</a></li>
                <li><a href="#tu-choi">Những trường hợp hệ thống từ chối</a></li>
            </ol>
        </nav>

        <section class="side-card" aria-labelledby="hSoNgay">
            <h2 id="hSoNgay">Số ngày mượn theo loại</h2>
            <asp:Repeater ID="rptLoai" runat="server">
                <HeaderTemplate><ul class="hd-ds"></HeaderTemplate>
                <ItemTemplate>
                    <li>
                        <span class="hd-ds-ten">
                            <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                            <span class="nho mo"><%# NhanGiaHan(Eval("ChoMuonVeNha"), Eval("SoLanGiaHan")) %></span>
                        </span>
                        <span class="hd-so"><%# NhanSoNgay(Eval("ChoMuonVeNha"), Eval("SoNgayMuon")) %></span>
                    </li>
                </ItemTemplate>
                <FooterTemplate></ul></FooterTemplate>
            </asp:Repeater>
        </section>

        <section class="side-card" aria-labelledby="hQuyDinh">
            <h2 id="hQuyDinh">Quy định chung</h2>
            <ul class="hd-ds">
                <li><span class="hd-ds-ten">số quyển giữ cùng lúc</span><span class="hd-so"><asp:Literal ID="ltHanMuc" runat="server" /></span></li>
                <li><span class="hd-ds-ten">phí trả trễ mỗi ngày</span><span class="hd-so"><asp:Literal ID="ltPhiTre" runat="server" /></span></li>
                <li><span class="hd-ds-ten">ngày giữ sách cho người đăng ký</span><span class="hd-so"><asp:Literal ID="ltGiuNgay" runat="server" /></span></li>
                <li><span class="hd-ds-ten">ngày đặt trước còn hiệu lực</span><span class="hd-so"><asp:Literal ID="ltDatNgay" runat="server" /></span></li>
            </ul>
        </section>
    </aside>
    </div>
</div>

</asp:Content>
