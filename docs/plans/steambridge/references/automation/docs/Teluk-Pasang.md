# Teluk Pasang · dokumen desain prototipe

[Kembali](../README.md)

**Fantasi pemain** — menghidupkan lagi mercusuar di teluk yang terputus dari daratan. Saat air naik, rak memanen rumput laut. Saat surut, pengeruk mengumpulkan tanah liat. Pemain harus menyimpan cukup hasil dari kedua musim pendek agar bengkel di atas panggung terus membuat filter untuk permukiman.

Target awal PC, kamera atas, grid persegi dan satu peta 32 × 24 petak. Satu sesi uji 15–20 menit. Semua nilai berikut hipotesis untuk playtest.

## Apa yang pemain lakukan

- Menit 0–2. Klik pantai untuk membaca garis air. Pasang rak di zona biru bergelombang dan pengeruk di zona cokelat bertitik. Pratinjau menunjukkan berapa detik sampai alat aktif.
- Menit 2–5. Tarik talang dari alat ke peti. Putar arah dengan R, hapus ruas dengan klik kanan. Saat air berubah, lihat alat pertama berhenti sementara peti masih memasok bengkel.
- Menit 5–10. Pasang dua pengolah, meja ikat dan jalur ke dermaga. Klik meja untuk menyorot asal bahan yang kurang. Kirim enam filter pertama untuk membuka grafik proyeksi stok.
- Menit 10–20. Capai 12 filter per siklus selama tiga siklus penuh berturut-turut. Lampu mercusuar menyala satu tingkat setiap siklus sukses. Bila gagal, progres beruntun kembali nol dan grafik menyimpan penyebabnya. Pemain bisa lanjut setelah menang.

Konstruksi prototipe menggunakan palet bangunan gratis dengan batas satu per mesin produksi, dua peti dan 80 ruas talang. Bongkar mengembalikan kuota. Semua alat tersedia sejak awal. Pemain bisa memindah bangunan kosong, tetapi tidak bisa membawa bahan. Pembatasan ini membuat pengujian fokus pada aliran otomatis. Belum ada musuh, ekonomi uang, jaringan listrik atau multiplayer.

## Kamus visual dan ekonomi

|ID barang|Siluet ikon orisinal|Sumber|Tujuan|
|---|---|---|---|
|kelp|Dua pita hijau melengkung bertakik|Rak saat pasang|Anyaman|
|clay|Tiga gumpal merah bata dengan retak putih|Pengeruk saat surut|Cincin|
|mesh|Jala persegi dengan simpul sudut|Penenun|Inti filter|
|ring|Cincin terakota berlubang besar|Cetakan|Bingkai filter|
|filter|Cakram krem dengan jala diagonal dan segel|Meja ikat|Kontrak dermaga|

Gambar ikon pada kanvas 32 × 32 dengan area aman dua piksel. Uji pada 16 × 16 dan dalam skala abu-abu. Cincin berlubang, filter berisi garis silang. Barang di talang memakai siluet yang sama dengan ikon. Mesin memakai kayu pucat, keramik dan kain layar. Pertahankan sisi keluaran dengan takik segitiga pada setiap rotasi.

|Bangunan|Ukuran|Bentuk dan gerak|Aturan|
|---|---|---|---|
|Rak panen|2×2|Rangka bambu, jaring naik turun|2 kelp setiap 5 detik pasang|
|Pengeruk|2×2|Roda sendok kecil|2 clay setiap 5 detik surut|
|Talang|1×1|Saluran beralur dan panah|Satu barang per petak, satu petak per detik|
|Peti apung|1×1|Pelampung dengan pengukur vertikal|24 unit satu jenis, keluar satu per detik|
|Penenun|2×2|Dua sisir bergerak berlawanan|2 kelp → 1 mesh dalam 8 detik|
|Cetakan|2×2|Tuas menekan tanah ke cetakan bundar|2 clay → 1 ring dalam 8 detik|
|Meja ikat|3×2|Dua kait mengatup pada cakram|1 mesh + 1 ring → 1 filter dalam 8 detik|
|Dermaga|3×3|Tiang lampu dan peti kiriman|Terima satu filter per detik, langsung catat sebagai kiriman|

```text
  perairan        penyangga     pengolahan        perakitan
  rak panen ───→ peti A ────→ penenun ──────────┐
                                                ├→ meja ikat ──→ dermaga
  pengeruk ────→ peti B ────→ cetakan ──────────┘
```

Dua jalur masuk ke port berbeda pada meja. Semua mesin lain menerima dari belakang dan mengeluarkan dari depan. Port mendorong dan menarik otomatis. Setiap slot bahan masuk menampung dua siklus resep, keluaran menampung dua siklus. Talang hanya menghubungkan satu sumber dengan satu tujuan. Tolak percabangan dan persilangan pada versi pertama.

## Hitungan keseimbangan

Pasang 60 detik diikuti surut 60 detik. Setiap pemanen bekerja 12 kali per 120 detik sehingga tersedia 24 kelp dan 24 clay. Masing-masing menjadi 12 komponen. Meja sanggup 15 filter dalam 120 detik sehingga utilisasi jangka panjang maksimal 80%. Pasokan membatasi keluaran menjadi enam filter per menit. Menambah meja kedua tidak menaikkan angka itu.

Pada konsumsi rata-rata 0,2 bahan per detik, jeda 60 detik menghabiskan 12 bahan mentah per jenis. Peti 24 memberi ruang untuk satu panen penuh. Pada laju maksimum pengolah, konsumsi selama jeda bisa mencapai 15 unit. Perhitungkan juga barang dalam perjalanan dan stok komponen. Karena pasokan bergantian, meja boleh berhenti sebentar meski kuota terpenuhi.

Siklus pertama untuk mengisi jalur. Penghitungan kontrak dimulai pada detik 120. Untuk menguji keseimbangan, gunakan dua petak talang di setiap sambungan pada diagram. Dengan jalur pendek, panen pertama tanah liat selesai detik 65. Setelah transfer, cetak dan ikat, filter pertama seharusnya tiba sebelum detik 100. Ukur lagi setelah implementasi. Jika rute panjang menggeser pengiriman, beri pemain tombol mulai kontrak setelah persiapan.

## Data dan simulasi

Pisahkan definisi tetap dari status dunia. Simpan ID stabil agar penggantian nama tampilan tidak merusak save. Satu contoh definisi resep dalam JSON berikut dapat dipakai lintas engine.

```json
{
  "id": "bind_filter",
  "machine": "binding_table",
  "duration_ticks": 80,
  "inputs": {"mesh": 1, "ring": 1},
  "outputs": {"filter": 1},
  "allowed_phases": ["high", "low"]
}
```

Gunakan 10 tick simulasi per detik dan interpolasi posisi saat render. Satu fase berlangsung 600 tick. Proses tick terakhir fase lama sampai tuntas sebelum berganti agar hasil panen ke-12 terhitung.

1. Terapkan perintah pemain sesuai urutan rekaman. Validasi area, kuota, port dan rotasi. Tolak pembongkaran jika ada barang atau proses aktif. Sediakan mode kuras yang menghentikan penerimaan baru dan menyelesaikan antrean.
2. Ambil snapshot inventaris. Setiap 10 tick, tentukan transfer dari ujung hilir ke hulu. Barang yang akan keluar boleh membuka tempat bagi tetangga di belakang. Satu barang hanya boleh menempuh satu sambungan. Terapkan seluruh perpindahan sekaligus. Tolak loop tertutup saat pemasangan.
3. Bila mesin diam, periksa fase, input lengkap dan ruang keluaran. Ambil seluruh input secara atomik dan pesan ruang hasil. Bila fase salah, bekukan progres yang belum selesai. Tambah satu tick kerja bagi mesin aktif. Saat durasi tercapai, tulis hasil sekali dan kosongkan reservasi.
4. Catat kiriman yang diterima dermaga. Setiap 1.200 tick, evaluasi kontrak setelah periode persiapan. Simpan ringkasan stok, produksi, kiriman dan alasan berhenti per mesin.
5. Simpan nomor tick, ID entitas, posisi, orientasi, isi port, barang di talang, progres, reservasi, mode kuras, kuota dan status kontrak. Rekonstruksi koneksi dari posisi saat memuat.

**Kasus buntu saat menyunting.** Jika jalur putus dan tidak bisa dikuras, izinkan memindahkan ruas beserta isinya ke petak kosong yang valid. Sediakan pembatalan perintah terakhir saat simulasi dijeda. Untuk bahan sisa yang kurang dari satu resep, izinkan pengembalian ke peti sejenis dengan ruang cukup saat pembongkaran. Catat transaksi agar barang tidak tergandakan.

## Informasi di layar

Bagian atas menunjukkan fase, detik tersisa, kiriman siklus ini dan tiga lampu kontrak. Saat memilih mesin tampilkan bahan aktual dibanding kebutuhan, sisa waktu, hasil per menit terakhir dan satu alasan berhenti. Klik alasan untuk menyorot titik terkait.

|Status|Petunjuk dalam game|
|---|---|
|Fase tidak sesuai|“Air naik lagi dalam 18 dtk. Rak mulai bekerja saat itu.”|
|Bahan kurang|“Meja menunggu 1 cincin. Lihat jalur cetakan.”|
|Keluaran penuh|“Peti berisi 24/24. Periksa talang menuju penenun.”|
|Port terputus|“Putar talang agar panah menghadap port masuk.”|
|Kuota gagal|“10 dari 12 filter terkirim. Meja menunggu jala selama 42 dtk.”|

Tampilkan nilai aktual dari simulasi untuk semua angka. Gunakan ikon gelombang, kotak penuh dan konektor terputus agar status tetap terbaca tanpa warna.

## Susunan proyek yang disarankan

```text
data/         items.json, buildings.json, recipes.json, contracts.json
sim/          clock, grid, transfer, crafting, tide, contracts, save
view/         world, placement, inspector, statistics
art/          icons, tiles, buildings, effects
tests/        recipes, conservation, transitions, replay
docs/         keputusan desain dan hasil playtest
```

## Urutan implementasi dan kriteria lolos

- [ ] **Simulasi tanpa grafis.** Jalankan tiap pemanen selama 1.200 tick dengan keluaran selalu dikosongkan. Hasil harus 24 unit masing-masing. Tidak ada hasil tambahan tepat saat pergantian fase.
- [ ] **Transfer.** Isi tiga ruas berurutan, kosongkan tujuan lalu jalankan satu langkah. Semua barang maju satu petak. Tutup tujuan dan pastikan tidak ada barang lenyap.
- [ ] **Resep.** Beri meja satu jala tanpa cincin selama 80 tick. Jala tetap ada. Tambahkan cincin, lalu pastikan tepat satu filter tercipta setelah 80 tick aktif.
- [ ] **Konservasi.** Untuk setiap bahan mentah, jumlah dipanen sama dengan stok mentah ditambah dua kali ekuivalen komponen dan filter, termasuk barang di mesin, dalam proses, di jalur dan terkirim. Hitung tiap barang sekali.
- [ ] **Peta dan UI.** Pemain baru bisa mengetahui penyebab mesin diam tanpa membuka dokumentasi. Uji dengan sengaja membalik satu talang.
- [ ] **Kontrak.** Jalankan layout contoh selama sepuluh siklus setelah pemanasan. Catat kiriman per siklus dan pastikan sedikitnya tiga siklus berturut-turut mencapai 12. Jika gagal, periksa waktu transfer dan distribusi stok sebelum mengubah angka.
- [ ] **Save/load.** Simpan saat meja bekerja di tick 599. Muat ulang dan bandingkan seluruh keadaan pada tick 2.400 dengan simulasi tanpa interupsi.
- [ ] **Playtest.** Catat waktu sampai filter pertama, jumlah perubahan tata letak dan apakah pemain bisa menjelaskan mengapa meja kedua tidak membantu.

Sesudah alur ini menarik, coba satu fitur per iterasi. Mulai dengan pembagi berprioritas untuk dua dermaga, lalu tambahkan perubahan panjang pasang yang diumumkan satu siklus sebelumnya. Ukur apakah pemain mengubah keputusan penyimpanan. Tunda perluasan katalog sampai muncul kebutuhan baru yang dapat dikenali pemain.
