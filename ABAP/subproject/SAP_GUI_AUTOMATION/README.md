# SAP GUI Automation

PoC pengendalian SAP GUI for Java lewat display X11 khusus.

## Aturan Eksekusi GUI — WAJIB DIPATUHI
- Jika Baginda meminta sesi PCR pribadi, gunakan portal PCR dan baca nomor screen dari label noVNC setelah badge akun cocok. Lihat [prompt akses PCR](docs/PROMPT_AKSES_PCR.md).
- Untuk layar bersama gunakan Virtual VNC display `:99` + `cua-driver` sesuai instruksi tugas.
- Dilarang keras mengalihkan ke RFC / BAPI jika permintaan eksplisit GUI, agar Baginda dapat memantau langsung via browser.
- Endpoint Monitor: `https://pc.abap.web.id`
- Endpoint Override: `https://pcr.abap.web.id` (login akun MCP)

## Start

`scripts/start-sap-gui-monitor.sh`

Output memberi DISPLAY, socket cua-driver, dan endpoint VNC view-only.

## Control

Gunakan environment:

- `DISPLAY=:99`
- `XDG_SESSION_TYPE=x11`
- socket cua-driver: `~/.cache/cua-driver/cua-driver-sap.sock`

Urutan stabil:

1. `list_windows` untuk PID dan window_id terbaru.
2. `get_window_state` dan simpan screenshot.
3. Gunakan AT-SPI element bila tersedia; SAP GUI Java saat ini membutuhkan koordinat piksel.
4. Jalankan input background lebih dulu.
5. Jika verdict `background_unavailable`, eskalasi ke foreground. Display ini khusus agent.
6. Capture ulang. Verifikasi visual sebelum lanjut.

## Monitor

x11vnc hanya bind localhost, view-only, port 5999. Tidak diekspos publik.

## Metode B — SAP GUI Scripting (Windows)
Alternatif dari display :120/xdotool: COM `win32com` ke SAP GUI for Windows, baca nilai sel langsung + `HardCopy`.
Bisa dijalankan dari server (via SSH ke PC, `schtasks /IT`) atau langsung di PC Windows.
Panduan lengkap, aturan keras (whitelist TRD/TRQ, hanya baca) dan pola: `docs/GUI_SCRIPTING_WINDOWS.md`.
Skrip: `scripts/win_gui_scripting/`. Hasil uji: `outputs/win_gui_scripting_<tanggal>/`.
