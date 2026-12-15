# Pull Request Template

## Judul

`feat(notes): <ringkasan perubahan>`

## Tujuan

Jelaskan masalah yang ingin diselesaikan dan dampaknya bagi pengguna.

## Perubahan

- [ ] Satu fitur kecil, mudah direview
- [ ] Arah branch: `feature/*` → `develop`
- [ ] Perubahan mengikuti batas presentation → domain ← data
- [ ] Dokumentasi terkait diperbarui

## Verifikasi

```text
flutter analyze:
dart format --output=none --set-exit-if-changed lib test:
flutter test:
```

Jelaskan test manual yang dilakukan dan lampirkan screenshot bila perubahan
memengaruhi UI.

## Review

- [ ] Komentar reviewer sudah ditanggapi
- [ ] Semua request changes sudah diselesaikan
- [ ] CI hijau
- [ ] Approve dari reviewer sejawat

Closes #<issue>
