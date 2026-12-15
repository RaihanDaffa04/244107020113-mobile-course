# Issue dan PR: Status Bukti

## Bukti yang terverifikasi

- PR [#1](https://github.com/RaihanDaffa04/244107020113-mobile-course/pull/1),
  `fix(notes): cegah judul kosong tersimpan`, berstatus merged ke `main`.
- PR #1 berisi satu commit dan empat file berubah.
- Tidak ada issue yang ditemukan pada daftar issue repository, dan PR #1 tidak
  memiliki review record.

## Kesenjangan terhadap tugas

Kriteria `issue + PR kecil dari feature/* ke develop yang di-merge melalui
review sejawat` **belum terpenuhi sepenuhnya**. PR #1 memakai base `main`, bukan
`develop`, dan tidak menunjukkan review sejawat. Jangan menyatakan kriteria
tersebut selesai sampai bukti GitHub tersedia.

## Langkah untuk melengkapi

1. Buat issue untuk validasi judul catatan.
2. Buat branch `feature/<nama-fitur>` dari `develop`.
3. Buka PR ke `develop` menggunakan [`pr-template.md`](pr-template.md) dan
   tautkan issue dengan `Closes #<issue>`.
4. Minta review sejawat. Jangan merge ketika masih ada request changes.
5. Tanggapi komentar, push perbaikan, dan minta re-review hingga approve.
6. Merge PR setelah CI hijau; tambahkan URL issue/PR dan bukti review ke dokumen
   ini.

## Catatan akses

Pada sesi penyusunan ini, tools GitHub yang tersedia hanya dapat membaca issue
dan pull request, bukan membuatnya atau mengirim review. Karena itu issue/PR
baru tidak dibuat dan statusnya dicatat secara transparan.
