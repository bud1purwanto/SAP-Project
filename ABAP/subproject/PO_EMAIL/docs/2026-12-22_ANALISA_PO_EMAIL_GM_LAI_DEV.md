# Analisa penerima notifikasi PO GM/Lai di DEV

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-22 |
| Modul | MM |
| Server | DEV AIX (TRD 130), read-only |
| Objek | `ZMMI_PO_EMAIL`, `ZMAP_TYPE`, `ZTS_PO_APPROVAL` |
| Sub-project | PO_EMAIL |

## Ringkasan

Data GM ada di email uji untuk Indah. Email memuat 27 PO T2 dan 4 PO T1. Sapaan Melisa dipakai untuk seluruh isi karena beberapa approver berbagi satu alamat uji dan program membuat satu email per alamat.

## Pertanyaan yang dijawab

Ke mana PO GM/Lai dikirim di DEV dan kenapa email Indah serta Nadin sama-sama menyapa Ibu Melisa?

## Fakta data

| Sumber | Temuan |
|---|---|
| Forward Indah 14:29 WIB, email asli 13:51 WIB | To Indah, sapaan Ibu Melisa, 31 PO unik (27 T2, 4 T1). PO `4501001768` contoh T2. PO `4501001887` contoh T1 P13. |
| Forward Nadin 14:31 WIB, email asli 13:41 WIB | To Nadin, sapaan Ibu Melisa, 5 PO unik seluruhnya T1. Empat PO P09/P10 masuk mapping Melisa. PO `4525000024` P02 masuk mapping Lisa. |
| `ZMAP_TYPE` aktif DEV | GM/Lai dan T1 P13/Melisa memakai inbox uji Indah. T1 P12/P14/Feny juga memakai inbox itu. T1 P09/P10/Melisa dan T1 P02/Lisa memakai inbox uji Nadin. |
| `TBTCO` dan `TBTCP` | Job `ZTS_PO_APPROVAL` selesai sekitar 13:40 dan 13:50 WIB. Step 2 memakai `ZMMI_PO_EMAIL` dengan variant `AUTO EMAIL`. |
| `SOOD`, `SOOS`, `SOES` DEV | Request `6223` / recipient `335` tercatat ke Nadin 13:41:46. Request `6225` / recipient `336` tercatat ke Indah 13:51:45. Keduanya berstatus SAPconnect `73` dan cocok dengan forward. |

## Analisa

- Source aktif DEV baris 590–657 menentukan tier dari total PO dalam USD. T2 di atas USD 5.000 hingga batas atas konfigurasi memakai `APPROVER/GM`. T1 di atas USD 500 hingga USD 5.000 memakai purchasing group, dengan fallback `DEFAULT`.
- Baris 851–882 menyimpan alamat dan nama dari mapping, lalu `F_SEND_ALL` (1380–1411) membuat satu header dan satu email per alamat. Nama dan gender diambil dari satu baris header yang tersisa setelah deduplikasi alamat; source tidak menetapkan prioritas GM. `F_MAIL_START` (1428–1445) memakai nama itu untuk sapaan.
- Di dua email ini, sapaan yang tersisa adalah Melisa. Isi email Indah masih membawa PO T2 milik GM/Lai. Email Nadin memang berisi T1 saja.

## Kesimpulan dan uji ulang

Penyebabnya gabungan konfigurasi alamat uji bersama dan pengelompokan email per alamat. Jika UAT perlu membuktikan email Lai terpisah, pakai inbox uji khusus untuk `APPROVER/GM` dan gunakan `P_TEST = X` untuk memeriksa calon penerima sebelum kirim. Jika satu inbox uji wajib dipakai bersama dan setiap approver tetap perlu email tersendiri, pengelompokan di program perlu membedakan identitas approver. Penggantian alamat GM ke alamat bisnis di DEV berisiko mengirim data PO uji ke approver asli.

SAP diperiksa read-only. Tidak ada perubahan mapping, source, status PO, atau pengiriman ulang.
