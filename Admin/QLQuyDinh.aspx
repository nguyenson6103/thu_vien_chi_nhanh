<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLQuyDinh.aspx.cs" Inherits="WebApp.Admin.QLQuyDinh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tham số hệ thống</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Tham số hệ thống</h1>
        <span class="mo nho"><asp:Literal ID="ltTongSo" runat="server" /></span>
    </div>

    <%-- ==================================================================
         NHUNG CON SO NAY KHONG NAM TRONG MA NGUON, VA DO LA CO Y.

         Han muc muon, phi tre moi ngay, so ngay giu sach dat truoc... deu
         la quyet dinh cua thu vien, khong phai cua nguoi viet ma. Cam chung
         vao ma nguon nghia la moi lan thu vien doi quy dinh thi phai bien
         dich lai va trien khai lai.

         Cac thu tuc doc thang tu bang nay:
           MUON_TOI_DA        - sp_PhieuMuon_LapPhieu (dieu kien thu 7)
           PHI_TRE_MOI_NGAY   - sp_PhieuMuon_NhanTra
           PHI_MAT_MOI_QUYEN  - sp_PhiTre_GhiPhiMat
           THE_SO_THANG       - sp_TheDocGia_GiaHan, sp_User_DangKy
           DAT_GIU_NGAY       - sp_DatTruoc_CapNhatSanSang
           DAT_HIEU_LUC_NGAY  - sp_DatTruoc_Dat
           TRANG_CO           - cac trang tra cuu

         KHOA KHONG THEM VA KHONG XOA DUOC o day: mot khoa moi chi co nghia
         khi co thu tuc doc no, va viec do phai lam trong ma nguon. Mot man
         hinh cho phep them khoa tu do se sinh ra nhung dong khong ai doc -
         va nguoi dung tuong minh vua dat mot quy dinh.
         ================================================================== --%>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="the">
    <div class="bang-cuon">
        <asp:GridView ID="gvQuyDinh" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvQuyDinh_RowCommand"
                      OnRowDataBound="gvQuyDinh_RowDataBound">
            <Columns>
                <asp:TemplateField HeaderText="Khoá">
                    <ItemTemplate>
                        <span class="ma-vach dam"><%# Server.HtmlEncode(Convert.ToString(Eval("Khoa"))) %></span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Ý nghĩa">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("MoTa"))) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Giá trị" ItemStyle-CssClass="giua"
                                   HeaderStyle-CssClass="giua">
                    <ItemTemplate>
                        <%-- O nhap nam TRONG mau nen khong duoc khai bao o tep
                             .designer.cs; code-behind cham vao no bang
                             FindControl trong su kien RowCommand. --%>
                        <asp:TextBox ID="txtGiaTri" runat="server" CssClass="o-nhap"
                                     Style="width:90px;text-align:center;"
                                     MaxLength="6"
                                     Text='<%# Eval("GiaTri") %>' />
                        <asp:HiddenField ID="hdnKhoa" runat="server"
                                         Value='<%# Eval("Khoa") %>' />
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đơn vị">
                    <ItemTemplate><span class="nho mo"><%# DonVi(Eval("Khoa")) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <%-- DisplayIndex, KHONG PHAI ItemIndex.

                             Trong TemplateField cua GridView, "Container" duoc
                             bien dich thanh IDataItemContainer - giao dien do
                             co DisplayIndex va DataItemIndex, nhung KHONG co
                             ItemIndex (ItemIndex la cua RepeaterItem). Viet
                             Container.ItemIndex thi thu vien C# van bien dich
                             sach, va loi CS1061 chi hien ra luc AI DO MO
                             DUNG TRANG NAY - dang mot trang 500 giua khu quan
                             tri. Bo quet HTTP bat duoc chinh vi no mo het moi
                             trang. --%>
                        <asp:LinkButton ID="btnLuu" runat="server" CssClass="btn btn-nho btn-primary"
                                        CommandName="Luu"
                                        CommandArgument='<%# Container.DisplayIndex %>'
                                        Text="Lưu" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        Bảng tham số trống. Đây là một chỗ lệch dữ liệu — script
        <code>03_SeedData.sql</code> luôn nạp bảy khoá bắt buộc.
    </asp:Panel>

    <p class="goi-y mt16 mb0">
        Sửa một tham số có tác dụng <strong>từ giao dịch tiếp theo</strong>.
        Những phiếu đã lập giữ nguyên hạn trả và số lần gia hạn đã chốt — hạn
        đó đã in trên tờ phiếu người đọc đang giữ.
    </p>
</div>

</asp:Content>
