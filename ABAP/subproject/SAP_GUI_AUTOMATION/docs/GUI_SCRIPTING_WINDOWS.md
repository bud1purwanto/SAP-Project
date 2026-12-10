# SAP GUI Scripting (Windows) — Metode B uji GUI

Alternatif dari metode A (SAP GUI Java di server, Xvfb `:120`, xdotool).
Dipakai lewat COM (`win32com`) ke **SAP GUI for Windows**, jadi tidak ada klik piksel:
objek dicari lewat `findById`, nilai dibaca langsung (`GetCell`, `GetCellValue`), screenshot lewat `HardCopy`.

Terbukti 10 Des 2026: DO 0085006285 di TRD 130, 10 MIC terbaca, sama dengan screenshot dan catatan uji 18 Nov.

## Kapan pakai yang mana

| | Metode A (server :120) | Metode B (GUI Scripting) |
|---|---|---|
| Perlu | Xvfb + SAP GUI Java di server | SAP GUI for Windows (PC/laptop) |
| Baca data | screenshot | nilai sel langsung |
| Kerapuhan | koordinat piksel | `findById`, stabil |
| Print COA | hang di SapBrowser | belum diuji, jangan klik |
| Default | **ya** | hanya bila user minta / untuk baca banyak data |

## Prasyarat (sekali)

1. **Server**: RZ11 `sapgui/user_scripting` = TRUE (dinamis; Profile Value FALSE → hilang saat restart; permanen lewat RZ10 oleh Basis). Sudah TRUE di DEV 10 Des.
2. **Client**: SAP Logon → Options → Accessibility & Scripting → Scripting → *Enable scripting*.
3. **Login baru** setelah parameter berubah. Cek: `connection.DisabledByServer` harus `False`. Kalau `True`, logoff semua sesi lalu login ulang.
4. Python 3 + `pywin32` di mesin Windows.
5. Mesin yang dipakai harus menyala, SAP sudah login (oleh user, password tidak lewat agen), layar tidak terkunci. `HardCopy` bisa hitam bila jendela minimize/terkunci.

## Aturan keras

- **Whitelist SID `TRD` dan `TRQ`** (di `sapgs.py`, `ALLOWED_SID`). TRP dan lainnya ditolak. Skill asal hanya memblokir nama `PRD`, jadi TRP lolos; jangan pakai guard itu.
- **Hanya baca.** Tidak Save, Post, Print, Export, commit.
- **Pakai sesi baru** (`createSession`) supaya sesi kerja user tidak terganggu; tutup di akhir (`/i`).
- `HardCopy(path, 1)` menghasilkan **JPEG**, bukan PNG. Simpan sebagai `.jpg`.
- Password tidak ditulis ke file, skrip, dokumen, atau memory.
- Sesi default tetap TRST-BUDI; client DEV 130.

## Dua cara menjalankan

Skrip sama di dua mode: `scripts/win_gui_scripting/` (`sapgs.py` helper, `probe.py`, `zqm002_screen.py`, `zqm002_run.py`, `run_remote.sh`). Hasil selalu di folder `out/` di samping skrip, tiap skrip menulis `<nama>.json` + `<nama>.done` + `*.jpg`.

### Mode 1 — agen di server (Linux), SAP GUI di PC Windows

Agen tidak bisa memanggil COM langsung (proses SSH terpisah dari desktop, `ROT_COUNT: 0`), jadi skrip dijalankan di desktop lewat `schtasks /IT`.

Jalur: Tailscale + OpenSSH Server di PC (`ssh user@<ip-tailscale>`), key server di `administrators_authorized_keys`. Detail PC kerja saat ini ada di memory `sap-gui-scripting-laptop`.

```bash
cd /data/Projects/SAP/ABAP/subproject/SAP_GUI_AUTOMATION
scripts/win_gui_scripting/run_remote.sh zqm002_run.py zqm002_run outputs/win_gui_scripting_<YYYYMMDD> 240
# argumen skrip ditaruh setelah timeout, mis. DO lain:
scripts/win_gui_scripting/run_remote.sh zqm002_run.py zqm002_run outputs/win_gui_scripting_<YYYYMMDD> 240 0085006286
```

`run_remote.sh` mengirim `sapgs.py` + skrip lewat stdin PowerShell (`scp` tidak jalan), membuat task `/it`, menunggu `<nama>.done`, lalu menarik `.json` dan semua `.jpg` (base64) ke folder lokal.
Alamat PC bisa diganti: `LAPTOP=user@<ip> run_remote.sh ...`.

### Mode 2 — agen/terminal di PC Windows sendiri

Kalau Claude Code (atau terminal biasa) berjalan **di desktop Windows yang sama** dengan SAP GUI, tidak perlu SSH atau schtasks:

```powershell
cd <folder>\scripts\win_gui_scripting
python probe.py            # daftar sesi + HardCopy (TRD/TRQ saja)
python zqm002_screen.py    # dump field layar seleksi
python zqm002_run.py 0085006285
# hasil: .\out\*.json, *.jpg
```

Catatan:
- Salin folder `scripts/win_gui_scripting/` ke PC (git/sync), tanpa `out/`.
- Terminal harus **bukan elevated** bila SAP Logon tidak elevated (COM ROT beda level tidak saling lihat).
- Agen berbasis sandbox/VM (mis. Cowork bila berjalan di Linux terisolasi) **tidak** bisa dipakai di mode ini; cek dengan `python -c "import win32com.client"`.

## Pola stabil (dari pilot)

- `wait_ready(session)`: loop `session.Busy` + jeda 0,4 dtk. ZQM002/ZQM005 lambat (SR query ≥14 dtk), beri timeout 60–90 dtk.
- Selalu ambil ulang objek lewat `findById` setelah round-trip.
- Buka T-Code: `okcd.Text = "/nZQM002"` + `sendVKey(0)`. Execute = `sendVKey(8)`.
- Popup `wnd[1]`: tutup dengan Return (bukan Escape) bila itu "Leave List?"/"Tidak ada data"; hindari menutup yang tidak dikenal.
- **ZQM002 layar hasil = `GuiTableControl`** `wnd[0]/usr/tblZQMI_COATCERTI` (bukan ALV). Baca `GetCell(r,c).Text` per halaman lewat `verticalScrollbar.position`; `RowCount` melaporkan 28 tapi hanya baris berisi yang dipakai. Kolom: `IT_DATA-VBELN/UECHA/MATNR/MIC/MICDES/OUT_ICON/UOM/METHOD/MICMIN/MICMAX/CMICMIT`.
- Field seleksi ZQM002: `P_CHARG`, `P_ATWRT` (Nomor SR), `P_MATNR`, `P_VBELN` (Nomor ODO), `P_POSNR`, masing-masing `ctxt...-LOW/-HIGH`.
- Out Limit = ikon (teks kosong); bandingkan sendiri `CMICMIT` dengan `MICMIN/MICMAX`, atau baca screenshot.
- ALV grid sungguhan (`GuiGridView`): `RowCount`, `ColumnOrder`, `GetCellValue(row, col)`.

## Hasil uji

Simpan di `outputs/win_gui_scripting_<tanggal>/` subproject terkait: `.json` per skenario, `.jpg` HardCopy, dan Excel/markdown sesuai aturan subproject (satu sheet per skenario/DO).

## Batasan / belum diuji

- Print COA, Export, Batch List (OLE) di Windows belum diuji.
- Belum ada pembanding otomatis dengan ZQM005 / harness regresi 24 DO.
- Setting RZ11 hilang saat DEV restart sampai Basis memasukkannya ke profil.
- QA (TRQ) dan koneksi S4 HANA belum dicoba (S4 masih `DisabledByServer`).
