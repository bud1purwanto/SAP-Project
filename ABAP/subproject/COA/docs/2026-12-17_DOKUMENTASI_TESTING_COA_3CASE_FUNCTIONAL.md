# Dokumentasi testing COA 3 case untuk functional (DEV AIX, 17 Des 2026)

Excel: [Dokumentasi_Testing_COA_3Case_20261217.xlsx](../outputs/uji_gui_functional_3case_20261217/Dokumentasi_Testing_COA_3Case_20261217.xlsx). Screenshot: [screenshot/](../outputs/uji_gui_functional_3case_20261217/screenshot/). Generator: `build_xlsx.py` di folder yang sama.

Sistem DEV AIX TRD client 130, SAP GUI Java di server PCR :121, user TRST-ABAP. Uji baca saja: tanpa Save, Print, atau posting. CR TRDK925089 / task TRDK925090 (GLPI #20558).

| Case | Transaksi | Langkah | PASS | NOT RUN | Hasil |
|---|---|--:|--:|--:|---|
| 1. Upload Edit panel klasik (Pak Mugi) | ZQM001A | 7 | 6 | 1 | Preview SRVC2I: 1 berubah (PVC2TSMD 11/18), 1 no change, 2 ditolak (Lower > Upper, MIC hapus). Display setelahnya: data tidak berubah. Save tidak dijalankan. |
| 2. Alias MZOB-18 DO 0085461246 (Pak Yopi) | ZQM002 | 4 | 4 | 0 | Sebelum (PRD): 3 kelompok, alias NONE. Sesudah (DEV): 2 kelompok (item 10 SRGA1I, item 30 SREAII), 23 baris MIC. |
| 3. ZQM003 Limit/Method = ZQM002, judul, popup New Value | ZQM003 | 12 | 12 | 0 | Judul "Report Certificate of Analysis"; limit DO 6289/6286 = ZQM002; hotspot New Value hanya untuk override > 1 (SA9JO2TR); popup log print dan lot tetap jalan. Regresi 27 DO: hanya Limit di 2 DO berubah. |

Temuan:
- Case 1: Save Upload Edit NOT RUN (mengubah data DEV, perlu izin; bisa dijalankan dengan restore).
- Case 3: popup log override, kolom "Jam Diganti" di baris aktif tampil 00:00:00 (kosmetik).
- Case 2: DO 0085461246 di DEV = replika data PRD; uji ulang di QA/PRD setelah transport.
