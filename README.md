# ZapFast Glass

Build Windows x64 dari [ZapFast](https://github.com/crmne/zapfast) 0.22.0 dengan jendela transparan, blur acrylic, dan tema Translucent. Termasuk launcher yang menyiapkan semuanya tiap kali dibuka.

## Download

1. Buka tab **Releases** → `v0.22.0-glass` → download `zapfast-glass-win64-v0.22.0.zip` (36 MB)
2. Extract ke folder mana pun, jangan di `Program Files`
3. Double click **ZapFast Glass.bat**
4. Scan QR WhatsApp seperti WhatsApp Web

Selalu buka lewat `ZapFast Glass.bat`, jangan `zapfast.exe` langsung, biar transparan + blur-nya aktif.

## Kenapa perlu launcher

Di Windows, ZapFast hanya membuat jendela transparan kalau start dengan tema Messages (Mica). Tema custom JSON cuma mengganti warna, alpha-nya di-flatten jadi opaque. Jadi launcher ini:

1. set tema Messages tanpa cache di settings
2. start ZapFast, jendela transparan dibuat
3. `zapfast reload-themes`, tema Translucent kebaca
4. `DwmSetWindowAttribute(DWMWA_SYSTEMBACKDROP_TYPE, 3)` biar dapat acrylic blur, lalu `DwmExtendFrameIntoClientArea(-1)` supaya blur menutup seluruh client area

## Tema

`Translucent.json` dipasang otomatis ke `%APPDATA%\paolino\zapfast\config\themes\` kalau belum ada, dan tidak menimpa kalau sudah diedit.

| Bagian | Warna | Alpha |
|---|---|---|
| window | `#0A0E14` | 40% |
| panel | `#0E121A` | 40% |
| chat | `#0A0E14` | 30% |
| bubble masuk | `#202C33` | 50% |
| bubble keluar (navy) | `#1F3A5F` | 50% |
| overlay dialog | `#141A24` | 50% |

Dua digit hex terakhir adalah alpha: `4D` 30%, `66` 40%, `80` 50%, `B3` 70%. Setelah edit, jalankan `zapfast.exe reload-themes` atau buka ulang lewat launcher.

## Catatan

- Acrylic tidak punya setelan intensitas. Kelembutan blur hanya bisa diatur lewat alpha tema.
- `custom_titlebar=true` bikin title bar digambar ZapFast sendiri, jadi ikut transparan.
- Start langsung dengan tema custom menghasilkan jendela opaque, itu batasan kode ZapFast, makanya pakai launcher.
- Binary ini termasuk patch animasi halus (hover eased, slide pindah chat, bubble enter). Source patch-nya tidak disertakan di repo.

## Lisensi

ZapFast MIT © Carmine Paolino. Binary di Releases adalah redistribusi, `LICENSE` ikut di dalamnya.
