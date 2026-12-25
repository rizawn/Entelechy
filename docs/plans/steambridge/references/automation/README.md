# Dari Factorio ke prototipe game otomasi

Mulai dengan satu pertanyaan saat bermain. **Kalau pemain pergi selama dua menit, apa yang masih diproduksi, dan kenapa akhirnya berhenti?** Jawabannya menghubungkan desain item, kapasitas mesin, logistik, energi, riset dan antarmuka.

## Peta dokumen

- [Bedah gameplay](docs/Gameplay.md) mengikuti satu pesanan dari tambang sampai lab, termasuk hitungan mesin dan cara membaca kemacetan.
- [Katalog game dasar](docs/Base.md) memuat barang, fluida, proses dan riset.
- [Katalog Space Age](docs/Space-Age.md) mencakup konten dasar yang berlaku dalam ekspansi. Cari ID seperti `copper-cable` untuk melihat produsen sekaligus konsumennya.
- [GDD dan spesifikasi prototipe Teluk Pasang](docs/Teluk-Pasang.md) mengubah prinsip tersebut menjadi game orisinal dengan ekonomi, tampilan, simulasi dan tes sendiri.

## Berapa banyak isi Factorio?

Patokan di sini adalah snapshot **2.0.77** untuk dua konfigurasi tanpa mod komunitas. Kedua kolom berdiri sendiri. Jangan dijumlahkan. Ini hitungan entri model produksi FactorioLab, bukan seluruh objek internal game.

|Yang dihitung|Dasar|Dengan Space Age|
|---|---:|---:|
|Logistik|59|71|
|Produksi|36|50|
|Bahan, komponen dan paket riset|47|83|
|Angkasa sebagai kategori terpisah|0|13|
|Tempur dan perlengkapan|52|64|
|**Total entri barang nonfluida**|**194**|**281**|
|Paket riset, sudah termasuk di atas|7|12|
|Entri fluida termasuk dua suhu uap|9|22|
|Jenis fluida jika dua suhu uap digabung|8|21|
|Proses selain riset|214|659|
|Node teknologi|196|275|
|Node dengan proses riset di data|189|243|
|Semua baris proses termasuk riset|403|902|

Selisih bersih **87 barang** berasal dari 88 ID tambahan dan satu ID yang hanya ada di katalog dasar, yaitu `satellite`. Kategori juga berpindah. Contohnya silo roket ada di kedua konfigurasi. Fluoroketon panas dan dingin tetap terpisah karena punya ID proses berbeda sebagai bahan. Lima mutu di ekspansi tidak dikalikan ke jumlah barang.

### Batas hitungan

- Pilih semua baris `items` selain kategori `technology` dan `fluids` untuk menghitung barang. Ini mencakup komponen internal seperti `rocket-part`. Beberapa benda seperti pistol awal, alat perencana, blueprint dan remote tidak terwakili. Musuh, pohon, proyektil, dekorasi, sinyal virtual dan ubin dunia bukan inventaris tabel ini.
- Hitung `recipes` selain kategori `technology` untuk proses. Angka ini mencakup operasi kalkulator seperti daur ulang, ekstraksi dan peluncuran. Jumlah tombol di menu crafting akan berbeda.
- Satu item dapat menempatkan satu entitas dengan inventarisnya sendiri. Mesin yang dipasang seribu kali tetap satu jenis barang. Teknologi berulang dapat punya banyak level walau model hanya mencatat satu node lanjutan.
- Untuk audit instalasi tertentu, catat versi dan daftar mod lalu bandingkan dengan koleksi runtime [LuaPrototypes](https://lua-api.factorio.com/latest/classes/LuaPrototypes.html) untuk item, fluid, recipe, technology dan entity secara terpisah. Tentukan dulu apakah objek tersembunyi ikut dihitung.

## Sumber dan cara membaca

Data angka, ID, relasi serta parameter diolah dari [FactorioLab dasar](https://github.com/factoriolab/factoriolab/blob/main/public/data/2.0/data.json) dan [FactorioLab Space Age](https://github.com/factoriolab/factoriolab/blob/main/public/data/spa/data.json). Tautan mengarah ke cabang yang bisa berubah. Deskripsi Indonesia merupakan ringkasan interpretatif. Untuk melihat ikon dan wujud di dunia, gunakan [indeks visual barang](https://wiki.factorio.com/Items), [daftar material dan resep](https://wiki.factorio.com/Materials_and_recipes) serta [riwayat versi](https://wiki.factorio.com/Version_history). Wiki dapat menampilkan versi lain.

Angka game di katalog dipakai sebagai referensi analisis. Semua angka dalam GDD Teluk Pasang adalah usulan awal untuk diuji.
