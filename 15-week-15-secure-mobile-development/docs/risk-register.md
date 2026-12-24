# Risk Register - Aplikasi Catatan

Skala: likelihood dan impact dinilai kualitatif (Rendah/Sedang/Tinggi) untuk
prototipe mata kuliah, bukan penilaian sertifikasi.

| ID | Risiko / aset | Inheren | Kontrol saat ini | Residual dan keputusan |
|---|---|---|---|---|
| R1 | Backup menyalin catatan SQLite dan preferensi pengguna. | Tinggi | `allowBackup=false`; cloud backup dan device-transfer mengecualikan data aplikasi. | Rendah-Sedang. Risiko dikurangi; backup/restore belum diuji di perangkat. |
| R2 | API key Gemini dicuri dan kuota/akses API disalahgunakan. | Tinggi | Key milik pengguna, disimpan dengan `flutter_secure_storage`, tidak ditanam di source, tidak ditulis ke log, dan dikirim via HTTPS. | Sedang-Tinggi pada perangkat root/instrumentasi karena key harus ada di memori. Diterima untuk prototipe personal saja; bukan key bersama untuk aplikasi publik. |
| R3 | Prompt berisi informasi pribadi diproses layanan AI eksternal. | Tinggi | Peringatan di UI, batas panjang prompt, tidak mengirim prompt sebagai parameter Analytics, dan tidak menyimpan cache prompt secara persisten. | Sedang. Pemrosesan eksternal merupakan fitur yang disengaja; pengguna diminta tidak memasukkan data sensitif. |
| R4 | Traffic HTTP dapat dibaca/diubah di jaringan. | Sedang | Cleartext dinonaktifkan; endpoint yang ditinjau memakai HTTPS dan validasi TLS Android. | Rendah. Certificate pinning tidak dipasang karena ketergantungan pada sertifikat Google yang dapat berubah. |
| R5 | Detail exception internal terlihat di UI. | Sedang | Pesan jaringan dan storage dibuat generik; dites dengan exception palsu berisi detail internal. | Rendah untuk jalur yang diuji; jalur error lain belum diuji di perangkat. |
| R6 | Database diekstrak dari perangkat yang di-root atau dikompromikan. | Tinggi | Sandbox Android dan backup dinonaktifkan. | Sedang-Tinggi karena SQLite belum dienkripsi. Diterima hanya untuk data non-sensitif dalam prototipe; perlu enkripsi database sebelum penggunaan produksi. |

## Keputusan penerimaan risiko

Risiko residual R2, R3, dan R6 diterima terbatas pada demonstrasi pendidikan
dengan data uji. Jangan memasukkan catatan nyata yang sensitif atau memakai
Gemini API key bersama. Untuk produksi, evaluasi backend perantara dengan
autentikasi/rate limiting, enkripsi database, kontrol retensi data, dan
verifikasi kebijakan pemrosesan penyedia.
