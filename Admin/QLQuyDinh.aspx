<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLQuyDinh.aspx.cs" Inherits="WebApp.Admin.QLQuyDinh" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tham số hệ thống</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-quydinh">

<div class="adm-head">
    <div>
        <h1>Tham số hệ thống</h1>
        <p>Những con số nghiệp vụ mà các thủ tục mượn, trả, đặt trước và tính phí đọc trực tiếp.</p>
    </div>
    <span class="nhan nhan-xam qd-tong"><asp:Literal ID="ltTongSo" runat="server" /></span>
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

     Trinh bay: code-behind sap cac dong theo nhom nghiep vu va chen tieu
     de nhom vao dong dau cua moi nhom (DauNhom). Moi dong van co nut Lưu
     rieng - khong tu luu.
     ================================================================== --%>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<div class="qd-luoi">
    <div class="qd-chinh">
        <asp:GridView ID="gvQuyDinh" runat="server" CssClass="qd-bang"
                      AutoGenerateColumns="false" GridLines="None" ShowHeader="false"
                      UseAccessibleHeader="true" OnRowCommand="gvQuyDinh_RowCommand"
                      OnRowDataBound="gvQuyDinh_RowDataBound">
            <Columns>
                <asp:TemplateField ItemStyle-CssClass="qd-td-nhom">
                    <ItemTemplate><%# DauNhom(Container.DataItemIndex) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField ItemStyle-CssClass="qd-td-ten">
                    <ItemTemplate>
                        <span class="qd-ten"><%# Server.HtmlEncode(Convert.ToString(Eval("MoTa"))) %></span>
                        <span class="qd-khoa"><span class="ma-vach"><%# Server.HtmlEncode(Convert.ToString(Eval("Khoa"))) %></span> · <%# DonVi(Eval("Khoa")) %></span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField ItemStyle-CssClass="qd-td-gt">
                    <ItemTemplate>
                        <%-- O nhap nam TRONG mau nen khong duoc khai bao o tep
                             .designer.cs; code-behind cham vao no bang
                             FindControl trong su kien RowCommand. --%>
                        <span class="qd-o">
                            <asp:TextBox ID="txtGiaTri" runat="server" CssClass="o-nhap"
                                         MaxLength="6" inputmode="numeric"
                                         Text='<%# Eval("GiaTri") %>' />
                            <span class="qd-dv" aria-hidden="true"><%# DonViNgan(Eval("Khoa")) %></span>
                        </span>
                        <asp:HiddenField ID="hdnKhoa" runat="server"
                                         Value='<%# Eval("Khoa") %>' />
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField ItemStyle-CssClass="qd-td-nut">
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
                        <asp:LinkButton ID="btnLuu" runat="server" CssClass="btn btn-nho btn-soft"
                                        CommandName="Luu"
                                        CommandArgument='<%# Container.DisplayIndex %>'
                                        ToolTip='<%# "Lưu " + Eval("Khoa") %>'><i class="ph ph-floppy-disk" aria-hidden="true"></i>Lưu</asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>

        <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
            <strong>Bảng tham số trống</strong>
            Đây là một chỗ lệch dữ liệu — script
            <code>03_SeedData.sql</code> luôn nạp bảy khoá bắt buộc.
        </asp:Panel>
    </div>

    <aside class="qd-ben">
        <div class="panel">
            <div class="panel-head"><h2>Cách lưu</h2></div>
            <div class="panel-body">
                <p class="qd-ben-p">Mỗi tham số được lưu riêng bằng nút <strong>Lưu</strong> trên chính dòng đó. Trang không tự lưu khi bạn gõ.</p>
                <p class="ghi-chu mb0">
                    <span>Sửa một tham số có tác dụng <strong>từ giao dịch tiếp theo</strong>.
                    Những phiếu đã lập giữ nguyên hạn trả và số lần gia hạn đã chốt — hạn
                    đó đã in trên tờ phiếu người đọc đang giữ.</span>
                </p>
            </div>
        </div>
    </aside>
</div>

</div>
</asp:Content>
