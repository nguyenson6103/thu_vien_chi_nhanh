<%@ Page Language="C#" MasterPageFile="~/MasterPages/Admin.master" AutoEventWireup="true" CodeBehind="QLTaiLieu.aspx.cs" Inherits="WebApp.Admin.QLTaiLieu" %>

<asp:Content ID="cTieuDe" ContentPlaceHolderID="TieuDeTrang" runat="server">Tài liệu</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
<div class="pg-tailieu">

<div class="adm-head">
    <div>
        <h1>Tài liệu</h1>
        <p>Biên mục dùng chung cho mọi chi nhánh: mỗi dòng là một đầu sách.
           Từng cuốn vật lý có mã vạch nằm ở <a href="<%= ResolveUrl("~/Admin/QLBanSao.aspx") %>">Kho bản sao</a>.</p>
    </div>
    <div class="hang-nut">
        <asp:Button ID="btnThem" runat="server" CssClass="btn btn-primary"
                    Text="Thêm tài liệu" OnClick="btnThem_Click"
                    CausesValidation="false" />
    </div>
</div>

<asp:Panel ID="pnlOk" runat="server" Visible="false" CssClass="tb tb-ok" data-toast="1">
    <asp:Literal ID="ltOk" runat="server" />
</asp:Panel>
<asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="tb tb-loi" data-toast="1">
    <asp:Literal ID="ltLoi" runat="server" />
</asp:Panel>

<%-- ==================================================================
     BIEU MAU THEM / SUA: hien NGAY TREN danh sach, trong cung trang.
     Chia ba nhom (thong tin, mo ta, hinh anh) chi la chuyen trinh bay -
     moi o nhap, validator va ValidationGroup "tl" giu nguyen.
     ================================================================== --%>
<asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="panel tl-form" DefaultButton="btnLuu">
    <div class="panel-head">
        <div>
            <h2><asp:Literal ID="ltTieuDeForm" runat="server" /></h2>
            <p>Đây là thông tin của đầu sách, không phải của một cuốn cụ thể.</p>
        </div>
    </div>

    <asp:HiddenField ID="hdnMa" runat="server" Value="0" />

    <div class="panel-body tl-form-body">
        <div class="tl-form-main">
            <section class="form-section">
                <h3 class="form-section-title"><i class="ph ph-list-bullets" aria-hidden="true"></i> Metadata</h3>
                <div class="form-grid">
                    <div class="o-nhom o-rong">
                        <asp:Label ID="lblTieuDe" runat="server" AssociatedControlID="txtTieuDe"
                                   CssClass="nhan-o">Tiêu đề *</asp:Label>
                        <asp:TextBox ID="txtTieuDe" runat="server" CssClass="o-nhap" MaxLength="250" />
                        <asp:RequiredFieldValidator ID="vTieuDe" runat="server" CssClass="loi-o"
                                                    ControlToValidate="txtTieuDe" Display="Dynamic"
                                                    ValidationGroup="tl"
                                                    ErrorMessage="Nhập tiêu đề tài liệu." />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblTacGia" runat="server" AssociatedControlID="txtTacGia"
                                   CssClass="nhan-o">Tác giả</asp:Label>
                        <asp:TextBox ID="txtTacGia" runat="server" CssClass="o-nhap" MaxLength="200" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblISBN" runat="server" AssociatedControlID="txtISBN"
                                   CssClass="nhan-o">Mã ISBN</asp:Label>
                        <asp:TextBox ID="txtISBN" runat="server" CssClass="o-nhap ma-vach" MaxLength="20" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblNXB" runat="server" AssociatedControlID="txtNXB"
                                   CssClass="nhan-o">Nhà xuất bản</asp:Label>
                        <asp:TextBox ID="txtNXB" runat="server" CssClass="o-nhap" MaxLength="150" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblNam" runat="server" AssociatedControlID="txtNam"
                                   CssClass="nhan-o">Năm xuất bản</asp:Label>
                        <asp:TextBox ID="txtNam" runat="server" CssClass="o-nhap mono" MaxLength="4" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblFormLoai" runat="server" AssociatedControlID="ddlLoai"
                                   CssClass="nhan-o">Loại tài liệu *</asp:Label>
                        <asp:DropDownList ID="ddlLoai" runat="server" CssClass="o-chon" />
                    </div>

                    <div class="o-nhom">
                        <asp:Label ID="lblFormChuDe" runat="server" AssociatedControlID="ddlChuDe"
                                   CssClass="nhan-o">Chủ đề</asp:Label>
                        <asp:DropDownList ID="ddlChuDe" runat="server" CssClass="o-chon" />
                    </div>
                </div>
            </section>

            <section class="form-section">
                <h3 class="form-section-title"><i class="ph ph-text-align-left" aria-hidden="true"></i> Mô tả</h3>
                <div class="o-nhom">
                    <asp:Label ID="lblTomTat" runat="server" AssociatedControlID="txtTomTat"
                               CssClass="nhan-o">Tóm tắt</asp:Label>
                    <%-- MaxLength PHAI KHOP muc cat cua TaiLieuBLL.Luu (1000 ky tu).
                         De 2000 o day thi nguoi dung go 1500 ky tu, bam luu, he thong bao
                         "da luu" va am tham cat mat 500 ky tu cuoi - mot loi khong ai
                         phat hien ra cho den luc doc lai ban ghi. --%>
                    <asp:TextBox ID="txtTomTat" runat="server" CssClass="o-nhap" TextMode="MultiLine"
                                 Rows="4" MaxLength="1000" data-dem="demTomTat" />
                    <span id="demTomTat" class="nho mo"></span>
                </div>

                <div class="o-nhom mb0">
                    <asp:CheckBox ID="chkKichHoat" runat="server" Checked="true" CssClass="o-tich"
                                  Text="Hiện trong tra cứu công khai" />
                </div>
            </section>
        </div>

        <section class="form-section tl-form-anh">
            <h3 class="form-section-title"><i class="ph ph-image" aria-hidden="true"></i> Hình ảnh</h3>
            <div class="tl-anh-xem" id="tlAnhXem"><asp:Literal ID="ltBiaHienTai" runat="server" /></div>
            <div class="o-nhom mb0">
                <asp:Label ID="lblBia" runat="server" AssociatedControlID="fuBia"
                           CssClass="nhan-o">Ảnh bìa (JPG/PNG, tối đa 2 MB)</asp:Label>
                <asp:FileUpload ID="fuBia" runat="server" CssClass="o-nhap tl-tep" />
            </div>
        </section>
    </div>

    <div class="panel-foot">
        <span>Trường có dấu * là bắt buộc.</span>
        <div class="hang-nut">
            <asp:Button ID="btnBoQua" runat="server" CssClass="btn" Text="Bỏ qua"
                        OnClick="btnBoQua_Click" CausesValidation="false" />
            <asp:Button ID="btnLuu" runat="server" CssClass="btn btn-primary" Text="Lưu"
                        OnClick="btnLuu_Click" ValidationGroup="tl" />
        </div>
    </div>
</asp:Panel>

<div class="panel">
    <%-- ==============================================================
         BIEN MUC LA DUNG CHUNG CHO CA HE THONG, khong thuoc chi nhanh
         nao. Mot cuon "Lập trình Web với ASP.NET" la MOT dong tai lieu;
         moi chi nhanh giu bao nhieu ban thi do la viec cua bang ban sao.

         Nen o day khong co o loc chi nhanh, va cung khong co phep chan
         theo chi nhanh: dong tai lieu khong co chi nhanh de chan.
         ============================================================== --%>
    <asp:Panel ID="pnlTim" runat="server" CssClass="toolbar" DefaultButton="btnTim">
        <div class="o-nhom grow o-tim-icon">
            <asp:Label ID="lblTuKhoa" runat="server" AssociatedControlID="txtTuKhoa"
                       CssClass="nhan-o">Tiêu đề, tác giả hoặc ISBN</asp:Label>
            <i class="ph ph-magnifying-glass" aria-hidden="true"></i>
            <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" MaxLength="100" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblLoai" runat="server" AssociatedControlID="ddlLocLoai"
                       CssClass="nhan-o">Loại tài liệu</asp:Label>
            <asp:DropDownList ID="ddlLocLoai" runat="server" CssClass="o-chon" />
        </div>

        <div class="o-nhom">
            <asp:Label ID="lblChuDe" runat="server" AssociatedControlID="ddlLocChuDe"
                       CssClass="nhan-o">Chủ đề</asp:Label>
            <asp:DropDownList ID="ddlLocChuDe" runat="server" CssClass="o-chon" />
        </div>

        <asp:Button ID="btnTim" runat="server" CssClass="btn btn-primary"
                    Text="Tìm" OnClick="btnTim_Click" CausesValidation="false" />
    </asp:Panel>

    <div class="bang-cuon">
        <asp:GridView ID="gvTaiLieu" runat="server" CssClass="bang tl-bang"
                      AutoGenerateColumns="false" GridLines="None"
                      UseAccessibleHeader="true" OnRowCommand="gvTaiLieu_RowCommand">
            <Columns>
                <asp:TemplateField HeaderText="Tài liệu">
                    <ItemTemplate>
                        <div class="tl-dau">
                            <%# HienThi.Bia(Eval("AnhBia"), Eval("TieuDe"), Eval("TacGia"), Eval("TenLoai"), Eval("MaTaiLieu"), true) %>
                            <div class="tl-ten">
                                <asp:HyperLink ID="lnkXem" runat="server" CssClass="dam"
                                               NavigateUrl='<%# "~/Pages/ChiTietTaiLieu.aspx?id=" + Eval("MaTaiLieu") %>'
                                               Text='<%# Server.HtmlEncode(Convert.ToString(Eval("TieuDe"))) %>' />
                                <div class="nho mo">
                                    <%# Server.HtmlEncode(Convert.ToString(Eval("TacGia"))) %>
                                    · <%# HienThi.HoacGach(Eval("NhaXuatBan")) %>
                                    <%# HienThi.HoacGach(Eval("NamXuatBan")) %>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="ISBN">
                    <ItemTemplate><span class="ma-vach nho nowrap"><%# HienThi.HoacGach(Eval("MaISBN")) %></span></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Loại">
                    <ItemTemplate>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("TenLoai"))) %>
                        <div class="nho mo"><%# HienThi.HoacGach(Eval("TenChuDe")) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Bản sao" HeaderStyle-CssClass="giua"
                                   ItemStyle-CssClass="giua">
                    <ItemTemplate>
                        <span class="tl-so"><%# Eval("SoBanSao") %></span>
                        <div class="nho mo nowrap">kệ: <%# Eval("SoTrenKe") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Công khai">
                    <ItemTemplate><%# HienThi.NhanBat(Eval("KichHoat")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderStyle-CssClass="td-acts" ItemStyle-CssClass="td-acts">
                    <HeaderTemplate><span class="sr-only">Thao tác</span></HeaderTemplate>
                    <ItemTemplate>
                        <div class="acts">
                            <asp:HyperLink ID="lnkBanSao" runat="server" CssClass="act"
                                           NavigateUrl='<%# "~/Admin/QLBanSao.aspx?tl=" + Eval("MaTaiLieu") %>'
                                           ToolTip="Xem các bản sao vật lý của đầu sách này"><i class="ph ph-barcode" aria-hidden="true"></i><span>Bản sao</span></asp:HyperLink>

                            <%-- CommandName "Sua" va "Xoa" la gia tri nghiep vu,
                                 khong phai chu tieng Viet de doc - khong them
                                 dau vao chung. --%>
                            <asp:LinkButton ID="btnSua" runat="server" CssClass="act"
                                            CommandName="Sua"
                                            CommandArgument='<%# Eval("MaTaiLieu") %>'><i class="ph ph-pencil-simple" aria-hidden="true"></i><span>Sửa</span></asp:LinkButton>

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="act act-do"
                                            CommandName="Xoa"
                                            CommandArgument='<%# Eval("MaTaiLieu") %>'
                                            OnClientClick="return HoiXoa('tài liệu này');"><i class="ph ph-trash" aria-hidden="true"></i><span>Xoá</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:Panel ID="pnlTrong" runat="server" Visible="false" CssClass="trong">
        <strong>Không có tài liệu nào khớp điều kiện lọc.</strong>
        Thử bỏ bớt từ khoá hoặc chọn lại loại, chủ đề.
    </asp:Panel>

    <div class="panel-foot">
        <span><asp:Literal ID="ltTongSo" runat="server" /></span>
        <nav class="phan-trang" aria-label="Phân trang"><asp:Literal ID="ltPhanTrang" runat="server" /></nav>
    </div>
</div>

<p class="ghi-chu">
    <span>Xoá một tài liệu chỉ được khi nó <strong>chưa có bản sao nào</strong>.
    Muốn ngừng cho mượn mà vẫn giữ lịch sử thì bỏ dấu “Hiện trong tra cứu
    công khai”.</span>
</p>

</div>
</asp:Content>

<asp:Content ID="cCuoi" ContentPlaceHolderID="CuoiTrang" runat="server">
<script>
    // Xem truoc anh vua chon (chi phia trinh duyet, khong tai len gi).
    (function () {
        var tep = document.querySelector('.pg-tailieu .tl-tep');
        var khung = document.getElementById('tlAnhXem');
        if (!tep || !khung || !window.URL || !URL.createObjectURL) return;
        tep.addEventListener('change', function () {
            var f = tep.files && tep.files[0];
            var cu = khung.querySelector('.tl-anh-moi');
            if (cu) cu.remove();
            if (!f || !/^image\/(jpeg|png|gif)$/.test(f.type)) return;
            var hop = document.createElement('div');
            hop.className = 'tl-anh-moi';
            var bia = document.createElement('span');
            bia.className = 'bia';
            var img = document.createElement('img');
            img.alt = 'Ảnh vừa chọn';
            img.src = URL.createObjectURL(f);
            bia.appendChild(img);
            var chu = document.createElement('div');
            chu.className = 'nho mo';
            chu.textContent = 'Ảnh vừa chọn (chưa lưu): ' + f.name;
            hop.appendChild(bia);
            hop.appendChild(chu);
            khung.insertBefore(hop, khung.firstChild);
        });
    })();
</script>
</asp:Content>
