<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLDanhMuc.aspx.cs" Inherits="WebApp.Admin.QLDanhMuc" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Danh mục</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Danh mục</h1>
    </div>

    <%-- ==============================================================
         HAI DANH MUC NAY KHONG CUNG VAI TRO, du hai bang trong nhu nhau:

         LOAI TAI LIEU quyet dinh NGHIEP VU. So ngay muon, so lan gia han
         va "cho muon ve nha" duoc sp_PhieuMuon_LapPhieu doc truc tiep -
         doi mot con so o day la doi luat cho muon cua moi cuon thuoc loai
         do, ke tu phieu tiep theo.

         CHU DE chi de TRA CUU. Doi ten hay tat mot chu de khong lam thay
         doi mot phep tinh nao.

         Nen o day nut xoa cua loai tai lieu duoc canh bao khac han.
         ============================================================== --%>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- ====================================================== loai tai lieu --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Loại tài liệu</h2>
        <asp:Button ID="btnThemLoai" runat="server" CssClass="btn btn-primary"
                    Text="Thêm loại" OnClick="btnThemLoai_Click"
                    CausesValidation="false" />
    </div>

    <asp:Panel ID="pnlFormLoai" runat="server" Visible="false" CssClass="tb tb-tin"
               DefaultButton="btnLuuLoai">
        <asp:HiddenField ID="hdnMaLoai" runat="server" Value="0" />

        <div class="luoi luoi-2">
            <div class="o-nhom">
                <asp:Label ID="lblTenLoai" runat="server" AssociatedControlID="txtTenLoai"
                           CssClass="nhan-o">Tên loại *</asp:Label>
                <asp:TextBox ID="txtTenLoai" runat="server" CssClass="o-nhap" MaxLength="100" />
                <asp:RequiredFieldValidator ID="vTenLoai" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtTenLoai" Display="Dynamic"
                                            ValidationGroup="loai"
                                            ErrorMessage="Nhập tên loại tài liệu." />
            </div>

            <div class="o-nhom">
                <asp:Label ID="lblSoNgay" runat="server" AssociatedControlID="txtSoNgay"
                           CssClass="nhan-o">Số ngày được mượn *</asp:Label>
                <asp:TextBox ID="txtSoNgay" runat="server" CssClass="o-nhap" MaxLength="3" />
            </div>

            <div class="o-nhom">
                <asp:Label ID="lblSoLan" runat="server" AssociatedControlID="txtSoLan"
                           CssClass="nhan-o">Số lần gia hạn tối đa *</asp:Label>
                <asp:TextBox ID="txtSoLan" runat="server" CssClass="o-nhap" MaxLength="2" />
            </div>

            <div class="o-nhom">
                <asp:CheckBox ID="chkVeNha" runat="server" Checked="true"
                              Text="Cho mượn về nhà" />
                <div class="nho mo">Bỏ dấu này thì loại đó chỉ đọc tại chỗ —
                    <code>sp_PhieuMuon_LapPhieu</code> sẽ từ chối lập phiếu.</div>
            </div>
        </div>

        <div class="o-nhom">
            <asp:CheckBox ID="chkLoaiKichHoat" runat="server" Checked="true"
                          Text="Đang dùng" />
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnLuuLoai" runat="server" CssClass="btn btn-primary"
                        Text="Lưu" OnClick="btnLuuLoai_Click" ValidationGroup="loai" />
            <asp:Button ID="btnBoLoai" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoLoai_Click" CausesValidation="false" />
        </div>
    </asp:Panel>

    <div class="bang-cuon">
        <asp:GridView ID="gvLoai" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvLoai_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Loại tài liệu">
                    <ItemTemplate><span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Ngày mượn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# Eval("SoNgayMuon") %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Lần gia hạn" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# Eval("SoLanGiaHan") %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Mượn về nhà">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("ChoMuonVeNha")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đang dùng">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <asp:LinkButton ID="btnSua" runat="server" CssClass="btn btn-nho"
                                            CommandName="Sua"
                                            CommandArgument='<%# Eval("MaLoai") %>'
                                            Text="Sửa" />

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="btn btn-nho btn-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaLoai") %>'
                                            OnClientClick="return HoiXoa('loại tài liệu này');"
                                            Text="Xoá" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <p class="goi-y mt16 mb0">
        Sửa số ngày mượn <strong>không đổi những phiếu đã lập</strong>: ngày hẹn
        trả được chốt vào từng dòng chi tiết lúc lập phiếu, nên phiếu cũ giữ
        nguyên hạn cũ. Đó là điều đúng — hạn trả đã in trên tờ phiếu người đọc
        đang giữ.
    </p>
</div>

<%-- ============================================================= chu de --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Chủ đề</h2>
        <asp:Button ID="btnThemChuDe" runat="server" CssClass="btn btn-primary"
                    Text="Thêm chủ đề" OnClick="btnThemChuDe_Click"
                    CausesValidation="false" />
    </div>

    <asp:Panel ID="pnlFormChuDe" runat="server" Visible="false" CssClass="tb tb-tin"
               DefaultButton="btnLuuChuDe">
        <asp:HiddenField ID="hdnMaChuDe" runat="server" Value="0" />

        <div class="luoi luoi-2">
            <div class="o-nhom">
                <asp:Label ID="lblTenChuDe" runat="server" AssociatedControlID="txtTenChuDe"
                           CssClass="nhan-o">Tên chủ đề *</asp:Label>
                <asp:TextBox ID="txtTenChuDe" runat="server" CssClass="o-nhap" MaxLength="150" />
                <asp:RequiredFieldValidator ID="vTenChuDe" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtTenChuDe" Display="Dynamic"
                                            ValidationGroup="chude"
                                            ErrorMessage="Nhập tên chủ đề." />
            </div>

            <div class="o-nhom">
                <asp:Label ID="lblDuongDan" runat="server" AssociatedControlID="txtDuongDan"
                           CssClass="nhan-o">Đường dẫn</asp:Label>
                <asp:TextBox ID="txtDuongDan" runat="server" CssClass="o-nhap ma-vach"
                             MaxLength="80" placeholder="cong-nghe-thong-tin" />
                <span class="nho mo">Để trống thì hệ thống tự tạo từ tên chủ đề.</span>
            </div>

            <div class="o-nhom">
                <asp:Label ID="lblThuTu" runat="server" AssociatedControlID="txtThuTu"
                           CssClass="nhan-o">Thứ tự hiển thị</asp:Label>
                <asp:TextBox ID="txtThuTu" runat="server" CssClass="o-nhap" MaxLength="4" />
            </div>

            <div class="o-nhom">
                <asp:CheckBox ID="chkChuDeKichHoat" runat="server" Checked="true"
                              Text="Đang dùng" />
            </div>
        </div>

        <div class="hang-nut">
            <asp:Button ID="btnLuuChuDe" runat="server" CssClass="btn btn-primary"
                        Text="Lưu" OnClick="btnLuuChuDe_Click" ValidationGroup="chude" />
            <asp:Button ID="btnBoChuDe" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoChuDe_Click" CausesValidation="false" />
        </div>
    </asp:Panel>

    <div class="bang-cuon">
        <asp:GridView ID="gvChuDe" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvChuDe_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Thứ tự" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# Eval("ThuTu") %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Chủ đề">
                    <ItemTemplate><span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChuDe"))) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đường dẫn">
                    <ItemTemplate><span class="ma-vach nho"><%# Server.HtmlEncode(Convert.ToString(Eval("DuongDan"))) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Tài liệu" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate><%# HienThi.So(Eval("SoTaiLieu")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đang dùng">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="hang-nut">
                            <asp:LinkButton ID="btnSua" runat="server" CssClass="btn btn-nho"
                                            CommandName="Sua"
                                            CommandArgument='<%# Eval("MaChuDe") %>'
                                            Text="Sửa" />

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="btn btn-nho btn-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaChuDe") %>'
                                            OnClientClick="return HoiXoa('chủ đề này');"
                                            Text="Xoá" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</div>

</asp:Content>
