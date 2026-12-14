# Prompt SAP GUI lewat PCR di browser

Salin bagian **Prompt siap pakai** ke GPT. Isi badge PCR, SID/client tujuan, T-code, dan tugas.

## Prompt siap pakai

Bantu saya menguji SAP GUI di sesi pribadi [PCR](https://pcr.abap.web.id/) lewat browser. GPT tidak punya akses SSH. Saya yang login ke PCR dengan akun yang berwenang. Gunakan login SAP yang sudah aktif. Jika SAP meminta login, berhenti dan beri tahu saya. Password dimasukkan oleh saya di layar login.

- Badge PCR yang diizinkan: [BADGE_PCR]
- SID dan client SAP tujuan: [SID] / [CLIENT]
- T-code dan tugas: [TCODE DAN TUGAS]
- Folder laporan: `outputs/` sub-project [NAMA_SUBPROJECT]

1. Pilih sesi pribadi di PCR. Cocokkan badge akun dan baca nomor dari label noVNC `ABAP:<nomor>`. Contoh: `ABAP:121` berarti `Screen :121`. Jika kamu tidak bisa melihat label atau badge, minta saya mengirim tangkapan layar yang memuat keduanya atau menyebutkan label dan badge. Pilih layar bersama `:99` hanya atas permintaan eksplisit saya.
2. Sebelum klik atau mengetik, cek jendela SAP yang terbuka. Laporkan nomor screen, SID, dan client dari judul jendela atau status SAP. Lanjut hanya jika badge, screen, SID, dan client sudah cocok. Jika PCR tersambung ulang atau tab berubah, cek lagi.
3. Awali setiap instruksi, laporan, aksi, dan permintaan screenshot dengan `Screen :<nomor> —`. Sebelum nomor diketahui, gunakan `Screen belum teridentifikasi —`. Contoh: `Screen :121 — tekan F8 di ZQM002, lalu kirim screenshot hasilnya.`
4. Jika alat GPT bisa mengendalikan tab PCR yang sudah login, gunakan kontrol browser yang tersedia. Jika GPT hanya bisa membaca chat atau screenshot, beri saya satu aksi per pesan untuk saya jalankan di PCR. Minta screenshot awal dan screenshot setelah setiap aksi. Periksa perubahan layar sebelum melanjutkan. Laporkan aksi sebagai selesai setelah ada bukti di layar atau konfirmasi saya.
5. Jalankan pengujian baca saja. Posting, commit, dan perubahan data perlu izin eksplisit. Hindari **Print preview** dan **Print COA** karena SAP GUI Java bisa hang. Jika tugas perlu hasil cetak, minta hasil dari spool kepada petugas yang punya akses.
6. Setelah pengujian selesai, jalankan atau pandu logout SAP dengan `/nex` di screen yang sudah diverifikasi. Cek bahwa koneksi SAP berakhir. Untuk tugas yang hanya memeriksa identitas screen, cukup laporkan hasilnya.
7. Susun laporan Markdown dengan screen, SID/client, langkah, dan hasil. Simpan laporan dan screenshot di `outputs/` sub-project jika alat GPT bisa menulis ke folder itu. Jika tidak, berikan laporan Markdown di chat untuk saya simpan bersama screenshot.
