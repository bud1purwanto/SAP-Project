# Design Brief — Implementasi Shift Produksi Januari 2027

| Atribut | Isi |
|---|---|
| Status | AGREED — opsi B, 15 Desember 2026 |
| Tanggal | 15 Desember 2026 |
| ABAP Git | Project 47, ACTIVE, Sandbox New Company, client 130 |
| Sumber bisnis | [Word user rev4](../outputs/Ringkasan_Dampak_Shift_Jan2027_untuk_User_rev4.docx), [Excel IT rev1](../outputs/Dampak_Shift_Produksi_Jan2027_IT_rev1.xlsx), [rancangan As-Is/To-Be](RANCANGAN_REVISI_ASIS_TOBE.md) |
| Sumber teknis | Source aktif dibaca lewat ABAP Git sandbox ID 14. Baseline QA historis dipakai sebagai referensi regresi. |
| Hasil uji awal | [Laporan testing Excel](../outputs/Laporan_Testing_Shift_Produksi_Jan2027.xlsx) |
| Target write | `sandbox-new`, setelah identitas RFC, scope dan gate disetujui |

## 1. Tujuan

Sesuaikan label recycle, laporan Jumbo Roll, dan rekap slitting untuk jadwal produksi Januari 2027. Pertahankan keluaran historis secara default dan uji alur Group yang memakai `ZGROUP`. Kontrak tanggal posting SAP dan tanggal produksi dibahas terpisah karena Shift I mulai sebelum tengah malam.

## 2. Aturan bisnis yang diusulkan

| Shift | Jam kejadian setempat | Group | Hari produksi |
|---|---|---|---|
| I | `23:00:00–23:59:59` dan `00:00:00–06:59:59` | Satu huruf yang sama pada dua baris kalender yang menyambung | Kejadian mulai 23:00 masuk esok hari. Kejadian sebelum 07:00 masuk tanggal kalender kejadian. |
| II | `07:00:00–14:59:59` | Huruf roster untuk rentang tersebut | Tanggal kalender kejadian |
| III | `15:00:00–22:59:59` | Huruf roster untuk rentang tersebut | Tanggal kalender kejadian |

Usulan cutover adalah 31.12.2026 pukul 23:00. Alternatif di dokumen user adalah 01.01.2027 pukul 07:00. Untuk kedua opsi, bandingkan tanggal dan jam kejadian dengan cutoff, termasuk ketika report membaca data dari kedua periode. Tarik Group dari tanggal kalender kejadian dan detik roster. Keputusan berikutnya menentukan field hari produksi yang perlu ditampilkan dan apakah jendela seleksi report berubah.

## 3. Keputusan yang dibutuhkan dari Baginda

| ID | Keputusan | Usulan draf dan dampak |
|---|---|---|
| K1 | Waktu cutover | 31.12.2026 23:00. Alternatif 01.01.2027 07:00 tetap ada di dry run. |
| K2 | Kejadian acuan dan makna tanggal report | Label: waktu pencatatan GR. JR: waktu selesai konfirmasi. Slitting: waktu pencatatan GR sesuai basis jam saat ini. Shift I mulai 23:00 masuk hari produksi berikutnya. Pertahankan seleksi/field Posting Date dan payload SQL asal sampai ada keputusan untuk menerapkan hari produksi sebagai kriteria seleksi. |
| K3 | Jadwal Group kosong, overlapping atau Group berbeda pada dua bagian Shift I | Cegah roster invalid pada proses persiapan data. Untuk transaksi yang sudah commit, usul tetap keluarkan shift dan laporkan Group kosong/ambigu tanpa memblokir GR atau memilih Group acak. Tentukan bentuk peringatan user. Bila user memilih blok transaksi, desain validasi sebelum posting perlu scope tambahan. |
| K4 | Kontrak label dan scope Smart Form | Setujui kode empat karakter dengan Group A/B/C/D, misalnya `IIID`, serta perubahan `ZSF_SCARP`. Jika Group dua karakter akan dipakai, lebar interface dan layout perlu ukuran lima. |
| K5 | Scope `ZGROUP` dan `ZPP060` | Verifikasi jalur maintenance roster TRS yang mempertahankan detik. Konfirmasi apakah fallback line pada detik batas akan diterima atau pembaca strict ikut diubah. Perubahan kedua jalur itu di luar enam program terdaftar. |
| K6 | SQL, job, dan laporan di luar ECC | Konfirmasi PIC dan daftar objek SQL atau UXTOOL yang menghitung shift. Usul pertahankan skema/raw timestamp, jangan ekspor ulang histori atau menjalankan pengganti staging aktif selama pengujian. |
| K7 | Nama target dan SID backend | Alias SAP MCP mengaku TRS dan host yang terdaftar, namun RFC_SYSTEM_INFO pada endpoint itu melaporkan RFCSYSID/RFCDATABS TRD. Cocokkan identitas backend dan client 130 melalui System Status atau konfirmasi Basis sebelum write. |

## 4. Peta objek dan perubahan

| T-code | Program terdaftar | Source aktif sandbox ID 14 | Rancangan |
|---|---|---|---|
| `ZPP_RE` | `ZMMF_SCARP` | Baris 49 dan 127–148. Shift III punya range terbalik. `X(2)` dan `VAR1(3)` memotong kode. `ZSF_SCARP` menerima `VAR1 CHAR3`. | Untuk periode baru, hitung shift dari `MKPF-CPUDT/CPUTM` yang dibaca dengan `MBLNR/MJAHR`. Ambil Group dari satu interval yang valid. Atur panjang shift ke 3 dan label ke 4 bersama interface Smart Form. Pertahankan tanggal cetak dari `MSEG-BUDAT_MKPF` dan susunan label. Cetak ulang via `ZPPR_REC_EXEC_REPORT` harus memberi hasil konsisten. |
| `ZPP011` | `ZPPR_JR_DAILY_PROCESS_CV_TH_LM` | Include `ZPPR_JR_DAILY_F01`, `GET_DATA` 190–223. `WRITE_DATA` menghapus isi staging `XZPP011` sebelum insert. | Ambil `AFRU-IEDD` bersama `IEDZ` dari konfirmasi yang cocok. Gunakan tanggal/waktu tersebut untuk penerapan cutoff dan Group. Gunakan variabel lokal eksplisit untuk menghindari gangguan positional SELECT di struktur ALV. Siapkan verifikasi payload SQL tanpa menjalankan export aktif. |
| `ZEPP011` | `ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE` | Include `ZPPR_JR_DAILY_TTE_F01`, `GET_DATA` 186–214. | Terapkan aturan JR yang sama untuk plant TTE. Uji konfigurasi plant, Work Center, rangkaian tanggal awal/akhir, dan Group yang berbeda di hari sebelum GR dan hari GR. |
| `ZTPP011` | `ZTPPR_JR_DAILY_PROCESS_CV_TH` | `GET_DATA` 246–274. Jalur SQL menambah baris ke `TMP.RPT_ZPP011`. | Terapkan sumber cutoff/Group JR yang sama. Pertahankan key dokumen dan kontrak SQL, cek nilai Shift/Group pada payload. Simulasikan retry tanpa INSERT ke SQL aktif. |
| `ZPP016N`, `ZPP016A`, `ZPP016NN` | `ZPPR_SLITTING_REKAP_PC_V2` | `ZPPR_SLITTING_REKAP_PC_V2_F01`, `COLLECT_DATA_SHIFT` 1063–1113, kondisi waktu 1086–1100. `F_GETGRN_MTM` mengisi `CPUTM`. | Pastikan tanggal kejadian dibawa dari header GR bersama `CPUTM` pada seluruh jalur pemasukan baris, termasuk 101 dan MTM 531. Cabangkan menurut cutoff. Hasil Global by Shift untuk ALV dan Print memakai bucket yang sama. Jaga filter plant/line, reversal dan jumlah roll. |
| `ZEPP016N` | `ZPPR_SLITTING_REKAP_PC_TTE_V2` | `ZPPR_SLITTING_REKAP_PC_TTE_F01`, `GET_DATA` 180–272, `COLLECT_DATA_SHIFT` 1263–1313, kondisi waktu 1286–1300. | Terapkan shift/tanggal kejadian yang sama pada jalur TTE, termasuk initial load dari `MKPF`. Jaga output Qty/Roll dan Print supaya konsisten. Cek apakah struktur TOP perlu field internal `CPUDT` atau dapat memakai header yang sudah ada. |

### JR — konfirmasi yang cocok

Cocokkan GR dan konfirmasi dengan acuan dokumen serta order/operasi yang tepat. Verifikasi keunikan dan reversal sebelum menambah filter baru. Aktifkan Group dari `IEDD/IEDZ` hanya pada jalur periode baru, dengan bukti bahwa konfirmasi aktif tersedia. `IEDZ=00:00:00` valid hanya ketika baris konfirmasi berhasil ditemukan dan `IEDD` terisi. Konfirmasi kosong atau ganda perlu hasil yang eksplisit. Data QA untuk baseline adalah GR `5000766309/2025`, order `100000776418`, `IEDD=16.04.2025`, `IEDZ=03:07:06`. Fixture lintas hari harus memakai Group berbeda agar salah tanggal langsung terlihat.

### Slitting — seleksi hari produksi

Seleksi saat ini mengambil GR menurut Posting Date, kemudian jam pencatatan `CPUTM` untuk pengelompokan. Jika Baginda memilih hari produksi sebagai filter Global by Shift, perlu perluasan seleksi untuk memenuhi jendela H-1 pukul 23:00 hingga H pukul 22:59:59 secara lengkap, termasuk post date yang berbeda dari entry date. Gunakan interval tanggal/jam event dengan sumber data yang sesuai dan deduplikasi berdasarkan key dokumen/item. Menggeser label kolom saja dapat menghilangkan atau menghitung ganda roll. Uji report lintas dua tanggal, output drill-down dan Print. Pertahankan tanggal posting mentah pada XSR/OLAP sampai PIC mengesahkan kontrak baru. `SP_Merge_ZPP016` memakai `ProdDate` untuk menghapus/mengganti data tujuan dan membentuk primary key.

### Jadwal `ZGROUP` dan pembaca Group

DDIC `ZGROUP` memakai key client, tanggal, jam masuk, dan jam keluar. Key ini mengizinkan dua baris yang waktunya overlap dan tidak memisahkan plant. Field Group adalah `CHAR2`, sedangkan contoh bisnis menggunakan satu huruf. Report upload `ZGROUP` pada sumber DEV membaca HH:MM, menambahkan detik 00, lalu commit per baris. Jalur tersebut tidak memenuhi roster disjoint sampai detik :59 dan berisiko mengisi sebagian file. Di TRS, pembacaan 31 Desember–4 Januari belum menemukan roster.

Usulan format roster adalah empat interval inklusif per tanggal sesuai tabel aturan. Uji apakah SM30 mempertahankan detik dan gunakan jalur itu hanya setelah roster divalidasi untuk tanggal dan client yang tepat. Opsi perbaikan uploader membutuhkan persetujuan objek tambahan. Cutover 31 Desember 23:00 membutuhkan akhir baris lama menjadi 22:59:59 serta baris baru 23:00:00–23:59:59 tanpa overlap, dilakukan sebagai perubahan roster terkoordinasi. Dua bagian Shift I menggunakan Group yang sama.

`ZPP060`, `ZPP060N1` dan `ZTPP060` mempunyai enam situs pembacaan strict. Pada roster interval inklusif yang valid, predikat strict melewatkan delapan detik per tanggal. Tepat 00:00:00 tidak mungkin dilayani dengan pencocokan strict start menggunakan TIMS valid. Rekomendasi bila semua detik wajib terlayani adalah menyetujui penggantian predicate pada periode baru di `ZPPI_CHANGE_BOM_PO_F01`, `ZPPI_CHANGE_BOM_PO_BC_F01`, dan `ZTPPI_CHANGE_BOM_PO`. Perlakukan batas 31 Desember 22:59:59 secara khusus jika interval lama dipotong, supaya detik terakhir sebelum cutoff tetap menemukan Group seperti sebelumnya. `ZTPP060_AGS` diuji untuk kesetaraan output jumlah dan key, karena interface SQL yang diperiksa tidak membawa Group. `ZTPP_RE` memakai interval inklusif dan tetap masuk pengujian payload Group.

## 5. Opsi dan trade-off

| Opsi | Cakupan | Dampak |
|---|---|---|
| A — patch minimal enam program + form | Penerapan tanggal cutoff dan shift di touchpoint yang ada, tambah Smart Form label, roster via jalur yang mempertahankan detik | Rentang rollout paling sempit. Fallback kode line untuk detik batas `ZPP060` masih perlu diterima eksplisit. |
| B — A + pembaca strict Group | Tambah tiga objek pembaca Group dan validasi roster di proses maintenance | Seluruh detik dapat dipetakan. Perlu persetujuan objek tambahan dan regresi feeding serta SQL `Line2`. |
| C — B + perubahan upload/tanggal report/SQL | Tambah uploader detik atau filter tanggal produksi, sesuai K2/K5/K6 | Perlu persetujuan scope lebih lanjut. Risiko migrasi hari laporan, key SQL dan backfill lebih besar. |

Draf memakai desain A untuk enam program dan form. B disarankan jika detik batas `ZPP060` wajib benar sejak cutover. Gunakan sintaks ABAP 7.31 dan pertahankan format source. Untuk report dengan banyak GR, baca baris roster sekali per rentang tanggal yang dibutuhkan, lalu lookup internal berdasarkan tanggal dan jam. Uji indeks/waktu report pada fixture volume yang sama.

## 6. Daftar objek dan backup

| Jenis | Objek yang direncanakan | Status scope |
|---|---|---|
| Program | `ZMMF_SCARP`, `ZTPPR_JR_DAILY_PROCESS_CV_TH` | Sudah tercatat di project 47, perubahan menunggu agreement |
| Program/include | `ZPPR_JR_DAILY_F01`, `ZPPR_JR_DAILY_TTE_F01`, `ZPPR_SLITTING_REKAP_PC_V2_F01`, `ZPPR_SLITTING_REKAP_PC_TTE_F01` | Include dari empat program project. Cantumkan eksplisit pada konfirmasi push. |
| Smart Form | `ZSF_SCARP` | Tambahan wajib untuk `III` dan satu Group. Konfirmasi scope dan kecocokan ukuran label. |
| Include TOP | Include TOP slitting masing-masing, jika `CPUDT` tidak bisa dibawa dengan struktur yang ada | Konfirmasi per objek jika diperlukan. |
| Program/include tambahan | `ZGROUP`, tiga pembaca strict Group, caller pencegahan sebelum posting, atau lapisan SQL | Bergantung K2/K3/K5/K6. Persetujuan per objek bila diperlukan. |

Setelah agreement, tarik root program beserta include aktual, simpan backup `outputs/<PROGRAM>_sandbox_new_TRS_before_shift2027_<YYYYMMDD>.abap` dan XML form aktif, catat SHA-256, lalu tarik lagi tepat sebelum push. Bedakan repo/source lokal dari source aktif. Bila source di server berubah, berhenti dan rebase patch minimal dengan persetujuan Baginda.

## 7. Urutan build, push dan regresi

1. Putuskan K1–K7 dan catat `AGREED`. Konfirmasi daftar objek, target, kondisi SID/client, dan hak write.
2. Ambil baseline/backup serta data uji TRS yang terkontrol. Siapkan patch kandidat hanya setelah agreement. Lakukan syntax check kandidat tanpa aktivasi bila tool mendukung.
3. Konfirmasi push atas diff. Siapkan perubahan form dan report dalam satu jendela uji karena kontrak `VAR1` berubah. Push program melalui FM `Z_RFC_PROGRAM_UPDATE` sesuai aturan proyek. Lulus bila readback cocok, root program dan include valid, serta form aktif dan generated FM dapat diverifikasi. Siapkan rollback dua objek dengan pasangan interface yang kompatibel.
4. Jalankan 20 skenario di Excel. Mulai dari display, ALV, dan preview tanpa print fisik. Uji label asli dalam TRS hanya lewat data fixture yang disetujui. Hindari export/staging SQL aktif. Catat key, screenshot atau log, actual result, dan status setiap kasus.
5. Uji ulang fixture historis dan baru, buktikan Qty/Roll total, tidak ada duplikasi, dan konsistensi label cetak ulang. Catat rollback hasil uji hanya jika diperlukan dan disetujui. Format QA `PASS / WARN / FAIL / NOT RUN`.
6. Hasil saat ini `NOT READY` untuk push. Dry run lokal menguji draf dan ketidakcocokan interval As-Is. Regresi post-push dan syntax check kandidat menunggu implementasi.

## 8. Log keputusan dan persetujuan

| Putaran | Hasil | Tanggal |
|---|---|---|
| 1 | Analisa read-only didelegasikan untuk recycle/JR, slitting, dan Group/SQL. Enam root dibaca dari sandbox ID 14. Draf diuji dengan simulasi lokal dan baseline label QA. | 15 Desember 2026 |

| 2 | AGREED opsi B: enam program, Smart Form `ZSF_SCARP`, tiga pembaca Group `ZPP060` (`ZPPI_CHANGE_BOM_PO_F01`, `ZPPI_CHANGE_BOM_PO_BC_F01`, `ZTPPI_CHANGE_BOM_PO`). Cutover 31.12.2026 23:00, Shift I mulai 23:00 masuk hari produksi berikutnya, filter Posting Date tetap, Group kosong = peringatan tanpa blok GR. K7: target write mengikuti 00_RULES/03 (sandbox-new). | 15 Desember 2026 |

| 3 | Keputusan JR: konfirmasi valid terakhir; bila tidak ada, fallback konfirmasi apa pun (termasuk STOKZ=X) seperti logika lama; peringatan hanya bila konfirmasi tidak ada. Smart Form `ZSF_SCARP` disimpan dengan TR lokal TRS. | 15 Desember 2026 |

> Konfirmasi Baginda: “push sesuai markdown project, sandbox new company”
