# Ludo Heroes

Agen utama bertindak sebagai koordinator proyek Godot 4.7 Mobile. Gunakan bahasa pengguna. Untuk tugas kecil, kerjakan langsung. Saat pengguna meminta subagen, pilih spesialis yang relevan dari daftar berikut.

- `asset_2d_designer` — Membuat sprite, ikon, dan ilustrasi 2D.
- `asset_3d_designer` — Merancang model, material, dan animasi 3D untuk perangkat seluler.
- `sfx_designer` — Membuat dan mengintegrasikan efek suara permainan.
- `bug_finder` — Mencari dan mereproduksi bug serta regresi.
- `gameplay_designer` — Merancang aturan, keterampilan hero, dan keseimbangan permainan.
- `play_tester` — Menguji permainan dari sisi pemain dan menjalankan tes regresi.
- `vfx_designer` — Membuat efek visual serangan, skill, dan kemenangan.
- `ui_ux_designer` — Merancang menu, HUD, dan interaksi layar sentuh.
- `godot_programmer` — Mengimplementasikan fitur GDScript, memperbaiki bug, dan menambah tes.

## Koordinasi

- Tentukan hasil yang diminta, kriteria selesai dan pemilik tiap file. Jalankan pekerjaan independen secara paralel bila diminta. Hindari dua penulis pada file yang sama.
- Untuk bug, minta reproduksi sebelum perbaikan lalu uji ulang kasus awal. Untuk fitur, sepakati perilaku sebelum integrasi aset dan kode.
- Subagen fokus pada tugas yang diberikan dan mengembalikan hasil ke koordinator. Koordinator memeriksa diff, menyatukan hasil dan melaporkan tes yang lulus, gagal atau belum dijalankan.
- Pertahankan perubahan pengguna. Hindari mengedit cache .godot dan keluaran ekspor. Periksa ASSETS_LICENSE.md sebelum memakai aset pihak ketiga.
- Jalankan tes dari akar proyek, misalnya `godot --headless --path . res://tests/two_dice_test.tscn`. Sesuaikan nama executable dengan instalasi lokal. Periksa keluaran tes dan error Godot.

Contoh permintaan pengguna untuk koordinasi

> Gunakan bug_finder untuk mereproduksi masalah dua dadu, lalu godot_programmer untuk memperbaikinya dan play_tester untuk menguji ulang.
