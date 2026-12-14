<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLDanhMuc.aspx.cs" Inherits="WebApp.Admin.QLDanhMuc" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Danh mục</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-danhmuc">

<div class="adm-head">
    <div>
        <h1>Danh mục</h1>
        <p>Loại tài liệu quyết định luật cho mượn; chủ đề chỉ dùng để tra cứu.</p>
    </div>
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

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- Tab mo lai sau postback: form nao dang mo thi tab do (server chi dinh),
     con lai theo tab nguoi dung chon lan truoc (sessionStorage, ui.js). --%>
<div class="tv-tabs" role="tablist" aria-label="Danh mục" data-tabs="danhmuc"
     data-tab-mo="<%= pnlFormChuDe.Visible ? "tabChuDe" : (pnlFormLoai.Visible ? "tabLoai" : "") %>">
    <button type="button" class="tv-tab" role="tab" id="tabLoaiNut" aria-controls="tabLoai"><i class="ph ph-books" aria-hidden="true"></i>Loại tài liệu</button>
    <button type="button" class="tv-tab" role="tab" id="tabChuDeNut" aria-controls="tabChuDe"><i class="ph ph-tag" aria-hidden="true"></i>Chủ đề</button>
</div>

<%-- ====================================================== loai tai lieu --%>
<div id="tabLoai" class="tv-tabpanel" role="tabpanel" aria-labelledby="tabLoaiNut">
<div class="dm-luoi<%= pnlFormLoai.Visible ? " co-form" : "" %>">

    <section class="panel">
        <div class="panel-head">
            <div>
                <h2>Loại tài liệu</h2>
                <p>Số ngày mượn, số lần gia hạn và quyền mượn về nhà áp dụng cho mọi bản sao thuộc loại.</p>
            </div>
            <asp:Button ID="btnThemLoai" runat="server" CssClass="btn btn-primary"
                        Text="Thêm loại" OnClick="btnThemLoai_Click"
                        CausesValidation="false" />
        </div>

        <div class="bang-cuon">
            <asp:GridView ID="gvLoai" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true" OnRowCommand="gvLoai_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Tên loại">
                        <ItemTemplate><span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Số ngày mượn" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dm-so"><%# Eval("SoNgayMuon") %></span> <span class="nho mo">ngày</span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Số lần gia hạn" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dm-so"><%# Eval("SoLanGiaHan") %></span> <span class="nho mo">lần</span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Cho phép mượn về nhà">
                        <ItemTemplate><%# HienThi.NhanBat(Eval("ChoMuonVeNha")) %></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Đang dùng">
                        <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Thao tác" HeaderStyle-CssClass="td-acts"
                                       ItemStyle-CssClass="td-acts">
                        <ItemTemplate>
                            <div class="acts">
                                <asp:LinkButton ID="btnSua" runat="server" CssClass="act"
                                                CommandName="Sua"
                                                CommandArgument='<%# Eval("MaLoai") %>'
                                                ToolTip="Sửa loại tài liệu"><i class="ph ph-pencil-simple" aria-hidden="true"></i>Sửa</asp:LinkButton>

                                <asp:LinkButton ID="btnXoa" runat="server" CssClass="act act-do"
                                                CommandName="Xoa"
                                                CommandArgument='<%# Eval("MaLoai") %>'
                                                OnClientClick="return HoiXoa('loại tài liệu này');"
                                                ToolTip="Xoá loại tài liệu" aria-label="Xoá"><i class="ph ph-trash" aria-hidden="true"></i></asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <div class="panel-body dm-ghichu">
            <p class="ghi-chu mb0">
                <span>Sửa số ngày mượn <strong>không đổi những phiếu đã lập</strong>: ngày hẹn
                trả được chốt vào từng dòng chi tiết lúc lập phiếu, nên phiếu cũ giữ
                nguyên hạn cũ. Đó là điều đúng — hạn trả đã in trên tờ phiếu người đọc
                đang giữ.</span>
            </p>
        </div>
    </section>

    <asp:Panel ID="pnlFormLoai" runat="server" Visible="false" CssClass="panel dm-form"
               DefaultButton="btnLuuLoai">
        <div class="panel-head">
            <div>
                <h2><%= hdnMaLoai.Value == "0" ? "Thêm loại tài liệu" : "Sửa loại tài liệu" %></h2>
                <p>Thay đổi áp dụng từ phiếu mượn tiếp theo.</p>
            </div>
        </div>

        <div class="panel-body">
            <asp:HiddenField ID="hdnMaLoai" runat="server" Value="0" />

            <div class="o-nhom">
                <asp:Label ID="lblTenLoai" runat="server" AssociatedControlID="txtTenLoai"
                           CssClass="nhan-o">Tên loại *</asp:Label>
                <asp:TextBox ID="txtTenLoai" runat="server" CssClass="o-nhap" MaxLength="100" />
                <asp:RequiredFieldValidator ID="vTenLoai" runat="server" CssClass="loi-o"
                                            ControlToValidate="txtTenLoai" Display="Dynamic"
                                            ValidationGroup="loai"
                                            ErrorMessage="Nhập tên loại tài liệu." />
            </div>

            <div class="form-grid">
                <div class="o-nhom">
                    <asp:Label ID="lblSoNgay" runat="server" AssociatedControlID="txtSoNgay"
                               CssClass="nhan-o">Số ngày được mượn *</asp:Label>
                    <div class="dm-donvi">
                        <asp:TextBox ID="txtSoNgay" runat="server" CssClass="o-nhap" MaxLength="3" inputmode="numeric" />
                        <span aria-hidden="true">ngày</span>
                    </div>
                </div>

                <div class="o-nhom">
                    <asp:Label ID="lblSoLan" runat="server" AssociatedControlID="txtSoLan"
                               CssClass="nhan-o">Số lần gia hạn tối đa *</asp:Label>
                    <div class="dm-donvi">
                        <asp:TextBox ID="txtSoLan" runat="server" CssClass="o-nhap" MaxLength="2" inputmode="numeric" />
                        <span aria-hidden="true">lần</span>
                    </div>
                </div>
            </div>

            <div class="dm-tich">
                <asp:CheckBox ID="chkVeNha" runat="server" Checked="true" CssClass="o-tich"
                              Text="Cho mượn về nhà" />
                <p class="nho mo">Bỏ dấu này thì loại đó chỉ đọc tại chỗ —
                    <code>sp_PhieuMuon_LapPhieu</code> sẽ từ chối lập phiếu.</p>
            </div>

            <div class="dm-tich">
                <asp:CheckBox ID="chkLoaiKichHoat" runat="server" Checked="true" CssClass="o-tich"
                              Text="Đang dùng" />
            </div>

            <div class="hang-nut dm-nut">
                <asp:Button ID="btnLuuLoai" runat="server" CssClass="btn btn-primary"
                            Text="Lưu" OnClick="btnLuuLoai_Click" ValidationGroup="loai" />
                <asp:Button ID="btnBoLoai" runat="server" CssClass="btn" Text="Bỏ qua"
                            OnClick="btnBoLoai_Click" CausesValidation="false" />
            </div>
        </div>
    </asp:Panel>

</div>
</div>

<%-- ============================================================= chu de --%>
<div id="tabChuDe" class="tv-tabpanel" role="tabpanel" aria-labelledby="tabChuDeNut">
<div class="dm-luoi<%= pnlFormChuDe.Visible ? " co-form" : "" %>">

    <section class="panel">
        <div class="panel-head">
            <div>
                <h2>Chủ đề</h2>
                <p>Dùng để phân nhóm khi tra cứu trên trang công khai.</p>
            </div>
            <asp:Button ID="btnThemChuDe" runat="server" CssClass="btn btn-primary"
                        Text="Thêm chủ đề" OnClick="btnThemChuDe_Click"
                        CausesValidation="false" />
        </div>

        <div class="bang-cuon">
            <asp:GridView ID="gvChuDe" runat="server" CssClass="bang"
                          AutoGenerateColumns="false" GridLines="None"
                          UseAccessibleHeader="true" OnRowCommand="gvChuDe_RowCommand">
                <Columns>
                    <asp:TemplateField HeaderText="Thứ tự" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dm-so mo"><%# Eval("ThuTu") %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Chủ đề">
                        <ItemTemplate><span class="dam"><%# Server.HtmlEncode(Convert.ToString(Eval("TenChuDe"))) %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Đường dẫn">
                        <ItemTemplate><span class="ma-vach nho"><%# Server.HtmlEncode(Convert.ToString(Eval("DuongDan"))) %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Tài liệu" HeaderStyle-CssClass="giua"
                                       ItemStyle-CssClass="giua">
                        <ItemTemplate><span class="dm-so"><%# HienThi.So(Eval("SoTaiLieu")) %></span></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Đang dùng">
                        <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Thao tác" HeaderStyle-CssClass="td-acts"
                                       ItemStyle-CssClass="td-acts">
                        <ItemTemplate>
                            <div class="acts">
                                <asp:LinkButton ID="btnSua" runat="server" CssClass="act"
                                                CommandName="Sua"
                                                CommandArgument='<%# Eval("MaChuDe") %>'
                                                ToolTip="Sửa chủ đề"><i class="ph ph-pencil-simple" aria-hidden="true"></i>Sửa</asp:LinkButton>

                                <asp:LinkButton ID="btnXoa" runat="server" CssClass="act act-do"
                                                CommandName="Xoa"
                                                CommandArgument='<%# Eval("MaChuDe") %>'
                                                OnClientClick="return HoiXoa('chủ đề này');"
                                                ToolTip="Xoá chủ đề" aria-label="Xoá"><i class="ph ph-trash" aria-hidden="true"></i></asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </section>

    <asp:Panel ID="pnlFormChuDe" runat="server" Visible="false" CssClass="panel dm-form"
               DefaultButton="btnLuuChuDe">
        <div class="panel-head">
            <div>
                <h2><%= hdnMaChuDe.Value == "0" ? "Thêm chủ đề" : "Sửa chủ đề" %></h2>
                <p>Đổi tên hay tắt chủ đề không ảnh hưởng tới phiếu mượn.</p>
            </div>
        </div>

        <div class="panel-body">
            <asp:HiddenField ID="hdnMaChuDe" runat="server" Value="0" />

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

            <div class="form-grid">
                <div class="o-nhom">
                    <asp:Label ID="lblThuTu" runat="server" AssociatedControlID="txtThuTu"
                               CssClass="nhan-o">Thứ tự hiển thị</asp:Label>
                    <asp:TextBox ID="txtThuTu" runat="server" CssClass="o-nhap" MaxLength="4" inputmode="numeric" />
                </div>

                <div class="o-nhom dm-tich-o">
                    <asp:CheckBox ID="chkChuDeKichHoat" runat="server" Checked="true" CssClass="o-tich"
                                  Text="Đang dùng" />
                </div>
            </div>

            <div class="hang-nut dm-nut">
                <asp:Button ID="btnLuuChuDe" runat="server" CssClass="btn btn-primary"
                            Text="Lưu" OnClick="btnLuuChuDe_Click" ValidationGroup="chude" />
                <asp:Button ID="btnBoChuDe" runat="server" CssClass="btn" Text="Bỏ qua"
                            OnClick="btnBoChuDe_Click" CausesValidation="false" />
            </div>
        </div>
    </asp:Panel>

</div>
</div>

</div>
</asp:Content>
