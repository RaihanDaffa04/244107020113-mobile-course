# Threat Model - Aplikasi Catatan

## Konteks dan batas kepercayaan

Mini-project: aplikasi catatan mahasiswa dengan SQLite lokal dan fitur tanya
jawab Google Gemini. Aplikasi berjalan pada perangkat yang tidak diasumsikan
selalu tepercaya. Batas kepercayaan utama adalah penyimpanan privat Android,
proses aplikasi, jaringan HTTPS ke Gemini, serta layanan Firebase yang menerima
event startup dan laporan error.

## Aset utama

| Aset | Lokasi / aliran | Dampak bila terekspos |
|---|---|---|
| Isi dan judul catatan | Database SQLite privat aplikasi | Privasi dan kerahasiaan pengguna |
| Gemini API key pengguna | `flutter_secure_storage`, lalu header request HTTPS | Penyalahgunaan kuota dan akses API |
| Prompt dan jawaban AI | Memori aplikasi; prompt dikirim ke Google Gemini | Informasi pengguna dapat diproses pihak ketiga |

Preferensi mode gelap/waktu buka dan cache artikel publik bukan aset utama.
Balasan AI disimpan dalam cache memori dengan hash prompt sebagai key, bukan
disimpan ke SharedPreferences.

## Ancaman dan kontrol

| ID | Ancaman / skenario | Kontrol dan status |
|---|---|---|
| T1 | Backup atau transfer perangkat menyalin database catatan ke tempat yang tidak diharapkan. | `allowBackup=false` dan aturan cloud/device-transfer mengecualikan data aplikasi. Build Android berhasil; pemulihan/transfer perangkat belum diuji. |
| T2 | API key tertanam di repository, terbaca dari storage, atau terekspos melalui pesan error. | Key dimasukkan oleh pengguna, disimpan dengan `flutter_secure_storage`, dikirim di header HTTPS, dan error storage/jaringan ditampilkan generik. Key tetap tersedia di memori saat request sehingga perangkat yang di-root/instrumentasi masih dapat mengeksposnya. |
| T3 | Pengguna mengirim data pribadi dalam prompt ke layanan AI eksternal. | UI memberi peringatan agar tidak mengirim NIM, kata sandi, atau informasi pribadi/sensitif. Prompt tidak ditambahkan sebagai parameter Analytics dan tidak ditulis ke log aplikasi. Pengiriman ke Gemini tetap terjadi atas tindakan pengguna. |
| T4 | Penyerang jaringan mencoba downgrade ke HTTP. | `usesCleartextTraffic=false`; endpoint Gemini dan artikel publik yang ditinjau menggunakan HTTPS dan validasi TLS platform. Certificate pinning tidak ditambahkan karena sertifikat/infrastruktur Google dapat berubah; perubahan pin berisiko memutus layanan. |
| T5 | Pesan exception membocorkan detail internal kepada pengguna. | Exception jaringan dan secure-storage dipetakan ke pesan generik; tes regresi memeriksa detail internal tidak ditampilkan. |

## Keputusan batasan

Database SQLite belum dienkripsi dengan SQLCipher. Perlindungan saat ini
bergantung pada sandbox Android dan backup yang dinonaktifkan; akses root atau
perangkat yang sudah dikompromikan tetap berisiko. Untuk data rahasia atau
aplikasi produksi, diperlukan evaluasi enkripsi database, pemulihan kunci, dan
pengujian migrasi sebelum menerima risiko ini.
