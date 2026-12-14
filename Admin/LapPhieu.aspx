<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="LapPhieu.aspx.cs" Inherits="WebApp.Admin.LapPhieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Lập phiếu mượn</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Lập phiếu mượn</h1>
        <span class="mo nho">Tại: <asp:Literal ID="ltChiNhanh" runat="server" /></span>
    </div>

    <asp:Panel ID="pnlTimThe" runat="server" CssClass="o-hang" DefaultButton="btnTimThe">
        <div class="o-nhom">
            <asp:Label ID="lblSoThe" runat="server" AssociatedControlID="txtSoThe"
                       CssClass="nhan-o">Số thẻ đọc giả</asp:Label>
            <asp:TextBox ID="txtSoThe" runat="server" CssClass="o-nhap ma-vach"
                         MaxLength="20" placeholder="Ví dụ HN01-000007" />
        </div>
        <div class="o-nhom khong-gian">
            <asp:Button ID="btnTimThe" runat="server" CssClass="btn btn-primary"
                        Text="Tra thẻ" OnClick="btnTimThe_Click" CausesValidation="false" />
        </div>
    </asp:Panel>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlThe" runat="server" Visible="false">
    <div class="the">
        <div class="the-dau">
            <h2 class="mb0"><asp:Literal ID="ltTenDocGia" runat="server" /></h2>
            <asp:Literal ID="ltNhanThe" runat="server" />
        </div>

        <table class="bang" style="font-size:14px;">
            <tr><th style="width:170px;">Số thẻ</th>
                <td><span class="ma-vach dam"><asp:Literal ID="ltSoTheHien" runat="server" /></span></td></tr>
            <tr><th>Chi nhánh cấp thẻ</th>
                <td><asp:Literal ID="ltChiNhanhCap" runat="server" /></td></tr>
            <tr><th>Hạn thẻ</th>
                <td><asp:Literal ID="ltHanThe" runat="server" /></td></tr>
            <tr><th>Đang giữ</th>
                <td><asp:Literal ID="ltDangGiu" runat="server" /></td></tr>
        </table>

        <%-- Ba ly do tu choi hien NGAY TREN MAN HINH, truoc khi thu thu chon
             sach. Neu de thu tuc tu choi sau khi da chon xong thi thu thu
             phai lam lai tu dau, va nguoi doc dung cho o quay. --%>
        <asp:Panel ID="pnlCanhBao" runat="server" Visible="false" CssClass="tb tb-loi mt16 mb0">
            <asp:Literal ID="ltCanhBao" runat="server" />
        </asp:Panel>
    </div>

    <div class="the">
        <div class="the-dau">
            <h2 class="mb0">Chọn tài liệu trên kệ</h2>
            <span class="mo nho" data-so-chon="bansao">Chưa chọn quyển nào</span>
        </div>

        <asp:Panel ID="pnlTimSach" runat="server" CssClass="o-hang" DefaultButton="btnTimSach">
            <div class="o-nhom">
                <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                           CssClass="nhan-o">Tìm theo mã vạch hoặc tên tài liệu</asp:Label>
                <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" MaxLength="200" />
            </div>
            <div class="o-nhom khong-gian">
                <asp:Button ID="btnTimSach" runat="server" CssClass="btn" Text="Tìm"
                            OnClick="btnTimSach_Click" CausesValidation="false" />
            </div>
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
            <asp:GridView ID="gvTrenKe" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true">
                <Columns>
                    <asp:TemplateField>
                        <HeaderTemplate>
                            <input type="checkbox" data-chon-tatca="bansao"
                                   title="Chọn tất cả" />
                        </HeaderTemplate>
                        <ItemTemplate>
                            <asp:CheckBox ID="chkChon" runat="server"
                                          data-nhom="bansao" />
                            <asp:HiddenField ID="hdnMaBanSao" runat="server"
                                             Value='<%# Eval("MaBanSao") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Mã vạch">
                        <ItemTemplate><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("MaVach"))) %></span></ItemTemplate>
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

                    <asp:TemplateField HeaderText="Ghi chú">
                        <ItemTemplate>
                            <%# NhanKhachO(Eval("MaChiNhanhGoc")) %>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <asp:Panel ID="pnlKheTrong" runat="server" Visible="false" CssClass="trong">
            Không có bản sao nào trên kệ khớp với từ khoá.
        </asp:Panel>

        <div class="o-nhom mt16">
            <asp:Label ID="lblGhiChu" runat="server" AssociatedControlID="txtGhiChu"
                       CssClass="nhan-o">Ghi chú phiếu (không bắt buộc)</asp:Label>
            <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" MaxLength="300" />
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnLap" runat="server" CssClass="btn btn-primary"
                        Text="Lập phiếu mượn" OnClick="btnLap_Click"
                        CausesValidation="false" data-mot-lan="1" />
            <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoQua_Click" CausesValidation="false" />
        </div>
    </div>
</asp:Panel>

</asp:Content>
