# Layout Rescue

Aplikasi edukasi desain grafis interaktif berbasis Flutter dengan backend PHP/MySQL (XAMPP), mencakup 3 Bab pembelajaran (**Tipografi**, **Tata Letak**, dan **Komposisi Visual**), kuis interaktif dengan poster nyata, mode multiplayer sinkron (*ready check* + hitung mundur serentak + timer 30 detik/soal), dan leaderboard rata-rata 3 Bab.

## Struktur Folder

- `layoutrescue/` — Aplikasi Flutter (Android / Web / Desktop)
  - `lib/screens/` — Login, Register, Home, Cara Bermain, Profil, Materi, Lobby Multiplayer, Quiz, Result
  - `lib/data/` — Data 3 Bab materi & 27 soal kuis (9 soal/Bab: Pemahaman, Analisis, Simulasi)
  - `assets/images/` — Maskot, logo instansi (UPI Kampus Cibiru & HIMAPEDIA), dan aset poster desain
  - `test/widget_test.dart` — Suite pengujian otomatis (18 widget & unit tests)
- `backend/` — Backend API PHP/MySQL (`auth.php` & `db_connect.php`) untuk XAMPP (`htdocs/layout_rescue_api/`)
- `User_Flow_Layout_Rescue.png` — Diagram alur pengguna (Start to Finish)

## Cara Menjalankan

1. **Backend (XAMPP):**
   - Salin folder `backend/` ke `C:\xampp\htdocs\layout_rescue_api\`.
   - Jalankan Apache & MySQL di XAMPP, dan pastikan database `layout_resuce_db` (tabel `layoutrescue`, `rooms`, `room_players`) sudah dibuat.
2. **Aplikasi Flutter:**
   ```bash
   cd layoutrescue
   flutter pub get
   flutter run
   ```
   *(Tip: Pada halaman Login, tahan lama/long-press logo maskot untuk mengganti URL IP server API langsung dari aplikasi.)*
