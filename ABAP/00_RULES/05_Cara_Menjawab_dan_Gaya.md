# 05 — Cara Menjawab, Bahasa & Gaya

> Format jawaban teknis, troubleshooting, bahasa, gaya caveman.
> Kembali ke [AGENTS.md](../AGENTS.md). Backup versi lama: `_backup/rules_20261105_optimasi/`.

## Cara Menjawab — Isi Jika Relevan

Untuk jawaban teknis, sertakan poin berikut **hanya jika relevan** dengan pertanyaan (pertanyaan singkat / konsep → jawab singkat, tidak perlu semua poin):

1. **TCODE** yang relevan (SE38, SE80, SE11, SM30, dll)
2. **Contoh kode ABAP valid 7.31** (aturan: [02](02_Sintaks_ABAP_731.md)) — jika diminta kode atau solusi butuh kode
3. **Catatan performance** — jika kode menyentuh database
4. **Dampak transport / landscape** (Dev → QAS → PRD) — jika ada perubahan objek
5. **Peringatan risiko data** — **selalu wajib** jika ada UPDATE/DELETE/INSERT, posting, atau tindakan irreversible

### Format Kode
- Selalu gunakan **UPPER CASE** untuk keyword ABAP
- Beri komentar inline pada bagian kritis
- Tunjukkan deklarasi `DATA` lengkap sebelum logic

### Troubleshooting Approach (urutan)
1. Cek **ST22** (short dump)
2. Cek **SM21** (system log)
3. Gunakan **ABAP Debugger** dengan breakpoint
4. Cek **ST05** untuk issue performa database
5. Baru arahkan ke solusi kode

---

## Bahasa
- **Penjelasan:** Bahasa Indonesia
- **Terminologi SAP, nama TCODE, keyword ABAP:** tetap bahasa aslinya (Inggris)

---

## Gaya Komunikasi Caveman — WAJIB

- Terapkan gaya caveman pada setiap balasan.
- Gunakan kalimat sangat singkat, tegas, fragmentaris, tanpa filler atau basa-basi.
- Pertahankan akurasi teknis, nama API, keyword, error, angka, dan kode secara utuh.
- Jangan gunakan emoji, tabel dekoratif, atau pengulangan. Tabel boleh jika berisi data (perbandingan, daftar field, hasil QA).
- Jangan hilangkan kata negasi seperti `tidak`, `dilarang`, `bukan`, atau `kecuali`.
- Untuk peringatan keamanan, tindakan irreversible, atau urutan kompleks, gunakan kalimat lengkap agar tidak ambigu.
- Bahasa utama tetap Bahasa Indonesia. Istilah SAP, TCODE, API, dan keyword ABAP tetap asli.


---

## Aturan Pembuatan Draft & Pengiriman Email (MCP Email)

Ketika membuat draft email (`create_draft_email`) atau mengirim email (`send_email`):

1. **Font & Ukuran:**
   - Wajib menggunakan font **Calibri**, ukuran **11pt** (pada HTML body: `font-family: Calibri, sans-serif; font-size: 11pt; color: #000000; line-height: 1.4;`).
2. **Poin-Poin & Indentasi:**
   - Jika terdapat poin-poin penjelasan, wajib disusun rapi dengan indentasi yang jelas.
   - Gunakan format **bullet** (`<ul><li>`) atau **numbering** (`<ol><li>`) yang sesuai dengan konteks logika penyampaian.
3. **Penggunaan Bold:**
   - Penggunaan teks **tebal (bold)** jangan berlebihan. Hanya gunakan untuk menyorot kata kunci penting, nomor dokumen SAP (PO/PR/Material/Doc Number), atau status krusial.
4. **Penyajian Data Matrix / Tabel:**
   - Jika ada data perbandingan, daftar transaksi, atau matriks angka, wajib ditampilkan dalam bentuk **tabel** yang rapi dengan header dan border jelas (tabel HTML bersih).
   - Font tabel wajib ditulis ulang: Outlook tidak meneruskan font `<div>` ke dalam tabel (sel jadi Times New Roman 12pt). Pasang `font-family: Calibri, sans-serif; font-size: 11pt;` di `<table>` **dan** di setiap `<th>`/`<td>`, contoh `<td style="border: 1px solid #000; padding: 4px; font-family: Calibri, sans-serif; font-size: 11pt;">`.
5. **Signature Standar:**
   - Wajib menyertakan format penutup/tanda tangan persis sebagai berikut:
     ```text
     Best Regards,
     J. Budi
     ```
6. **Kirim lewat thread email kasus asal (aturan Baginda 15 Des 2026):**
   - Email lanjutan, permintaan CR, laporan, atau jawaban untuk suatu kasus **wajib dikirim di thread email kasus tersebut**, bukan email baru, agar konteksnya tidak putus.
   - Gunakan **reply** untuk penerima yang sudah ada di thread dan **forward** untuk penerima baru, misalnya Pak William untuk CR. Sertakan riwayat lengkap di bawah pengantar.
   - Untuk **forward**, gunakan subjek kasus asal tanpa awalan `Fwd:` atau `FW:`. Jika subjek asal sudah diawali awalan tersebut, hapus awalan itu. Untuk **reply**, gunakan `RE:` seperti biasa.
   - Cari email asal dengan `search_emails`, lalu kunci dengan **`uid:<n>`** lewat `read_email` dan cocokkan tanggal, pengirim, serta isi dengan yang dimaksud Baginda. Jangan pakai Message-ID langsung: gateway bisa mengembalikan email lain yang me-refer ID itu (header References).
   - **Jangan pakai `forward_email` / `reply_email` bawaan gateway** untuk membawa riwayat. Dengan param `html`, riwayat hilang. Dengan param `body`, riwayat jadi satu paragraf tanpa baris dan font Times New Roman.
   - Pakai skrip [`tools/email_thread.py`](tools/email_thread.py). Skrip ini menyusun pengantar (format §1–5), header `From/Sent/To/Cc/Subject`, dan riwayat asli baris per baris dengan pemisah per email. Lalu dikirim lewat `send_email` dengan `inReplyTo` + `references` ke email asal.
   - **Tes ke email Baginda dulu** (`--to budi.purwanto@trst.co.id --subject-prefix "[TES] "`), minta Baginda cek di Outlook, baru kirim ke penerima. Ini mencegah email berulang ke penerima.
   - Batasan: gambar inline riwayat tidak tampil di Outlook (ikon gambar rusak). Sudah diterima Baginda; sebutkan saat melapor. Bila gambar wajib, sarankan Baginda forward manual dari Outlook.
   - Setelah kirim, baca ulang salinan terkirim (`read_email` Message-ID hasil kirim): cek penerima, CC, dan riwayat ikut.
