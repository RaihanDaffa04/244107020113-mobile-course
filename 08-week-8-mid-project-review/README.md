# Mid-Project Review & Code Review

**Nama:** Raihan Daffa Izzuddin

**NIM:** 244107020113

## Ringkasan

Portofolio ini melanjutkan aplikasi catatan offline dari minggu 5–7, bukan
membuat project baru. Fokus review adalah validasi catatan, clean architecture,
test, formatting, dan bukti kolaborasi.

## Project dan stack

- **Aplikasi:** catatan offline-first
- **Framework:** Flutter
- **State management:** Riverpod
- **Database lokal:** SQLite / Sqflite
- **Routing:** GoRouter
- **Arsitektur:** feature-first Clean Architecture
- **Pengujian:** Flutter Test

## Fitur dan hasil

- Catatan disimpan lokal dan dapat digunakan offline.
- Layer `presentation`, `domain`, dan `data` dipisahkan.
- `AddNote` menolak judul kosong dan merapikan whitespace tepi.
- UI membuat catatan melalui use case domain, bukan memanggil repository
  langsung.
- Error domain dikembalikan sebagai `Failure` dan ditampilkan melalui pesan UI.

Kode aplikasi utama tetap berada di
[`07-week-7-clean-architecture/week5_offline_notes`](../07-week-7-clean-architecture/week5_offline_notes).

## Bukti mesin

Dijalankan dari folder aplikasi di atas:

```text
flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test
Formatted 23 files (0 changed)

flutter test
All tests passed! (8 tests)
```

CI pada [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) menjalankan
format check, analyze, dan test untuk setiap pull request.

## Issue dan pull request

- PR [#1](https://github.com/RaihanDaffa04/244107020113-mobile-course/pull/1)
  untuk validasi judul telah di-merge ke `main`.
- PR tersebut **bukan** PR ke `develop` dan tidak memiliki review record.
- Repository saat diperiksa belum memiliki issue terbuka atau tertutup yang
  dapat dikaitkan dengan pekerjaan ini.
- Template PR dan status bukti saat ini ada di
  [`docs/issue-pr-status.md`](docs/issue-pr-status.md) dan
  [`docs/pr-template.md`](docs/pr-template.md).

Karena issue dan peer review PR ke `develop` belum tercatat, bagian kolaborasi
belum boleh dianggap selesai. Buat issue, buka PR `feature/*` → `develop`,
minta review sejawat, tanggapi komentar, lalu merge setelah disetujui.

## Review AI

Prompt, lima temuan, verifikasi, bukti, dan keputusan yang diterima atau ditolak
tersedia di [`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md).

## Refleksi

- **LGTM vs. approve:** LGTM adalah sinyal informal bahwa perubahan terlihat
  baik. Approve adalah keputusan review formal setelah bukti dan persyaratan
  repository diperiksa. Approve tanpa menjalankan verifikasi dapat membiarkan
  bug lolos dan membebani tim.
- **Kapan request changes:** gunakan ketika ada bug, test penting yang hilang,
  atau pelanggaran arsitektur yang perlu diperbaiki sebelum merge. Saran kecil
  yang tidak mengubah kebenaran dapat disampaikan sebagai komentar biasa.
- **Saran AI yang ditolak:** validasi hanya di dialog dianggap cukup. UI dapat
  dilewati, jadi validasi tetap berada di use case.
- **Perbaikan setelah review:** UI sebelumnya memanggil repository langsung dan
  melewati `AddNote`. Setelah diarahkan melalui use case, aturan judul kosong
  berlaku pada alur aplikasi; perubahan ini juga menjaga pemisahan layer.

## Screenshot

- [Daftar catatan](screenshots/notes-list.png)
- [Status sinkronisasi](screenshots/sync-status.png)
- [Pemeriksaan batas dependency](screenshots/dependency-check.png)