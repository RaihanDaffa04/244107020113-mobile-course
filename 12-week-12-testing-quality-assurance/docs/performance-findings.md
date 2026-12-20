# Temuan Performance Week 11

## Metode dan batasan

Dokumen ini mencatat temuan dari perbandingan kode baseline Week 10 dengan
implementasi Week 11. Temuan kode di bawah adalah **audit statis**; screenshot
DevTools yang tersedia hanya merekam scroll Posts, bukan streaming Chat AI.
Lihat [`performance-report.md`](performance-report.md) untuk metrik yang
terlihat di screenshot dan batasannya.

## Temuan

| Area | Bukti pada baseline Week 10 | Perubahan Week 11 | Verifikasi yang diperlukan |
|---|---|---|---|
| Build saat streaming | Setiap chunk SSE mengganti teks pesan lewat `setState` di halaman chat. Akibatnya seluruh `AiChatPage` dijadwalkan untuk build ulang untuk setiap chunk. | Teks jawaban dipisahkan ke `ValueNotifier` dan `ValueListenableBuilder` pada bubble asisten. | Di Performance/Flame Chart, periksa bahwa perubahan teks tidak membangun ulang `Scaffold` dan kontrol input untuk setiap chunk. |
| Repaint jawaban | Bubble yang berubah tidak memiliki batas repaint tersendiri. | `RepaintBoundary` dipakai pada bubble yang sedang streaming. | Periksa repaint pada frame saat jawaban bertambah dan pastikan batas repaint tidak menambah biaya yang tidak perlu. |
| Scroll otomatis | Setiap chunk menjadwalkan `animateTo` baru dengan durasi 180 ms, sehingga animasi dapat sering dimulai ulang saat token datang rapat. | Scroll otomatis dibatasi oleh timer 120 ms dan animasi disesuaikan ke interval tersebut. | Bandingkan jumlah/aktivitas frame scroll selama skenario prompt yang sama. |
| Pembuatan item daftar | Chat dan daftar catatan menggunakan `ListView.builder`; item di luar viewport tidak dibuat sekaligus. | Pola lazy ini dipertahankan. | Bila jumlah item diperbanyak, pastikan build tetap mengikuti viewport. Pagination tidak ditambahkan karena belum ada kebutuhan daftar jaringan yang besar. |

## Kesimpulan sementara

Tiga optimasi utama yang diterapkan pada alur chat adalah pembatasan build,
isolasi repaint, dan pembatasan frekuensi scroll. Tes otomatis membuktikan
bahwa jawaban streaming tetap ditampilkan. Screenshot scroll Posts menunjukkan
55 FPS rata-rata pada Week 10 dan Week 11, dengan bar jank terlihat di kedua
grafik. Karena skenario tersebut tidak menggunakan Chat AI dan FPS rata-rata
sama, data ini tidak membuktikan dampak optimasi streaming.
