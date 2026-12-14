<%@ Page Language="C#" MasterPageFile="~/MasterPages/Site.master" AutoEventWireup="true" CodeBehind="HuongDan.aspx.cs" Inherits="WebApp.Pages.HuongDan" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Hướng dẫn sử dụng</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="duong-dan">
    <a href="<%= ResolveUrl("~/Default.aspx") %>">Trang chủ</a>
    <span>/</span> Hướng dẫn sử dụng
</div>

<div class="hai-cot">
    <div>
        <div class="the">
            <div class="the-dau"><h1 class="mb0">Hướng dẫn sử dụng</h1></div>

            <h2>Mượn ở một chi nhánh, trả ở chi nhánh khác</h2>
            <p>
                Hệ thống gồm nhiều chi nhánh ở các địa điểm khác nhau. Thẻ đọc
                giả của bạn được cấp tại một chi nhánh nhưng
                <strong>dùng được ở mọi chi nhánh</strong>.
            </p>
            <p>
                Bạn có thể mượn tài liệu ở chi nhánh này và
                <strong>trả ở chi nhánh khác</strong>. Khi đó hệ thống tự tạo
                một lệnh luân chuyển để đưa sách về chi nhánh mà nó thuộc về —
                bạn không phải làm gì thêm.
            </p>

            <h2>Tra cứu tài liệu</h2>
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

            <h2>Đăng ký mượn và gia hạn</h2>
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

            <h2>Những trường hợp hệ thống từ chối</h2>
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
        </div>
    </div>

    <aside>
        <div class="the">
            <div class="khoi-ben">
                <h3>Số ngày mượn theo loại</h3>
                <asp:Repeater ID="rptLoai" runat="server">
                    <HeaderTemplate><ul class="ds-ben"></HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <span class="so"><%# NhanSoNgay(Eval("ChoMuonVeNha"), Eval("SoNgayMuon")) %></span>
                            <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                            <div class="nho mo"><%# NhanGiaHan(Eval("ChoMuonVeNha"), Eval("SoLanGiaHan")) %></div>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
            </div>

            <div class="khoi-ben">
                <h3>Quy định chung</h3>
                <ul class="ds-ben">
                    <li><span class="so"><asp:Literal ID="ltHanMuc" runat="server" /></span> số quyển giữ cùng lúc</li>
                    <li><span class="so"><asp:Literal ID="ltPhiTre" runat="server" /></span> phí trả trễ mỗi ngày</li>
                    <li><span class="so"><asp:Literal ID="ltGiuNgay" runat="server" /></span> ngày giữ sách cho người đăng ký</li>
                    <li><span class="so"><asp:Literal ID="ltDatNgay" runat="server" /></span> ngày đặt trước còn hiệu lực</li>
                </ul>
            </div>
        </div>
    </aside>
</div>

</asp:Content>
