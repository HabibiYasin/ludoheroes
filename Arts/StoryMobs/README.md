# Mob Story Mode

Setiap PNG memakai enam kolom dan tiga baris. Ukuran sel 384 ? 384 piksel. Dari atas ke bawah, baris berisi attack, skill, dan hurt. Frame pertama dan terakhir sama dengan idle. Semua mob menghadap kanan. Gunakan flip_h untuk arah sebaliknya.

Salin folder Arts/StoryMobs ke akar proyek Godot. Pasang file .tres pada properti Sprite Frames milik AnimatedSprite2D. Panggil play("attack"), play("skill"), atau play("hurt"). Ketiganya berhenti pada pose awal. Animasi idle memakai satu pose statis. Efek proyektil pada gambar bersifat visual. Logika serangan dan statistik belum ditentukan.

| Faksi | Mob | Peran | Senjata |
|---|---|---|---|
| Astherion | Bara | Melee | Pedang bara |
| Astherion | Suluh | Ranged | Meriam api |
| Nekravia | Belati | Melee | Belati kembar |
| Nekravia | Sumbu | Ranged | Lentera arwah |
| Thornvale | Duri | Melee | Gada duri |
| Thornvale | Pucuk | Ranged | Busur silang |
| Nerathis | Karang | Melee | Trisula karang |
| Nerathis | Buih | Ranged | Meriam kerang |
