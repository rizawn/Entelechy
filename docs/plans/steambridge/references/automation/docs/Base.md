# Base · Factorio 2.0.77

[Kembali ke panduan](../README.md) · [Proses](#proses) · [Riset](#riset)

Nama Inggris mengikuti FactorioLab agar mudah dicari. Bentuk berupa deskripsi ringkas atau penanda konsep, bukan spesifikasi sprite. Stack adalah batas per slot menurut data. Ukuran dalam petak, kecepatan sabuk dalam barang/detik sebelum penumpukan. Kolom terakhir memberi maksimal tiga contoh proses pemakai selain riset dan daur ulang. Tanda — berarti tidak ada nilai yang ditampilkan.

## logistics · 59 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Wooden chest `wooden-chest`|Peti kayu · stok awal|50|—|—|
|Iron chest `iron-chest`|Peti besi · kapasitas menengah|50|—|—|
|Steel chest `steel-chest`|Peti baja · stok besar|50|—|active-provider-chest, passive-provider-chest, storage-chest|
|Storage tank `storage-tank`|Tangki silinder · buffer fluida|50|—|fluid-wagon|
|Transport belt `transport-belt`|Sabuk berpanah · angkut dua lajur|100|15 brg/dtk|fast-transport-belt, underground-belt, splitter|
|Fast transport belt `fast-transport-belt`|Sabuk berpanah · angkut dua lajur|100|30 brg/dtk|express-transport-belt|
|Express transport belt `express-transport-belt`|Sabuk berpanah · angkut dua lajur|100|45 brg/dtk|—|
|Underground belt `underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|fast-underground-belt|
|Fast underground belt `fast-underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|express-underground-belt|
|Express underground belt `express-underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|—|
|Splitter `splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|fast-splitter|
|Fast splitter `fast-splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|express-splitter|
|Express splitter `express-splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|—|
|Burner inserter `burner-inserter`|Lengan bertungku · pindah barang dengan bahan bakar|50|—|—|
|Inserter `inserter`|Lengan kuning · transfer listrik standar|50|—|long-handed-inserter, fast-inserter, logistic-science-pack|
|Long-handed inserter `long-handed-inserter`|Lengan merah panjang · jangkau dua petak|50|—|—|
|Fast inserter `fast-inserter`|Lengan biru · transfer cepat|50|—|bulk-inserter|
|Bulk inserter `bulk-inserter`|Lengan hijau · ambil banyak sekaligus|50|—|—|
|Small electric pole `small-electric-pole`|Tiang kayu · distribusi lokal|50|—|—|
|Medium electric pole `medium-electric-pole`|Tiang logam · cakupan lokal lebih luas|50|—|—|
|Big electric pole `big-electric-pole`|Menara rangka · transmisi jauh|50|—|—|
|Substation `substation`|Gardu persegi · suplai area padat|50|—|—|
|Pipe `pipe`|Tabung · hubungkan jaringan fluida|100|—|pipe-to-ground, pump, fluid-wagon|
|Pipe to ground `pipe-to-ground`|Siku pipa · lintasan bawah tanah|50|—|—|
|Pump `pump`|Pompa segaris · paksa aliran satu arah, isi gerbong|50|1200 brg/dtk|—|
|Rail `rail`|Dua batang sejajar · jalur kereta|100|—|production-science-pack|
|Train stop `train-stop`|Papan stasiun · tujuan jadwal|10|—|—|
|Rail signal `rail-signal`|Lampu blok · kontrol akses ke blok berikut|50|—|—|
|Rail chain signal `rail-chain-signal`|Lampu rantai · cek jalan keluar persimpangan|50|—|—|
|Locomotive `locomotive`|Kepala kereta · tarik rangkaian|5|—|—|
|Cargo wagon `cargo-wagon`|Gerbong kotak · angkut barang|5|—|—|
|Fluid wagon `fluid-wagon`|Gerbong tangki · angkut fluida|5|—|—|
|Artillery wagon `artillery-wagon`|Meriam rel · bombardir jarak jauh|5|—|—|
|Car `car`|Mobil roda empat · eksplorasi|1|—|—|
|Tank `tank`|Kendaraan berantai · tempur lapis baja|1|—|—|
|Spidertron `spidertron`|Walker berkaki delapan · lintasi rintangan|1|—|—|
|Logistic robot `logistic-robot`|Drone kargo · penuhi permintaan barang|50|—|—|
|Construction robot `construction-robot`|Drone perkakas · bangun, bongkar dan perbaiki|50|—|—|
|Active provider chest `active-provider-chest`|Peti ungu · dorong isi keluar lewat robot|50|—|—|
|Passive provider chest `passive-provider-chest`|Peti merah · sediakan isi saat diminta|50|—|—|
|Storage chest `storage-chest`|Peti kuning · tampung pengembalian|50|—|—|
|Buffer chest `buffer-chest`|Peti hijau · minta stok lalu layani permintaan yang diizinkan|50|—|—|
|Requester chest `requester-chest`|Peti biru · tarik barang ke konsumen|50|—|—|
|Roboport `roboport`|Hanggar persegi · isi daya dan perluas jaringan robot|10|—|—|
|Lamp `small-lamp`|Lampu bulat · penerangan dan indikator|50|—|—|
|Arithmetic combinator `arithmetic-combinator`|Kotak operator · hitung sinyal|50|—|—|
|Decider combinator `decider-combinator`|Kotak pembanding · keluarkan sinyal bersyarat|50|—|selector-combinator|
|Selector combinator `selector-combinator`|Kotak seleksi · pilih atau hitung sinyal|50|—|—|
|Constant combinator `constant-combinator`|Kotak dial · kirim nilai tetap|50|—|—|
|Power switch `power-switch`|Sakelar · putus atau sambung jaringan listrik|10|—|—|
|Programmable speaker `programmable-speaker`|Pengeras suara · alarm terprogram|10|—|—|
|Display panel `display-panel`|Papan layar · tampilkan ikon dan pesan|10|—|—|
|Stone brick `stone-brick`|Bata merah · pengerasan jalan dan bahan konstruksi|100|—|concrete, steel-furnace, electric-furnace|
|Concrete `concrete`|Ubin abu · percepat jalan kaki|100|—|hazard-concrete, refined-concrete, nuclear-reactor|
|Hazard concrete `hazard-concrete`|Ubin belang · tandai area bahaya|100|—|—|
|Refined concrete `refined-concrete`|Ubin halus · jalan cepat|100|—|refined-hazard-concrete|
|Refined hazard concrete `refined-hazard-concrete`|Ubin halus belang · marka jalan cepat|100|—|—|
|Landfill `landfill`|Urukan batu · tutup air dangkal atau danau|100|—|—|
|Cliff explosives `cliff-explosives`|Paket peledak · bongkar tebing|20|—|—|

## production · 36 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Repair pack `repair-pack`|Perkakas · pulihkan ketahanan bangunan|100|—|—|
|Boiler `boiler`|Ketel bertungku · air menjadi uap|50|3×2|—|
|Steam engine `steam-engine`|Silinder berpiston · uap menjadi listrik|10|—|—|
|Solar panel `solar-panel`|Panel kotak biru · listrik siang|50|—|satellite, solar-panel-equipment|
|Accumulator `accumulator`|Bank sel · simpan energi|50|—|satellite|
|Nuclear reactor `nuclear-reactor`|Blok reaktor · hasilkan panas fisi|10|5×5|—|
|Heat pipe `heat-pipe`|Batang termal · hantarkan panas|50|—|—|
|Heat exchanger `heat-exchanger`|Unit pipa · panas menjadi uap|50|3×2|—|
|Steam turbine `steam-turbine`|Rotor panjang · listrik dari uap suhu tinggi|10|—|—|
|Burner mining drill `burner-mining-drill`|Bor kecil · tambang dengan bahan bakar|50|2×2|—|
|Electric mining drill `electric-mining-drill`|Bor berlengan · tambang otomatis|50|3×3, 3 slot modul|—|
|Offshore pump `offshore-pump`|Intake tepi pantai · sedot fluida permukaan|20|1×2|—|
|Pumpjack `pumpjack`|Pompa angguk · ekstraksi sumur|20|3×3, 2 slot modul|—|
|Stone furnace `stone-furnace`|Tungku batu · peleburan awal|50|2×2|boiler, burner-mining-drill|
|Steel furnace `steel-furnace`|Tungku logam · peleburan cepat berbahan bakar|50|2×2|—|
|Electric furnace `electric-furnace`|Tungku berkumparan · lebur dengan listrik dan modul|50|3×3, 2 slot modul|production-science-pack|
|Assembling machine 1 `assembling-machine-1`|Mesin rakit abu · komponen sederhana|50|3×3|assembling-machine-2|
|Assembling machine 2 `assembling-machine-2`|Mesin rakit biru · menerima fluida dan modul|50|3×3, 2 slot modul|assembling-machine-3|
|Assembling machine 3 `assembling-machine-3`|Mesin rakit kuning · perakitan cepat|50|3×3, 4 slot modul|—|
|Oil refinery `oil-refinery`|Kompleks kolom · fraksinasi minyak|10|5×5, 3 slot modul|—|
|Chemical plant `chemical-plant`|Tangki reaksi · kimia dan cracking|10|3×3, 3 slot modul|—|
|Centrifuge `centrifuge`|Rotor hijau · olah isotop|50|3×3, 2 slot modul|—|
|Lab `lab`|Kubah · konsumsi paket riset|10|3×3, 2 slot modul|—|
|Beacon `beacon`|Pemancar · sebarkan efek modul yang kompatibel|20|—|—|
|Speed module `speed-module`|Chip biru · percepat proses dengan biaya daya|50|—|assembling-machine-3, speed-module-2, destroyer-capsule|
|Speed module 2 `speed-module-2`|Chip biru · percepat proses dengan biaya daya|50|—|speed-module-3, power-armor-mk2|
|Speed module 3 `speed-module-3`|Chip biru · percepat proses dengan biaya daya|50|—|—|
|Efficiency module `efficiency-module`|Chip hijau · kurangi konsumsi energi|50|—|efficiency-module-2|
|Efficiency module 2 `efficiency-module-2`|Chip hijau · kurangi konsumsi energi|50|—|efficiency-module-3, power-armor-mk2|
|Efficiency module 3 `efficiency-module-3`|Chip hijau · kurangi konsumsi energi|50|—|spidertron|
|Productivity module `productivity-module`|Chip merah · tambah hasil pada resep yang mendukung|50|—|productivity-module-2, production-science-pack|
|Productivity module 2 `productivity-module-2`|Chip merah · tambah hasil pada resep yang mendukung|50|—|productivity-module-3|
|Productivity module 3 `productivity-module-3`|Chip merah · tambah hasil pada resep yang mendukung|50|—|—|
|Rocket silo `rocket-silo`|Silo berpintu · rakit dan luncurkan roket|1|9×9, 4 slot modul|—|
|Cargo landing pad `cargo-landing-pad`|Landasan · terima kiriman dari orbit|1|—|—|
|Satellite `satellite`|Satelit berpanel · kirim untuk riset angkasa|1|—|space-science-pack|

## intermediate-products · 47 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Wood `wood`|Gelondong · tiang dan bahan bakar|100|—|wooden-chest, small-electric-pole, shotgun|
|Coal `coal`|Bongkah hitam · panas dan plastik|50|—|coal-liquefaction, coal-liquefaction-steam-500, plastic-bar|
|Stone `stone`|Batu kelabu · bata dan rel|50|—|rail, stone-brick, landfill|
|Iron ore `iron-ore`|Bongkah biru kelabu · sumber besi|50|—|concrete, iron-plate|
|Copper ore `copper-ore`|Bongkah jingga · sumber tembaga|50|—|copper-plate|
|Uranium ore `uranium-ore`|Mineral hijau · sumber isotop|50|—|uranium-processing|
|Raw fish `raw-fish`|Ikan · pemulihan kesehatan|100|—|spidertron|
|Iron plate `iron-plate`|Pelat perak · komponen mekanis|100|—|iron-chest, storage-tank, transport-belt|
|Copper plate `copper-plate`|Pelat jingga · kabel dan elektronik|100|—|solar-panel, nuclear-reactor, heat-pipe|
|Steel plate `steel-plate`|Balok baja · struktur berat|100|—|steel-chest, storage-tank, medium-electric-pole|
|Solid fuel `solid-fuel`|Kubus gelap · bahan bakar padat|50|—|rocket-fuel|
|Plastic bar `plastic-bar`|Batang putih · sirkuit dan struktur ringan|100|—|advanced-circuit, low-density-structure, cannon-shell|
|Sulfur `sulfur`|Kristal kuning · asam dan peledak|50|—|sulfuric-acid, explosives, chemical-science-pack|
|Battery `battery`|Sel silinder · penyimpanan energi dan robot|200|—|accumulator, flying-robot-frame, battery-equipment|
|Explosives `explosives`|Bundel batang · bahan amunisi|50|—|cliff-explosives, cannon-shell, explosive-cannon-shell|
|Water barrel `water-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-water-barrel|
|Crude oil barrel `crude-oil-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-crude-oil-barrel|
|Petroleum gas barrel `petroleum-gas-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-petroleum-gas-barrel|
|Light oil barrel `light-oil-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-light-oil-barrel|
|Heavy oil barrel `heavy-oil-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-heavy-oil-barrel|
|Lubricant barrel `lubricant-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-lubricant-barrel|
|Sulfuric acid barrel `sulfuric-acid-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-sulfuric-acid-barrel|
|Iron gear wheel `iron-gear-wheel`|Roda bergigi · transmisi dan mesin|100|—|transport-belt, fast-transport-belt, express-transport-belt|
|Iron stick `iron-stick`|Batang lurus · rel dan tiang|100|—|medium-electric-pole, big-electric-pole, rail|
|Copper cable `copper-cable`|Gulungan tembaga · jalur konduktif sirkuit|200|—|small-electric-pole, medium-electric-pole, big-electric-pole|
|Barrel `barrel`|Drum kosong · kemasan berulang|10|—|cliff-explosives, water-barrel, crude-oil-barrel|
|Electronic circuit `electronic-circuit`|Papan hijau · kontrol dasar|200|—|splitter, fast-splitter, inserter|
|Advanced circuit `advanced-circuit`|Papan merah · elektronik lanjutan|200|—|express-splitter, bulk-inserter, substation|
|Processing unit `processing-unit`|Papan biru · komputasi tingkat tinggi|100|—|spidertron, speed-module-2, speed-module-3|
|Engine unit `engine-unit`|Blok piston · penggerak kendaraan|50|—|pump, locomotive, artillery-wagon|
|Electric engine unit `electric-engine-unit`|Motor listrik · penggerak robot|50|—|rocket-silo, flying-robot-frame, power-armor|
|Flying robot frame `flying-robot-frame`|Rangka terbang · badan drone|50|—|logistic-robot, construction-robot, utility-science-pack|
|Low density structure `low-density-structure`|Rangka berongga · konstruksi ringan|50|—|spidertron, satellite, rocket-part|
|Rocket fuel `rocket-fuel`|Bundel propelan · peluncuran roket|20|—|satellite, rocket-part, nuclear-fuel|
|Rocket part `rocket-part`|Segmen roket · progres internal silo|5|—|space-science-pack|
|Uranium-235 `uranium-235`|Butiran hijau terang · isotop fisil|100|—|uranium-fuel-cell, kovarex-enrichment-process, nuclear-fuel|
|Uranium-238 `uranium-238`|Butiran hijau gelap · bahan sel dan amunisi|100|—|uranium-fuel-cell, kovarex-enrichment-process, uranium-rounds-magazine|
|Uranium fuel cell `uranium-fuel-cell`|Batang bahan bakar · suplai reaktor|50|—|depleted-uranium-fuel-cell, fission-reactor-equipment|
|Depleted uranium fuel cell `depleted-uranium-fuel-cell`|Batang bekas · proses ulang uranium|50|—|nuclear-fuel-reprocessing|
|Nuclear fuel `nuclear-fuel`|Kapsul energi · bahan bakar kendaraan|1|—|—|
|Automation science pack `automation-science-pack`|Botol merah · riset otomasi|200|—|—|
|Logistic science pack `logistic-science-pack`|Botol hijau · riset logistik|200|—|—|
|Military science pack `military-science-pack`|Botol abu · riset militer|200|—|—|
|Chemical science pack `chemical-science-pack`|Botol biru · riset kimia|200|—|—|
|Production science pack `production-science-pack`|Botol ungu · riset produksi|200|—|—|
|Utility science pack `utility-science-pack`|Botol kuning · riset utilitas|200|—|—|
|Space science pack `space-science-pack`|Botol putih · riset angkasa|2000|—|—|

## combat · 52 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Submachine gun `submachine-gun`|Senapan ringkas · tembakan otomatis|5|—|—|
|Shotgun `shotgun`|Senapan sebar · serang kerumunan|5|—|—|
|Combat shotgun `combat-shotgun`|Senapan sebar berat · tembakan cepat|5|—|—|
|Rocket launcher `rocket-launcher`|Peluncur tabung · serangan roket|5|—|spidertron|
|Flamethrower `flamethrower`|Nosel api · bakar area|5|—|—|
|Firearm magazine `firearm-magazine`|Magasin standar · senjata dan turret|100|—|piercing-rounds-magazine|
|Piercing rounds magazine `piercing-rounds-magazine`|Magasin merah · kerusakan lebih tinggi|100|—|military-science-pack, uranium-rounds-magazine, defender-capsule|
|Uranium rounds magazine `uranium-rounds-magazine`|Magasin hijau · amunisi lanjut|100|—|—|
|Shotgun shells `shotgun-shell`|Selongsong · peluru sebar|100|—|piercing-shotgun-shell|
|Piercing shotgun shells `piercing-shotgun-shell`|Selongsong khusus · sebar berdaya tinggi|100|—|—|
|Cannon shell `cannon-shell`|Proyektil tank · tembak langsung|100|—|uranium-cannon-shell|
|Explosive cannon shell `explosive-cannon-shell`|Proyektil tank · ledakan area|100|—|explosive-uranium-cannon-shell, artillery-shell|
|Uranium cannon shell `uranium-cannon-shell`|Proyektil uranium · hantaman berat|100|—|—|
|Explosive uranium cannon shell `explosive-uranium-cannon-shell`|Proyektil uranium · ledakan berat|100|—|—|
|Artillery shell `artillery-shell`|Peluru artileri · serang sarang jauh|1|—|—|
|Rocket `rocket`|Roket · tembakan terarah|100|—|explosive-rocket|
|Explosive rocket `explosive-rocket`|Roket peledak · kerusakan area|100|—|—|
|Atomic bomb `atomic-bomb`|Hulu ledak · ledakan area sangat luas|10|—|—|
|Flamethrower ammo `flamethrower-ammo`|Tangki kecil · suplai penyembur genggam|100|—|—|
|Grenade `grenade`|Granat · ledakan lempar|100|—|cliff-explosives, military-science-pack, cluster-grenade|
|Cluster grenade `cluster-grenade`|Granat gugus · ledakan susulan|100|—|—|
|Poison capsule `poison-capsule`|Kapsul gas · racuni area|100|—|—|
|Slowdown capsule `slowdown-capsule`|Kapsul penghambat · perlambat musuh|100|—|—|
|Defender capsule `defender-capsule`|Kapsul drone · pengawal bersenjata|100|—|distractor-capsule|
|Distractor capsule `distractor-capsule`|Kapsul drone · pengalih stasioner|100|—|destroyer-capsule|
|Destroyer capsule `destroyer-capsule`|Kapsul drone · pengawal listrik|100|—|—|
|Light armor `light-armor`|Rompi · proteksi awal|1|—|—|
|Heavy armor `heavy-armor`|Pelindung tebal · reduksi kerusakan|1|—|—|
|Modular armor `modular-armor`|Baju berslot · pasang perangkat|1|—|—|
|Power armor `power-armor`|Baju bertenaga · ruang perangkat lebih besar|1|—|—|
|Power armor MK2 `power-armor-mk2`|Baju bertenaga lanjut · grid luas|1|—|—|
|Portable solar panel `solar-panel-equipment`|Panel mini · suplai grid siang|20|—|—|
|Portable fission reactor `fission-reactor-equipment`|Reaktor mini · daya grid stabil|20|—|spidertron|
|Personal battery `battery-equipment`|Sel portabel · cadangan energi grid|20|—|battery-mk2-equipment|
|Personal battery MK2 `battery-mk2-equipment`|Sel portabel · cadangan energi grid|20|—|—|
|Belt immunity equipment `belt-immunity-equipment`|Modul sepatu · tahan gerakan sabuk|20|—|—|
|Exoskeleton `exoskeleton-equipment`|Rangka kaki · tambah kecepatan|20|—|spidertron|
|Personal roboport `personal-roboport-equipment`|Hanggar mini · robot konstruksi pribadi|20|—|personal-roboport-mk2-equipment|
|Personal roboport MK2 `personal-roboport-mk2-equipment`|Hanggar mini · robot konstruksi pribadi|20|—|—|
|Nightvision `night-vision-equipment`|Kacamata · penglihatan malam|20|—|—|
|Energy shield `energy-shield-equipment`|Generator perisai · serap kerusakan dengan energi|20|—|energy-shield-mk2-equipment|
|Energy shield MK2 `energy-shield-mk2-equipment`|Generator perisai · serap kerusakan dengan energi|20|—|—|
|Personal laser defense `personal-laser-defense-equipment`|Laser mini · pertahanan otomatis|20|—|—|
|Discharge defense `discharge-defense-equipment`|Koil pelepas · dorong musuh lewat aktivasi|20|—|—|
|Wall `stone-wall`|Dinding batu · tahan serangan|100|—|military-science-pack, gate|
|Gate `gate`|Pintu geser · akses otomatis|50|—|—|
|Radar `radar`|Antena putar · pantau peta|50|—|spidertron, satellite, artillery-shell|
|Land mine `land-mine`|Cakram ranjau · ledakan saat musuh dekat|100|—|—|
|Gun turret `gun-turret`|Menara senapan · pertahanan bermagasin|50|—|—|
|Laser turret `laser-turret`|Menara laser · gunakan listrik|50|—|personal-laser-defense-equipment, discharge-defense-equipment|
|Flamethrower turret `flamethrower-turret`|Menara nosel · bakar area dengan minyak|50|—|—|
|Artillery turret `artillery-turret`|Meriam besar · serangan strategis|10|—|—|

## fluids · 9 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Water `water`|Air · pendinginan, uap dan kimia|—|—|concrete, refined-concrete, advanced-oil-processing|
|Steam (165°C) `steam`|Uap · pembangkit dan proses termal|—|—|coal-liquefaction|
|Steam (500°C) `steam-500`|Uap panas · turbin|—|—|coal-liquefaction-steam-500|
|Crude oil `crude-oil`|Minyak mentah · bahan kilang|—|—|basic-oil-processing, advanced-oil-processing, crude-oil-barrel|
|Petroleum gas `petroleum-gas`|Gas minyak · plastik dan sulfur|—|—|solid-fuel-from-petroleum-gas, plastic-bar, sulfur|
|Light oil `light-oil`|Minyak ringan · propelan dan cracking|—|—|light-oil-cracking, solid-fuel-from-light-oil, light-oil-barrel|
|Heavy oil `heavy-oil`|Minyak berat · pelumas dan cracking|—|—|coal-liquefaction, coal-liquefaction-steam-500, heavy-oil-cracking|
|Lubricant `lubricant`|Pelumas · motor dan sabuk cepat tingkat lanjut|—|—|express-transport-belt, express-underground-belt, express-splitter|
|Sulfuric acid `sulfuric-acid`|Asam · baterai, chip dan tambang uranium|—|—|battery, sulfuric-acid-barrel, processing-unit|

## Proses

Angka mengikuti model kalkulator. Waktu dalam detik sebelum pengaruh mesin. Hasil pecahan bisa berupa nilai harapan. Proses mencakup ekstraksi, konversi dan operasi khusus. Daftar produsen mengikuti model dan tidak menentukan bisa tidaknya crafting manual. Periksa kondisi planet, suhu, produktivitas bawaan dan peluang hasil di game.

|ID proses|Masuk|Keluar|Detik|Produsen|
|---|---|---|---:|---|
|wooden-chest|2 wood|1 wooden-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|iron-chest|8 iron-plate|1 iron-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steel-chest|8 steel-plate|1 steel-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|storage-tank|20 iron-plate, 5 steel-plate|1 storage-tank|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|transport-belt|1 iron-plate, 1 iron-gear-wheel|2 transport-belt|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-transport-belt|5 iron-gear-wheel, 1 transport-belt|1 fast-transport-belt|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|express-transport-belt|10 iron-gear-wheel, 1 fast-transport-belt, 20 lubricant|1 express-transport-belt|0.5|assembling-machine-2, assembling-machine-3|
|underground-belt|10 iron-plate, 5 transport-belt|2 underground-belt|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-underground-belt|40 iron-gear-wheel, 2 underground-belt|2 fast-underground-belt|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|express-underground-belt|80 iron-gear-wheel, 2 fast-underground-belt, 40 lubricant|2 express-underground-belt|2|assembling-machine-2, assembling-machine-3|
|splitter|5 electronic-circuit, 5 iron-plate, 4 transport-belt|1 splitter|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-splitter|1 splitter, 10 iron-gear-wheel, 10 electronic-circuit|1 fast-splitter|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|express-splitter|1 fast-splitter, 10 iron-gear-wheel, 10 advanced-circuit, 80 lubricant|1 express-splitter|2|assembling-machine-2, assembling-machine-3|
|burner-inserter|1 iron-plate, 1 iron-gear-wheel|1 burner-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|inserter|1 electronic-circuit, 1 iron-gear-wheel, 1 iron-plate|1 inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|long-handed-inserter|1 iron-gear-wheel, 1 iron-plate, 1 inserter|1 long-handed-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-inserter|2 electronic-circuit, 2 iron-plate, 1 inserter|1 fast-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|bulk-inserter|15 iron-gear-wheel, 15 electronic-circuit, 1 advanced-circuit, 1 fast-inserter|1 bulk-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|small-electric-pole|1 wood, 2 copper-cable|2 small-electric-pole|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|medium-electric-pole|4 iron-stick, 2 steel-plate, 2 copper-cable|1 medium-electric-pole|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|big-electric-pole|8 iron-stick, 5 steel-plate, 4 copper-cable|1 big-electric-pole|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|substation|10 steel-plate, 5 advanced-circuit, 6 copper-cable|1 substation|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|pipe|1 iron-plate|1 pipe|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|pipe-to-ground|10 pipe, 5 iron-plate|2 pipe-to-ground|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|pump|1 engine-unit, 1 steel-plate, 1 pipe|1 pump|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail|1 stone, 1 iron-stick, 1 steel-plate|2 rail|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|train-stop|5 electronic-circuit, 6 iron-plate, 6 iron-stick, 3 steel-plate|1 train-stop|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail-signal|1 electronic-circuit, 5 iron-plate|1 rail-signal|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail-chain-signal|1 electronic-circuit, 5 iron-plate|1 rail-chain-signal|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|locomotive|20 engine-unit, 10 electronic-circuit, 30 steel-plate|1 locomotive|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cargo-wagon|10 iron-gear-wheel, 20 iron-plate, 20 steel-plate|1 cargo-wagon|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fluid-wagon|10 iron-gear-wheel, 16 steel-plate, 8 pipe, 1 storage-tank|1 fluid-wagon|1.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|artillery-wagon|64 engine-unit, 10 iron-gear-wheel, 40 steel-plate, 16 pipe, 20 advanced-circuit|1 artillery-wagon|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|car|8 engine-unit, 20 iron-plate, 5 steel-plate|1 car|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|tank|32 engine-unit, 50 steel-plate, 15 iron-gear-wheel, 10 advanced-circuit|1 tank|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|spidertron|4 exoskeleton-equipment, 2 fission-reactor-equipment, 4 rocket-launcher, 16 processing-unit, 150 low-density-structure, 2 radar, 2 efficiency-module-3, 1 raw-fish|1 spidertron|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|logistic-robot|1 flying-robot-frame, 2 advanced-circuit|1 logistic-robot|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|construction-robot|1 flying-robot-frame, 2 electronic-circuit|1 construction-robot|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|active-provider-chest|1 steel-chest, 3 electronic-circuit, 1 advanced-circuit|1 active-provider-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|passive-provider-chest|1 steel-chest, 3 electronic-circuit, 1 advanced-circuit|1 passive-provider-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|storage-chest|1 steel-chest, 3 electronic-circuit, 1 advanced-circuit|1 storage-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|buffer-chest|1 steel-chest, 3 electronic-circuit, 1 advanced-circuit|1 buffer-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|requester-chest|1 steel-chest, 3 electronic-circuit, 1 advanced-circuit|1 requester-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|roboport|45 steel-plate, 45 iron-gear-wheel, 45 advanced-circuit|1 roboport|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|small-lamp|1 electronic-circuit, 3 copper-cable, 1 iron-plate|1 small-lamp|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|arithmetic-combinator|5 copper-cable, 5 electronic-circuit|1 arithmetic-combinator|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|decider-combinator|5 copper-cable, 5 electronic-circuit|1 decider-combinator|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|selector-combinator|2 advanced-circuit, 5 decider-combinator|1 selector-combinator|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|constant-combinator|5 copper-cable, 2 electronic-circuit|1 constant-combinator|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|power-switch|5 iron-plate, 5 copper-cable, 2 electronic-circuit|1 power-switch|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|programmable-speaker|3 iron-plate, 4 iron-stick, 5 copper-cable, 4 electronic-circuit|1 programmable-speaker|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|display-panel|1 iron-plate, 1 electronic-circuit|1 display-panel|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|stone-brick|2 stone|1 stone-brick|3.2|stone-furnace, steel-furnace, electric-furnace|
|concrete|5 stone-brick, 1 iron-ore, 100 water|10 concrete|10|assembling-machine-2, assembling-machine-3|
|hazard-concrete|10 concrete|10 hazard-concrete|0.25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|refined-concrete|20 concrete, 8 iron-stick, 1 steel-plate, 100 water|10 refined-concrete|15|assembling-machine-2, assembling-machine-3|
|refined-hazard-concrete|10 refined-concrete|10 refined-hazard-concrete|0.25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|landfill|50 stone|1 landfill|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cliff-explosives|10 explosives, 1 grenade, 1 barrel|1 cliff-explosives|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|repair-pack|2 electronic-circuit, 2 iron-gear-wheel|1 repair-pack|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|boiler|1 stone-furnace, 4 pipe|1 boiler|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steam-engine|8 iron-gear-wheel, 5 pipe, 10 iron-plate|1 steam-engine|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|solar-panel|5 steel-plate, 15 electronic-circuit, 5 copper-plate|1 solar-panel|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|accumulator|2 iron-plate, 5 battery|1 accumulator|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|nuclear-reactor|500 concrete, 500 steel-plate, 500 advanced-circuit, 500 copper-plate|1 nuclear-reactor|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|heat-pipe|10 steel-plate, 20 copper-plate|1 heat-pipe|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|heat-exchanger|10 steel-plate, 100 copper-plate, 10 pipe|1 heat-exchanger|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steam-turbine|50 iron-gear-wheel, 50 copper-plate, 20 pipe|1 steam-turbine|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|burner-mining-drill|3 iron-gear-wheel, 1 stone-furnace, 3 iron-plate|1 burner-mining-drill|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electric-mining-drill|3 electronic-circuit, 5 iron-gear-wheel, 10 iron-plate|1 electric-mining-drill|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|offshore-pump|3 pipe, 2 iron-gear-wheel|1 offshore-pump|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|pumpjack|5 steel-plate, 10 iron-gear-wheel, 5 electronic-circuit, 10 pipe|1 pumpjack|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|stone-furnace|5 stone|1 stone-furnace|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steel-furnace|6 steel-plate, 10 stone-brick|1 steel-furnace|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electric-furnace|10 steel-plate, 5 advanced-circuit, 10 stone-brick|1 electric-furnace|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|assembling-machine-1|3 electronic-circuit, 5 iron-gear-wheel, 9 iron-plate|1 assembling-machine-1|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|assembling-machine-2|2 steel-plate, 3 electronic-circuit, 5 iron-gear-wheel, 1 assembling-machine-1|1 assembling-machine-2|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|assembling-machine-3|4 speed-module, 2 assembling-machine-2|1 assembling-machine-3|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|oil-refinery|15 steel-plate, 10 iron-gear-wheel, 10 stone-brick, 10 electronic-circuit, 10 pipe|1 oil-refinery|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|chemical-plant|5 steel-plate, 5 iron-gear-wheel, 5 electronic-circuit, 5 pipe|1 chemical-plant|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|centrifuge|100 concrete, 50 steel-plate, 100 advanced-circuit, 100 iron-gear-wheel|1 centrifuge|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|lab|10 electronic-circuit, 10 iron-gear-wheel, 4 transport-belt|1 lab|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|beacon|20 electronic-circuit, 20 advanced-circuit, 10 steel-plate, 10 copper-cable|1 beacon|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|speed-module|5 advanced-circuit, 5 electronic-circuit|1 speed-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|speed-module-2|4 speed-module, 5 advanced-circuit, 5 processing-unit|1 speed-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|speed-module-3|4 speed-module-2, 5 advanced-circuit, 5 processing-unit|1 speed-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|efficiency-module|5 advanced-circuit, 5 electronic-circuit|1 efficiency-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|efficiency-module-2|4 efficiency-module, 5 advanced-circuit, 5 processing-unit|1 efficiency-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|efficiency-module-3|4 efficiency-module-2, 5 advanced-circuit, 5 processing-unit|1 efficiency-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|productivity-module|5 advanced-circuit, 5 electronic-circuit|1 productivity-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|productivity-module-2|4 productivity-module, 5 advanced-circuit, 5 processing-unit|1 productivity-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|productivity-module-3|4 productivity-module-2, 5 advanced-circuit, 5 processing-unit|1 productivity-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket-silo|1000 steel-plate, 1000 concrete, 100 pipe, 200 processing-unit, 200 electric-engine-unit|1 rocket-silo|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cargo-landing-pad|200 concrete, 25 steel-plate, 10 processing-unit|1 cargo-landing-pad|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|satellite|100 low-density-structure, 100 solar-panel, 100 accumulator, 5 radar, 100 processing-unit, 50 rocket-fuel|1 satellite|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|basic-oil-processing|100 crude-oil|45 petroleum-gas|5|oil-refinery|
|advanced-oil-processing|50 water, 100 crude-oil|25 heavy-oil, 45 light-oil, 55 petroleum-gas|5|oil-refinery|
|coal-liquefaction|10 coal, 25 heavy-oil, 50 steam|90 heavy-oil, 20 light-oil, 10 petroleum-gas|5|oil-refinery|
|coal-liquefaction-steam-500|10 coal, 25 heavy-oil, 50 steam-500|90 heavy-oil, 20 light-oil, 10 petroleum-gas|5|oil-refinery|
|heavy-oil-cracking|30 water, 40 heavy-oil|30 light-oil|2|chemical-plant|
|light-oil-cracking|30 water, 30 light-oil|20 petroleum-gas|2|chemical-plant|
|solid-fuel-from-petroleum-gas|20 petroleum-gas|1 solid-fuel|1|chemical-plant|
|solid-fuel-from-light-oil|10 light-oil|1 solid-fuel|1|chemical-plant|
|solid-fuel-from-heavy-oil|20 heavy-oil|1 solid-fuel|1|chemical-plant|
|lubricant|10 heavy-oil|10 lubricant|1|chemical-plant|
|sulfuric-acid|5 sulfur, 1 iron-plate, 100 water|50 sulfuric-acid|1|chemical-plant|
|iron-plate|1 iron-ore|1 iron-plate|3.2|stone-furnace, steel-furnace, electric-furnace|
|copper-plate|1 copper-ore|1 copper-plate|3.2|stone-furnace, steel-furnace, electric-furnace|
|steel-plate|5 iron-plate|1 steel-plate|16|stone-furnace, steel-furnace, electric-furnace|
|plastic-bar|20 petroleum-gas, 1 coal|2 plastic-bar|1|chemical-plant|
|sulfur|30 water, 30 petroleum-gas|2 sulfur|1|chemical-plant|
|battery|20 sulfuric-acid, 1 iron-plate, 1 copper-plate|1 battery|4|chemical-plant|
|explosives|1 sulfur, 1 coal, 10 water|2 explosives|4|chemical-plant|
|water-barrel|50 water, 1 barrel|1 water-barrel|0.2|assembling-machine-2, assembling-machine-3|
|crude-oil-barrel|50 crude-oil, 1 barrel|1 crude-oil-barrel|0.2|assembling-machine-2, assembling-machine-3|
|petroleum-gas-barrel|50 petroleum-gas, 1 barrel|1 petroleum-gas-barrel|0.2|assembling-machine-2, assembling-machine-3|
|light-oil-barrel|50 light-oil, 1 barrel|1 light-oil-barrel|0.2|assembling-machine-2, assembling-machine-3|
|heavy-oil-barrel|50 heavy-oil, 1 barrel|1 heavy-oil-barrel|0.2|assembling-machine-2, assembling-machine-3|
|lubricant-barrel|50 lubricant, 1 barrel|1 lubricant-barrel|0.2|assembling-machine-2, assembling-machine-3|
|sulfuric-acid-barrel|50 sulfuric-acid, 1 barrel|1 sulfuric-acid-barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-water-barrel|1 water-barrel|50 water, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-crude-oil-barrel|1 crude-oil-barrel|50 crude-oil, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-petroleum-gas-barrel|1 petroleum-gas-barrel|50 petroleum-gas, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-light-oil-barrel|1 light-oil-barrel|50 light-oil, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-heavy-oil-barrel|1 heavy-oil-barrel|50 heavy-oil, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-lubricant-barrel|1 lubricant-barrel|50 lubricant, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-sulfuric-acid-barrel|1 sulfuric-acid-barrel|50 sulfuric-acid, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|iron-gear-wheel|2 iron-plate|1 iron-gear-wheel|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|iron-stick|1 iron-plate|2 iron-stick|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|copper-cable|1 copper-plate|2 copper-cable|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|barrel|1 steel-plate|1 barrel|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electronic-circuit|1 iron-plate, 3 copper-cable|1 electronic-circuit|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|advanced-circuit|2 electronic-circuit, 2 plastic-bar, 4 copper-cable|1 advanced-circuit|6|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|processing-unit|20 electronic-circuit, 2 advanced-circuit, 5 sulfuric-acid|1 processing-unit|10|assembling-machine-2, assembling-machine-3|
|engine-unit|1 steel-plate, 1 iron-gear-wheel, 2 pipe|1 engine-unit|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electric-engine-unit|1 engine-unit, 15 lubricant, 2 electronic-circuit|1 electric-engine-unit|10|assembling-machine-2, assembling-machine-3|
|flying-robot-frame|1 electric-engine-unit, 2 battery, 1 steel-plate, 3 electronic-circuit|1 flying-robot-frame|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|low-density-structure|2 steel-plate, 20 copper-plate, 5 plastic-bar|1 low-density-structure|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket-fuel|10 solid-fuel, 10 light-oil|1 rocket-fuel|15|assembling-machine-2, assembling-machine-3|
|rocket-part|10 processing-unit, 10 low-density-structure, 10 rocket-fuel|1 rocket-part|3|rocket-silo|
|uranium-processing|10 uranium-ore|0.007 uranium-235, 0.993 uranium-238|12|centrifuge|
|depleted-uranium-fuel-cell|0 uranium-fuel-cell|0 depleted-uranium-fuel-cell|1|nuclear-reactor|
|uranium-fuel-cell|10 iron-plate, 1 uranium-235, 19 uranium-238|10 uranium-fuel-cell|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|nuclear-fuel-reprocessing|5 depleted-uranium-fuel-cell|3 uranium-238|60|centrifuge|
|kovarex-enrichment-process|40 uranium-235, 5 uranium-238|41 uranium-235, 2 uranium-238|60|centrifuge|
|nuclear-fuel|1 uranium-235, 1 rocket-fuel|1 nuclear-fuel|90|centrifuge|
|automation-science-pack|1 copper-plate, 1 iron-gear-wheel|1 automation-science-pack|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|logistic-science-pack|1 inserter, 1 transport-belt|1 logistic-science-pack|6|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|military-science-pack|1 piercing-rounds-magazine, 1 grenade, 2 stone-wall|2 military-science-pack|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|chemical-science-pack|2 engine-unit, 3 advanced-circuit, 1 sulfur|2 chemical-science-pack|24|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|production-science-pack|1 electric-furnace, 1 productivity-module, 30 rail|3 production-science-pack|21|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|utility-science-pack|3 low-density-structure, 2 processing-unit, 1 flying-robot-frame|3 utility-science-pack|21|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|space-science-pack|1 satellite, 100 rocket-part|1000 space-science-pack|40.6|rocket-silo|
|submachine-gun|10 iron-gear-wheel, 5 copper-plate, 10 iron-plate|1 submachine-gun|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|shotgun|15 iron-plate, 5 iron-gear-wheel, 10 copper-plate, 5 wood|1 shotgun|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|combat-shotgun|15 steel-plate, 5 iron-gear-wheel, 10 copper-plate, 10 wood|1 combat-shotgun|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket-launcher|5 iron-plate, 5 iron-gear-wheel, 5 electronic-circuit|1 rocket-launcher|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|flamethrower|5 steel-plate, 10 iron-gear-wheel|1 flamethrower|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|firearm-magazine|4 iron-plate|1 firearm-magazine|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|piercing-rounds-magazine|2 firearm-magazine, 1 steel-plate, 2 copper-plate|2 piercing-rounds-magazine|6|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|uranium-rounds-magazine|1 piercing-rounds-magazine, 1 uranium-238|1 uranium-rounds-magazine|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|shotgun-shell|2 copper-plate, 2 iron-plate|1 shotgun-shell|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|piercing-shotgun-shell|2 shotgun-shell, 5 copper-plate, 2 steel-plate|1 piercing-shotgun-shell|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cannon-shell|2 steel-plate, 2 plastic-bar, 1 explosives|1 cannon-shell|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|explosive-cannon-shell|2 steel-plate, 2 plastic-bar, 2 explosives|1 explosive-cannon-shell|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|uranium-cannon-shell|1 cannon-shell, 1 uranium-238|1 uranium-cannon-shell|12|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|explosive-uranium-cannon-shell|1 explosive-cannon-shell, 1 uranium-238|1 explosive-uranium-cannon-shell|12|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|artillery-shell|4 explosive-cannon-shell, 1 radar, 8 explosives|1 artillery-shell|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket|1 explosives, 2 iron-plate|1 rocket|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|explosive-rocket|1 rocket, 2 explosives|1 explosive-rocket|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|atomic-bomb|10 processing-unit, 10 explosives, 30 uranium-235|1 atomic-bomb|50|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|flamethrower-ammo|5 steel-plate, 100 crude-oil|1 flamethrower-ammo|6|chemical-plant|
|grenade|5 iron-plate, 10 coal|1 grenade|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cluster-grenade|7 grenade, 5 explosives, 5 steel-plate|1 cluster-grenade|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|poison-capsule|3 steel-plate, 3 electronic-circuit, 10 coal|1 poison-capsule|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|slowdown-capsule|2 steel-plate, 2 electronic-circuit, 5 coal|1 slowdown-capsule|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|defender-capsule|3 piercing-rounds-magazine, 3 electronic-circuit, 3 iron-gear-wheel|1 defender-capsule|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|distractor-capsule|4 defender-capsule, 3 advanced-circuit|1 distractor-capsule|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|destroyer-capsule|4 distractor-capsule, 1 speed-module|1 destroyer-capsule|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|light-armor|40 iron-plate|1 light-armor|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|heavy-armor|100 copper-plate, 50 steel-plate|1 heavy-armor|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|modular-armor|30 advanced-circuit, 50 steel-plate|1 modular-armor|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|power-armor|40 processing-unit, 20 electric-engine-unit, 40 steel-plate|1 power-armor|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|power-armor-mk2|25 efficiency-module-2, 25 speed-module-2, 60 processing-unit, 40 electric-engine-unit, 30 low-density-structure|1 power-armor-mk2|25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|solar-panel-equipment|1 solar-panel, 2 advanced-circuit, 5 steel-plate|1 solar-panel-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fission-reactor-equipment|200 processing-unit, 50 low-density-structure, 4 uranium-fuel-cell|1 fission-reactor-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|battery-equipment|5 battery, 10 steel-plate|1 battery-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|battery-mk2-equipment|10 battery-equipment, 15 processing-unit, 5 low-density-structure|1 battery-mk2-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|belt-immunity-equipment|5 advanced-circuit, 10 steel-plate|1 belt-immunity-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|exoskeleton-equipment|10 processing-unit, 30 electric-engine-unit, 20 steel-plate|1 exoskeleton-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|personal-roboport-equipment|10 advanced-circuit, 40 iron-gear-wheel, 20 steel-plate, 45 battery|1 personal-roboport-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|personal-roboport-mk2-equipment|5 personal-roboport-equipment, 100 processing-unit, 20 low-density-structure|1 personal-roboport-mk2-equipment|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|night-vision-equipment|5 advanced-circuit, 10 steel-plate|1 night-vision-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|energy-shield-equipment|5 advanced-circuit, 10 steel-plate|1 energy-shield-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|energy-shield-mk2-equipment|10 energy-shield-equipment, 5 processing-unit, 5 low-density-structure|1 energy-shield-mk2-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|personal-laser-defense-equipment|20 processing-unit, 5 low-density-structure, 5 laser-turret|1 personal-laser-defense-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|discharge-defense-equipment|5 processing-unit, 20 steel-plate, 10 laser-turret|1 discharge-defense-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|stone-wall|5 stone-brick|1 stone-wall|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|gate|1 stone-wall, 2 steel-plate, 2 electronic-circuit|1 gate|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|radar|5 electronic-circuit, 5 iron-gear-wheel, 10 iron-plate|1 radar|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|land-mine|1 steel-plate, 2 explosives|4 land-mine|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|gun-turret|10 iron-gear-wheel, 10 copper-plate, 20 iron-plate|1 gun-turret|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|laser-turret|20 steel-plate, 20 electronic-circuit, 12 battery|1 laser-turret|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|flamethrower-turret|30 steel-plate, 15 iron-gear-wheel, 10 pipe, 5 engine-unit|1 flamethrower-turret|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|artillery-turret|60 steel-plate, 60 concrete, 40 iron-gear-wheel, 20 advanced-circuit|1 artillery-turret|40|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|water|—|1200 water|1|offshore-pump|
|steam|1 water|10 steam|300|boiler|
|heat-exchanger-steam-boil|1 water|10 steam-500|970|heat-exchanger|
|iron-ore|—|1 iron-ore|1|burner-mining-drill, electric-mining-drill|
|copper-ore|—|1 copper-ore|1|burner-mining-drill, electric-mining-drill|
|coal|—|1 coal|1|burner-mining-drill, electric-mining-drill|
|stone|—|1 stone|1|burner-mining-drill, electric-mining-drill|
|uranium-ore|1 sulfuric-acid|1 uranium-ore|2|electric-mining-drill|
|crude-oil|—|10 crude-oil|1|pumpjack|

## Riset

Biaya dan waktu per unit riset, belum dikalikan jumlah unit. Node tanpa biaya di tabel dapat memakai pemicu aksi. Level berulang mengikuti representasi kalkulator.

|ID|Prasyarat langsung|Paket per unit|Detik|
|---|---|---|---:|
|steam-power|—|—|—|
|electronics|—|—|—|
|automation-science-pack-technology|steam-power, electronics|—|—|
|steel-axe|steel-processing|—|—|
|space-science-pack-technology|rocket-silo-technology|—|—|
|oil-processing|oil-gathering|—|—|
|uranium-processing-technology|uranium-mining|—|—|
|electric-mining-drill-technology|automation-science-pack-technology|1 automation-science-pack|10|
|repair-pack-technology|automation-science-pack-technology|1 automation-science-pack|10|
|radar-technology|automation-science-pack-technology|1 automation-science-pack|10|
|physical-projectile-damage-1|military|1 automation-science-pack|30|
|weapon-shooting-speed-1|military|1 automation-science-pack|30|
|automation|automation-science-pack-technology|1 automation-science-pack|10|
|logistic-science-pack-technology|automation-science-pack-technology|1 automation-science-pack|5|
|steel-processing|automation-science-pack-technology|1 automation-science-pack|5|
|military|automation-science-pack-technology|1 automation-science-pack|15|
|fast-inserter-technology|automation-science-pack-technology|1 automation-science-pack|15|
|logistics-technology|automation-science-pack-technology|1 automation-science-pack|15|
|lamp|automation-science-pack-technology|1 automation-science-pack|15|
|heavy-armor-technology|military, steel-processing|1 automation-science-pack|30|
|gun-turret-technology|automation-science-pack-technology|1 automation-science-pack|10|
|stone-wall-technology|automation-science-pack-technology|1 automation-science-pack|10|
|physical-projectile-damage-2|physical-projectile-damage-1, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|weapon-shooting-speed-2|weapon-shooting-speed-1, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|stronger-explosives-1|military-2|1 automation-science-pack, 1 logistic-science-pack|30|
|bulk-inserter-technology|fast-inserter-technology, logistics-2, advanced-circuit-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|inserter-capacity-bonus-1|bulk-inserter-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|inserter-capacity-bonus-2|inserter-capacity-bonus-1|1 automation-science-pack, 1 logistic-science-pack|30|
|automation-2|automation, steel-processing, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|military-2|military, steel-processing, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|railway|logistics-2, engine|1 automation-science-pack, 1 logistic-science-pack|30|
|automated-rail-transportation|railway|1 automation-science-pack, 1 logistic-science-pack|30|
|automobilism|logistics-2, engine|1 automation-science-pack, 1 logistic-science-pack|30|
|solar-energy|steel-processing, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|research-speed-1|automation-2|1 automation-science-pack, 1 logistic-science-pack|30|
|research-speed-2|research-speed-1|1 automation-science-pack, 1 logistic-science-pack|30|
|electric-energy-distribution-1|steel-processing, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|advanced-material-processing|steel-processing, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|concrete-technology|advanced-material-processing, automation-2|1 automation-science-pack, 1 logistic-science-pack|30|
|engine|steel-processing, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|landfill-technology|logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|logistics-2|logistics-technology, logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|toolbelt|logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|gate-technology|stone-wall-technology, military-2|1 automation-science-pack, 1 logistic-science-pack|30|
|chemical-science-pack-technology|advanced-circuit-technology, sulfur-processing|1 automation-science-pack, 1 logistic-science-pack|10|
|military-science-pack-technology|military-2, stone-wall-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|explosives-technology|sulfur-processing|1 automation-science-pack, 1 logistic-science-pack|15|
|cliff-explosives-technology|explosives-technology, military-2|1 automation-science-pack, 1 logistic-science-pack|15|
|flammables|oil-processing|1 automation-science-pack, 1 logistic-science-pack|30|
|advanced-circuit-technology|plastics|1 automation-science-pack, 1 logistic-science-pack|15|
|fluid-wagon-technology|railway, fluid-handling|1 automation-science-pack, 1 logistic-science-pack|30|
|modular-armor-technology|heavy-armor-technology, advanced-circuit-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|electric-energy-accumulators|electric-energy-distribution-1, battery-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|battery-technology|sulfur-processing|1 automation-science-pack, 1 logistic-science-pack|30|
|night-vision-equipment-technology|solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|belt-immunity-equipment-technology|solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|battery-equipment-technology|battery-technology, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|solar-panel-equipment-technology|modular-armor-technology, solar-energy|1 automation-science-pack, 1 logistic-science-pack|15|
|fluid-handling|automation-2, engine|1 automation-science-pack, 1 logistic-science-pack|15|
|oil-gathering|fluid-handling|1 automation-science-pack, 1 logistic-science-pack|30|
|sulfur-processing|oil-processing|1 automation-science-pack, 1 logistic-science-pack|30|
|plastics|oil-processing|1 automation-science-pack, 1 logistic-science-pack|30|
|modules|advanced-circuit-technology|1 automation-science-pack, 1 logistic-science-pack|30|
|speed-module-technology|modules|1 automation-science-pack, 1 logistic-science-pack|30|
|productivity-module-technology|modules|1 automation-science-pack, 1 logistic-science-pack|30|
|efficiency-module-technology|modules|1 automation-science-pack, 1 logistic-science-pack|30|
|mining-productivity-1|advanced-circuit-technology|1 automation-science-pack, 1 logistic-science-pack|60|
|circuit-network|logistic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack|15|
|physical-projectile-damage-3|physical-projectile-damage-2, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|60|
|physical-projectile-damage-4|physical-projectile-damage-3|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|60|
|stronger-explosives-2|stronger-explosives-1, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|refined-flammables-1|flamethrower-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|refined-flammables-2|refined-flammables-1|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|weapon-shooting-speed-3|weapon-shooting-speed-2, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|60|
|weapon-shooting-speed-4|weapon-shooting-speed-3|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|60|
|follower-robot-count-1|defender|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|follower-robot-count-2|follower-robot-count-1|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|land-mine-technology|explosives-technology, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|flamethrower-technology|flammables, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|rocketry|explosives-technology, flammables, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|15|
|energy-shield-equipment-technology|solar-panel-equipment-technology, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|15|
|defender|military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack|30|
|inserter-capacity-bonus-3|inserter-capacity-bonus-2, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|production-science-pack-technology|productivity-module-technology, advanced-material-processing-2, railway|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|utility-science-pack-technology|robotics, processing-unit-technology, low-density-structure-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|processing-unit-technology|chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|braking-force-1|railway, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|braking-force-2|braking-force-1|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|laser|battery-technology, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|power-armor-technology|modular-armor-technology, electric-engine, processing-unit-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|robotics|electric-engine, battery-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|rocket-fuel-technology|flammables, advanced-oil-processing-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|45|
|low-density-structure-technology|advanced-material-processing, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|45|
|research-speed-3|research-speed-2, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|research-speed-4|research-speed-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|electric-energy-distribution-2|electric-energy-distribution-1, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|45|
|advanced-material-processing-2|advanced-material-processing, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|lubricant-technology|advanced-oil-processing-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|electric-engine|lubricant-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|construction-robotics|robotics|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|logistic-robotics|robotics|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|worker-robots-speed-1|robotics|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|worker-robots-speed-2|worker-robots-speed-1|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|worker-robots-storage-1|robotics|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|battery-mk2-equipment-technology|battery-equipment-technology, low-density-structure-technology, power-armor-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|exoskeleton-equipment-technology|processing-unit-technology, electric-engine, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|personal-roboport-equipment-technology|construction-robotics, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|advanced-oil-processing-technology|chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|speed-module-2-technology|speed-module-technology, processing-unit-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|productivity-module-2-technology|productivity-module-technology, processing-unit-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|efficiency-module-2-technology|efficiency-module-technology, processing-unit-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|uranium-mining|chemical-science-pack-technology, concrete-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|nuclear-power|uranium-processing-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|mining-productivity-2|mining-productivity-1, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|60|
|advanced-combinators|circuit-network, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|physical-projectile-damage-5|physical-projectile-damage-4, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|weapon-shooting-speed-5|weapon-shooting-speed-4, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|laser-shooting-speed-3|laser-shooting-speed-2|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|laser-shooting-speed-4|laser-shooting-speed-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|follower-robot-count-3|follower-robot-count-2, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|military-3|chemical-science-pack-technology, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|tank-technology|automobilism, military-3, explosives-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|explosive-rocketry|rocketry, military-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|energy-shield-mk2-equipment-technology|energy-shield-equipment-technology, military-3, low-density-structure-technology, power-armor-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|personal-laser-defense-equipment-technology|laser-turret-technology, military-3, low-density-structure-technology, power-armor-technology, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|discharge-defense-equipment-technology|laser-turret-technology, military-3, power-armor-technology, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|distractor|defender, military-3, laser|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|stronger-explosives-3|stronger-explosives-2, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|60|
|refined-flammables-3|refined-flammables-2, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|60|
|laser-weapons-damage-1|laser, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|30|
|laser-weapons-damage-2|laser-weapons-damage-1|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|30|
|laser-weapons-damage-3|laser-weapons-damage-2|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|60|
|laser-weapons-damage-4|laser-weapons-damage-3|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|60|
|laser-shooting-speed-1|laser, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|30|
|laser-shooting-speed-2|laser-shooting-speed-1|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|30|
|laser-turret-technology|laser, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack|30|
|inserter-capacity-bonus-4|inserter-capacity-bonus-3, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|inserter-capacity-bonus-5|inserter-capacity-bonus-4|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|inserter-capacity-bonus-6|inserter-capacity-bonus-5|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|automation-3|speed-module-technology, production-science-pack-technology, electric-engine|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|braking-force-3|braking-force-2, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|braking-force-4|braking-force-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|braking-force-5|braking-force-4|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|35|
|logistics-3|production-science-pack-technology, lubricant-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|15|
|research-speed-5|research-speed-4, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|effect-transmission|processing-unit-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|worker-robots-storage-2|worker-robots-storage-1, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|coal-liquefaction-technology|advanced-oil-processing-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|speed-module-3-technology|speed-module-2-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|productivity-module-3-technology|productivity-module-2-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|efficiency-module-3-technology|efficiency-module-2-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|kovarex-enrichment-process-technology|production-science-pack-technology, uranium-processing-technology, rocket-fuel-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|nuclear-fuel-reprocessing-technology|nuclear-power, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|logistic-system|utility-science-pack-technology, logistic-robotics|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|30|
|worker-robots-speed-3|worker-robots-speed-2, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|worker-robots-speed-4|worker-robots-speed-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|personal-roboport-mk2-equipment-technology|personal-roboport-equipment-technology, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|30|
|physical-projectile-damage-6|physical-projectile-damage-5, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|stronger-explosives-4|stronger-explosives-3, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|stronger-explosives-5|stronger-explosives-4|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|stronger-explosives-6|stronger-explosives-5|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|refined-flammables-4|refined-flammables-3, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|refined-flammables-5|refined-flammables-4|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|refined-flammables-6|refined-flammables-5|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|laser-weapons-damage-5|laser-weapons-damage-4, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|laser-weapons-damage-6|laser-weapons-damage-5|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|weapon-shooting-speed-6|weapon-shooting-speed-5, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|laser-shooting-speed-5|laser-shooting-speed-4, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|laser-shooting-speed-6|laser-shooting-speed-5|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|laser-shooting-speed-7|laser-shooting-speed-6|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|follower-robot-count-4|follower-robot-count-3, destroyer|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|inserter-capacity-bonus-7|inserter-capacity-bonus-6, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|30|
|military-4|military-3, utility-science-pack-technology, explosives-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|45|
|uranium-ammo|uranium-processing-technology, military-4, tank-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|45|
|braking-force-6|braking-force-5, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|45|
|braking-force-7|braking-force-6|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|power-armor-mk2-technology|power-armor-technology, military-4, speed-module-2-technology, efficiency-module-2-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|rocket-silo-technology|concrete-technology, rocket-fuel-technology, electric-energy-accumulators, solar-energy, utility-science-pack-technology, speed-module-3-technology, productivity-module-3-technology, radar-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|research-speed-6|research-speed-5, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|30|
|worker-robots-speed-5|worker-robots-speed-4, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|worker-robots-storage-3|worker-robots-storage-2, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|fission-reactor-equipment-technology|utility-science-pack-technology, power-armor-technology, military-science-pack-technology, nuclear-power|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|destroyer|military-4, distractor, speed-module-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|mining-productivity-3|mining-productivity-2, production-science-pack-technology, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|artillery|military-4, tank-technology, concrete-technology, radar-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|atomic-bomb-technology|military-4, kovarex-enrichment-process-technology, rocketry|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 production-science-pack, 1 utility-science-pack|45|
|spidertron-technology|military-4, exoskeleton-equipment-technology, fission-reactor-equipment-technology, rocketry, efficiency-module-3-technology, radar-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|30|
|physical-projectile-damage-7|physical-projectile-damage-6, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|stronger-explosives-7|stronger-explosives-6, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|refined-flammables-7|refined-flammables-6, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|laser-weapons-damage-7|laser-weapons-damage-6, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|artillery-shell-range-1|artillery, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|artillery-shell-speed-1|artillery, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|worker-robots-speed-6|worker-robots-speed-5, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|mining-productivity-4|mining-productivity-3, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|follower-robot-count-5|follower-robot-count-4, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack|30|
