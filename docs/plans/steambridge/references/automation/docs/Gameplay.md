# Cara membaca pabrik Factorio

[Kembali](../README.md) · [Katalog dasar](Base.md) · [Ekspansi](Space-Age.md)

## Satu putaran permainan

Pada awal permainan pemain sendiri menjadi pengangkut. Ia memindahkan batu bara ke bor dan tungku, mengumpulkan pelat, lalu merakit peralatan. Ketika dua mesin bekerja bersamaan, perjalanan bolak-balik mulai menyita waktu. Sabuk menggantikan perjalanan itu. Lengan memindahkan barang dari sabuk ke mesin. Listrik mengurangi kebutuhan mengantar bahan bakar ke setiap titik. Kini tugas pemain bergeser ke penentuan jalur dan kapasitas.

Riset membuat konsumsi terus berlangsung selama ada proyek aktif. Teknologi berikutnya meminta lebih banyak jenis paket sekaligus. Pemain bisa mempercepat satu lini, menggandakan satu blok, mencari tambang baru, atau memindahkan produksi ke dekat bahan baku. Pabrik juga membuat alat untuk memperluas dirinya sendiri. Bengkel yang menyimpan 200 sabuk dan 30 lengan membuat ekspansi berikutnya jauh lebih cepat. Angka stok ini contoh kebijakan pemain.

## Studi kasus 30 paket riset merah per menit

Kondisi ideal tanpa modul, bonus atau kekurangan daya. Setiap paket membutuhkan satu roda gigi dan satu pelat tembaga. Satu roda gigi membutuhkan dua pelat besi. Target 30 per menit berarti 0,5 per detik.

```text
bijih besi → tungku → pelat besi → perakit roda gigi ─┐
                                                     ├→ perakit paket → sabuk → lab
bijih tembaga → tungku → pelat tembaga ───────────────┘
batu bara → tungku dan ketel → uap dari ketel → mesin uap → jaringan listrik
```

Rumus laju ideal satu mesin adalah hasil per siklus × kecepatan mesin ÷ detik dasar. Jumlah mesin adalah kebutuhan per detik dibagi laju itu, dibulatkan ke atas. Untuk produksi bercabang, jumlahkan kebutuhan semua konsumen sebelum membulatkan.

|Tahap|Target per menit|Hitungan|Terpasang|
|---|---:|---|---:|
|Bor listrik besi|60|60 ÷ 30|2|
|Bor listrik tembaga|30|30 ÷ 30|1|
|Tungku batu besi|60|60 × 3,2 ÷ 60|4|
|Tungku batu tembaga|30|30 × 3,2 ÷ 60|2|
|Perakit tingkat 1 roda gigi|30|30 × 0,5 ÷ (60 × 0,5)|1|
|Perakit tingkat 1 paket|30|30 × 5 ÷ (60 × 0,5)|5|
|Lab kecepatan 1 untuk riset 10 detik per unit, satu merah per unit|30|30 × 10 ÷ 60|5|

Satu perakit roda gigi mampu membuat 60 per menit. Separuh waktu menganggur itu normal. Lima perakit paket masing-masing membuat enam per menit. Bila riset berikutnya memerlukan 30 detik per unit, lima lab hanya memakai sepuluh paket per menit. Stok yang menumpuk di depan lab berarti konsumsi turun. Tambahkan lab sampai 15 jika ingin mempertahankan 30 per menit. Perhitungan belum memasukkan infrastruktur bahan bakar, waktu perjalanan dan biaya membangun lini.

**Percobaan diagnosis.** Lepas satu bor besi. Setelah buffer habis, pasokan turun menjadi 30 pelat per menit dan hasil maksimal tinggal 15 paket. Perakit paket akan bergantian menunggu roda gigi, sedangkan tembaga menumpuk. Ikuti sabuk kosong ke hulu sampai menemukan mesin yang bekerja terus tetapi keluarannya langsung habis.

## Bagaimana tiap sistem bekerja

|Sistem|Keputusan pemain|Tanda yang perlu terlihat|
|---|---|---|
|Sabuk|Pilih arah, sisi muat, jalur bawah tanah, pembagi, prioritas dan filter|Barang bergerak di dua lajur independen. Satu sisi bisa penuh sementara sisi lain kosong|
|Lengan pemindah|Atur titik ambil, jangkauan, filter dan jumlah sekali angkut|Lengan menunggu bahan, memegang barang atau menunggu tempat kosong|
|Perakit|Pilih resep, beri semua input, kosongkan keluaran|Tampilkan bahan yang kurang, progres, daya dan status keluaran penuh|
|Peti|Batasi slot agar bahan tidak tersedot ke stok tak terpakai|Jumlah aktual dan batas stok dapat dibandingkan|
|Pipa|Pisahkan fluida, sambungkan port yang cocok, manfaatkan tangki dan pompa|Jenis, suhu, keterisian dan batas luas jaringan|
|Listrik|Seimbangkan produksi, prioritas, konsumsi dan cadangan malam|Grafik kepuasan daya, produksi dan muatan akumulator|
|Panas|Dekatkan sumber panas ke penukar atau mesin dingin|Suhu dan kondisi membeku|
|Kereta|Pilih panjang, lokasi stasiun, batas kereta dan kondisi berangkat|Blok terisi, jalur dipesan, stasiun penuh dan pesan tidak ada jalur|
|Robot|Atur peti penyedia, permintaan, penyimpanan dan pengisian daya|Antrean isi daya dan barang yang belum terpenuhi|
|Sirkuit|Baca isi peti atau tangki, bandingkan angka, kendalikan pompa atau lengan|Nilai sinyal aktual dan alasan kondisi benar atau salah|
|Konstruksi|Salin blok lewat blueprint, pesan pembangunan lewat bayangan bangunan|Kekurangan bahan dan jangkauan robot konstruksi|
|Pertahanan|Pilih lokasi tembok, radar, turret, pasokan amunisi dan perbaikan|Awan polusi, serangan dan celah pasokan|

Sabuk biasa, cepat, ekspres dan turbo membawa 15, 30, 45 dan 60 barang per detik untuk dua lajur penuh satu lapis. Turbo dan tumpukan di sabuk tersedia dengan ekspansi. Pada empat lapis, batas ideal turbo menjadi 240. Lengan tetap harus mampu memuat dan mengosongkannya. Dua sisi sabuk kuning masing-masing hanya membawa 7,5 per detik.

## Tiga masalah yang membuat otomasi menarik

### 1. Satu keluaran menghentikan seluruh kilang

Pengolahan minyak lanjut mengubah 100 minyak mentah dan 50 air menjadi 25 minyak berat, 45 minyak ringan dan 55 gas minyak per siklus dasar. Jika tangki berat penuh, lini plastik bisa kekurangan gas walaupun sumur masih produktif. Cadangkan minyak berat untuk pelumas. Aktifkan pompa menuju cracking saat stok berat melewati 15.000. Ubah kelebihan minyak ringan menjadi gas bila stok ringan juga tinggi. Angka ambang ini pilihan desain. Untuk menghindari pompa berkedip, simpan status menyala sampai stok turun di bawah 10.000 menggunakan rangkaian memori.

### 2. Kereta berhenti di tengah persimpangan

Sinyal biasa memberi izin berdasarkan blok berikutnya. Sinyal rantai ikut memperhitungkan sinyal lanjutan pada rute yang dipilih. Pasang sinyal rantai sebelum area konflik dan sinyal biasa saat keluar menuju blok yang muat satu rangkaian penuh. Uji dua kereta berlawanan arah dengan salah satu tujuan penuh. Bila ekor kereta masih menutup simpang, perpanjang blok tunggu atau pindahkan sinyal.

### 3. Listrik turun lalu tambang bahan bakar ikut lambat

Satu ketel standar pada beban penuh memasok dua mesin uap standar dengan total 1,8 MW. Ketika pabrik tumbuh, bor listrik batu bara dapat melambat karena kekurangan daya sehingga produksi listrik turun lagi. Simpan bahan bakar darurat, prioritaskan suplai ketel dan sediakan cara menyalakan kembali sistem. Panel surya butuh cadangan saat malam. Fisi menambah pengelolaan panas dan sel bekas.

## Dari satu lini ke seluruh peta

1. **Awal** — otomatisasi besi, tembaga, listrik dan paket merah. Pastikan pemain melihat hubungan bahan bakar dengan laju.
2. **Hijau** — konsumsi sabuk dan lengan sebagai bahan riset. Buat cabang untuk stok konstruksi. Gunakan jalur utama paralel untuk pelat dan sirkuit yang sering dipakai.
3. **Kimia dan militer** — cari minyak, buat plastik, sulfur, mesin dan sirkuit lanjut. Paket militer mendukung pertahanan. Sarang yang menyerap polusi dapat mengirim serangan. Waktu, produksi polusi dan penghancuran sarang memengaruhi evolusi musuh.
4. **Produksi dan utilitas** — rel, tungku listrik, modul, rangka robot, struktur ringan dan chip meningkatkan permintaan bahan. Tambang menipis sehingga jaringan kereta dan pembangunan jarak jauh makin bernilai.
5. **Roket** — di game dasar peluncuran roket menjadi sasaran kemenangan. Satelit memasok riset angkasa. Pemain dapat melanjutkan permainan dan mengukur paket per menit saat riset aktif.

Modul kecepatan menambah siklus dan permintaan daya. Produktivitas memberi hasil tambahan pada resep yang mengizinkan, dengan penalti. Efisiensi menekan konsumsi. Beacon menyebarkan efek yang diizinkan ke mesin sekitar. Ketika output naik, cek ulang kapasitas input, lengan dan daya. Contoh lain adalah kabel tembaga. Satu pelat menghasilkan dua kabel, sehingga merakit kabel di samping perakit sirkuit menghemat ruang angkut. Tiga perakit kabel dapat melayani dua perakit sirkuit hijau pada kecepatan sama tanpa bonus.

## Space Age mengubah masalah per lokasi

|Lokasi|Kendala|Pola solusi|
|---|---|---|
|Nauvis|Cadangan menyusut dan polusi mencapai sarang|Perluas tambang dan pertahankan koridor suplai|
|Orbit dan perjalanan|Luas platform, asteroid dan kapasitas kirim|Tangkap pecahan, hancurkan, buat amunisi dan kedua fluida pendorong, buang kelebihan|
|Vulcanus|Lava, kebutuhan kalsit dan wilayah demolisher|Cor logam dekat konsumen dan buka akses tungsten|
|Fulgora|Rongsokan menghasilkan banyak produk sekaligus, pulau terpisah|Sortir, daur ulang surplus, simpan energi petir dan gunakan rel layang|
|Gleba|Umur simpan, nutrisi, telur menetas dan spora|Panen sesuai permintaan, prioritaskan bahan yang segera rusak, olah limbah dan sediakan jalur pemulihan|
|Aquilo|Mesin membeku, lahan terbatas dan ketergantungan impor|Rancang jaringan panas bersama tata letak, kirim komponen sebelum ekspansi|
|Tepi tata surya dan lebih jauh|Asteroid berat dan waktu perjalanan panjang|Uji pertahanan dan produksi mandiri. Capai tepi untuk menang, lanjutkan ke promethium untuk riset akhir|

Ekspansi memindahkan peran roket ke logistik rutin. Dari Nauvis pemain dapat memilih urutan Vulcanus, Fulgora dan Gleba sebelum Aquilo. Kualitas memberi lima tingkat dari normal, uncommon, rare, epic sampai legendary. Mutu memengaruhi atribut tertentu sesuai barang. Sortir berdasarkan mutu agar komponen langka tidak bercampur dengan aliran biasa. Daur ulang dapat memberi kesempatan baru dengan biaya kehilangan material.

## Bacaan mekanik

[Sabuk](https://wiki.factorio.com/Belt_transport_system) · [Lengan](https://wiki.factorio.com/Inserters) · [Fluida](https://wiki.factorio.com/Fluid_system) · [Listrik](https://wiki.factorio.com/Electric_system) · [Minyak](https://wiki.factorio.com/Oil_processing) · [Kereta](https://wiki.factorio.com/Railway) · [Robot](https://wiki.factorio.com/Logistic_network) · [Sirkuit](https://wiki.factorio.com/Circuit_network) · [Polusi](https://wiki.factorio.com/Pollution) · [Ekspansi](https://wiki.factorio.com/Space_Age) · [Kualitas](https://wiki.factorio.com/Quality) · [Pembusukan](https://wiki.factorio.com/Spoilage)
