# Catatan Prompt dan Verifikasi AI

## Konteks

Fitur yang dipilih adalah satu fitur sesuai tugas Week 10: chat AI pada aplikasi
catatan Week 7. Implementasi memakai REST API Gemini dengan streaming SSE.
Catatan/catatan lokal tidak otomatis disertakan dalam prompt.
Model yang dipakai adalah `gemini-3.8-flash`, model stabil yang tersedia di
dokumentasi Gemini saat implementasi.

## System prompt

> Kamu adalah asisten kampus yang ramah. Jawab dalam Bahasa Indonesia dengan
> ringkas dan jelas. Jika tidak yakin, katakan bahwa informasi perlu
> diverifikasi. Jangan meminta atau mengulang data pribadi yang tidak diperlukan.

## User prompt untuk AI coding assistant

> Tambahkan satu fitur Chat AI ke aplikasi Flutter catatan yang sudah memakai
> Riverpod dan GoRouter. Gunakan Gemini REST API dengan streaming response,
> simpan API key di flutter_secure_storage, sediakan batas 10 request per hari,
> cache jawaban identik sementara di memori, dan tampilkan error yang ramah
> dengan opsi coba lagi serta fallback ke cache. Jangan kirim catatan lokal
> otomatis, jangan log API key, dan tambahkan test untuk stream, cache, error
> kuota, serta batas harian. Pertahankan arsitektur dan fitur catatan yang ada.

## Ringkasan output awal AI

Draft awal menyarankan mengirim prompt ke endpoint Gemini dan menampilkan
jawaban di layar chat. Sebelum dipakai, implementasi diperketat dengan
`streamGenerateContent` (SSE), header `x-goog-api-key` alih-alih query string,
validasi panjang input, penyimpanan key di secure storage, pembatasan request,
cache sesi, dan pesan error yang tidak menampilkan body respons mentah.

## Verifikasi dan keputusan

- Respons streaming diuji memakai klien HTTP palsu; tes tidak memerlukan API key
  atau koneksi internet.
- Cache hanya disimpan di memori selama maksimal 24 jam; teks prompt tidak
  disimpan di `SharedPreferences`.
- Penghitung request harian menggunakan tanggal lokal perangkat dan diuji saat
  pergantian hari.
- API key tidak dimasukkan ke source code, log, maupun URL request.
- Model diperbarui ke `gemini-3.8-flash` setelah `gemini-2.5-flash` memberi
  respons HTTP 404 dan dokumentasi resmi menandai model lama tersebut deprecated.
- Hasil AI tetap harus diverifikasi pengguna; fitur ini tidak mengakses data
  catatan tanpa tindakan pengguna.
