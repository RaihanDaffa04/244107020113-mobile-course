# Week 10 - Integrasi Fitur AI

## Fitur yang dipilih

Chat AI untuk aplikasi catatan Week 7. Aplikasi menyediakan halaman Chat AI
sebagai tab, tampilan percakapan, indikator loading, dan jawaban yang tampil
bertahap melalui streaming Gemini 3.8 Flash. Catatan lokal tidak dikirim
otomatis.

## Menjalankan

Gunakan Flutter SDK dan jalankan dari folder ini:

```powershell
flutter pub get
flutter analyze
flutter test
```

Untuk memakai AI, buat Gemini API key melalui Google AI Studio, lalu buka
**Pengaturan > Gemini API key** dan masukkan key di aplikasi. Key tidak disimpan
di source code; aplikasi menyimpannya menggunakan `flutter_secure_storage`.
Jangan membagikan key atau memasukkannya ke screenshot.

## Batas, privasi, dan penanganan risiko

| Risiko | Mitigasi |
|---|---|
| Data pribadi terkirim ke penyedia AI | Aplikasi menampilkan peringatan sebelum chat. Jangan masukkan NIM, kata sandi, atau data sensitif. Catatan lokal tidak ditambahkan otomatis. |
| API key bocor | Key disimpan dengan secure storage dan dikirim melalui header HTTPS, bukan URL atau log. Penyimpanan di perangkat tetap tidak sekuat backend; untuk produksi, gunakan backend/proxy dan batasi key di Google Cloud. |
| Biaya/kuota meningkat | Maksimal 10 request per hari, prompt dibatasi 2.000 karakter, output dibatasi 512 token, dan pertanyaan identik memakai cache memori hingga 24 jam. |
| API error atau offline | UI menampilkan pesan yang mudah dipahami dan tombol coba lagi. Jika jawaban untuk pertanyaan identik masih ada di cache, aplikasi menampilkannya sebagai fallback. |
| Respons tidak akurat | System prompt meminta AI menyatakan ketidakpastian. Pengguna tetap diminta memverifikasi informasi penting. |

Cache jawaban hanya berada di memori selama aplikasi berjalan; teks prompt tidak
disimpan di `SharedPreferences`. Penghitung request harian disimpan lokal tanpa
menyimpan isi percakapan.

## Bukti pengujian

```text
flutter analyze
flutter test
```

Test memverifikasi streaming SSE dan cache tanpa menghubungi API sungguhan,
pemetaan error kuota dan koneksi, pembatasan request harian, serta penutupan
dialog API key. Bukti penggunaan manual:

- [Pengaturan API key (key disamarkan)](<screenshots/Screenshot 2026-12-20 152053.png>)
- [Percakapan Chat AI berhasil](<screenshots/Screenshot 2026-12-20 153927.png>)

## Prompt dan refleksi

Prompt sistem, prompt untuk AI coding assistant, ringkasan output awal, dan
keputusan verifikasi dicatat di [`docs/ai-log.md`](docs/ai-log.md).

- **Mengapa memilih Chat AI?** Praktikum Week 10 memberi contoh alur chat secara
  lengkap, termasuk request API dan streaming. Tugas mini project meminta satu
  fitur AI.
- **Bagaimana privasi dijaga?** Key disimpan dengan secure storage; prompt
  dikirim melalui HTTPS hanya setelah pengguna menekan kirim. UI mengingatkan
  untuk tidak mengirim data pribadi, dan aplikasi tidak mengirim catatan secara
  otomatis.
- **Apa fallback saat API gagal?** Pesan error ramah, tombol coba lagi, dan
  jawaban cache lokal untuk prompt identik jika tersedia.
- **Apa pelajaran UX mobile?** Tampilkan status loading dan progres streaming,
  batasi input/kuota, dan jelaskan dengan transparan bahwa jawaban dikirim ke
  layanan pihak ketiga serta dapat keliru.