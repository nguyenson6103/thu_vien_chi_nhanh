/* ============================================================================
   THU VIEN PHAN TAN TRUC TUYEN - Nhom 06, lop IT15.055

   JavaScript TU VIET, KHONG DUNG THU VIEN NGOAI va khong tai gi tu CDN.

   ------------------------------------------------------------------------
   NGUYEN TAC: TEP NAY CHI LO TIEN LOI, KHONG LO AN TOAN.

   Moi thu o day - hoi truoc khi xoa, dem ky tu, chon tat ca o tich, khong
   cho bam hai lan - deu co the bi vo hieu bang cach tat JavaScript hoac gui
   mot yeu cau HTTP viet tay. Vi vay khong mot phep kiem nao o day duoc coi
   la mot lop bao ve: MOI dieu kien that su nam trong stored procedure va
   tang BLL.

   Vi du ro nhat: ham HoiXoa() ben duoi chi hien mot hop thoai. Nguoi dung
   bam Cancel thi postback khong xay ra - nhung mot yeu cau POST viet tay
   thi khong di qua hop thoai nao ca. Cai chan that su la phep kiem quyen so
   huu trong BLL va rang buoc khoa ngoai o CSDL.
   ------------------------------------------------------------------------
   ============================================================================ */

(function () {
    "use strict";

    /* ----------------------------------------------------------------------
       Hoi truoc khi lam viec khong hoan lai duoc.
       Goi tu markup: OnClientClick="return HoiXoa('bản sao này');"
       ---------------------------------------------------------------------- */
    window.HoiXoa = function (ten) {
        return window.confirm("Bạn có chắc muốn xoá " + (ten || "mục này") + " không?");
    };

    window.HoiThucHien = function (cau) {
        return window.confirm(cau || "Bạn có chắc muốn thực hiện thao tác này?");
    };

    /* ----------------------------------------------------------------------
       Dem ky tu con lai cho o nhap dai.

       Doc thuoc tinh maxlength cua chinh o do thay vi truyen con so vao:
       neu truyen tay thi som muon con so tren trang se lech voi maxlength,
       va nguoi dung se thay "con 200 ky tu" trong khi trinh duyet da chan
       o 100.
       ---------------------------------------------------------------------- */
    function ganDemKyTu() {
        var os = document.querySelectorAll("[data-dem]");
        for (var i = 0; i < os.length; i++) {
            (function (o) {
                var dich = document.getElementById(o.getAttribute("data-dem"));
                if (!dich) return;

                var toiDa = parseInt(o.getAttribute("maxlength"), 10);
                if (!toiDa || toiDa < 1) return;

                // Chi hien khi gan toi han (con <=20 ky tu hoac <=20%),
                // khong hien lien tuc ngay tu dau de form do nhin hon.
                function ve() {
                    var con = toiDa - o.value.length;
                    var nguong = Math.min(20, Math.ceil(toiDa * 0.2));
                    if (con <= nguong) {
                        dich.textContent = "Còn " + con + " ký tự";
                        dich.style.color = con < 20 ? "#b02a2a" : "";
                    } else {
                        dich.textContent = "";
                        dich.style.color = "";
                    }
                }

                o.addEventListener("input", ve);
                ve();
            })(os[i]);
        }
    }

    /* ----------------------------------------------------------------------
       O tich "chon tat ca" trong bang.

       Chi tich nhung o CUNG TEN NHOM va DANG HIEN. Bo qua o bi an la co y:
       mot dong da loc khoi bang khong nen bi chon ngam - nguoi dung se lap
       phieu cho nhung ban sao ho khong nhin thay.
       ---------------------------------------------------------------------- */
    function ganChonTatCa() {
        var dau = document.querySelectorAll("[data-chon-tatca]");
        for (var i = 0; i < dau.length; i++) {
            (function (o) {
                var nhom = o.getAttribute("data-chon-tatca");
                o.addEventListener("change", function () {
                    var con = oTrongNhom(nhom);
                    for (var j = 0; j < con.length; j++) {
                        if (con[j].offsetParent !== null) con[j].checked = o.checked;
                    }
                    capNhatSoChon(nhom);
                });
            })(dau[i]);
        }

        /* asp:CheckBox dat data-nhom len <span> boc ngoai: lay ca input ben trong */
        var con = document.querySelectorAll("input[data-nhom], [data-nhom] input[type='checkbox']");
        for (var k = 0; k < con.length; k++) {
            con[k].addEventListener("change", function () {
                var goc = this.closest("[data-nhom]");
                if (goc) capNhatSoChon(goc.getAttribute("data-nhom"));
            });
        }
    }

    function oTrongNhom(nhom) {
        return document.querySelectorAll("input[data-nhom='" + nhom + "'], [data-nhom='" + nhom + "'] input[type='checkbox']");
    }

    function capNhatSoChon(nhom) {
        var dich = document.querySelector("[data-so-chon='" + nhom + "']");
        if (!dich) return;

        var con = oTrongNhom(nhom);
        var so = 0;
        for (var i = 0; i < con.length; i++) {
            if (con[i].checked) so++;
        }
        dich.textContent = so > 0 ? ("Đã chọn " + so + " quyển") : "Chưa chọn quyển nào";
    }

    /* ----------------------------------------------------------------------
       Chan bam hai lan vao nut ghi.

       Lap phieu muon va nhan tra la hai thao tac GHI: bam hai lan nhanh se
       gui hai postback. O may chu, lan thu hai se bi tu choi (ban sao khong
       con tren ke nua), nen khong sinh du lieu sai - nhung nguoi dung nhan
       duoc mot thong bao loi kho hieu ngay sau khi vua thanh cong.

       Chi vo hieu SAU khi trang da qua validation, va dat lai neu trang
       khong gui di - neu khong thi mot o nhap sai se lam nut chet han.
       ---------------------------------------------------------------------- */
    function ganChanBamKep() {
        var nut = document.querySelectorAll("[data-mot-lan]");
        for (var i = 0; i < nut.length; i++) {
            nut[i].addEventListener("click", function (e) {
                var o = this;

                // Confirm bi Huy hoac handler inline da chan click: khong khoa nut.
                if (e.defaultPrevented) return;

                // Validation cua Web Forms dat Page_IsValid sau khi chay.
                if (typeof window.Page_IsValid !== "undefined"
                    && window.Page_IsValid === false) return;

                var chu = o.value || o.textContent;
                window.setTimeout(function () {
                    o.disabled = true;
                    if (o.value !== undefined) o.value = "Đang xử lý...";
                }, 0);

                // Neu 8 giay sau trang van chua roi di thi coi nhu postback
                // that bai - mo lai nut de nguoi dung thu lai duoc.
                window.setTimeout(function () {
                    if (o.disabled) {
                        o.disabled = false;
                        if (o.value !== undefined) o.value = chu;
                    }
                }, 8000);
            });
        }
    }

    /* ----------------------------------------------------------------------
       Danh dau muc menu dang mo.

       So khop theo DUONG DAN TEP, khong so khop ca chuoi dia chi: trang
       tra cuu co them "?q=..." va "?trang=2", so ca chuoi thi khong bao gio
       khop va menu se khong bao gio sang.
       ---------------------------------------------------------------------- */
    function danhDauMenu() {
        var duong = window.location.pathname.toLowerCase();
        var a = document.querySelectorAll(".menu a");

        for (var i = 0; i < a.length; i++) {
            var href = a[i].getAttribute("href");
            if (!href) continue;

            var tep = href.split("?")[0].toLowerCase();
            var vi = tep.lastIndexOf("/");
            if (vi >= 0) tep = tep.substring(vi + 1);

            if (tep.length > 0 && duong.indexOf("/" + tep) >= 0) {
                a[i].className += " dang";
            }
        }
    }

    /* ----------------------------------------------------------------------
       In trang - dung o trang chi tiet phieu muon.
       ---------------------------------------------------------------------- */
    window.InTrang = function () {
        window.print();
        return false;
    };

    document.addEventListener("DOMContentLoaded", function () {
        ganDemKyTu();
        ganChonTatCa();
        ganChanBamKep();
        danhDauMenu();
    });
})();

/* Nut hien/an mat khau (Dang nhap/Dang ky/Doi mat khau). Web Forms dung
   <input type="password">, doi thuoc tinh type la du - khong dung tao o
   thu hai vi se lam hong postback va lo mat khau trong ViewState. CSS
   (site.css) lo het viec an/hien icon Eye/EyeOff qua [aria-pressed]. */
(function () {
    'use strict';
    function ganHienAnMatKhau() {
        var ds = document.querySelectorAll('[data-hien-matkhau]');
        for (var i = 0; i < ds.length; i++) {
            (function (nut) {
                nut.addEventListener('click', function () {
                    var o = document.getElementById(nut.getAttribute('data-hien-matkhau'));
                    if (!o) return;
                    var dangAn = o.type === 'password';
                    o.type = dangAn ? 'text' : 'password';
                    nut.setAttribute('aria-pressed', dangAn ? 'true' : 'false');
                    nut.setAttribute('aria-label', dangAn ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
                    o.focus();
                });
            })(ds[i]);
        }
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', ganHienAnMatKhau);
    } else {
        ganHienAnMatKhau();
    }
})();
