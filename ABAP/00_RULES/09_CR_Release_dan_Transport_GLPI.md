# 09 — Permintaan CR, Release CR & Transport via ITSM GLPI

> Alur 3 tahap pengajuan CR baru, release CR di DEV, dan permintaan transport QA/PRD via ITSM GLPI (`https://itsm.trst.co.id`).
> Kembali ke [AGENTS.md](../AGENTS.md). Aturan email terkait: [05 §Email](05_Cara_Menjawab_dan_Gaya.md#aturan-pembuatan-draft--pengiriman-email-mcp-email).

---

## 1. Alur End-to-End & PIC

```text
1 Permintaan CR Baru (Pak William)
   -> 2 Pemasangan DEV & Release CR (Balas Tiket GLPI ke Pak William)
      -> 3 Transport QA / PRD (Tiket / Followup GLPI ke Tim Basis)
```

| Tahap | PIC / Tujuan | Kanal | Output / Target |
|---|---|---|---|
| **1. Permintaan CR Baru** | **Pak William Febrian Piktono** (`william.fp@trst.co.id`) | Email / GLPI (bila via email: **forward/reply di thread email kasus asal**, lihat [05 §6](05_Cara_Menjawab_dan_Gaya.md#aturan-pembuatan-draft--pengiriman-email-mcp-email); CC functional/requester terkait + `SAP-ABAP`) | Tiket GLPI (`https://itsm.trst.co.id/front/ticket.form.php?id=<ID>`) berisi `Issue no`, `CR no.` (`TRDK...`), `CR Description`, dan `SAP Object List` awal |
| **2. Release CR (DEV)** | **Pak William Febrian Piktono** | **Balas di tiket GLPI CR tersebut** (`Dear Pak William,`) | Balasan Pak William: `CR RELEASED. Silahkan dilanjut untuk proses transport CR oleh tim BASIS` |
| **3. Transport QA / PRD** | **Tim Basis** | Followup di tiket GLPI atau tiket transport baru (`Transport QA` / `Transport QA PRD`, `Dear Tim Basis,`) | CR ter-import di **QA (`TRQ` client 320)** dan/atau **PRD (`Production` client 999)** |

> **Wajib gunakan MCP `cr-management` (`glpi_search`, `glpi_get_ticket`)** untuk membaca nomor tiket GLPI, `Issue no`, `CR no.`, dan `SAP Object List` awal langsung dari sistem. Jangan berasumsi atau meminta Baginda menyalin ulang isi tiket.

---

## 2. Pengecekan Teknis Wajib (Read-Only SAP) Sebelum Membuat Draft

### Tahap 1 — Sebelum Draft Permintaan CR Baru
1. Cek status CR sebelumnya di DEV (`E070`, `E071`, `E07T`) apakah objek yang sama sudah masuk QA/PRD (dasar perlu CR terpisah & penentuan urutan import).
2. Susun daftar objek lengkap (`R3TR PROG`, `R3TR SSFO`, `R3TR SSST`, `R3TR TABL`, `R3TR TRAN`, `LIMU DYNP`, `LIMU VARX`) dan package target (umumnya `ZTRD`).
3. Pastikan syntax check di `sandbox-new` (`TRS` 130) `RC 0` dan ringkasan hasil uji sandbox/harness tersedia.

### Tahap 2 — Sebelum Draft Balasan Release CR (DEV `TRD` client 130)
1. **Task & lock (`E070` / `E071`):** seluruh objek sudah terikat di task DEV (`LOCKFLAG = 'X'`), status CR & task masih `Modifiable` (`TRSTATUS = 'D'`).
2. **Kesamaan source:** bandingkan source DEV vs versi teruji di `sandbox-new` → wajib `0 diff`.
3. **Aktivasi (`DWINACTIV`):** `0` objek inaktif terkait.
4. **Syntax & Smart Form:** syntax check program `RC 0`; bila ada Smart Form/Smart Style, cek aktif di `STXFADM` / `SSF_FUNCTION_MODULE_NAME`.
5. **Short dump (`SNAP` / `ST22`):** `0` dump baru dari pengujian di DEV.
6. **Bandingkan dengan tiket GLPI awal:** cocokkan isi `E071` task DEV dengan `SAP Object List` di tiket GLPI (`glpi_get_ticket`). Setiap objek tambahan yang belum ada di tiket awal **wajib ditandai eksplisit** dengan `<i>(Tambahan, belum di daftar objek GLPI awal)</i>`.
7. **Dependensi & urutan import:** catat objek yang **wajib satu transport** (mis. Smart Form dengan parameter baru + program pemanggil) dan urutan import terhadap CR sebelumnya.
8. **Update sebelum release:** bila ada tambahan objek/perubahan setelah draft release pertama namun CR belum di-release, buat draft update (`GLPI_UPDATE_CR_<TRDK...>_<YYYYMMDD>.html`).

### Pengikatan & Pengelolaan Entri CR di DEV (Khusus MCP Hermes / `sap-leader-mcp`)

- **Lingkup khusus (strict):** hanya untuk urusan administratif CR / entri transport (`E071`) di **DEV (`TRD` client `130`)** atas **instruksi atau konfirmasi eksplisit Baginda** — misalnya mengikat objek ke task via `TR_APPEND_TO_COMM_OBJS_KEYS`, melengkapi entri `LIMU REPS` menjadi `R3TR PROG`, serta kompresi daftar objek task via `TR_SORT_AND_COMPRESS_COMM`.
- **Alasan otorisasi:** koneksi `mcp-sap` default di beberapa sesi dapat login sebagai `TRST-BUDI` sehingga terkena `TR 771` (*can be changed only by holder `TRSTDEV`*) pada CR/task milik `TRSTDEV`. **MCP Hermes** (`/var/www/MCP/MCP SAP/sap-leader-mcp/`, via `src/server-manager.js` + `src/tools/query-tools.js` pada server `'Development AIX'`) login sebagai **`TRSTDEV`** sehingga memiliki otorisasi holder task.
- **Guard wajib:**
  1. **Bukan** pengecualian untuk write/push program, include, FM, Smart Form, atau ubah data tabel bisnis di DEV (aturan [03](03_Push_Program_dan_SmartForm.md) tetap mutlak: write program/Smart Form hanya ke `sandbox-new`).
  2. Wajib pre-check `E070` (`TRSTATUS = 'D'` / `Modifiable`) dan `E071` sebelum eksekusi; batalkan segera jika request atau task sudah `Released` (`R`).
  3. **Dilarang** melakukan release CR atau task tanpa perintah eksplisit Baginda.
  4. Jika perubahan menyentuh screen (`DYNP`), text elements/`TEXTPOOL` (`REPT`), atau GUI Status (`CUAD`), wajib pastikan terikat sebagai **`R3TR PROG`** (bukan hanya `LIMU REPS`), lalu jalankan `TR_SORT_AND_COMPRESS_COMM` (`IV_DIALOG = ' '`).
  5. Verifikasi readback `E071`, `E070` (tetap `D`), `DWINACTIV` (`0`), dan `SNAP`, serta pastikan `mcp-sap` `set_active_server` dikembalikan ke `sandbox-new`.
  6. Referensi pola skrip: `subproject/COA/scripts/_adhoc/dev_bind_zmap_coa_mic_trdk925090.mjs`.

### Tahap 3 — Sebelum Draft Permintaan Transport Basis (QA `TRQ/320` & PRD `Production/999`)
1. **Status Released:** pastikan CR sudah berstatus `Released` (ada balasan `CR RELEASED` di GLPI & di `E070` `TRSTATUS = 'R'`).
2. **Urutan QA → PRD:** transport ke PRD mensyaratkan uji QA lulus. Jika tujuan yang diminta hanya QA, pesan ke Basis cukup meminta import ke QA. Jika diminta QA dan PRD sekaligus, tulis QA terlebih dahulu dan PRD setelah uji QA lulus serta dikonfirmasi.
3. **Multi-CR:** cek dependensi dan riwayat import. Jika beberapa CR harus diimpor berurutan, tulis nomor CR dalam daftar bernomor sesuai urutan import. Bila ada prasyarat yang masih perlu dicek Basis, sebutkan tindakan yang diperlukan dalam satu kalimat.
4. **Pengecekan pasca-import:** catat rincian teknis di dokumen internal. Cantumkan instruksi tambahan di pesan hanya jika Basis perlu bertindak, misalnya cek error generate Smart Form atau Smart Style.

---

## 3. Struktur Isi Wajib 3 Jenis Draft GLPI

### A. Permintaan CR Baru (`Dear Pak William,`)
1. Sapaan `Dear Pak William,` + permohonan pembuatan **CR ABAP baru** + konteks mengapa perlu CR terpisah (mis. CR sebelumnya sudah di QA/PRD).
2. **Tabel Perubahan:** `No | T-Code | Objek | Perubahan | Sumber` (email user / hasil trace / tiket).
3. **Catatan untuk Functional / User** (jika ada dampak operasional, mis. perubahan perilaku mapping atau kolom konfigurasi).
4. **Tabel Hasil Uji** (sandbox / harness regresi / syntax check `RC 0`).
5. **Tabel Detail CR yang diminta:** `Item | Isi` mencakup:
   - `Judul CR (usulan)` (format `AB - ...`)
   - `Objek` (lengkap dengan tipe transport, mis. `R3TR PROG ...`)
   - `Package` (mis. `ZTRD`)
   - `Alur` (`DEV TRD → QA TRQ → PRD`)
   - `Urutan import` (sebut CR prasyarat)
   - `Uji di QA` (dan `Uji di PRD` bila relevan)
6. Penutup: minta nomor CR dan task di-share agar perubahan bisa dipasang di DEV dan objek diikat ke CR + signature `Best Regards,<br>J. Budi`.

### B. Balasan Release CR (`Dear Pak William,`)
1. Sapaan `Dear Pak William,` + terima kasih atas CR + konfirmasi perbaikan `Issue no ...` sudah dipasang di DEV, diuji, dan seluruh objek terikat di task `TRDK...` + permohonan **release CR `TRDK...` (task `TRDK...`)** agar lanjut ke QA.
2. Bullet identitas: `CR no.`, `CR Description`, `SAP Object List (task TRDK...)`.
3. **Tabel Objek:** `No | Tipe | Objek | T-Code | Perubahan / Keterangan` (tandai objek tambahan yang belum ada di tiket GLPI awal).
4. **Tabel Ringkasan Hasil Uji:** `No | Lingkup Uji | Data / Skenario | Hasil`.
5. Bullet **Pengecekan teknis di DEV (client 130) & catatan urutan import** (objek aktif, `DWINACTIV` kosong, `LOCKFLAG = X`, wajib satu transport, urutan import CR, dan rencana uji di QA/PRD).
6. Signature `Best Regards,<br>J. Budi`.

### C. Permintaan Transport Basis (`Dear Tim Basis,`)

Gunakan format email biasa untuk GLPI dan email ke Tim Basis. Taruh **nomor CR yang akan diimpor** dan **tujuan import** di kalimat pertama setelah sapaan. Sertakan konteks singkat tentang perubahan agar permintaan mudah dikenali dan minta kabar setelah import selesai. Gunakan satu atau dua paragraf pendek untuk satu CR. Tambahkan sistem atau client bila diperlukan untuk membedakan tujuan.

- **QA saja:** “Mohon bantuannya untuk transport CR **TRDK925089** ke **QA (TRQ / 320)** untuk perbaikan COA Case No. 26 di ZQM002. Mohon kabari setelah import selesai agar kami bisa lanjut uji di QA.”
- **PRD saja setelah uji QA lulus:** “Mohon transport CR **TRDK925089** ke **PRD**.”
- **QA dan PRD:** “Mohon transport CR **TRDK925089** ke **QA** terlebih dahulu. Mohon lanjutkan ke **PRD** setelah uji QA lulus dan kami konfirmasi.”

Simpan nomor task, daftar objek, hasil uji, dan bukti pengecekan di catatan internal. Sebutkan hanya nomor request yang diminta untuk diimpor pada pesan untuk satu CR. Masukkan rincian ke pesan jika diminta Baginda atau diperlukan agar Basis bisa menjalankan import dengan benar. Pengecekan teknis pada §2 tetap dilakukan sebelum membuat draft. Untuk email atau draft HTML, gunakan sapaan `Dear Tim Basis,`, Calibri 11 pt, dan signature `Best Regards,<br>J. Budi`.

---

## 4. Format HTML, Penamaan File & Guard Pengiriman

### Format HTML Bersih (Aman Paste ke GLPI & Outlook)
- Bungkus seluruh isi dengan:
  `<div style="font-family: Calibri, sans-serif; font-size: 11pt; color: #000000; line-height: 1.4;">`
- Letakkan metadata tujuan dalam komentar HTML di paling atas file:
  `<!-- Tujuan / Kepada / URL GLPI / Issue / Judul -->`
- Tabel HTML wajib memakai:
  - `<table style="border-collapse: collapse; font-family: Calibri, sans-serif; font-size: 11pt;">`
  - Header `<th>`: `style="border: 1px solid #000; padding: 4px; background: #D9E1F2; font-family: Calibri, sans-serif; font-size: 11pt;"`
  - Sel `<td>`: `style="border: 1px solid #000; padding: 4px; font-family: Calibri, sans-serif; font-size: 11pt;"` *(wajib ulangi `font-family` dan `font-size` di setiap `<th>`/`<td>` agar tidak berubah ke Times New Roman 12pt saat di-paste)*.
- Gunakan `<b>` secukupnya untuk nomor CR/task, Issue no, nomor DO, status krusial, dan kata kunci penting.
- Signature standar: `<p>Best Regards,<br>J. Budi</p>`.

### Konvensi Nama File di `subproject/<NAMA>/outputs/`

| Jenis Draft | Pola Nama File | Contoh |
|---|---|---|
| Permintaan CR Baru | `GLPI_PERMINTAAN_CR_<TOPIK>_<YYYYMMDD>.html` | `GLPI_PERMINTAAN_CR_COA_CUSTMIC_LIMIT_20261209.html` |
| Balasan Release CR | `GLPI_RELEASE_CR_<TRDK...>_<YYYYMMDD>.html` | `GLPI_RELEASE_CR_TRDK924983_20261208.html` |
| Update Release CR | `GLPI_UPDATE_CR_<TRDK...>_<YYYYMMDD>.html` | `GLPI_UPDATE_CR_TRDK924975_20261204.html` |
| Permintaan Transport | `GLPI_PERMINTAAN_TRANSPORT_<QA\|PRD\|QA_PRD>_<TRDK...\|TOPIK>_<YYYYMMDD>.html` | `GLPI_PERMINTAAN_TRANSPORT_QA_PRD_TRDK924981_20261207.html` |

### Guard Pengiriman
- Secara default agent hanya membuat **file draft `.html`** di `subproject/<NAMA>/outputs/` (dan/atau `create_draft_email` jika diminta via email).
- **Dilarang** mengirim email (`send_email`) atau memposting balasan/tiket ke GLPI tanpa konfirmasi eksplisit Baginda.
