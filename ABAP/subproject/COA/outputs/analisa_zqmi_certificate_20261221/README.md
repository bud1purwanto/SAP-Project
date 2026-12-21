# Analisa ZQMI_CERTIFICATE (ZQM002 lama) – risiko performa terulang (21 Des 2026)

Semua baca saja di PRD (RPY_PROGRAM_READ, RFC_READ_TABLE, SWNC_COLLECTOR_GET_AGGREGATES).

## Program lama
- Source PRD: ZQMI_CERTIFICATE (20 baris) + TOP 146, F01 831, F02 601. Dibuat 2012 (Hisar Sianturi), TR terakhir TRDK923196 (22 Mei 2025). Sejak 5 Des TCODE ZQM002 → ZQMI_COA.
- Selection: Batch, No. Roll (ATWRT), Material, Nomor ODO, Item. **DO tidak wajib**; cek hanya "Selection screen tidak boleh kosong", Item/Material wajib DO. Batch saja atau No. Roll saja boleh tanpa DO, tanpa filter tanggal.
- Pola berat: LIPS WHERE CHARG IN P_CHARG tanpa VBELN (index LIPS Z01 = MATNR+CHARG, tanpa MATNR → scan); AUSP + SELECT SINGLE INOB per objek + SELECT…ENDSELECT LIPS per objek; SELECT SINGLE QALS/QAMV/ZQM_LOG_GS per batch di dalam LOOP.

## Bukti beban di PRD (ST03N bulanan, task dialog)
| Bulan | User | Langkah | Total respons | Catatan |
|---|---|--:|--:|---|
| Okt 2026 | QAW_02 | 5 | 5.193 dtk (±1.039 dtk/langkah ≈ 17 menit) | DB baca sekuensial 3.814 dtk, CPU 604 dtk, 706.424 record |
| Okt 2026 | QAK_02 | 17 | 42 dtk | normal |
| Nov 2026 | QAK_02 | 6 | 122 dtk | |
Data harian/hitlist Okt tidak tersedia lagi; isi input QAW_02 tidak diketahui. GLPI tidak bisa diakses (ETIMEDOUT), email/RAG tidak menemukan keluhan tertulis.

## Pelajaran untuk ZQMI_COA
- ZQM002 baru: DO wajib ("…agar SAP tidak Time-Out") → pola lama (batch/roll tanpa DO) sudah tertutup.
- ZQM003 baru: tanpa DO boleh dengan Delivery Date. 1 bulan PRD ≈ 6.025 DO, ±90 ribu roll (est.), jauh lebih besar dari kasus Okt (706 ribu record, 17 menit/langkah). Risiko terulang ada di ZQM003 rentang panjang tanpa DO.
