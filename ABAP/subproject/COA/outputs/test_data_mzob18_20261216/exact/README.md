# Replika persis DO PRD 0085461246 (MZOB-18 PRIMAPLAS) – 17 Des 2026

Permintaan user: data sandbox + DEV **sama persis** dengan PRD (material, item, batch, alias, nilai MIC).
Cara (disetujui user, "Sandbox dulu, lalu DEV"): salin baris tabel PRD (baca RFC saja, PRD tidak diubah) lalu INSERT langsung ke sandbox-new / DEV AIX.
Nomor dokumen sama dengan PRD: DO **0085461246**, SO **0000121601**, batch, lot, dokumen material, order.

## Isi yang disalin
| Manifest | Isi |
|---|---|
| manifest.json | material (MARA/MAKT/MARC/MARM/MVKE), ZZCODE (CAWN/CAWNT ATINN 811), batch rantai DO 304 (MCH1/MCHA/INOB/KSSK/AUSP), ZBATCHISTORY, MSEG/AUFM/MKPF rantai, AFPO, QALS 203 + QAMV/QAMR MIC mapping, ZMAP_COA 35 baris (SRGA1I/SREAII/SRE1AI), plan Q (MAPL/PLKO/PLAS/PLPO/PLMK), QPMK/QPMT, LIKP/LIPS/VBUK/VBUP/VBFA/VBAK/VBAP/VBKD/VBPA/VEKP/VEPO |
| manifest2.json | 768 batch JR kandidat GET_JR_PREV_LOT (nomor roll prefix sama / bulan sebelumnya) + lot 278, QASE barrier, dokumen 261/101 turunan JR |
| manifest3.json | GR 101 order anak MILL_OC dari order kolektif (sibling SR, mis. 0032480375) + AFPO |
| manifest4.json | QAMV/QAMR semua karakteristik semua lot (JR_LOT_HAS_RESULT menghitung hasil MIC apa pun) |

Penyesuaian per sistem:
- AUSP ATINN ZZCORETYPE: PRD 901 → sandbox 910, DEV 914.
- ZZCODE MZOB-18: sandbox ATZHL 0432 sudah dipakai (AGL) → disisipkan sebagai 1881; DEV sudah punya MZOB-18 (0350, EAI) → baris 0432 tidak disalin. 1MZOB-18 (E1A, 1880) dan VOB-18 (GA1, 0838) ditambahkan.
- Baris yang kuncinya sudah ada di target dibiarkan (tercatat DUP), mis. MARA SRAH6I/JRAH6I, plan MZOB18S/J alt 01–04, QPMK yang sudah ada.

## Log dan rollback
- Kunci setiap baris yang berhasil INSERT: `log_sbx.json` / `log_dev.json` (per tabel, field `ok`). Ringkasan: `run_sbx.log` / `run_dev.log`.
- Rollback: `MAN=<manifest> node load.mjs <server> del <TABEL...>` untuk tiap manifest (hapus hanya kunci yang tercatat `ok`).
  CAWN/CAWNT sandbox MZOB-18: `MAN=m_cawn.json ZMAP='{"0432":"1881"}' node load.mjs sandbox-new del CAWN CAWNT`.
- Catatan nomor: lot 0500015…/0400010…, batch 0032…–0034…, MBLNR 49…/50… dari PRD jauh di atas nomor berjalan non-PRD saat ini.

## Hasil uji sandbox (GET_DATA asli ZQMI_COA, harness baca-saja + GUI :121 TRD (1))
- 3 kelompok sama dengan PRD, pesan **"Alias MZOB-18 dicetak per tipe produksi: NONE"**.
- Nilai 34/35 MIC sama dengan screenshot PRD 16 Des (`../../zqm002_do85461246_prd_20261216/`). File: `live_sbx_out4.txt`, `GUI_sbx_ZQM002_hal1.png`, `GUI_sbx_ZQM002_hal2.png`.
- Satu beda: SREAII PEAIFDUZ PRD 0.620, sandbox 0.622. Data sama; penyebab: order kolektif 100007264381 mengonsumsi 2 JR (0034336804, 0034336826) dan ZQM_GET_BATCH_JR_BY_SR memilih tanpa ORDER BY → urutan DB berbeda → roll 0034220668/69 dapat JR lain (5 lot JR dirata-rata, PRD 4 lot).
- Ikon Out Limit segitiga di sandbox = fitur No.15 status lot (sandbox aktif, PRD NO15_OFF), bukan data.

## DEV AIX (17 Des 2026)
- Dimuat semua manifest (`run_dev.out`, `log_dev.json`). DUP dibiarkan: MARA/MAKT/MARC/MARM/MVKE SREAII, SRAH6I, JRAH6I milik DEV; plan MZOB18S/J alt 01–04; QPMK yang sudah ada.
- ZZCODE DEV: MZOB-18 sudah ada (0350 EAI), 1MZOB-18 E1A 1880 baru, VOB-18 GA1 disisipkan sebagai ATZHL 1881 (0838 = VBE). Rollback: `MAN=m_cawn_dev.json ZMAP='{"0838":"1881"}' node load.mjs "Development AIX" del CAWN CAWNT`.
- GET_DATA ZQMI_COA DEV (`live_dev_out.txt`): 3 kelompok, 34/35 sama dengan PRD; beda sama seperti sandbox (PEAIFDUZ 0.622 vs 0.620, urutan DB pilih JR).
