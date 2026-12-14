<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="BaoCao.aspx.cs" Inherits="WebApp.Admin.BaoCao" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Báo cáo</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="the">
    <div class="the-dau">
        <h1 class="mb0">Báo cáo</h1>
        <span class="mo nho">Số liệu tính tại <asp:Literal ID="ltLuc" runat="server" /></span>
    </div>

    <div class="luoi luoi-4">
        <div class="o-so">
            <div class="con-so"><asp:Literal ID="ltSoChiNhanh" runat="server" /></div>
            <div class="nhan-so">chi nhánh</div>
        </div>
        <div class="o-so">
            <div class="con-so"><asp:Literal ID="ltSoTaiLieu" runat="server" /></div>
            <div class="nhan-so">đầu sách trong biên mục</div>
        </div>
        <div class="o-so xanh">
            <div class="con-so"><asp:Literal ID="ltSoTrenKe" runat="server" /></div>
            <div class="nhan-so">bản sao đang trên kệ</div>
        </div>
        <div class="o-so tim">
            <div class="con-so"><asp:Literal ID="ltSoDangMuon" runat="server" /></div>
            <div class="nhan-so">bản sao đang cho mượn</div>
        </div>

        <div class="o-so cam">
            <div class="con-so"><asp:Literal ID="ltSoLuanChuyen" runat="server" /></div>
            <div class="nhan-so">đang trên đường giữa các chi nhánh</div>
        </div>
        <div class="o-so do">
            <div class="con-so"><asp:Literal ID="ltSoQuaHan" runat="server" /></div>
            <div class="nhan-so">lượt quá hạn chưa trả</div>
        </div>
        <div class="o-so">
            <div class="con-so"><asp:Literal ID="ltSoDatTruoc" runat="server" /></div>
            <div class="nhan-so">lượt đặt trước đang chờ</div>
        </div>
        <div class="o-so do">
            <div class="con-so"><asp:Literal ID="ltPhiChuaThu" runat="server" /></div>
            <div class="nhan-so">phí chưa thu</div>
        </div>
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- ================================================== doi soat bo dem --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Đối soát bộ đếm</h2>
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
    <asp:Panel ID="pnlKhopHet" runat="server" Visible="false" CssClass="tb tb-ok">
        Không có chỗ lệch nào. Bốn phép đối soát — số bản sao ghi sẵn của từng
        đầu sách, bản sao “đang cho mượn” so với dòng chi tiết mượn đang mở,
        trạng thái phiếu so với các dòng chi tiết của nó, và lệnh luân chuyển
        đang trên đường so với vị trí bản sao — đều khớp với sổ sự kiện.
    </asp:Panel>

    <asp:Panel ID="pnlCoLech" runat="server" Visible="false">
        <div class="tb tb-loi">
            <strong>Có chỗ lệch dữ liệu.</strong> Mỗi dòng dưới đây là một bộ
            đếm nói khác sổ sự kiện. Hãy xem nhật ký của bản sao hoặc thẻ liên
            quan trước khi sửa bất cứ thứ gì.
        </div>

        <div class="bang-cuon">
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
                            <div class="nho mo">mã <%# Eval("Ma") %></div>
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
</div>

<%-- ==================================================== theo chi nhanh --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Theo chi nhánh</h2>
    </div>

    <div class="bang-cuon">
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

    <p class="goi-y mt16 mb0">
        <strong>Nhận trả hộ</strong> đếm số lượt chi nhánh đó nhận trả một cuốn
        thuộc chi nhánh khác. Mỗi lượt như vậy sinh ra một lệnh luân chuyển, nên
        cột này chính là khối lượng việc mà mô hình “mượn ở đâu, trả ở đâu cũng
        được” tạo ra cho từng chi nhánh.
    </p>
</div>

<%-- ================================================ luong luan chuyen --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Luồng luân chuyển giữa các chi nhánh</h2>
    </div>

    <div class="bang-cuon">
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

    <asp:Panel ID="pnlKhongLuong" runat="server" Visible="false" CssClass="trong">
        Chưa có lệnh luân chuyển nào giữa các chi nhánh.
    </asp:Panel>
</div>

<%-- ======================================================== qua han --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Sách quá hạn chưa trả</h2>
        <span class="mo nho"><asp:Literal ID="ltSoQuaHanBang" runat="server" /></span>
    </div>

    <div class="bang-cuon">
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
                <asp:TemplateField HeaderText="Đọc giả">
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
                <asp:TemplateField HeaderText="Phiếu">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkPhieu" runat="server" CssClass="btn btn-nho"
                                       NavigateUrl='<%# "~/Admin/ChiTietPhieu.aspx?id=" + Eval("MaPhieu") %>'
                                       Text="Xem phiếu" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongQuaHan" runat="server" Visible="false" CssClass="trong">
        Không có cuốn nào quá hạn.
    </asp:Panel>
</div>

<%-- ======================================================== phi tre --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Phí chưa thu</h2>
        <span class="mo nho"><asp:Literal ID="ltTongPhi" runat="server" /></span>
    </div>

    <div class="bang-cuon">
        <asp:GridView ID="gvPhi" runat="server" CssClass="bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvPhi_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Đọc giả">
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
                        <div class="nho mo">phiếu <%# Server.HtmlEncode(Convert.ToString(Eval("SoPhieu"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Số tiền" HeaderStyle-CssClass="phai"
                                   ItemStyle-CssClass="phai">
                    <ItemTemplate><span class="dam"><%# HienThi.SoTien(Eval("SoTien")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:LinkButton ID="btnThu" runat="server" CssClass="btn btn-nho btn-xanh"
                                        CommandName="Thu"
                                        CommandArgument='<%# Eval("MaPhi") %>'
                                        OnClientClick="return HoiThucHien('Xác nhận đã thu khoản phí này bằng tiền mặt tại quầy?');"
                                        Text="Đã thu" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlKhongPhi" runat="server" Visible="false" CssClass="trong">
        Không còn khoản phí nào chưa thu.
    </asp:Panel>

    <asp:Literal ID="ltPhanTrangPhi" runat="server" />
</div>

<%-- ================================================== sach muon nhieu --%>
<div class="the">
    <div class="the-dau">
        <h2 class="mb0">Mười đầu sách được mượn nhiều nhất</h2>
    </div>

    <div class="bang-cuon">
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

    <asp:Panel ID="pnlKhongMuon" runat="server" Visible="false" CssClass="trong">
        Chưa có lượt mượn nào.
    </asp:Panel>
</div>

</asp:Content>
