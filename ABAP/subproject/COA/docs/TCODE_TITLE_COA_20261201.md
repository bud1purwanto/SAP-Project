# TCODE & judul COA sesuai BP Step (1 Des 2026)

Acuan: tabel BP Step project COA (dari user, 1 Des 2026).

| BP Step | T-Code | R/I/C/E/F | Role |
|---|---|---|---|
| Mapping COA | ZQM001A | E | QA Staff |
| Mapping Batch List & Header COA | ZQM001B | E | QA Delivery |
| Barrier Inspection Process | ZQM004 | E | QA Lab |
| Print Certificate of Analysis & Batch List | ZQM002 | F | QA Delivery |
| Report COA | ZQM003 | R | QA Staff |

## Alasan ZQM001 dipecah
Program COA tidak punya `AUTHORITY-CHECK`; akses hanya lewat `S_TCODE`. Dengan satu ZQM001, siapa pun yang punya tcode itu bisa mengubah mapping MIC dan juga Batch List/Header. Usulan mbak Alfa: tcode dipisah per role. ZQM001 tidak dibawa ke QA/PRD.

## Perubahan (sandbox-new, 1 Des 2026)
Source: `src/tcode_title_sbx/`. Backup sebelum: `outputs/tcode_title_20261201/before/`. Push sukses, `RS_SYNTAX_CHECK` RC 0, readback identik dengan source lokal.

| Objek | Perubahan |
|---|---|
| `ZMAP_COA` | Jika `SY-TCODE = 'ZQM001B'`: pilihan MIC disembunyikan (`MODIF ID MIC`), default Batch List, guard di START-OF-SELECTION. Dari ZQM001 lama: tetap 3 pilihan. |
| `ZMAP_COA_MIC` | Download template selalu pakai nama `ZQM001` (file `/spare/saplabel/templateupload/ZQM001.xlsx`), supaya tidak perlu file `ZQM001A.xlsx` di server. Header komentar. |
| `ZMAP_COA_BATCH` | Judul layar: `Mapping Batch List per Group` / `Mapping Header COA per Group`. Header komentar. |
| `ZQMI_COA_F01` | Judul layar seleksi (1000) per tcode lewat `SY-TITLE`: ZQM003 = `Report COA`, lainnya = `Print Certificate of Analysis & Batch List`. Pesan mapping kosong: `(ZQM001A)`. |

Teks program (Goto > Attributes / Text elements) dan title GUI (SE41), bahasa E:

| Program | Judul program | Lainnya |
|---|---|---|
| `ZMAP_COA` | Mapping Batch List & Header COA | Selection text: RB_MIC `Mapping COA (MIC)`, RB_BATCH `Mapping Batch List`, RB_HDR `Mapping Header COA` |
| `ZMAP_COA_MIC` | Mapping COA | Title MAIN101/102/103: `Mapping COA - Add New` / `- Edit` / `- Display` |
| `ZMAP_COA_BATCH` | Mapping Batch List & Header COA | – |
| `ZQMI_COA` | Print Certificate of Analysis & Batch List | Title T0100: `Print Certificate of Analysis & Batch List` |
| `ZQMI_PENDING_BARRIER` | Barrier Inspection Process | Sandbox juga punya judul bahasa I (`Barrier Pending Inspection lot`), tidak diubah; DEV hanya E. |

Tcode uji di sandbox ($TMP, tanpa transport): `ZQM001A` → ZMAP_COA_MIC, `ZQM001B` → ZMAP_COA.

## Checklist DEV
Status 1 Des 2026: source 4 program dideploy user (identik dengan sandbox), judul program + title GUI DEV sudah sesuai. Tcode dikerjakan Claude atas permintaan user (lihat di bawah).

- [x] Deploy source 4 program dari `src/tcode_title_sbx/` (ZQMI_COA_F01 berbasis sandbox: sudah memuat pesan ZQM001 30 Nov).
- [x] SE38 judul program + selection text sesuai tabel di atas (5 program).
- [x] SE41 title: ZQMI_COA `T0100`, ZMAP_COA_MIC `MAIN101..103`.
- [x] SE93 baru (report transaction, layar 1000, GUI support HTML/Java/Windows):
  - `ZQM001A` → `ZMAP_COA_MIC`, teks `Mapping COA`
  - `ZQM001B` → `ZMAP_COA`, teks `Mapping Batch List & Header COA`
- [x] SE93 ubah teks: `ZQM002` → `Print Cert. of Analysis & Batch List` (maks 36 karakter), `ZQM004` → `Barrier Inspection Process`. ZQM003 sudah `Report COA`.
- [x] Masukkan `TRAN ZQM001A`, `TRAN ZQM001B` ke CR COA; `TRAN ZQM001` tidak ikut.
- DEV tcode (1 Des): ZQM001A/ZQM001B dibuat di paket ZTRD lewat `RPY_TRANSACTION_INSERT` ke CR TRDK924626 (task TRDK924627, E071 pos 43/44, GUI HTML/Win/Java). Teks TSTCT ZQM002/ZQM004 diubah (keduanya sudah ada di task). `R3TR TRAN ZQM001` dilepas dari task lewat `TR_DELETE_COMM_OBJECT_KEYS` (lock ikut lepas); tcode ZQM001 tetap ada di DEV, tidak ikut transport.
- ABAP-Git project COA Automation (id 3), via MCP 1 Des: ZMAP_COA tcode ZQM001 → ZQM001B, tambah ZMAP_COA_MIC (ZQM001A) dan ZMAP_COA_BATCH. Source 4 program di Git (ZMAP_COA v3, MIC v19, BATCH v22, F01 v130) identik DEV. Status CR: ZQMI_PENDING_BARRIER + variant PENDING + TRAN ZQM004 kini di CR terpisah TRDK924965 (task TRDK924966, "Create new program Barrier Inspection Result for COA"); objek COA lain di TRDK924626.
- [ ] Role PRD/QA: S_TCODE ZQM001A (QA Staff), ZQM001B + ZQM002 (QA Delivery), ZQM004 (QA Lab), ZQM003 (QA Staff).

## Catatan title GUI `&`
Di title GUI (SE41) `&` adalah placeholder, jadi "Print Certificate of Analysis & Batch List" tampil tanpa `&` di layar 0100. Teks harus ditulis `&&`. Sandbox T0100 sudah `Print Certificate of Analysis && Batch List`; uji `SET TITLEBAR` → SY-TITLE sandbox = `... & Batch List`, DEV masih `...   Batch List` (perlu SE41 di DEV). Judul layar seleksi (SY-TITLE) dan judul program tidak terdampak.

## Belum diverifikasi
- Tampilan di SAP GUI (judul layar seleksi ZQM002/ZQM003, menu ZQM001B tanpa MIC) belum dicek: sesi GUI server sedang login ke DEV dengan user lain, belum ada login sandbox.
