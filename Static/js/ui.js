/* ============================================================================
   ui.js - tuong tac giao dien (Bulma khong co JavaScript di kem).

   - Menu dien thoai (drawer) va menu tai khoan (dropdown) cua khu cong khai.
   - Sidebar khu nghiep vu: thu gon tren may tinh, drawer tren dien thoai.
   - Danh dau muc menu dang mo + breadcrumb nhom.
   - Hop xac nhan SweetAlert2: thay window.confirm cua HoiXoa/HoiThucHien
     (site.js) va ho tro thuoc tinh data-xac-nhan="Cau hoi".
   - Thong bao Toastify cho .tb[data-toast].
   - Tabs: [data-tabs] > .tv-tab[aria-controls] + .tv-tabpanel.
   - Enter trong o quet ma: [data-enter="IdNut"] bam dung nut do, khong gui
     nham nut mac dinh cua form.

   NGUYEN TAC (giong site.js): tep nay chi lo TIEN LOI. Moi phep kiem that su
   nam o BLL va stored procedure; tat JavaScript thi trang van chay duoc
   (hop xac nhan quay ve window.confirm, menu van hien).
   ============================================================================ */
(function () {
    'use strict';

    var doc = document;
    var html = doc.documentElement;
    function $$(sel, goc) { return Array.prototype.slice.call((goc || doc).querySelectorAll(sel)); }
    function giam() { return window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches; }

    /* ------------------------------------------------------------------
       Drawer dung chung: mo/dong mot khoi + lop phu, Esc de dong, tra
       focus ve nut mo.
       ------------------------------------------------------------------ */
    function taoDrawer(khoi, lopPhu, nutMo, nutDong) {
        if (!khoi) return null;
        var dangMo = false;
        function mo() {
            dangMo = true;
            khoi.classList.add('mo');
            if (lopPhu) lopPhu.hidden = false;
            $$('[aria-controls="' + khoi.id + '"]').forEach(function (n) { n.setAttribute('aria-expanded', 'true'); });
            doc.body.style.overflow = 'hidden';
            var dau = khoi.querySelector('a, button, input');
            if (dau) window.setTimeout(function () { dau.focus(); }, 50);
        }
        function dong(traFocus) {
            if (!dangMo) return;
            dangMo = false;
            khoi.classList.remove('mo');
            if (lopPhu) lopPhu.hidden = true;
            $$('[aria-controls="' + khoi.id + '"]').forEach(function (n) { n.setAttribute('aria-expanded', 'false'); });
            doc.body.style.overflow = '';
            if (traFocus !== false && nutMo) nutMo.focus();
        }
        if (lopPhu) lopPhu.addEventListener('click', function () { dong(); });
        if (nutDong) nutDong.addEventListener('click', function () { dong(); });
        doc.addEventListener('keydown', function (e) { if (e.key === 'Escape') dong(); });
        return { mo: mo, dong: dong, dangMo: function () { return dangMo; } };
    }

    /* ---------------- Khu cong khai ---------------- */
    function khoiTaoHeader() {
        var menu = doc.getElementById('hdrMenu');
        if (!menu) return;
        var burger = doc.querySelector('.hdr-burger');
        var d = taoDrawer(menu, doc.querySelector('.hdr-overlay'), burger, menu.querySelector('.hdr-close'));
        if (burger) burger.addEventListener('click', function () { d.mo(); });
        window.addEventListener('resize', function () { if (window.innerWidth > 1024 && d.dangMo()) d.dong(false); });

        // Dropdown tai khoan
        $$('[data-dropdown]').forEach(function (dd) {
            var nut = dd.querySelector('button');
            if (!nut) return;
            function dong() { dd.classList.remove('mo'); nut.setAttribute('aria-expanded', 'false'); }
            nut.addEventListener('click', function (e) {
                e.stopPropagation();
                var mo = !dd.classList.contains('mo');
                dd.classList.toggle('mo', mo);
                nut.setAttribute('aria-expanded', mo ? 'true' : 'false');
            });
            doc.addEventListener('click', function (e) { if (!dd.contains(e.target)) dong(); });
            dd.addEventListener('keydown', function (e) { if (e.key === 'Escape') { dong(); nut.focus(); } });
        });
    }

    /* ---------------- Khu nghiep vu ---------------- */
    function khoiTaoSidebar() {
        var side = doc.getElementById('admSide');
        if (!side) return;
        var nut = doc.querySelector('.adm-toggle');
        var d = taoDrawer(side, doc.querySelector('.adm-overlay'), nut, side.querySelector('.adm-side-close'));
        function laDiDong() { return window.innerWidth <= 1024; }
        function capNhatAria() {
            if (!nut || laDiDong()) return;
            nut.setAttribute('aria-expanded', html.classList.contains('sb-thu') ? 'false' : 'true');
        }
        if (nut) nut.addEventListener('click', function () {
            if (laDiDong()) { d.mo(); return; }
            var thu = html.classList.toggle('sb-thu');
            try { localStorage.setItem('tv-sb-thu', thu ? '1' : '0'); } catch (e) { }
            capNhatAria();
        });
        window.addEventListener('resize', function () { if (!laDiDong() && d.dangMo()) d.dong(false); });
        if (laDiDong() && nut) nut.setAttribute('aria-expanded', 'false'); else capNhatAria();
    }

    /* ---------------- Danh dau menu dang mo ---------------- */
    function danhDauMenu() {
        var duong = window.location.pathname.toLowerCase();
        $$('[data-match]').forEach(function (a) {
            var khop = a.getAttribute('data-match').split('|').some(function (m) {
                if (!m) return false;
                if (m.charAt(m.length - 1) === '$') {
                    var goc = m.slice(0, -1);
                    return duong.slice(-goc.length) === goc;
                }
                return duong.indexOf(m) >= 0;
            });
            if (khop) { a.classList.add('dang'); a.setAttribute('aria-current', 'page'); }
        });
        // Menu tai khoan: so ten tep
        $$('.acc-menu a').forEach(function (a) {
            var tep = (a.getAttribute('href') || '').split('?')[0].toLowerCase();
            tep = tep.substring(tep.lastIndexOf('/') + 1);
            if (tep && duong.slice(-tep.length - 1) === '/' + tep) a.classList.add('dang');
        });
        // Breadcrumb khu nghiep vu: ten nhom cua muc dang mo
        var dang = doc.querySelector('.adm-nav a.dang');
        var o = doc.querySelector('.adm-crumb-group');
        if (dang && o) {
            var nhom = dang.closest('.adm-nav-group');
            var tieuDe = nhom && nhom.querySelector('.adm-nav-title');
            var tenMuc = (dang.textContent || '').trim();
            var trang = doc.querySelector('.adm-crumb strong');
            if (tieuDe) {
                o.textContent = tieuDe.textContent.trim();
                o.hidden = false;
                var sep = doc.querySelector('.adm-crumb-sep2');
                if (sep) sep.hidden = false;
            }
            if (trang && !trang.textContent.trim()) trang.textContent = tenMuc;
        }
    }

    /* ------------------------------------------------------------------
       Hop xac nhan (SweetAlert2).
       ------------------------------------------------------------------ */
    var nutVuaBam = null;
    doc.addEventListener('click', function (e) {
        var t = e.target && e.target.closest ? e.target.closest('input, button, a') : null;
        if (t) nutVuaBam = t;
    }, true);

    function hoi(opt) {
        if (!window.Swal) return Promise.resolve(window.confirm(opt.cau));
        return window.Swal.fire({
            title: opt.tieuDe || 'Xác nhận thao tác',
            text: opt.cau,
            icon: opt.nguyHiem ? 'warning' : 'question',
            showCancelButton: true,
            confirmButtonText: opt.nut || 'Đồng ý',
            cancelButtonText: 'Huỷ',
            reverseButtons: true,
            focusCancel: true,
            buttonsStyling: false,
            returnFocus: true,
            showClass: giam() ? { popup: '' } : undefined,
            hideClass: giam() ? { popup: '' } : undefined,
            customClass: {
                popup: 'tv-swal',
                confirmButton: opt.nguyHiem ? 'btn btn-do' : 'btn btn-primary',
                cancelButton: 'btn'
            }
        }).then(function (r) { return !!r.isConfirmed; });
    }

    // Bam lai chinh nut do sau khi nguoi dung dong y. Co __tvOk de lan bam
    // thu hai di thang qua, khong hoi lai.
    function bamLai(el) {
        el.__tvOk = true;
        el.click();
        window.setTimeout(function () { el.__tvOk = false; }, 0);
    }

    function hoiChoNut(el, opt) {
        if (el && el.__tvOk) { el.__tvOk = false; return true; }
        if (!el || !window.Swal) return window.confirm(opt.cau);
        hoi(opt).then(function (ok) { if (ok) bamLai(el); });
        return false;
    }

    // Ghi de ham cua site.js (goi tu OnClientClick="return HoiXoa('...');")
    window.HoiXoa = function (ten) {
        return hoiChoNut(nutVuaBam, {
            tieuDe: 'Xác nhận xoá',
            cau: 'Bạn có chắc muốn xoá ' + (ten || 'mục này') + ' không?',
            nut: 'Xoá', nguyHiem: true
        });
    };
    window.HoiThucHien = function (cau) {
        return hoiChoNut(nutVuaBam, { cau: cau || 'Bạn có chắc muốn thực hiện thao tác này?' });
    };

    // data-xac-nhan="Cau hoi" [data-xac-nhan-nut="Xoá"] [data-xac-nhan-loai="xoa"]
    doc.addEventListener('click', function (e) {
        var el = e.target && e.target.closest ? e.target.closest('[data-xac-nhan]') : null;
        if (!el) return;
        if (el.__tvOk) { el.__tvOk = false; return; }
        if (!window.Swal) {
            if (!window.confirm(el.getAttribute('data-xac-nhan'))) { e.preventDefault(); e.stopImmediatePropagation(); }
            return;
        }
        e.preventDefault();
        e.stopImmediatePropagation();
        var xoa = el.getAttribute('data-xac-nhan-loai') === 'xoa';
        hoi({
            tieuDe: xoa ? 'Xác nhận xoá' : 'Xác nhận thao tác',
            cau: el.getAttribute('data-xac-nhan'),
            nut: el.getAttribute('data-xac-nhan-nut') || (xoa ? 'Xoá' : 'Đồng ý'),
            nguyHiem: xoa
        }).then(function (ok) { if (ok) bamLai(el); });
    }, true);

    /* ---------------- Thong bao (Toastify) ---------------- */
    function toast(chu, ok) {
        if (!chu) return;
        if (!window.Toastify) return;
        window.Toastify({
            text: chu, duration: ok ? 4500 : 7000, close: true,
            gravity: 'top', position: 'right', stopOnFocus: true,
            className: 'tv-toast ' + (ok ? 'ok' : 'loi'),
            style: { background: '' },
            ariaLive: ok ? 'polite' : 'assertive'
        }).showToast();
    }
    window.TV = window.TV || {};
    window.TV.toast = toast;

    function khoiTaoToast() {
        $$('.tb[data-toast]').forEach(function (el) {
            if (el.__tvToast || el.offsetParent === null) return;
            el.__tvToast = true;
            var chu = (el.textContent || '').replace(/\s+/g, ' ').trim();
            if (!chu) return;
            var ok = el.classList.contains('tb-ok');
            toast(chu, ok);
            if (ok && el.getAttribute('data-toast') !== 'giu') el.hidden = true;  // thanh cong: toast la du
        });
    }

    /* ---------------- Tabs ---------------- */
    function khoiTaoTabs() {
        $$('[data-tabs]').forEach(function (nhom) {
            if (nhom.__tvTabs) return;
            nhom.__tvTabs = true;
            var tabs = $$('.tv-tab', nhom);
            var khoa = 'tv-tab:' + window.location.pathname + ':' + (nhom.getAttribute('data-tabs') || '');
            function chon(tab, luu) {
                tabs.forEach(function (t) {
                    var on = t === tab;
                    t.setAttribute('aria-selected', on ? 'true' : 'false');
                    t.tabIndex = on ? 0 : -1;
                    var p = doc.getElementById(t.getAttribute('aria-controls'));
                    if (p) p.hidden = !on;
                });
                if (luu) { try { sessionStorage.setItem(khoa, tab.getAttribute('aria-controls')); } catch (e) { } }
            }
            tabs.forEach(function (t, i) {
                t.addEventListener('click', function () { chon(t, true); });
                t.addEventListener('keydown', function (e) {
                    var j = e.key === 'ArrowRight' ? i + 1 : e.key === 'ArrowLeft' ? i - 1 : -99;
                    if (j === -99) return;
                    var k = tabs[(j + tabs.length) % tabs.length];
                    k.focus(); chon(k, true); e.preventDefault();
                });
            });
            // Uu tien: tab server chi dinh (data-tab-mo) > tab da luu > tab dau
            var mo = nhom.getAttribute('data-tab-mo'), daLuu = null;
            try { daLuu = sessionStorage.getItem(khoa); } catch (e) { }
            var tim = function (id) { return tabs.filter(function (t) { return t.getAttribute('aria-controls') === id; })[0]; };
            chon(tim(mo) || tim(daLuu) || tabs[0], false);
        });
    }

    /* ---------------- Enter trong o quet ma ---------------- */
    function khoiTaoEnter() {
        $$('[data-enter]').forEach(function (o) {
            if (o.__tvEnter) return;
            o.__tvEnter = true;
            o.addEventListener('keydown', function (e) {
                if (e.key !== 'Enter') return;
                e.preventDefault();
                var nut = doc.getElementById(o.getAttribute('data-enter'));
                if (nut && !nut.disabled) nut.click();
            });
        });
    }

    /* ------------------------------------------------------------------
       Enter "dung cho": trong Web Forms ca trang la MOT form, nen Enter o
       mot o nhap bat ky se bam nut submit DAU TIEN cua trang - chinh la nut
       "Tim" tren header. Hau qua: Enter o form dang nhap / bo loc chuyen
       sang trang tra cuu.
       Neu o nhap khong nam trong Panel co DefaultButton (Web Forms tu lo) va
       khong co data-enter, tim nut submit GAN NHAT (khoi cha nho nhat co
       nut) va bam nut do. Nut van chay validation va su kien cua no nhu khi
       bam chuot.
       ------------------------------------------------------------------ */
    doc.addEventListener('keydown', function (e) {
        if (e.key !== 'Enter' || e.defaultPrevented || e.isComposing) return;
        var o = e.target;
        if (!o || o.tagName !== 'INPUT') return;
        var kieu = (o.type || 'text').toLowerCase();
        if (['submit', 'button', 'image', 'checkbox', 'radio', 'file', 'reset'].indexOf(kieu) >= 0) return;
        if (o.hasAttribute('data-enter')) return;
        // Panel DefaultButton gan onkeypress="javascript:return WebForm_FireDefaultButton(...)"
        for (var p = o.parentNode; p && p.nodeType === 1; p = p.parentNode) {
            var kp = p.getAttribute('onkeypress');
            if (kp && kp.indexOf('WebForm_FireDefaultButton') >= 0) return;
            if (p.tagName === 'FORM') break;
        }
        for (var k = o.parentNode; k && k.nodeType === 1 && k.tagName !== 'FORM'; k = k.parentNode) {
            var nut = k.querySelector('input[type=submit]:not([disabled]), button[type=submit]:not([disabled]), button:not([type]):not([disabled])');
            if (nut) { e.preventDefault(); nut.click(); return; }
        }
        // Khong co nut nao gan: chan Enter thay vi bam nham nut cua header
        e.preventDefault();
    }, false);

    function chay() {
        khoiTaoToast();
        khoiTaoTabs();
        khoiTaoEnter();
    }

    function batDau() {
        khoiTaoHeader();
        khoiTaoSidebar();
        danhDauMenu();
        chay();
        // UpdatePanel: noi dung moi -> gan lai
        if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(chay);
        }
    }

    if (doc.readyState === 'loading') doc.addEventListener('DOMContentLoaded', batDau);
    else batDau();
})();
