# Daftar review di PC utama

Ditulis 25 Desember 2026, setelah 1.0.0 selesai dibangun. Review dimulai **hanya kalau kamu yang bilang**. Sampai saat itu tidak ada yang dimainkan.

## Keadaan sebenarnya

| Versi | Cabang | Keadaan |
|---|---|---|
| 0.5.0 | `migration/windows-server` | selesai, exe diuji |
| 0.6.0 | `dev/v0.6.0-electronics` | selesai, 393 tes, exe diuji; ada cacat yang baru ketemu, lihat bawah |
| 0.7.0 | `dev/v0.7.0-materials-circuits` | dibangun; survival berhenti di fase 3 dari 9 |
| 0.7.5 | `dev/v0.7.5-industrial-intelligence` | dibangun, belum dimainkan |
| 0.8.0 | `dev/v0.8.0-automation` | dibangun, belum dimainkan |
| 0.8.5 | `dev/v0.8.5-networks-logistics` | dibangun, belum dimainkan |
| 0.9.0 | `dev/v0.9.0-digital-engineering` | dibangun, belum dimainkan |
| 0.9.5 | `dev/v0.9.5-integration` | dibangun, belum dimainkan |
| **1.0.0** | `release/v1.0.0-genesis` | dibangun, belum dimainkan. **Ini yang direview**, isinya mencakup semua versi di atas |

"Dibangun" artinya kodenya jalan dan tes kecil dari bagian yang baru ditulis lolos. Itu **bukan** GENESIS RELEASE VERIFIED.

## Persiapan

1. Bawa cabang `release/v1.0.0-genesis` ke PC utama. Belum ada yang di-push ke GitHub, dan cabang ini hanya ada di PC ini, di `C:\IzoLabs\EntelechyCache\work\era5` dan di repo utama. Jangan hapus keduanya.
2. Cadangkan save lama dulu. Tes tidak menyentuhnya, tapi membuka dunia lama dengan 1.0.0 akan menulis ulang file itu.
3. Di folder repo, satu per satu:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\server\setup_environment.ps1
```

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\server\run_tests.ps1
```

Yang pertama menyiapkan aset dan library. Yang kedua menjalankan semua suite tanpa jendela. Suite penuh **belum pernah dijalankan** sejak 0.6.0.

## Yang harus dimainkan orang

Urutannya dari yang paling mungkin rusak.

| # | Apa | Lihat apakah |
|---|---|---|
| 1 | Dunia baru, survival, satu jam pertama | tujuan jelas, tidak ada yang buntu |
| 2 | Tas, halaman Plans: pasang BP-212, lalu BP-211 bertahap | hantu bangunan pas, jumlah yang kurang benar, tidak bayar dua kali |
| 3 | Dunia lama (0.3 sampai 0.6) dibuka | semua mesin masih ada dan jalan |
| 4 | Meja desain, halaman Plans: "Try it" pada BP-224 dan BP-250 | game tetap lancar selama percobaan, bisa dibatalkan |
| 5 | Creative: BP-224, lalu BP-239, 240, 241 | kabel, lampu, layar dan lengan terlihat benar |
| 6 | Creative: BP-250 di tanah awal | berapa fps, kendaraan dan kereta terlihat wajar |
| 7 | Era V: gambar rangkaian, tes, papan, pasang | |
| 8 | Era VI: kontroler, robot, gudang, kendaraan, kereta | |
| 9 | Era VII: oli, udara, mesin bubut dan frais, mesin buatan sendiri | |
| 10 | Survival sampai tahap 64 | setiap tujuan bisa dicapai tanpa bantuan |
| 11 | Suara, menu, pengaturan, semua ukuran layar | |
| 12 | RTX 5060: Vulkan, setelan Tinggi | belum pernah dicoba sejak 0.5.0 |

## Yang belum diuji sama sekali

- Suite penuh, uji beban panjang (30 menit ke atas), kecepatan gambar.
- Semua tampilan 0.7.5 sampai 1.0.0: model, ikon, halaman, hantu bangunan. Hanya dibuat, belum pernah dilihat di jendela game.
- Gambar rangkaian BP-031 sampai BP-070 untuk buku panduan: perlu jendela game (`tests/blueprint_pictures.gd`).
- Exe 1.0.0 (`builds/windows/v1.0.0`) dijalankan, disimpan, ditutup, dibuka lagi.
- Pabrik BP-211 sampai BP-250 dibangun sungguhan di dunia survival. Yang diuji: bangku coba tanpa jendela, dan apakah muat di tanah dunia asli.
- Review orang kedua (SENTINEL): belum ada satu temuan pun yang masuk.

## Cacat yang masih ada di cabang lama

Semuanya sudah beres di 1.0.0. Cabang lama sengaja tidak diubah.

| Cacat | Ada di | Akibat |
|---|---|---|
| Sakelar arus searah yang dipasang terbalik | 0.6.0 sampai 0.9.5 | **dunia tidak bisa dibuka lagi**. 1.0.0 bisa membukanya |
| `governor_drive` tidak bisa dibuat | 0.7.5 sampai 0.9.0 | tujuan buntu |
| Lengan robot tersangkut di mesin | 0.8.0 sampai 0.9.0 | berhenti terus |
| Kabel di sekrup ON pompa oli dan kompresor tidak terbaca, READY tidak keluar | 0.9.0 sampai 0.9.5 | tidak bisa dikendalikan |
| Papan otomatis gagal untuk BP-035, 037, 054, 062, 064, dan papan 200×140 selalu ditolak | 0.7.0 sampai 0.9.5 | harus menata papan dengan tangan |
| END pada mesin pres tidak pernah datang | 0.9.0 sampai 0.9.5 | program menunggu selamanya |

## Keputusan yang menunggu kamu

1. Boleh push ke GitHub atau tidak.
2. Teks lisensi: `LICENSE.txt` hanya ada di PC lama.
3. Mode "Industrial Challenge" dan dunia dengan era awal pilihan sendiri: arahan 1.0.0 menyebutnya, tapi melarang membuat mode tanpa persetujuan. Belum dibuat.
4. Apakah 1.0.0 boleh disebut terverifikasi tanpa ada orang yang memainkannya. Menurut arahan: tidak.

Setiap temuan dari review dicatat di `docs/qa/DEFECT_LEDGER.md`: nomor, diterima atau tidak, sebab, perubahan, tes, hasil.
