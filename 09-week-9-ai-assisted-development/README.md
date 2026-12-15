# Week 9 - AI-Assisted Development

## Tujuan

Melanjutkan aplikasi catatan offline minggu 5–7 dengan satu fitur kecil, memakai
AI sebagai asisten yang hasilnya tetap diverifikasi dan diputuskan oleh penulis.

## Fitur: pencarian judul catatan

- Ikon pencarian membuka pencarian pada halaman Catatan.
- Pencarian tidak membedakan huruf besar/kecil dan hanya memeriksa judul.
- Pesan hasil kosong berbeda dari keadaan belum ada catatan.
- Memilih hasil membuka detail catatan.
- Repository, database, dan dependency tidak diubah.

## Bukti

Dari `07-week-7-clean-architecture/week5_offline_notes`:

```text
flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test
Formatted 23 files (0 changed)

flutter test
All tests passed! (9 tests)
```

Prompt, output AI, keputusan, dan bukti terperinci ada di
[`docs/ai-log.md`](docs/ai-log.md).