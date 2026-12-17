# Checkpoint — SAP GUI noVNC publik: monitor dan override

Tanggal: 2026-09-15 WIB

## Endpoint publik

- Monitor view-only: `https://pc.abap.web.id/vnc.html`
- Override writable: `https://pcr.abap.web.id/vnc.html`

DNS kedua hostname diarahkan ke Cloudflare Tunnel `862b6d68-11e7-4468-b81a-3390defd19f0.cfargotunnel.com` melalui record CNAME proxied di zona `abap.web.id`.

## Arsitektur aktif

```text
pc.abap.web.id  -> Cloudflare Tunnel -> 127.0.0.1:6080 -> noVNC/websockify -> x11vnc :99 port 5999 (view-only)
pcr.abap.web.id -> Cloudflare Tunnel -> 127.0.0.1:6081 (nginx)
                    ├─ /login, /logout               -> 127.0.0.1:6082 oidc-auth-server (form pcr, verifikasi ke MCP)
                    ├─ /websockify (WebSocket VNC)   -> 127.0.0.1:6082 (cek sesi) -> 127.0.0.1:6083 websockify -> x11vnc :99 port 5998 (writable)
                    └─ / (file statis noVNC)         -> auth_request ke 6082 -> 127.0.0.1:6083
```

- Raw VNC port 5998/5999 hanya bind localhost.
- `pc` tidak meminta login dan tidak dapat dikendalikan, karena x11vnc memakai `-viewonly`.
- `pcr` login memakai akun MCP lewat form pcr (lihat bagian "Login pcr via MCP" di bawah). Basic Auth/htpasswd tidak dipakai lagi sejak 2026-11-20.
- Service persistensi gateway: `~/.config/systemd/user/pcr-auth-proxy.service` (nginx) dan `pcr-session-auth.service` (oidc-auth-server), keduanya enabled dan active.
- Service stack SAP GUI/noVNC: `sap-gui-monitor.service`.

## Verifikasi end-to-end aktual

Dilakukan 2026-09-15:

- `https://pc.abap.web.id/vnc.html` -> HTTP 200.
- WebSocket `pc.abap.web.id/websockify` -> HTTP 101 Switching Protocols.
- `https://pcr.abap.web.id/vnc.html` tanpa kredensial -> HTTP 401 Unauthorized.
- `pcr` dengan username benar tetapi password salah -> HTTP 401 Unauthorized.
- `pcr` dengan kredensial benar -> HTTP 200; WebSocket -> HTTP 101 Switching Protocols.

Ini membuktikan halaman noVNC dan koneksi WebSocket melewati Cloudflare berfungsi; bukan sekadar halaman HTTP yang merespons.

## URL ringkas (wrapper domain)

`/home/abap/.local/opt/novnc-web/index.html` adalah wrapper root noVNC. Ia otomatis mengarahkan domain root ke `/vnc.html?autoconnect=1&reconnect=1` dan meneruskan query tambahan bila ada.

- Cukup buka `https://pc.abap.web.id` untuk monitor.
- Cukup buka `https://pcr.abap.web.id` untuk override. Browser meminta Basic Auth sebelum wrapper/noVNC dimuat.

Uji 2026-09-15: `pc` root memuat wrapper; `pcr` root tanpa login -> 401, dengan login benar memuat wrapper; kedua target `vnc.html` -> 200.

## Re-autentikasi setelah sesi lama

Basic Auth dapat ditolak pada WebSocket ketika halaman noVNC lama masih terbuka. Browser tidak selalu menampilkan dialog Basic Auth untuk penolakan WebSocket; gejalanya sebelumnya adalah `Failed to reconnect` sampai halaman di-refresh.

`app/ui.js` noVNC diperbarui untuk hostname `pcr.abap.web.id`: pada disconnect tidak bersih, halaman otomatis sekali kembali ke root gateway yang dilindungi (`/?reauth=<timestamp>`). Root ini menghasilkan challenge Basic Auth browser sehingga popup muncul tanpa refresh manual. Batas 30 detik pada `sessionStorage` mencegah refresh-loop bila origin sedang benar-benar mati. `pc` tidak berubah dan tetap memakai auto-reconnect biasa.

Verifikasi 2026-09-15: patch JavaScript terlihat melalui HTTPS pada `pc` dan `pcr`; `pcr` dengan kredensial valid tetap HTTP 200.

## Operasional

Baginda dan teman kantor dapat membuka `pc` untuk melihat. Akses `pcr` memakai akun MCP yang aktif (sejak 2026-11-20). SAP login tetap lapisan terpisah setelah noVNC tersambung.

## Login pcr via MCP (2026-11-20)

Menggantikan htpasswd. Tampilan login tetap form pcr yang lama (`login.html`), tetapi username/password diverifikasi di belakang layar ke Central OIDC MCP (`https://mcp.abap.web.id`, database `ai_auth` di 192.168.1.162), sama seperti ABAP Git. Semua user MCP yang aktif boleh masuk; tidak ada password lokal.

- Server: `/home/abap/.local/opt/pcr-auth-proxy/oidc-auth-server.py` (aiohttp di `venv/`), port 6082, service `pcr-session-auth.service`. Konfigurasi lewat `Environment=PCR_*` di unit systemd.
- Login: form `POST /login` -> MCP `POST /v1/auth/login`. Sukses -> sesi server-side menyimpan refresh token MCP; browser hanya memegang cookie `pcr_sid` acak (HttpOnly, Secure). Sesi disimpan di `sessions.json` (mode 600, kunci = hash cookie). Pilihan masa berlaku di form (7 hari, 30 hari, 24 jam, selama browser dibuka) tetap berlaku.
- Akun yang wajib ganti password ditolak dengan pesan untuk ganti dulu di mcp.abap.web.id.
- Pencabutan akses: tiap `PCR_REVALIDATE_SECONDS` (120 dtk) sesi diperpanjang lewat MCP `POST /v1/auth/refresh`. MCP mencabut semua refresh token saat password diganti (sendiri, admin, atau lupa password) dan saat user dinonaktifkan, sehingga refresh ditolak -> sesi pcr dihapus dan WebSocket VNC yang terbuka diputus (close code 4401). Bila MCP tidak bisa dihubungi, sesi bertahan paling lama 10 menit sejak validasi terakhir lalu ditutup (fail-closed).
- WebSocket VNC `/websockify` diproksikan lewat server ini (bukan langsung nginx) agar koneksi yang berjalan bisa diputus.
- Logout pcr juga mencabut refresh token sesi itu di MCP.
- OAuth client `pcr-operator` sempat didaftarkan di MCP untuk alur redirect, tapi tidak dipakai lagi (user memilih tetap pakai form pcr).
- File lama: `session-auth-server.py.disabled-20261120` (berisi password cadangan hardcoded, jangan diaktifkan lagi), `.htpasswd`, `nginx.conf.bak-20261120`, `pcr-session-auth.service.bak-20261120`.

Verifikasi 2026-11-20: tanpa sesi `/`, `/vnc.html`, `/?reauth=` -> 302 ke `/login` (form lama tampil); password salah -> 401 dengan pesan; `/websockify` tanpa cookie -> 401; logout -> `/login?logged_out=1`. Uji sesi palsu dengan refresh token tidak valid: WebSocket VNC tersambung lewat proxy, lalu sekitar 40 detik kemudian MCP menolak refresh (401), sesi dihapus dan WebSocket diputus 4401. Login sukses dengan akun MCP nyata belum diuji (menunggu operator).

## Perbaikan tampilan dobel noVNC (2026-11-20)

Gejala: di `pc`/`pcr` layar SAP tampil dua kali bertumpuk vertikal dan halaman bisa di-scroll. Penyebab: `vnc.html` memuat `app/ui.js?v=...` sedangkan `app/mobile-assistant.js` meng-import `./ui.js` tanpa query; browser menganggapnya dua modul berbeda sehingga UI noVNC berjalan dua kali (dua koneksi RFB, dua canvas). Perbaikan: keduanya memakai URL yang sama persis (`ui.js?v=20261120_1`). Kalau versi cache-bust diganti, ubah di **kedua** tempat. Backup: `vnc.html.bak-20261120`, `app/mobile-assistant.js.bak-20261120`.

## Chip user & tombol Keluar di pcr (2026-11-20)

`app/mobile-assistant.js` (`createSessionChip`) memanggil `/oidc/whoami`; bila login, chip nama user + tombol "Keluar" tampil di kanan atas, satu grup dengan chip Clipboard (`#sma-top-right`). Di `pc` endpoint itu 404 sehingga chip tidak tampil. CSS di akhir `app/styles/mobile-assistant.css`. Versi cache: `mobile-assistant.js?v=20261120_2` dan `mobile-assistant.css?v=20261120_2` (`ui.js` tetap `20261120_1`, harus sama dengan import di mobile-assistant.js). Backup: `*.bak-20261120b`.

## Double-tap = double-click di HP (2026-11-20)

Sebelumnya `setupTouchGestures` di `app/mobile-assistant.js` menangkap tap kedua untuk toggle zoom Fit ⇄ 100%, sehingga SAP tidak pernah menerima double-click. Sekarang di mode **Klik** double-tap diteruskan ke noVNC (noVNC menyamakan posisi tap kedua dengan tap pertama) = double-click mouse. Toggle zoom lewat double-tap hanya di mode **Geser**; zoom tetap bisa lewat tombol Fit dan cubit 2 jari. Versi: `mobile-assistant.js?v=20261120_3`. Uji emulasi iPhone di port view-only 6080 dengan pengiriman klik diganti perekam: 2x tekan+lepas di koordinat sama, jarak 130 ms, skala zoom tidak berubah.

## Perbaikan kenyamanan HP, log pemakaian, bersih-bersih (2026-11-20)

**Bersih-bersih keamanan:** dihapus `session-auth-server.py.disabled-20261120` (berisi password cadangan hardcoded), `.htpasswd`, `session.secret`. OAuth client `pcr-operator` di MCP dinonaktifkan (`is_active=false`).

**Log pemakaian pcr:** `/home/abap/.local/opt/pcr-auth-proxy/logs/usage.log` (mode 600, satu JSON per baris). Event: `login` (ip, user agent, masa sesi), `login_failed` (ip, status MCP atau `must_change_password`), `vnc_connect` (ip, jumlah koneksi VNC terbuka), `vnc_disconnect` (detik tersambung), `session_closed` (alasan: logout, MCP menolak refresh, kedaluwarsa). Contoh baca:

```bash
tail -n 50 /home/abap/.local/opt/pcr-auth-proxy/logs/usage.log
```

**Status SAP:** `oidc-auth-server.py` (`sap_state`) membaca judul window di display `:99` lewat `xdotool` (cache 5 dtk): `closed` (window "Connection closed"), `logon` (hanya logon pad), `active`. Dikirim di `/oidc/whoami` sebagai `sap`.

**UI (`app/mobile-assistant.js` + `.css`, versi `20261120_5`):**
- Area layar SAP berhenti di atas toolbar (`--sma-reserve-bottom`, `updateViewportReserve`) sehingga status bar SAP selalu terlihat; saat toolbar dikecilkan ke bubble, area kembali penuh.
- Panel Keyboard maks 60% tinggi layar (52% di HP miring), latar tidak digelapkan penuh. Di HP layar SAP di-fit di atas panel; di desktop tidak. Input tidak auto-fokus di HP. Baris input membungkus di layar sempit sehingga "Kirim + ⏎" tidak terpotong. Tombol Keluar ganda di header panel disembunyikan.
- Banner status SAP ringkas (cek tiap 15 dtk), bisa ditutup; tersembunyi saat panel Keyboard terbuka. Bila `/oidc/whoami` 401 (sesi pcr dicabut), halaman pindah ke `/login?expired=1`.
- Petunjuk cara pakai muncul sekali (localStorage `sma-hint-seen-v1`), versi HP dan desktop.
- Toast dipindah ke bawah chip kanan atas.
- Font SAP GUI Java sengaja tidak diubah: setelan global satu layar bersama, mengurangi isi layar untuk pengguna desktop, dan perlu restart SAP GUI.

Uji emulasi iPhone 13 (tegak & miring) dan desktop 1440x860 di port view-only 6080 (whoami di-mock): bawah canvas SAP selalu di atas toolbar/panel, tombol panel muat di layar, banner & petunjuk tampil dan bisa ditutup, tidak ada error JS.

Tambahan: saat toolbar dikecilkan ke bubble, chip user/Keluar dan chip Clipboard ikut disembunyikan (class `sma-minimized` di `<html>`), muncul lagi saat bubble diketuk. Banner status SAP tetap tampil karena berisi info penting. Versi `20261120_6`.

## Pencabutan sesi lebih cepat (2026-11-20)

Uji user nonaktif oleh operator: sesi pcr memang tertutup, tetapi baru saat revalidasi berikutnya (sampai sekitar 2,5 menit). Sekarang `oidc-auth-server.py` mengecek status user tiap `PCR_CHECK_SECONDS` (15 dtk) lewat MCP `GET /v1/auth/me` memakai access token dari login/refresh. Endpoint ini tidak membuat token baru; ia menolak bila user nonaktif (cek DB) atau token dicabut setelah ganti password (Redis `user:revoked_before`). Bila `/me` menolak, dipastikan dengan refresh; refresh yang ditolak menutup sesi dan memutus VNC. Refresh rutin tiap `PCR_REFRESH_SECONDS` (600 dtk) untuk memperbarui access token (berlaku 15 menit). Uji sesi palsu: diputus 3 detik setelah server mulai. Backup sebelum perubahan: `oidc-auth-server.py.bak-20261120c`.
Uji nyata 2026-11-20 oleh operator: TRST-BUDI login 14:39:33, VNC tersambung 14:39:35, user dinonaktifkan di MCP, sesi ditutup dan VNC diputus 14:40:07; login ulang 14:40:18 ditolak (401).
- 2026-11-20: Zoom out/in di desktop sempat kembali ke 100% karena noVNC (resize=off) mereset skala ke 1.0 setiap ukuran kontainer berubah (mis. scrollbar browser hilang). mobile-assistant.js sekarang menimpa `_updateScale` agar zoom pilihan user tetap; mode Pas Layar ikut menyesuaikan ukuran jendela. Versi aset `?v=20261120_7`.

## 2026-12-02: SAP GUI pribadi per user (pcr) + tombol login di pc

- **pcr** (login MCP) sekarang membuka SAP GUI **pribadi** milik user yang login, bukan layar bersama :99, supaya beberapa orang tidak bentrok.
  - Isi tiap layar pribadi: Xvfb :120+, openbox, SAP GUI Java (`user.home` = `~/.local/opt/pcr-auth-proxy/sap-homes/<user>`), dan x11vnc writable di localhost:6200+.
  - Dijalankan `sap-user-session.sh` sebagai unit `systemd --user pcr-sap-<display>`, jadi tetap hidup walau gateway di-restart.
  - Satu user = satu layar. Semua browser/perangkat user itu melihat layar yang sama.
  - Layar dibuat saat login (pemanasan) atau saat WebSocket pertama. State-nya di `sap-sessions.json`.
  - Dihentikan saat user logout, sesi dicabut MCP (nonaktif/ganti password), sesi kedaluwarsa, atau setelah 8 jam tanpa koneksi (`PCR_SAP_IDLE_SECONDS`).
  - Maksimal 8 layar (`PCR_SAP_MAX_SESSIONS`), tiap layar dibatasi `MemoryMax=2G`.
- **Layar bersama :99** (dipakai otomasi/cua-driver) bisa dibuka dari pcr lewat tombol "Layar bersama" (`path=websockify?target=shared`).
  - View-only (diproksikan ke 6080), kecuali user di `PCR_SHARED_WRITERS` (sekarang `TRST-BUDI`, ke 6083 writable).
- **pc** tetap layar bersama view-only tanpa login, ditambah tombol "Login sesi sendiri" yang mengarah ke https://pcr.abap.web.id/.
- **Log pemakaian**: field `target` (personal/shared) dan event `sap_session_start` / `sap_session_stop`.
- **Uji 2026-12-02** (gateway uji di port 6092, display :140/:141):
  - dua user tersambung bersamaan ke layar masing-masing (ABAP:140, ABAP:141);
  - kill sesi user A menghentikan unit-nya, user B tetap jalan;
  - layar bersama tampil view-only;
  - tombol pindah layar bolak-balik berfungsi di desktop dan iPhone.
- **Cadangan**: `oidc-auth-server.py.bak-20261202`, `mobile-assistant.js.bak-20261202`, `mobile-assistant.css.bak-20261202`.

## 2026-12-16: nomor layar pribadi dikunci per user

- **Masalahnya:** nomor display dulu dipilih yang paling kecil yang kosong, jadi berubah-ubah (contoh: TRST-BUDI pernah dapat :120, :122, lalu :121).
- **Sekarang:** nomornya tetap per user dan disimpan di `~/.local/opt/pcr-auth-proxy/sap-displays.json` (mode 600).
  - TRST-WILLIAM :120, TRST-BUDI :121, TRST-YUNITA :122, TRST-FIRGI :123, TRSTDEV :124.
  - Port x11vnc = 6200 + (display − 120).
  - User baru otomatis dapat nomor kosong terkecil, lalu nomor itu dikunci.
  - Untuk mengganti nomor: edit file itu (nomor harus unik), lalu `systemctl --user restart pcr-session-auth`.
- **Kalau nomornya ternyata sedang dipakai X server lain:** sesi user itu gagal dengan pesan jelas, tidak pindah diam-diam ke nomor lain.
  - Lock file sisa crash (`/tmp/.X<n>-lock` yang PID-nya sudah mati) dibersihkan otomatis.
  - Unit `pcr-sap-<n>` yang masih jalan dipakai lagi.
- **Uji 2026-12-16:**
  - TEST-A dapat :140, di-stop, lalu TEST-B dapat :141; TEST-A masuk lagi tetap :140.
  - Setelah gateway di-restart, nomornya tetap sama.
  - Saat state hilang, unit yang masih jalan dipakai lagi.
- **Cadangan:** `oidc-auth-server.py.bak-20261216`.

## 2026-12-17: dashboard monitor pc & pcr

- **Alamat:** https://pcr.abap.web.id/oidc/monitor (login MCP). Hanya untuk admin: `PCR_ADMINS`, default sama dengan `PCR_SHARED_WRITERS` (TRST-BUDI). User lain dapat 403.
- **Isi (diperbarui tiap 5 detik):**
  - penonton pc tanpa login (jumlah klien x11vnc 5999 dikurangi penonton layar bersama lewat pcr);
  - user yang login di pcr, dan koneksi VNC yang sedang terbuka;
  - layar pribadi yang menyala n/8, RAM server;
  - layar bersama :99: thumbnail langsung, status SAP, siapa yang menonton atau mengendalikan;
  - kartu tiap layar pribadi: dipakai, menyala tanpa ditonton, atau mati; status SAP; RAM dari batas 2 GB; lama menyala;
  - tabel sesi login: perangkat, IP, login, berlaku sampai, layar terbuka;
  - feed aktivitas dari `usage.log`. Sambung ulang berulang digabung jadi satu baris.
- **Endpoint** (semua admin-only):
  - `/oidc/monitor` (`monitor.html`);
  - `/oidc/monitor/data` (JSON);
  - `/oidc/monitor/shared.jpg` (thumbnail :99, cache 4 detik).
- **Field baru:** sesi sekarang menyimpan `ip` dan `device` (HP / Tablet / Laptop/PC) saat login. Sesi lama tampil "–" sampai user login ulang.
- **Temuan saat uji:** koneksi VNC TRST-BUDI tersambung ulang kira-kira tiap 2 menit (16× dalam 2 jam 20 menit), belum diselidiki.
- **Cadangan:** `oidc-auth-server.py.bak-20261217`.

## 2026-12-17 (b): admin pcr = superadmin MCP, langsung ke dashboard

- **Siapa admin:** ditentukan dari role MCP (`user.role` saat login dan di `/v1/auth/me`), bukan daftar nama.
  - Default yang dihitung admin: `superadmin` (`PCR_ADMIN_ROLES`). `PCR_ADMINS` boleh menambah username tertentu, defaultnya kosong.
  - Perubahan role di MCP ikut terbawa di pengecekan berikutnya (paling lama sekitar 15 detik).
- **Admin:**
  - login pcr langsung diarahkan ke `/oidc/monitor`;
  - membuka `/` atau `vnc.html` juga diarahkan ke sana (`/auth_check` mengembalikan 403, lalu nginx `error_page 403` mengarahkan ke dashboard);
  - tidak mendapat layar SAP pribadi: tidak ada pemanasan saat login, WebSocket ditolak, dan layar yang telanjur menyala dimatikan oleh reaper.
- **User biasa:** tetap masuk noVNC dan SAP GUI pribadinya. Kalau membuka `/oidc/monitor`, muncul halaman "khusus admin" (bergaya, ada tombol Buka SAP Remote dan Ganti akun).
- **Dashboard:**
  - menampilkan chip admin yang sedang login, plus tombol Keluar;
  - angka "User SAP login" tidak menghitung admin;
  - di tabel sesi, admin ditandai.
- **Uji 2026-12-17:**
  - TRSTDEV (superadmin): `/auth_check` 403, `/login` diarahkan ke monitor, monitor 200, websockify 403.
  - User biasa: `/auth_check` 200, diarahkan ke `vnc.html`, monitor 403.
  - Setelah layanan di-restart, MCP `/me` memberi role TRSTDEV = superadmin dan TRST-YUNITA = viewer. Layar :124 milik TRSTDEV dimatikan otomatis.
- **Cadangan:** `oidc-auth-server.py.bak-20261217b`, `nginx.conf.bak-20261217`, `monitor.html.bak-20261217`.

## 2026-12-17 (c): catat sistem SAP yang dibuka + statistik 7 hari

- **Cara deteksi** (tiap 15 detik):
  - koneksi TCP SAP GUI ke port 3200–3399 (`ss -tnp`);
  - PID dipetakan ke display lewat `/proc/<pid>/environ` (DISPLAY);
  - IP:port dipetakan ke nama di `~/.SAPGUI/SAPGUILandscape.xml` (Development AIX, QA, Production AIX, S4 HANA, Sandbox New Company);
  - SID dan client dari judul jendela "SID (n) (client)", misalnya "TRD (1) (130)".
- **Log:** `usage.log` mendapat event `sap_connect` dan `sap_disconnect` (dengan seconds), berisi user, display, system, server, sid, client. Layar :99 dicatat sebagai user "layar bersama".
- **Dashboard:**
  - chip sistem SAP di tiap kartu layar dan di layar bersama; Production berwarna merah;
  - panel 7 hari: jam pakai per user (plus jumlah sambung ulang di bawah 5 menit), jam per sistem SAP beserta usernya, dan jumlah pengguna per hari;
  - feed: "masuk ke / keluar dari <sistem>".
- **Belum bisa:** user SAP yang dipakai dan t-code yang dijalankan (tidak terlihat dari luar SAP GUI).
- **Temuan:** sambung ulang VNC sangat sering untuk semua user (TRST-BUDI 410×, TRST-YUNITA 227×, TRST-WILLIAM 193× dalam 7 hari), sekitar tiap 2 menit. Belum diselidiki.
- **Cadangan:** `oidc-auth-server.py.bak-20261217c`, `monitor.html.bak-20261217b`.

## 2026-12-17 (d): VNC tersambung ulang tiap ~2 menit — penyebab & perbaikan

- **Gejala:** 1.197 dari 1.453 `vnc_disconnect` terjadi tepat di detik 120–129 (umumnya 126), untuk semua user, lalu noVNC tersambung lagi sekitar 6 detik kemudian. Sesi yang aktif dipakai bisa bertahan lama (3464 dtk).
- **Penyebab:** Cloudflare menutup WebSocket yang sekitar 100 detik tanpa lalu lintas. Saat layar SAP diam, x11vnc tidak mengirim apa pun.
  - Dibuktikan 2026-12-17: pc.abap.web.id dibuka lewat Cloudflare dan dibiarkan diam, WebSocket putus di detik ke-128.
- **Perbaikan:**
  - Gateway pcr: `WebSocketResponse(heartbeat=25)` (`PCR_WS_HEARTBEAT`), yaitu ping tiap 25 detik ke browser. Uji lokal: ping di detik 26 dan 52.
  - `start-sap-gui-monitor.sh`: websockify 6080 (pc) dan 6083 memakai `--heartbeat=25`. Ini baru berlaku saat `sap-gui-monitor.service` restart berikutnya. Sengaja tidak di-restart sekarang supaya SAP GUI :99 dan cua-driver tidak ikut terhenti.
- **Cadangan:** `oidc-auth-server.py.bak-20261217d`, `start-sap-gui-monitor.sh.bak-20261217`.

## 2026-12-17 (e): bedakan "login pcr" vs "sedang pakai SAP"

- **Kasus TRST-YUNITA:** namanya muncul di KPI "User SAP login", padahal layarnya Mati. Itu karena dia masih punya sesi login pcr ("ingat 7 hari", berlaku s.d. 22 Des).
  - Terakhir memakai pcr 15 Des 22:46. Layarnya dimatikan 16 Des 06:47 karena 8 jam tidak dipakai.
  - Tidak ada koneksi SAP dari server atas namanya. Sistem yang dia buka 15 Des tidak tercatat, karena pencatatan sistem baru mulai 17 Des.
- **Perubahan dashboard:**
  - KPI diganti jadi "Akun login di pcr", dengan keterangan per user: "sedang pakai" atau "terakhir <waktu> lalu".
  - Kartu layar yang mati menampilkan "terakhir dipakai …".
  - Tabel sesi mendapat kolom "Terakhir dipakai", plus catatan bahwa sesi login belum tentu sedang memakai SAP.
  - Format durasi memakai "hari/jam/mnt" (dulu "h/j" membingungkan).
- **Data:** `monitor_data` mendapat `last_used` per user, yaitu `vnc_connect`/`vnc_disconnect` terakhir dari `usage.log` (atau "sekarang" kalau ada koneksi aktif).
- **Cadangan:** `oidc-auth-server.py.bak-20261217e`, `monitor.html.bak-20261217c`.

## 2026-12-17 (f): akun admin tidak punya slot layar

- **Masalahnya:** TRSTDEV (superadmin) masih tampil sebagai kartu :124 di dashboard, karena nomornya sempat dikunci sebelum aturan admin dibuat.
- **Perbaikan:**
  - Reaper sekarang melepas nomor display tetap milik akun admin dari `sap-displays.json` (TRSTDEV :124 dilepas 19:34).
  - `monitor_data` tidak menampilkan layar milik admin yang sedang login.
- **Kalau akun admin diturunkan jadi user biasa:** saat membuka SAP, ia mendapat nomor kosong berikutnya.
- **Cadangan:** `oidc-auth-server.py.bak-20261217f`.
