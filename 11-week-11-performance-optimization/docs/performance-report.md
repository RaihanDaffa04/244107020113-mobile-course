# Laporan Performance Week 11

## Lingkungan dan skenario

- Tanggal: 20 Desember 2026
- Perangkat: Android emulator `emulator-5554`
- Mode: `profile`
- Skenario: scroll daftar Posts

## Hasil DevTools Performance

| Pengukuran | Week 10 baseline | Week 11 |
|---|---:|---:|
| FPS rata-rata | 55 FPS | 55 FPS |
| Frame lambat/jank | Bar merah terlihat | Bar merah terlihat |

Screenshot:

- Week 10: [before-profile.png](../screenshots/before-profile.png)
- Week 11: [after-profile.png](../screenshots/after-profile.png)

Kedua screenshot menunjukkan rata-rata FPS yang sama. Karena itu, hasil yang
tersedia belum menunjukkan peningkatan FPS pada skenario scroll Posts.

## Batas pengukuran

Laporan ini hanya mencatat informasi yang terlihat pada screenshot Performance.
Skenario Posts tidak mengukur dampak optimasi streaming di Chat AI.

## Validasi aplikasi

- `flutter analyze`: lulus.
- `flutter test`: lulus.
