# Week 11 - Performance Optimization

## Project dan bottleneck

Melanjutkan aplikasi catatan dan Chat AI dari Week 10. Pemeriksaan kode
menemukan bahwa setiap potongan SSE memanggil `setState` pada halaman Chat,
sehingga seluruh `Scaffold` dibangun ulang berkali-kali selama satu jawaban.
Pemanggilan scroll animation juga sebelumnya dijadwalkan untuk setiap potongan.

## Optimasi yang diterapkan

- Teks jawaban streaming memakai `ValueNotifier`; hanya bubble asisten yang
  mendengarkan perubahan, sementara halaman dan widget lain tidak memanggil
  `setState` untuk setiap potongan.
- `RepaintBoundary` membatasi repaint ke bubble yang sedang menerima jawaban.
- Scroll ke bawah dibatasi maksimal sekali setiap 120 ms selama streaming.
- Daftar catatan, posts, dan chat menggunakan `ListView.builder` agar item
  dibangun secara lazy. Pola ini sudah ada sebelumnya dan dipertahankan.
- Tidak menambah pagination atau optimasi gambar karena layar yang diprofilkan
  tidak memuat daftar jaringan besar atau gambar.

Tiga perubahan utama pada alur chat adalah membatasi rebuild dengan
`ValueNotifier`, mengisolasi repaint dengan `RepaintBoundary`, dan membatasi
frekuensi scroll otomatis. Daftar lazy adalah optimasi tambahan yang
dipertahankan.

## Menjalankan dan profiling

```powershell
flutter pub get
flutter analyze
flutter test
flutter run --profile -d emulator-5554
```

Skenario profiling Posts tidak mengirim pertanyaan ke Gemini dan tidak memakai
kuota AI. Hasil pengukuran yang tersedia dicatat di
[`docs/performance-report.md`](docs/performance-report.md). Temuan dari
perbandingan kode Week 10 dan Week 11 ada di
[`docs/performance-findings.md`](docs/performance-findings.md), sedangkan
laporan tersebut memuat metrik dan screenshot DevTools yang sudah tersedia.

**Catatan:** scroll Posts mengukur performa daftar, bukan dampak langsung
optimasi streaming di Chat AI. Screenshot baseline dan after sama-sama
menunjukkan 55 FPS rata-rata; bar jank juga terlihat pada keduanya. Jangan
mengklaim hasil scroll Posts sebagai peningkatan streaming. Profiling Memory
belum dilakukan. Bukti ada di [`screenshots/`](screenshots/).

## Validasi otomatis

```text
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

Tes widget memastikan jawaban streaming tetap tampil setelah perubahan state
dipisahkan ke bubble asisten. Tes service dan fitur catatan dari Week 10 tetap
dijalankan.