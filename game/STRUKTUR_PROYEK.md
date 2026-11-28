# Struktur proyek

Buka `project.godot` di Godot 4.7.

- `Features/Player`: scene dan script pemain.
- `Features/Hotbar`: HUD, tombol item, dan logika penggunaan item. `legacy_player_hud.gd` adalah script lama yang tidak terhubung ke HUD aktif.
- `Features/Areas`: scene area dan script portal/transisinya.
- `Features/Menu`: menu utama, pengaturan, dan pause.
- `Features/Battle`: scene dan script pertarungan.
- `Features/Enemies`: scene dan script musuh di area.
- `Features/Items`: scene dan script item yang dapat diambil.
- `Features/Interactions`: NPC, interaksi, dan dialog.
- `Features/Story`: scene dan script rangkaian cerita.
- `Features/Systems`: pengelola status game dan progres chapter.
- `Assets-gameplay`, `Assets-Battle`, `Assets-menu`, dan `Sound FX Starter Pack Vol. 1`: gambar, font, audio, dan aset bersama.
- `addons`: plugin Godot; `game-2d-demo` adalah proyek demo terpisah yang sudah ada dalam sumber asli.

Godot akan mengimpor ulang aset saat proyek pertama kali dibuka. Proyek sumber memuat beberapa UID gambar duplikat yang masih dilaporkan sebagai peringatan oleh editor.
