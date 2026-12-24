# Week 15 - Secure Mobile Development

## Ruang lingkup

Mini-project yang ditinjau adalah aplikasi Catatan Week 12: catatan lokal
SQLite, pengaturan Gemini API key, dan chat AI yang mengirim prompt ke Google
Gemini. Review dibatasi pada source dan Android build yang tersedia di
repository; ini bukan penetration test atau audit layanan cloud.

## Hardening yang diterapkan

- Android app backup dan device-transfer data extraction dinonaktifkan untuk
  melindungi database catatan dan preferensi lokal.
- Cleartext HTTP dinonaktifkan; endpoint aplikasi yang ditinjau menggunakan
  HTTPS.
- Detail exception jaringan dan secure-storage tidak ditampilkan mentah pada
  UI.
- Gemini API key tetap dimasukkan pengguna dan disimpan melalui
  `flutter_secure_storage`; tidak ditanam sebagai konstanta dalam source.

## Pemeriksaan

Jalankan dari folder aplikasi:

```powershell
Set-Location '12-week-12-testing-quality-assurance'
flutter analyze
flutter test
flutter build appbundle --release
```

Hasil pemeriksaan aktual, temuan, risiko residual, dan keterbatasan dicatat di
[`docs/security-review.md`](docs/security-review.md),
[`docs/threat-model.md`](docs/threat-model.md), dan
[`docs/risk-register.md`](docs/risk-register.md).