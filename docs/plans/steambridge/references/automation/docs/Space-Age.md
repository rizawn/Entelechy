# Space-Age · Factorio 2.0.77

[Kembali ke panduan](../README.md) · [Proses](#proses) · [Riset](#riset)

Nama Inggris mengikuti FactorioLab agar mudah dicari. Bentuk berupa deskripsi ringkas atau penanda konsep, bukan spesifikasi sprite. Stack adalah batas per slot menurut data. Ukuran dalam petak, kecepatan sabuk dalam barang/detik sebelum penumpukan. Kolom terakhir memberi maksimal tiga contoh proses pemakai selain riset dan daur ulang. Tanda — berarti tidak ada nilai yang ditampilkan.

## logistics · 71 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Wooden chest `wooden-chest`|Peti kayu · stok awal|50|—|—|
|Iron chest `iron-chest`|Peti besi · kapasitas menengah|50|—|—|
|Steel chest `steel-chest`|Peti baja · stok besar|50|—|active-provider-chest, passive-provider-chest, storage-chest|
|Storage tank `storage-tank`|Tangki silinder · buffer fluida|50|—|fluid-wagon|
|Transport belt `transport-belt`|Sabuk berpanah · angkut dua lajur|100|15 brg/dtk|fast-transport-belt, underground-belt, splitter|
|Fast transport belt `fast-transport-belt`|Sabuk berpanah · angkut dua lajur|100|30 brg/dtk|express-transport-belt|
|Express transport belt `express-transport-belt`|Sabuk berpanah · angkut dua lajur|100|45 brg/dtk|turbo-transport-belt|
|Turbo transport belt `turbo-transport-belt`|Sabuk berpanah · angkut dua lajur|100|60 brg/dtk|—|
|Underground belt `underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|fast-underground-belt|
|Fast underground belt `fast-underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|express-underground-belt|
|Express underground belt `express-underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|turbo-underground-belt|
|Turbo underground belt `turbo-underground-belt`|Mulut terowongan · lintasi jalur lain tanpa bercampur|50|—|—|
|Splitter `splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|fast-splitter|
|Fast splitter `fast-splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|express-splitter|
|Express splitter `express-splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|turbo-splitter|
|Turbo splitter `turbo-splitter`|Sabuk ganda · bagi, gabung, filter dan prioritaskan arus|50|—|—|
|Burner inserter `burner-inserter`|Lengan bertungku · pindah barang dengan bahan bakar|50|—|—|
|Inserter `inserter`|Lengan kuning · transfer listrik standar|50|—|long-handed-inserter, fast-inserter, logistic-science-pack|
|Long-handed inserter `long-handed-inserter`|Lengan merah panjang · jangkau dua petak|50|—|—|
|Fast inserter `fast-inserter`|Lengan biru · transfer cepat|50|—|bulk-inserter|
|Bulk inserter `bulk-inserter`|Lengan hijau · ambil banyak sekaligus|50|—|stack-inserter|
|Stack inserter `stack-inserter`|Lengan putih · susun barang bertingkat di sabuk|50|—|—|
|Small electric pole `small-electric-pole`|Tiang kayu · distribusi lokal|50|—|—|
|Medium electric pole `medium-electric-pole`|Tiang logam · cakupan lokal lebih luas|50|—|—|
|Big electric pole `big-electric-pole`|Menara rangka · transmisi jauh|50|—|—|
|Substation `substation`|Gardu persegi · suplai area padat|50|—|—|
|Pipe `pipe`|Tabung · hubungkan jaringan fluida|100|—|pipe-to-ground, casting-pipe-to-ground, pump|
|Pipe to ground `pipe-to-ground`|Siku pipa · lintasan bawah tanah|50|—|—|
|Pump `pump`|Pompa segaris · paksa aliran satu arah, isi gerbong|50|1200 brg/dtk|—|
|Rail `rail`|Dua batang sejajar · jalur kereta|100|—|rail-ramp, production-science-pack|
|Rail ramp `rail-ramp`|Tanjakan rel · pindah elevasi|10|—|—|
|Rail support `rail-support`|Pilar · topang jalur layang|20|—|—|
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
|Refined concrete `refined-concrete`|Ubin halus · jalan cepat|100|—|rail-ramp, rail-support, artillery-wagon|
|Refined hazard concrete `refined-hazard-concrete`|Ubin halus belang · marka jalan cepat|100|—|—|
|Landfill `landfill`|Urukan batu · tutup air dangkal atau danau|100|—|artificial-yumako-soil, artificial-jellynut-soil, agricultural-tower|
|Artificial yumako soil `artificial-yumako-soil`|Tanah tanam · perluas kebun yumako|100|—|overgrowth-yumako-soil|
|Overgrowth yumako soil `overgrowth-yumako-soil`|Tanah subur · perluas habitat yumako lebih jauh|100|—|—|
|Artificial jellynut soil `artificial-jellynut-soil`|Tanah tanam · perluas kebun jellynut|100|—|overgrowth-jellynut-soil|
|Overgrowth jellynut soil `overgrowth-jellynut-soil`|Tanah subur · perluas habitat jellynut lebih jauh|100|—|—|
|Ice platform `ice-platform`|Lempeng es · bangun di laut amonia|100|—|—|
|Foundation `foundation`|Pelat fondasi · tutup lava atau laut minyak|50|—|—|
|Cliff explosives `cliff-explosives`|Paket peledak · bongkar tebing|20|—|—|

## production · 50 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Repair pack `repair-pack`|Perkakas · pulihkan ketahanan bangunan|100|—|—|
|Boiler `boiler`|Ketel bertungku · air menjadi uap|50|3×2|heating-tower|
|Steam engine `steam-engine`|Silinder berpiston · uap menjadi listrik|10|—|—|
|Solar panel `solar-panel`|Panel kotak biru · listrik siang|50|—|solar-panel-equipment|
|Accumulator `accumulator`|Bank sel · simpan energi|50|—|lightning-collector, electromagnetic-science-pack|
|Nuclear reactor `nuclear-reactor`|Blok reaktor · hasilkan panas fisi|10|5×5|—|
|Heat pipe `heat-pipe`|Batang termal · hantarkan panas|50|—|heating-tower|
|Heat exchanger `heat-exchanger`|Unit pipa · panas menjadi uap|50|3×2|—|
|Steam turbine `steam-turbine`|Rotor panjang · listrik dari uap suhu tinggi|10|—|—|
|Fusion reactor `fusion-reactor`|Inti cincin · hasilkan plasma|1|—|—|
|Fusion generator `fusion-generator`|Unit generator · plasma menjadi listrik|5|—|—|
|Burner mining drill `burner-mining-drill`|Bor kecil · tambang dengan bahan bakar|50|2×2|—|
|Electric mining drill `electric-mining-drill`|Bor berlengan · tambang otomatis|50|3×3, 3 slot modul|big-mining-drill|
|Big mining drill `big-mining-drill`|Bor raksasa · cakupan luas, hemat cadangan|20|5×5, 4 slot modul|—|
|Offshore pump `offshore-pump`|Intake tepi pantai · sedot fluida permukaan|20|1×2|—|
|Pumpjack `pumpjack`|Pompa angguk · ekstraksi sumur|20|3×3, 2 slot modul|—|
|Stone furnace `stone-furnace`|Tungku batu · peleburan awal|50|2×2|boiler, burner-mining-drill|
|Steel furnace `steel-furnace`|Tungku logam · peleburan cepat berbahan bakar|50|2×2|—|
|Electric furnace `electric-furnace`|Tungku berkumparan · lebur dengan listrik dan modul|50|3×3, 2 slot modul|production-science-pack|
|Foundry `foundry`|Pabrik tuang · olah logam cair|20|5×5, 4 slot modul|—|
|Recycler `recycler`|Mesin pembongkar · pulihkan sebagian bahan|20|2×4, 4 slot modul|—|
|Agricultural tower `agricultural-tower`|Menara berlengan · tanam dan panen|20|—|—|
|Biochamber `biochamber`|Organ dalam tangki · olah bahan biologis dengan nutrisi|20|3×3, 4 slot modul|—|
|Captive biter spawner `captive-biter-spawner`|Sarang terkendali · hasilkan telur dengan pasokan bioflux|1|5×5, 0 slot modul|—|
|Assembling machine 1 `assembling-machine-1`|Mesin rakit abu · komponen sederhana|50|3×3|assembling-machine-2|
|Assembling machine 2 `assembling-machine-2`|Mesin rakit biru · menerima fluida dan modul|50|3×3, 2 slot modul|assembling-machine-3|
|Assembling machine 3 `assembling-machine-3`|Mesin rakit kuning · perakitan cepat|50|3×3, 4 slot modul|—|
|Oil refinery `oil-refinery`|Kompleks kolom · fraksinasi minyak|10|5×5, 3 slot modul|—|
|Chemical plant `chemical-plant`|Tangki reaksi · kimia dan cracking|10|3×3, 3 slot modul|—|
|Centrifuge `centrifuge`|Rotor hijau · olah isotop|50|3×3, 2 slot modul|—|
|Electromagnetic plant `electromagnetic-plant`|Pabrik berkumparan · produksi elektronik|20|4×4, 5 slot modul|—|
|Cryogenic plant `cryogenic-plant`|Instalasi dingin · proses kriogenik|20|5×5, 8 slot modul|—|
|Lab `lab`|Kubah · konsumsi paket riset|10|3×3, 2 slot modul|biolab|
|Biolab `biolab`|Kubah organik · hemat paket riset di Nauvis|5|5×5, 4 slot modul|—|
|Lightning rod `lightning-rod`|Batang runcing · lindungi area dan tangkap petir|50|—|lightning-collector|
|Lightning collector `lightning-collector`|Menara kolektor · panen petir lebih efisien|20|—|—|
|Heating tower `heating-tower`|Menara pembakar · ubah bahan bakar menjadi panas|20|3×3|—|
|Beacon `beacon`|Pemancar · sebarkan efek modul yang kompatibel|20|—|—|
|Speed module `speed-module`|Chip biru · percepat proses dengan biaya daya|50|—|assembling-machine-3, speed-module-2, power-armor-mk2|
|Speed module 2 `speed-module-2`|Chip biru · percepat proses dengan biaya daya|50|—|speed-module-3|
|Speed module 3 `speed-module-3`|Chip biru · percepat proses dengan biaya daya|50|—|—|
|Efficiency module `efficiency-module`|Chip hijau · kurangi konsumsi energi|50|—|efficiency-module-2, power-armor-mk2|
|Efficiency module 2 `efficiency-module-2`|Chip hijau · kurangi konsumsi energi|50|—|efficiency-module-3|
|Efficiency module 3 `efficiency-module-3`|Chip hijau · kurangi konsumsi energi|50|—|—|
|Productivity module `productivity-module`|Chip merah · tambah hasil pada resep yang mendukung|50|—|productivity-module-2, production-science-pack|
|Productivity module 2 `productivity-module-2`|Chip merah · tambah hasil pada resep yang mendukung|50|—|productivity-module-3|
|Productivity module 3 `productivity-module-3`|Chip merah · tambah hasil pada resep yang mendukung|50|—|—|
|Quality module `quality-module`|Chip kualitas · peluang mutu naik dengan penalti kecepatan|50|—|quality-module-2|
|Quality module 2 `quality-module-2`|Chip kualitas · peluang mutu naik dengan penalti kecepatan|50|—|quality-module-3|
|Quality module 3 `quality-module-3`|Chip kualitas · peluang mutu naik dengan penalti kecepatan|50|—|—|

## intermediate-products · 83 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Wood `wood`|Gelondong · tiang dan bahan bakar|100|—|wooden-chest, small-electric-pole, wood-processing|
|Coal `coal`|Bongkah hitam · panas dan plastik|50|—|simple-coal-liquefaction, coal-liquefaction, coal-liquefaction-steam-165|
|Stone `stone`|Batu kelabu · bata dan rel|50|—|rail, stone-brick, landfill|
|Iron ore `iron-ore`|Bongkah biru kelabu · sumber besi|50|—|concrete, iron-plate, molten-iron|
|Copper ore `copper-ore`|Bongkah jingga · sumber tembaga|50|—|copper-plate, molten-copper|
|Uranium ore `uranium-ore`|Mineral hijau · sumber isotop|50|—|uranium-processing|
|Raw fish `raw-fish`|Ikan · pemulihan kesehatan|100|—|spidertron, spoilage, fish-breeding|
|Ice `ice`|Kristal es · sumber air|50|—|ice-platform, ice-melting, space-science-pack|
|Iron plate `iron-plate`|Pelat perak · komponen mekanis|100|—|iron-chest, storage-tank, transport-belt|
|Copper plate `copper-plate`|Pelat jingga · kabel dan elektronik|100|—|solar-panel, nuclear-reactor, heat-pipe|
|Steel plate `steel-plate`|Balok baja · struktur berat|100|—|steel-chest, storage-tank, medium-electric-pole|
|Solid fuel `solid-fuel`|Kubus gelap · bahan bakar padat|50|—|rocket-fuel, ammonia-rocket-fuel, fluoroketone|
|Plastic bar `plastic-bar`|Batang putih · sirkuit dan struktur ringan|100|—|advanced-circuit, low-density-structure, casting-low-density-structure|
|Sulfur `sulfur`|Kristal kuning · asam dan peledak|50|—|sulfuric-acid, explosives, coal-synthesis|
|Battery `battery`|Sel silinder · penyimpanan energi dan robot|200|—|accumulator, flying-robot-frame, supercapacitor|
|Explosives `explosives`|Bundel batang · bahan amunisi|50|—|cliff-explosives, cannon-shell, explosive-cannon-shell|
|Carbon `carbon`|Butir gelap · bahan industri dan propelan|50|—|coal-synthesis, tungsten-carbide, carbon-fiber|
|Water barrel `water-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-water-barrel|
|Crude oil barrel `crude-oil-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-crude-oil-barrel|
|Petroleum gas barrel `petroleum-gas-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-petroleum-gas-barrel|
|Light oil barrel `light-oil-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-light-oil-barrel|
|Heavy oil barrel `heavy-oil-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-heavy-oil-barrel|
|Lubricant barrel `lubricant-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-lubricant-barrel|
|Sulfuric acid barrel `sulfuric-acid-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-sulfuric-acid-barrel|
|Fluoroketone (Hot) barrel `fluoroketone-hot-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-fluoroketone-hot-barrel|
|Fluoroketone (Cold) barrel `fluoroketone-cold-barrel`|Drum bertanda fluida · pindahkan isi lewat logistik barang lalu kembalikan drum|10|—|empty-fluoroketone-cold-barrel|
|Iron gear wheel `iron-gear-wheel`|Roda bergigi · transmisi dan mesin|100|—|transport-belt, fast-transport-belt, express-transport-belt|
|Iron stick `iron-stick`|Batang lurus · rel dan tiang|100|—|medium-electric-pole, big-electric-pole, rail|
|Copper cable `copper-cable`|Gulungan tembaga · jalur konduktif sirkuit|200|—|small-electric-pole, medium-electric-pole, big-electric-pole|
|Barrel `barrel`|Drum kosong · kemasan berulang|10|—|cliff-explosives, water-barrel, crude-oil-barrel|
|Electronic circuit `electronic-circuit`|Papan hijau · kontrol dasar|200|—|splitter, fast-splitter, inserter|
|Advanced circuit `advanced-circuit`|Papan merah · elektronik lanjutan|200|—|express-splitter, bulk-inserter, substation|
|Processing unit `processing-unit`|Papan biru · komputasi tingkat tinggi|100|—|turbo-splitter, stack-inserter, artillery-wagon|
|Engine unit `engine-unit`|Blok piston · penggerak kendaraan|50|—|pump, locomotive, artillery-wagon|
|Electric engine unit `electric-engine-unit`|Motor listrik · penggerak robot|50|—|big-mining-drill, flying-robot-frame, rocket-silo|
|Flying robot frame `flying-robot-frame`|Rangka terbang · badan drone|50|—|logistic-robot, construction-robot, utility-science-pack|
|Low density structure `low-density-structure`|Rangka berongga · konstruksi ringan|50|—|utility-science-pack, rocket-part, cargo-bay|
|Rocket fuel `rocket-fuel`|Bundel propelan · peluncuran roket|20|—|nuclear-fuel, rocket-part|
|Uranium-235 `uranium-235`|Butiran hijau terang · isotop fisil|100|—|captive-biter-spawner, biolab, uranium-fuel-cell|
|Uranium-238 `uranium-238`|Butiran hijau gelap · bahan sel dan amunisi|100|—|uranium-fuel-cell, kovarex-enrichment-process, uranium-rounds-magazine|
|Uranium fuel cell `uranium-fuel-cell`|Batang bahan bakar · suplai reaktor|50|—|depleted-uranium-fuel-cell, fission-reactor-equipment|
|Depleted uranium fuel cell `depleted-uranium-fuel-cell`|Batang bekas · proses ulang uranium|50|—|nuclear-fuel-reprocessing|
|Nuclear fuel `nuclear-fuel`|Kapsul energi · bahan bakar kendaraan|1|—|—|
|Calcite `calcite`|Batuan putih · fluks peleburan|50|—|cliff-explosives, simple-coal-liquefaction, acid-neutralisation|
|Tungsten ore `tungsten-ore`|Bijih gelap · sumber tungsten|50|—|tungsten-carbide, tungsten-plate|
|Tungsten carbide `tungsten-carbide`|Butiran karbida · komponen tahan panas|50|—|big-mining-drill, foundry, speed-module-3|
|Tungsten plate `tungsten-plate`|Pelat gelap · industri metalurgi|50|—|turbo-transport-belt, turbo-underground-belt, turbo-splitter|
|Scrap `scrap`|Rongsokan campur · daur ulang menjadi banyak produk|50|—|—|
|Holmium ore `holmium-ore`|Mineral merah muda · larutkan untuk ekstraksi|50|—|holmium-solution|
|Holmium plate `holmium-plate`|Pelat merah muda · elektronik khusus|100|—|electromagnetic-plant, superconductor, supercapacitor|
|Superconductor `superconductor`|Kawat khusus · komponen elektromagnetik|200|—|fusion-reactor, fusion-generator, cryogenic-plant|
|Supercapacitor `supercapacitor`|Sel kapasitor · penyimpanan muatan|100|—|lightning-collector, electromagnetic-science-pack, tesla-ammo|
|Yumako seed `yumako-seed`|Biji buah · tanam yumako|10|—|artificial-yumako-soil, overgrowth-yumako-soil, yumako-tree|
|Jellynut seed `jellynut-seed`|Biji kacang · tanam jellynut|10|—|artificial-jellynut-soil, overgrowth-jellynut-soil, jellystem|
|Yumako `yumako`|Buah merah · bubur dan benih|50|—|yumako-processing, yumako-spoil|
|Jellynut `jellynut`|Buah kenyal · jeli dan benih|50|—|jellynut-processing, jellynut-spoil|
|Iron bacteria `iron-bacteria`|Koloni mikroba · membusuk menjadi bijih besi|50|—|iron-ore, iron-bacteria-cultivation|
|Copper bacteria `copper-bacteria`|Koloni mikroba · membusuk menjadi bijih tembaga|50|—|copper-ore, copper-bacteria-cultivation|
|Spoilage `spoilage`|Gumpalan busuk · pulihkan nutrisi atau bakar|200|—|overgrowth-yumako-soil, overgrowth-jellynut-soil, agricultural-tower|
|Nutrients `nutrients`|Butiran organik · tenaga biochamber|100|—|artificial-yumako-soil, artificial-jellynut-soil, biochamber|
|Bioflux `bioflux`|Campuran hayati · pakan sarang dan bioproses|100|—|iron-bacteria-cultivation, copper-bacteria-cultivation, nutrients-from-bioflux|
|Yumako mash `yumako-mash`|Bubur buah · bahan bioflux|100|—|copper-bacteria, nutrients-from-yumako-mash, yumako-mash-spoil|
|Jelly `jelly`|Gel buah · bahan bioflux|100|—|stack-inserter, iron-bacteria, jelly-spoil|
|Carbon fiber `carbon-fiber`|Anyaman hitam · struktur lanjut|100|—|stack-inserter, foundation, quantum-processor|
|Biter egg `biter-egg`|Telur sarang · bahan biolab, bisa menetas|100|—|overgrowth-yumako-soil, overgrowth-jellynut-soil, captive-biter-spawner|
|Pentapod egg `pentapod-egg`|Telur alien · riset pertanian, bisa menetas|20|—|biochamber, pentapod-egg, agricultural-science-pack|
|Tree seed `tree-seed`|Benih · penghijauan|10|—|tree-plant|
|Lithium `lithium`|Garam litium · bahan pelat|50|—|fluoroketone, lithium-plate|
|Lithium plate `lithium-plate`|Pelat ringan · komponen kriogenik|100|—|foundation, cryogenic-plant, quantum-processor|
|Quantum processor `quantum-processor`|Chip kompleks · komputasi lanjut|100|—|fusion-reactor, fusion-generator, promethium-science-pack|
|Fusion power cell `fusion-power-cell`|Sel reaktor · suplai fusi|50|—|fusion-reactor-equipment|
|Automation science pack `automation-science-pack`|Botol merah · riset otomasi|200|—|—|
|Logistic science pack `logistic-science-pack`|Botol hijau · riset logistik|200|—|—|
|Military science pack `military-science-pack`|Botol abu · riset militer|200|—|—|
|Chemical science pack `chemical-science-pack`|Botol biru · riset kimia|200|—|—|
|Production science pack `production-science-pack`|Botol ungu · riset produksi|200|—|—|
|Utility science pack `utility-science-pack`|Botol kuning · riset utilitas|200|—|—|
|Space science pack `space-science-pack`|Botol putih · riset angkasa|200|—|—|
|Metallurgic science pack `metallurgic-science-pack`|Botol metalurgi · riset Vulcanus|200|—|—|
|Agricultural science pack `agricultural-science-pack`|Botol pertanian · riset Gleba, mudah rusak|200|—|agricultural-science-pack-spoil|
|Electromagnetic science pack `electromagnetic-science-pack`|Botol elektromagnetik · riset Fulgora|200|—|—|
|Cryogenic science pack `cryogenic-science-pack`|Botol kriogenik · riset Aquilo|200|—|—|
|Promethium science pack `promethium-science-pack`|Botol promethium · produktivitas riset|200|—|—|

## space · 13 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Rocket silo `rocket-silo`|Silo berpintu · rakit dan luncurkan roket|1|9×9, 4 slot modul|—|
|Rocket part `rocket-part`|Segmen roket · progres internal silo|5|—|—|
|Cargo landing pad `cargo-landing-pad`|Landasan · terima kiriman dari orbit|1|—|—|
|Space platform foundation `space-platform-foundation`|Ubin logam · perluas platform|100|—|space-platform-starter-pack|
|Cargo bay `cargo-bay`|Modul kargo · perluas penyimpanan hub atau landasan|10|—|—|
|Asteroid collector `asteroid-collector`|Lengan panjang · tangkap pecahan asteroid|10|—|—|
|Crusher `crusher`|Penggiling · pecah asteroid|10|2×3, 2 slot modul|—|
|Thruster `thruster`|Nosel · dorong platform|10|—|—|
|Space platform starter pack `space-platform-starter-pack`|Paket hub · mulai platform orbital|1|—|—|
|Metallic asteroid chunk `metallic-asteroid-chunk`|Batu metalik · sumber besi|1|—|metallic-asteroid-crushing, metallic-asteroid-reprocessing, advanced-metallic-asteroid-crushing|
|Carbonic asteroid chunk `carbonic-asteroid-chunk`|Batu karbon · sumber karbon|1|—|carbonic-asteroid-crushing, carbonic-asteroid-reprocessing, advanced-carbonic-asteroid-crushing|
|Oxide asteroid chunk `oxide-asteroid-chunk`|Batu es · sumber es|1|—|oxide-asteroid-crushing, oxide-asteroid-reprocessing, advanced-oxide-asteroid-crushing|
|Promethium asteroid chunk `promethium-asteroid-chunk`|Batu promethium · riset akhir|1|—|promethium-science-pack|

## combat · 64 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Submachine gun `submachine-gun`|Senapan ringkas · tembakan otomatis|5|—|—|
|Railgun `railgun`|Senjata rel · tembakan lurus berdaya tinggi|1|—|—|
|Tesla gun `teslagun`|Senjata kumparan · sambaran berantai|5|—|tesla-turret|
|Shotgun `shotgun`|Senapan sebar · serang kerumunan|5|—|—|
|Combat shotgun `combat-shotgun`|Senapan sebar berat · tembakan cepat|5|—|—|
|Rocket launcher `rocket-launcher`|Peluncur tabung · serangan roket|5|—|rocket-turret|
|Flamethrower `flamethrower`|Nosel api · bakar area|5|—|—|
|Firearm magazine `firearm-magazine`|Magasin standar · senjata dan turret|100|—|piercing-rounds-magazine|
|Piercing rounds magazine `piercing-rounds-magazine`|Magasin merah · kerusakan lebih tinggi|100|—|military-science-pack, uranium-rounds-magazine, defender-capsule|
|Uranium rounds magazine `uranium-rounds-magazine`|Magasin hijau · amunisi lanjut|100|—|—|
|Shotgun shells `shotgun-shell`|Selongsong · peluru sebar|100|—|piercing-shotgun-shell|
|Piercing shotgun shells `piercing-shotgun-shell`|Selongsong khusus · sebar berdaya tinggi|100|—|—|
|Cannon shell `cannon-shell`|Proyektil tank · tembak langsung|100|—|uranium-cannon-shell|
|Explosive cannon shell `explosive-cannon-shell`|Proyektil tank · ledakan area|100|—|explosive-uranium-cannon-shell|
|Uranium cannon shell `uranium-cannon-shell`|Proyektil uranium · hantaman berat|100|—|—|
|Explosive uranium cannon shell `explosive-uranium-cannon-shell`|Proyektil uranium · ledakan berat|100|—|—|
|Artillery shell `artillery-shell`|Peluru artileri · serang sarang jauh|1|—|—|
|Rocket `rocket`|Roket · tembakan terarah|100|—|explosive-rocket|
|Explosive rocket `explosive-rocket`|Roket peledak · kerusakan area|100|—|—|
|Atomic bomb `atomic-bomb`|Hulu ledak · ledakan area sangat luas|10|—|—|
|Capture bot rocket `capture-robot-rocket`|Roket robot · tangkap sarang|10|—|captive-biter-spawner, biolab|
|Flamethrower ammo `flamethrower-ammo`|Tangki kecil · suplai penyembur genggam|100|—|—|
|Railgun ammo `railgun-ammo`|Proyektil rel · suplai railgun|10|—|—|
|Tesla ammo `tesla-ammo`|Sel listrik · suplai teslagun|100|—|—|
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
|Power armor MK2 `power-armor-mk2`|Baju bertenaga lanjut · grid luas|1|—|mech-armor|
|Mech armor `mech-armor`|Baju mekanis · terbang melewati penghalang|1|—|—|
|Portable solar panel `solar-panel-equipment`|Panel mini · suplai grid siang|20|—|—|
|Portable fission reactor `fission-reactor-equipment`|Reaktor mini · daya grid stabil|20|—|spidertron, fusion-reactor-equipment|
|Portable fusion reactor `fusion-reactor-equipment`|Reaktor fusi mini · daya grid tinggi|20|—|—|
|Personal battery `battery-equipment`|Sel portabel · cadangan energi grid|20|—|battery-mk2-equipment|
|Personal battery MK2 `battery-mk2-equipment`|Sel portabel · cadangan energi grid|20|—|battery-mk3-equipment|
|Personal battery MK3 `battery-mk3-equipment`|Sel portabel · cadangan energi grid|20|—|—|
|Belt immunity equipment `belt-immunity-equipment`|Modul sepatu · tahan gerakan sabuk|20|—|—|
|Exoskeleton `exoskeleton-equipment`|Rangka kaki · tambah kecepatan|20|—|spidertron|
|Personal roboport `personal-roboport-equipment`|Hanggar mini · robot konstruksi pribadi|20|—|personal-roboport-mk2-equipment|
|Personal roboport MK2 `personal-roboport-mk2-equipment`|Hanggar mini · robot konstruksi pribadi|20|—|—|
|Nightvision `night-vision-equipment`|Kacamata · penglihatan malam|20|—|—|
|Toolbelt equipment `toolbelt-equipment`|Sabuk alat · tambah inventaris|20|—|—|
|Energy shield `energy-shield-equipment`|Generator perisai · serap kerusakan dengan energi|20|—|energy-shield-mk2-equipment|
|Energy shield MK2 `energy-shield-mk2-equipment`|Generator perisai · serap kerusakan dengan energi|20|—|—|
|Personal laser defense `personal-laser-defense-equipment`|Laser mini · pertahanan otomatis|20|—|—|
|Discharge defense `discharge-defense-equipment`|Koil pelepas · dorong musuh lewat aktivasi|20|—|—|
|Wall `stone-wall`|Dinding batu · tahan serangan|100|—|military-science-pack, gate|
|Gate `gate`|Pintu geser · akses otomatis|50|—|—|
|Radar `radar`|Antena putar · pantau peta|50|—|spidertron, artillery-shell|
|Land mine `land-mine`|Cakram ranjau · ledakan saat musuh dekat|100|—|—|
|Gun turret `gun-turret`|Menara senapan · pertahanan bermagasin|50|—|—|
|Laser turret `laser-turret`|Menara laser · gunakan listrik|50|—|personal-laser-defense-equipment, discharge-defense-equipment|
|Flamethrower turret `flamethrower-turret`|Menara nosel · bakar area dengan minyak|50|—|—|
|Artillery turret `artillery-turret`|Meriam besar · serangan strategis|10|—|—|
|Rocket turret `rocket-turret`|Menara roket · lawan sasaran berat|10|—|spidertron|
|Tesla turret `tesla-turret`|Menara koil · serangan berantai|10|—|—|
|Railgun turret `railgun-turret`|Menara rel · tembus sasaran segaris|10|—|—|

## fluids · 22 

|Nama dan ID|Bentuk atau jenis · fungsi|Stack|Parameter pilihan|Dipakai di|
|---|---|---:|---|---|
|Water `water`|Air · pendinginan, uap dan kimia|—|—|concrete, refined-concrete, overgrowth-yumako-soil|
|Steam (500°C) `steam`|Uap · pembangkit dan proses termal|—|—|coal-liquefaction, steam-condensation|
|Steam (165°C) `steam-165`|Uap · pembangkit dan proses termal|—|—|coal-liquefaction-steam-165, steam-condensation-steam-165|
|Crude oil `crude-oil`|Minyak mentah · bahan kilang|—|—|basic-oil-processing, advanced-oil-processing, crude-oil-barrel|
|Petroleum gas `petroleum-gas`|Gas minyak · plastik dan sulfur|—|—|solid-fuel-from-petroleum-gas, plastic-bar, sulfur|
|Light oil `light-oil`|Minyak ringan · propelan dan cracking|—|—|light-oil-cracking, solid-fuel-from-light-oil, light-oil-barrel|
|Heavy oil `heavy-oil`|Minyak berat · pelumas dan cracking|—|—|coal-liquefaction, coal-liquefaction-steam-165, heavy-oil-cracking|
|Lubricant `lubricant`|Pelumas · motor dan sabuk cepat tingkat lanjut|—|—|express-transport-belt, turbo-transport-belt, express-underground-belt|
|Sulfuric acid `sulfuric-acid`|Asam · baterai, chip dan tambang uranium|—|—|simple-coal-liquefaction, acid-neutralisation, battery|
|Thruster fuel `thruster-fuel`|Bahan bakar · dorongan platform|—|—|—|
|Thruster oxidizer `thruster-oxidizer`|Oksidator · pasangan bahan bakar pendorong|—|—|—|
|Lava `lava`|Lava · sumber logam dan batu|—|—|molten-iron-from-lava, molten-copper-from-lava|
|Molten iron `molten-iron`|Besi cair · pengecoran|—|—|casting-pipe, casting-pipe-to-ground, big-mining-drill|
|Molten copper `molten-copper`|Tembaga cair · pengecoran|—|—|casting-copper, casting-low-density-structure, casting-copper-cable|
|Holmium solution `holmium-solution`|Larutan holmium · pelat dan elektrolit|—|—|holmium-plate, electrolyte, electromagnetic-science-pack|
|Electrolyte `electrolyte`|Elektrolit · superkapasitor|—|—|lightning-collector, supercapacitor, electromagnetic-science-pack|
|Ammoniacal solution `ammoniacal-solution`|Larutan amonia · pisahkan air dan amonia|—|—|ammoniacal-solution-separation|
|Ammonia `ammonia`|Amonia · proses dingin dan bahan bakar|—|—|ice-platform, solid-fuel-from-ammonia, ammonia-rocket-fuel|
|Fluorine `fluorine`|Fluorin · rantai fluoroketon|—|—|fluoroketone|
|Fluoroketone (Hot) `fluoroketone-hot`|Fluoroketon panas · dinginkan kembali|—|—|fluoroketone-hot-barrel, fluoroketone-cooling|
|Fluoroketone (Cold) `fluoroketone-cold`|Fluoroketon dingin · pendingin fusi|—|—|foundation, captive-biter-spawner, fluoroketone-cold-barrel|
|Lithium brine `lithium-brine`|Air garam litium · ekstraksi litium|—|—|lithium|

## Proses

Angka mengikuti model kalkulator. Waktu dalam detik sebelum pengaruh mesin. Hasil pecahan bisa berupa nilai harapan. Proses mencakup ekstraksi, konversi dan operasi khusus. Daftar produsen mengikuti model dan tidak menentukan bisa tidaknya crafting manual. Periksa kondisi planet, suhu, produktivitas bawaan dan peluang hasil di game.

|ID proses|Masuk|Keluar|Detik|Produsen|
|---|---|---|---:|---|
|wooden-chest|2 wood|1 wooden-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|iron-chest|8 iron-plate|1 iron-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steel-chest|8 steel-plate|1 steel-chest|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|storage-tank|20 iron-plate, 5 steel-plate|1 storage-tank|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|transport-belt|1 iron-plate, 1 iron-gear-wheel|2 transport-belt|0.5|foundry, assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-transport-belt|5 iron-gear-wheel, 1 transport-belt|1 fast-transport-belt|0.5|foundry, assembling-machine-1, assembling-machine-2, assembling-machine-3|
|express-transport-belt|10 iron-gear-wheel, 1 fast-transport-belt, 20 lubricant|1 express-transport-belt|0.5|foundry, assembling-machine-2, assembling-machine-3|
|turbo-transport-belt|5 tungsten-plate, 1 express-transport-belt, 20 lubricant|1 turbo-transport-belt|0.5|foundry|
|underground-belt|10 iron-plate, 5 transport-belt|2 underground-belt|1|foundry, assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-underground-belt|40 iron-gear-wheel, 2 underground-belt|2 fast-underground-belt|2|foundry, assembling-machine-1, assembling-machine-2, assembling-machine-3|
|express-underground-belt|80 iron-gear-wheel, 2 fast-underground-belt, 40 lubricant|2 express-underground-belt|2|foundry, assembling-machine-2, assembling-machine-3|
|turbo-underground-belt|40 tungsten-plate, 2 express-underground-belt, 40 lubricant|2 turbo-underground-belt|2|foundry|
|splitter|5 electronic-circuit, 5 iron-plate, 4 transport-belt|1 splitter|1|foundry, assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-splitter|1 splitter, 10 iron-gear-wheel, 10 electronic-circuit|1 fast-splitter|2|foundry, assembling-machine-1, assembling-machine-2, assembling-machine-3|
|express-splitter|1 fast-splitter, 10 iron-gear-wheel, 10 advanced-circuit, 80 lubricant|1 express-splitter|2|foundry, assembling-machine-2, assembling-machine-3|
|turbo-splitter|1 express-splitter, 15 tungsten-plate, 2 processing-unit, 80 lubricant|1 turbo-splitter|2|foundry|
|burner-inserter|1 iron-plate, 1 iron-gear-wheel|1 burner-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|inserter|1 electronic-circuit, 1 iron-gear-wheel, 1 iron-plate|1 inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|long-handed-inserter|1 iron-gear-wheel, 1 iron-plate, 1 inserter|1 long-handed-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fast-inserter|2 electronic-circuit, 2 iron-plate, 1 inserter|1 fast-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|bulk-inserter|15 iron-gear-wheel, 15 electronic-circuit, 1 advanced-circuit, 1 fast-inserter|1 bulk-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|stack-inserter|1 bulk-inserter, 1 processing-unit, 2 carbon-fiber, 10 jelly|1 stack-inserter|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|small-electric-pole|1 wood, 2 copper-cable|2 small-electric-pole|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|medium-electric-pole|4 iron-stick, 2 steel-plate, 2 copper-cable|1 medium-electric-pole|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|big-electric-pole|8 iron-stick, 5 steel-plate, 4 copper-cable|1 big-electric-pole|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|substation|10 steel-plate, 5 advanced-circuit, 6 copper-cable|1 substation|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|pipe|1 iron-plate|1 pipe|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|pipe-to-ground|10 pipe, 5 iron-plate|2 pipe-to-ground|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|casting-pipe|10 molten-iron|1 pipe|1|foundry|
|casting-pipe-to-ground|50 molten-iron, 10 pipe|2 pipe-to-ground|1|foundry|
|pump|1 engine-unit, 1 steel-plate, 1 pipe|1 pump|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail|1 stone, 1 iron-stick, 1 steel-plate|2 rail|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail-ramp|100 refined-concrete, 8 rail, 10 steel-plate|1 rail-ramp|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail-support|20 refined-concrete, 10 steel-plate|1 rail-support|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|train-stop|5 electronic-circuit, 6 iron-plate, 6 iron-stick, 3 steel-plate|1 train-stop|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail-signal|1 electronic-circuit, 5 iron-plate|1 rail-signal|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rail-chain-signal|1 electronic-circuit, 5 iron-plate|1 rail-chain-signal|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|locomotive|20 engine-unit, 10 electronic-circuit, 30 steel-plate|1 locomotive|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cargo-wagon|10 iron-gear-wheel, 20 iron-plate, 20 steel-plate|1 cargo-wagon|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fluid-wagon|10 iron-gear-wheel, 16 steel-plate, 8 pipe, 1 storage-tank|1 fluid-wagon|1.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|artillery-wagon|60 engine-unit, 60 tungsten-plate, 60 refined-concrete, 40 iron-gear-wheel, 10 processing-unit|1 artillery-wagon|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|car|8 engine-unit, 20 iron-plate, 5 steel-plate|1 car|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|tank|32 engine-unit, 50 steel-plate, 15 iron-gear-wheel, 10 advanced-circuit|1 tank|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|spidertron|4 exoskeleton-equipment, 2 fission-reactor-equipment, 1 rocket-turret, 2 radar, 1 raw-fish|1 spidertron|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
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
|stone-brick-recycling|1 stone-brick|0.25 stone-brick|0.2|recycler|
|stone-wall-recycling|1 stone-wall|1.25 stone-brick|0.03125|recycler|
|concrete|5 stone-brick, 1 iron-ore, 100 water|10 concrete|10|assembling-machine-2, assembling-machine-3|
|hazard-concrete-recycling|1 hazard-concrete|0.25 concrete|0.015625|recycler|
|hazard-concrete|10 concrete|10 hazard-concrete|0.25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|refined-concrete|20 concrete, 8 iron-stick, 1 steel-plate, 100 water|10 refined-concrete|15|assembling-machine-2, assembling-machine-3|
|refined-hazard-concrete-recycling|1 refined-hazard-concrete|0.25 refined-concrete|0.015625|recycler|
|refined-hazard-concrete|10 refined-concrete|10 refined-hazard-concrete|0.25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|landfill|50 stone|1 landfill|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|landfill-recycling|1 landfill|0.25 landfill|0.03125|recycler|
|artificial-yumako-soil|2 yumako-seed, 50 nutrients, 5 landfill|10 artificial-yumako-soil|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|overgrowth-yumako-soil|2 artificial-yumako-soil, 5 yumako-seed, 10 biter-egg, 50 spoilage, 100 water|1 overgrowth-yumako-soil|10|assembling-machine-2, assembling-machine-3|
|artificial-jellynut-soil|2 jellynut-seed, 50 nutrients, 5 landfill|10 artificial-jellynut-soil|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|overgrowth-jellynut-soil|2 artificial-jellynut-soil, 5 jellynut-seed, 10 biter-egg, 50 spoilage, 100 water|1 overgrowth-jellynut-soil|10|assembling-machine-2, assembling-machine-3|
|ice-platform|400 ammonia, 50 ice|1 ice-platform|30|assembling-machine-2, assembling-machine-3|
|foundation|4 tungsten-plate, 4 lithium-plate, 4 carbon-fiber, 20 stone, 20 fluoroketone-cold|1 foundation|30|assembling-machine-2, assembling-machine-3|
|cliff-explosives|10 explosives, 10 calcite, 1 grenade, 1 barrel|1 cliff-explosives|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|repair-pack|2 electronic-circuit, 2 iron-gear-wheel|1 repair-pack|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|boiler|1 stone-furnace, 4 pipe|1 boiler|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steam-engine|8 iron-gear-wheel, 5 pipe, 10 iron-plate|1 steam-engine|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|solar-panel|5 steel-plate, 15 electronic-circuit, 5 copper-plate|1 solar-panel|10|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|accumulator|2 iron-plate, 5 battery|1 accumulator|10|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|nuclear-reactor|500 concrete, 500 steel-plate, 500 advanced-circuit, 500 copper-plate|1 nuclear-reactor|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|heat-pipe|10 steel-plate, 20 copper-plate|1 heat-pipe|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|heat-exchanger|10 steel-plate, 100 copper-plate, 10 pipe|1 heat-exchanger|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steam-turbine|50 iron-gear-wheel, 50 copper-plate, 20 pipe|1 steam-turbine|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fusion-reactor|200 tungsten-plate, 200 superconductor, 250 quantum-processor|1 fusion-reactor|60|cryogenic-plant|
|fusion-generator|100 tungsten-plate, 100 superconductor, 50 quantum-processor|1 fusion-generator|30|cryogenic-plant|
|burner-mining-drill|3 iron-gear-wheel, 1 stone-furnace, 3 iron-plate|1 burner-mining-drill|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electric-mining-drill|3 electronic-circuit, 5 iron-gear-wheel, 10 iron-plate|1 electric-mining-drill|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|big-mining-drill|1 electric-mining-drill, 200 molten-iron, 20 tungsten-carbide, 10 electric-engine-unit, 10 advanced-circuit|1 big-mining-drill|30|foundry|
|offshore-pump|3 pipe, 2 iron-gear-wheel|1 offshore-pump|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|pumpjack|5 steel-plate, 10 iron-gear-wheel, 5 electronic-circuit, 10 pipe|1 pumpjack|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|stone-furnace|5 stone|1 stone-furnace|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|steel-furnace|6 steel-plate, 10 stone-brick|1 steel-furnace|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electric-furnace|10 steel-plate, 5 advanced-circuit, 10 stone-brick|1 electric-furnace|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|foundry|50 tungsten-carbide, 50 steel-plate, 30 electronic-circuit, 20 refined-concrete, 20 lubricant|1 foundry|10|foundry, assembling-machine-2, assembling-machine-3|
|recycler|6 processing-unit, 20 steel-plate, 40 iron-gear-wheel, 20 concrete|1 recycler|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|agricultural-tower|10 steel-plate, 3 electronic-circuit, 20 spoilage, 1 landfill|1 agricultural-tower|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|biochamber|5 nutrients, 1 pentapod-egg, 20 iron-plate, 5 electronic-circuit, 1 landfill|1 biochamber|20|biochamber, assembling-machine-2, assembling-machine-3|
|captive-biter-spawner|10 biter-egg, 1 capture-robot-rocket, 15 uranium-235, 100 fluoroketone-cold|1 captive-biter-spawner|10|cryogenic-plant|
|captive-biter-spawner-recycling|1 captive-biter-spawner|0.25 captive-biter-spawner|0.625|recycler|
|assembling-machine-1|3 electronic-circuit, 5 iron-gear-wheel, 9 iron-plate|1 assembling-machine-1|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|assembling-machine-2|2 steel-plate, 3 electronic-circuit, 5 iron-gear-wheel, 1 assembling-machine-1|1 assembling-machine-2|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|assembling-machine-3|2 assembling-machine-2, 4 speed-module|1 assembling-machine-3|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|oil-refinery|15 steel-plate, 10 iron-gear-wheel, 10 stone-brick, 10 electronic-circuit, 10 pipe|1 oil-refinery|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|chemical-plant|5 steel-plate, 5 iron-gear-wheel, 5 electronic-circuit, 5 pipe|1 chemical-plant|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|centrifuge|100 concrete, 50 steel-plate, 100 advanced-circuit, 100 iron-gear-wheel|1 centrifuge|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electromagnetic-plant|150 holmium-plate, 50 steel-plate, 50 processing-unit, 50 refined-concrete|1 electromagnetic-plant|10|assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|cryogenic-plant|40 refined-concrete, 20 superconductor, 20 processing-unit, 20 lithium-plate|1 cryogenic-plant|10|assembling-machine-2, assembling-machine-3, cryogenic-plant|
|lab|10 electronic-circuit, 10 iron-gear-wheel, 4 transport-belt|1 lab|2|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|biolab|1 lab, 10 biter-egg, 25 refined-concrete, 2 capture-robot-rocket, 3 uranium-235|1 biolab|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|biolab-recycling|1 biolab|0.25 biolab|0.625|recycler|
|lightning-rod|12 copper-cable, 8 steel-plate, 4 stone-brick|1 lightning-rod|5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|lightning-collector|1 lightning-rod, 8 supercapacitor, 1 accumulator, 80 electrolyte|1 lightning-collector|5|electromagnetic-plant|
|heating-tower|2 boiler, 5 heat-pipe, 20 concrete|1 heating-tower|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|beacon|20 electronic-circuit, 20 advanced-circuit, 10 steel-plate, 10 copper-cable|1 beacon|15|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|speed-module|5 advanced-circuit, 5 electronic-circuit|1 speed-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|speed-module-2|4 speed-module, 5 advanced-circuit, 5 processing-unit|1 speed-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|speed-module-3|4 speed-module-2, 5 advanced-circuit, 5 processing-unit, 1 tungsten-carbide|1 speed-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|efficiency-module|5 advanced-circuit, 5 electronic-circuit|1 efficiency-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|efficiency-module-2|4 efficiency-module, 5 advanced-circuit, 5 processing-unit|1 efficiency-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|efficiency-module-3|4 efficiency-module-2, 5 advanced-circuit, 5 processing-unit, 5 spoilage|1 efficiency-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|productivity-module|5 advanced-circuit, 5 electronic-circuit|1 productivity-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|productivity-module-2|4 productivity-module, 5 advanced-circuit, 5 processing-unit|1 productivity-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|productivity-module-3|4 productivity-module-2, 5 advanced-circuit, 5 processing-unit, 1 biter-egg|1 productivity-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|quality-module|5 electronic-circuit, 5 advanced-circuit|1 quality-module|15|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|quality-module-2|4 quality-module, 5 advanced-circuit, 5 processing-unit|1 quality-module-2|30|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|quality-module-3|4 quality-module-2, 5 advanced-circuit, 5 processing-unit, 1 superconductor|1 quality-module-3|60|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|basic-oil-processing|100 crude-oil|45 petroleum-gas|5|oil-refinery|
|advanced-oil-processing|50 water, 100 crude-oil|25 heavy-oil, 45 light-oil, 55 petroleum-gas|5|oil-refinery|
|simple-coal-liquefaction|10 coal, 2 calcite, 25 sulfuric-acid|50 heavy-oil|5|oil-refinery|
|coal-liquefaction|10 coal, 25 heavy-oil, 50 steam|90 heavy-oil, 20 light-oil, 10 petroleum-gas|5|oil-refinery|
|coal-liquefaction-steam-165|10 coal, 25 heavy-oil, 50 steam-165|90 heavy-oil, 20 light-oil, 10 petroleum-gas|5|oil-refinery|
|heavy-oil-cracking|30 water, 40 heavy-oil|30 light-oil|2|biochamber, chemical-plant|
|light-oil-cracking|30 water, 30 light-oil|20 petroleum-gas|2|biochamber, chemical-plant|
|solid-fuel-from-petroleum-gas|20 petroleum-gas|1 solid-fuel|1|chemical-plant|
|solid-fuel-from-light-oil|10 light-oil|1 solid-fuel|1|chemical-plant|
|solid-fuel-from-heavy-oil|20 heavy-oil|1 solid-fuel|1|chemical-plant|
|lubricant|10 heavy-oil|10 lubricant|1|chemical-plant|
|sulfuric-acid|5 sulfur, 1 iron-plate, 100 water|50 sulfuric-acid|1|chemical-plant, cryogenic-plant|
|acid-neutralisation|1 calcite, 1000 sulfuric-acid|10000 steam|5|chemical-plant, cryogenic-plant|
|steam-condensation|1000 steam|90 water|1|chemical-plant, cryogenic-plant|
|steam-condensation-steam-165|1000 steam-165|90 water|1|chemical-plant, cryogenic-plant|
|ice-melting|1 ice|20 water|1|chemical-plant|
|wood-recycling|1 wood|0.25 wood|0.03125|recycler|
|wooden-chest-recycling|1 wooden-chest|0.5 wood|0.03125|recycler|
|coal-recycling|1 coal|0.25 coal|0.03125|recycler|
|stone-furnace-recycling|1 stone-furnace|1.25 stone|0.03125|recycler|
|stone-recycling|1 stone|0.25 stone|0.03125|recycler|
|iron-ore-recycling|1 iron-ore|0.25 iron-ore|0.03125|recycler|
|copper-ore-recycling|1 copper-ore|0.25 copper-ore|0.03125|recycler|
|uranium-ore-recycling|1 uranium-ore|0.25 uranium-ore|0.03125|recycler|
|spoilage|1 raw-fish|1 spoilage|1|—|
|raw-fish-recycling|1 raw-fish|0.25 raw-fish|0.03125|recycler|
|ice-platform-recycling|1 ice-platform|12.5 ice|1.875|recycler|
|ice-recycling|1 ice|0.25 ice|0.03125|recycler|
|firearm-magazine-recycling|1 firearm-magazine|1 iron-plate|0.0625|recycler|
|iron-chest-recycling|1 iron-chest|2 iron-plate|0.03125|recycler|
|iron-gear-wheel-recycling|1 iron-gear-wheel|0.5 iron-plate|0.03125|recycler|
|iron-plate|1 iron-ore|1 iron-plate|3.2|stone-furnace, steel-furnace, electric-furnace|
|iron-plate-recycling|1 iron-plate|0.25 iron-plate|0.2|recycler|
|iron-stick-recycling|1 iron-stick|0.125 iron-plate|0.03125|recycler|
|light-armor-recycling|1 light-armor|10 iron-plate|0.1875|recycler|
|pipe-recycling|1 pipe|0.25 iron-plate|0.03125|recycler|
|copper-cable-recycling|1 copper-cable|0.125 copper-plate|0.03125|recycler|
|copper-plate|1 copper-ore|1 copper-plate|3.2|stone-furnace, steel-furnace, electric-furnace|
|copper-plate-recycling|1 copper-plate|0.25 copper-plate|0.2|recycler|
|steel-chest-recycling|1 steel-chest|2 steel-plate|0.03125|recycler|
|steel-plate|5 iron-plate|1 steel-plate|16|stone-furnace, steel-furnace, electric-furnace|
|steel-plate-recycling|1 steel-plate|0.25 steel-plate|1|recycler|
|rocket-fuel-recycling|1 rocket-fuel|2.5 solid-fuel|0.9375|recycler|
|solid-fuel-recycling|1 solid-fuel|0.25 solid-fuel|0.03125|recycler|
|plastic-bar|20 petroleum-gas, 1 coal|2 plastic-bar|1|chemical-plant, cryogenic-plant|
|plastic-bar-recycling|1 plastic-bar|0.25 plastic-bar|0.0625|recycler|
|sulfur|30 water, 30 petroleum-gas|2 sulfur|1|chemical-plant, cryogenic-plant|
|sulfur-recycling|1 sulfur|0.25 sulfur|0.0625|recycler|
|battery|20 sulfuric-acid, 1 iron-plate, 1 copper-plate|1 battery|4|chemical-plant, cryogenic-plant|
|explosives|1 sulfur, 1 coal, 10 water|2 explosives|4|chemical-plant, cryogenic-plant|
|explosives-recycling|1 explosives|0.25 explosives|0.25|recycler|
|carbon|2 coal, 20 sulfuric-acid|1 carbon|1|chemical-plant, cryogenic-plant|
|carbon-recycling|1 carbon|0.25 carbon|0.0625|recycler|
|coal-synthesis|5 carbon, 1 sulfur, 10 water|1 coal|2|chemical-plant|
|crude-oil-barrel-recycling|1 crude-oil-barrel|0.25 barrel|0.0125|recycler|
|fluoroketone-cold-barrel-recycling|1 fluoroketone-cold-barrel|0.25 barrel|0.0125|recycler|
|fluoroketone-hot-barrel-recycling|1 fluoroketone-hot-barrel|0.25 barrel|0.0125|recycler|
|heavy-oil-barrel-recycling|1 heavy-oil-barrel|0.25 barrel|0.0125|recycler|
|light-oil-barrel-recycling|1 light-oil-barrel|0.25 barrel|0.0125|recycler|
|lubricant-barrel-recycling|1 lubricant-barrel|0.25 barrel|0.0125|recycler|
|petroleum-gas-barrel-recycling|1 petroleum-gas-barrel|0.25 barrel|0.0125|recycler|
|sulfuric-acid-barrel-recycling|1 sulfuric-acid-barrel|0.25 barrel|0.0125|recycler|
|water-barrel-recycling|1 water-barrel|0.25 barrel|0.0125|recycler|
|water-barrel|50 water, 1 barrel|1 water-barrel|0.2|assembling-machine-2, assembling-machine-3|
|crude-oil-barrel|50 crude-oil, 1 barrel|1 crude-oil-barrel|0.2|assembling-machine-2, assembling-machine-3|
|petroleum-gas-barrel|50 petroleum-gas, 1 barrel|1 petroleum-gas-barrel|0.2|assembling-machine-2, assembling-machine-3|
|light-oil-barrel|50 light-oil, 1 barrel|1 light-oil-barrel|0.2|assembling-machine-2, assembling-machine-3|
|heavy-oil-barrel|50 heavy-oil, 1 barrel|1 heavy-oil-barrel|0.2|assembling-machine-2, assembling-machine-3|
|lubricant-barrel|50 lubricant, 1 barrel|1 lubricant-barrel|0.2|assembling-machine-2, assembling-machine-3|
|sulfuric-acid-barrel|50 sulfuric-acid, 1 barrel|1 sulfuric-acid-barrel|0.2|assembling-machine-2, assembling-machine-3|
|fluoroketone-hot-barrel|50 fluoroketone-hot, 1 barrel|1 fluoroketone-hot-barrel|0.2|assembling-machine-2, assembling-machine-3|
|fluoroketone-cold-barrel|50 fluoroketone-cold, 1 barrel|1 fluoroketone-cold-barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-water-barrel|1 water-barrel|50 water, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-crude-oil-barrel|1 crude-oil-barrel|50 crude-oil, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-petroleum-gas-barrel|1 petroleum-gas-barrel|50 petroleum-gas, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-light-oil-barrel|1 light-oil-barrel|50 light-oil, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-heavy-oil-barrel|1 heavy-oil-barrel|50 heavy-oil, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-lubricant-barrel|1 lubricant-barrel|50 lubricant, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-sulfuric-acid-barrel|1 sulfuric-acid-barrel|50 sulfuric-acid, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-fluoroketone-hot-barrel|1 fluoroketone-hot-barrel|50 fluoroketone-hot, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|empty-fluoroketone-cold-barrel|1 fluoroketone-cold-barrel|50 fluoroketone-cold, 1 barrel|0.2|assembling-machine-2, assembling-machine-3|
|iron-gear-wheel|2 iron-plate|1 iron-gear-wheel|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|iron-stick|1 iron-plate|2 iron-stick|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|copper-cable|1 copper-plate|2 copper-cable|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|barrel|1 steel-plate|1 barrel|1|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|barrel-recycling|1 barrel|0.25 steel-plate|0.0625|recycler|
|electronic-circuit|1 iron-plate, 3 copper-cable|1 electronic-circuit|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|advanced-circuit|2 electronic-circuit, 2 plastic-bar, 4 copper-cable|1 advanced-circuit|6|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|processing-unit|20 electronic-circuit, 2 advanced-circuit, 5 sulfuric-acid|1 processing-unit|10|assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|engine-unit|1 steel-plate, 1 iron-gear-wheel, 2 pipe|1 engine-unit|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|electric-engine-unit|1 engine-unit, 15 lubricant, 2 electronic-circuit|1 electric-engine-unit|10|assembling-machine-2, assembling-machine-3|
|flying-robot-frame|1 electric-engine-unit, 2 battery, 1 steel-plate, 3 electronic-circuit|1 flying-robot-frame|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|low-density-structure|2 steel-plate, 20 copper-plate, 5 plastic-bar|1 low-density-structure|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket-fuel|10 solid-fuel, 10 light-oil|1 rocket-fuel|15|biochamber, assembling-machine-2, assembling-machine-3|
|nuclear-fuel-recycling|1 nuclear-fuel|0.25 uranium-235, 0.25 rocket-fuel|5.625|recycler|
|uranium-processing|10 uranium-ore|0.007 uranium-235, 0.993 uranium-238|12|centrifuge|
|uranium-235-recycling|1 uranium-235|0.25 uranium-235|0.03125|recycler|
|uranium-238-recycling|1 uranium-238|0.25 uranium-238|0.03125|recycler|
|depleted-uranium-fuel-cell|0 uranium-fuel-cell|0 depleted-uranium-fuel-cell|1|nuclear-reactor|
|uranium-fuel-cell|10 iron-plate, 1 uranium-235, 19 uranium-238|10 uranium-fuel-cell|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|uranium-fuel-cell-recycling|1 uranium-fuel-cell|0.25 uranium-fuel-cell|0.625|recycler|
|depleted-uranium-fuel-cell-recycling|1 depleted-uranium-fuel-cell|0.25 depleted-uranium-fuel-cell|0.03125|recycler|
|nuclear-fuel-reprocessing|5 depleted-uranium-fuel-cell|3 uranium-238|60|centrifuge|
|kovarex-enrichment-process|40 uranium-235, 5 uranium-238|41 uranium-235, 2 uranium-238|60|centrifuge|
|nuclear-fuel|1 uranium-235, 1 rocket-fuel|1 nuclear-fuel|90|centrifuge|
|calcite-recycling|1 calcite|0.25 calcite|0.03125|recycler|
|molten-iron-from-lava|500 lava, 1 calcite|250 molten-iron, 10 stone|16|foundry|
|molten-copper-from-lava|500 lava, 1 calcite|250 molten-copper, 15 stone|16|foundry|
|molten-iron|50 iron-ore, 1 calcite|500 molten-iron|32|foundry|
|molten-copper|50 copper-ore, 1 calcite|500 molten-copper|32|foundry|
|casting-iron|20 molten-iron|2 iron-plate|3.2|foundry|
|casting-copper|20 molten-copper|2 copper-plate|3.2|foundry|
|casting-steel|30 molten-iron|1 steel-plate|3.2|foundry|
|casting-iron-gear-wheel|10 molten-iron|1 iron-gear-wheel|1|foundry|
|casting-iron-stick|20 molten-iron|4 iron-stick|1|foundry|
|casting-low-density-structure|80 molten-iron, 250 molten-copper, 5 plastic-bar|1 low-density-structure|15|foundry|
|concrete-from-molten-iron|20 molten-iron, 100 water, 5 stone-brick|10 concrete|10|foundry|
|casting-copper-cable|5 molten-copper|2 copper-cable|1|foundry|
|tungsten-ore-recycling|1 tungsten-ore|0.25 tungsten-ore|0.03125|recycler|
|tungsten-carbide|2 tungsten-ore, 10 sulfuric-acid, 1 carbon|1 tungsten-carbide|1|assembling-machine-2, assembling-machine-3|
|tungsten-carbide-recycling|1 tungsten-carbide|0.25 tungsten-carbide|0.0625|recycler|
|tungsten-plate|4 tungsten-ore, 10 molten-iron|1 tungsten-plate|10|foundry|
|tungsten-plate-recycling|1 tungsten-plate|0.25 tungsten-plate|0.625|recycler|
|supercapacitor-recycling|1 supercapacitor|0.5 holmium-plate, 0.5 superconductor, 1 electronic-circuit, 0.25 battery|0.625|recycler|
|scrap-recycling|1 scrap|0.2 iron-gear-wheel, 0.07 solid-fuel, 0.06 concrete, 0.05 ice, 0.04 steel-plate, 0.04 battery, 0.04 stone, 0.03 advanced-circuit, 0.03 copper-cable, 0.02 processing-unit, 0.01 low-density-structure, 0.01 holmium-ore|0.2|recycler|
|holmium-ore-recycling|1 holmium-ore|0.25 holmium-ore|0.03125|recycler|
|holmium-solution|2 holmium-ore, 1 stone, 10 water|100 holmium-solution|10|chemical-plant|
|holmium-plate|20 holmium-solution|1 holmium-plate|1|foundry, assembling-machine-2, assembling-machine-3|
|holmium-plate-recycling|1 holmium-plate|0.25 holmium-plate|0.0625|recycler|
|superconductor|1 holmium-plate, 1 copper-plate, 1 plastic-bar, 5 light-oil|2 superconductor|5|electromagnetic-plant|
|superconductor-recycling|1 superconductor|0.25 superconductor|0.3125|recycler|
|electrolyte|1 stone, 10 heavy-oil, 10 holmium-solution|10 electrolyte|5|electromagnetic-plant|
|supercapacitor|2 holmium-plate, 2 superconductor, 4 electronic-circuit, 1 battery, 10 electrolyte|1 supercapacitor|10|electromagnetic-plant|
|yumako-processing|1 yumako|0.02 yumako-seed, 2 yumako-mash|1|biochamber, assembling-machine-2, assembling-machine-3|
|yumako-tree|1 yumako-seed|50 yumako|300|—|
|yumako-seed-recycling|1 yumako-seed|0.25 yumako-seed|0.03125|recycler|
|jellynut-processing|1 jellynut|0.02 jellynut-seed, 4 jelly|1|biochamber, assembling-machine-2, assembling-machine-3|
|jellystem|1 jellynut-seed|50 jellynut|300|—|
|jellynut-seed-recycling|1 jellynut-seed|0.25 jellynut-seed|0.03125|recycler|
|yumako-spoil|1 yumako|1 spoilage|1|—|
|yumako-recycling|1 yumako|0.25 yumako|0.03125|recycler|
|jellynut-spoil|1 jellynut|1 spoilage|1|—|
|jellynut-recycling|1 jellynut|0.25 jellynut|0.03125|recycler|
|iron-ore|1 iron-bacteria|1 iron-ore|1|—|
|iron-bacteria|6 jelly|0.1 iron-bacteria, 4 spoilage|1|biochamber, assembling-machine-2, assembling-machine-3|
|iron-bacteria-recycling|1 iron-bacteria|0.25 iron-bacteria|0.0625|recycler|
|iron-bacteria-cultivation|1 iron-bacteria, 1 bioflux|4 iron-bacteria|4|biochamber|
|copper-ore|1 copper-bacteria|1 copper-ore|1|—|
|copper-bacteria|3 yumako-mash|0.1 copper-bacteria, 1 spoilage|1|biochamber, assembling-machine-2, assembling-machine-3|
|copper-bacteria-recycling|1 copper-bacteria|0.25 copper-bacteria|0.0625|recycler|
|copper-bacteria-cultivation|1 copper-bacteria, 1 bioflux|4 copper-bacteria|4|biochamber|
|nutrients-recycling|1 nutrients|2.5 spoilage|0.125|recycler|
|spoilage-recycling|1 spoilage|0.25 spoilage|0.03125|recycler|
|nutrients-spoil|1 nutrients|1 spoilage|1|—|
|nutrients-from-spoilage|10 spoilage|1 nutrients|2|biochamber, assembling-machine-2, assembling-machine-3|
|nutrients-from-yumako-mash|4 yumako-mash|6 nutrients|4|biochamber|
|nutrients-from-bioflux|5 bioflux|40 nutrients|2|biochamber|
|pentapod-egg|1 pentapod-egg, 30 nutrients, 60 water|2 pentapod-egg|15|biochamber|
|bioflux-spoil|1 bioflux|1 spoilage|1|—|
|bioflux-recycling|1 bioflux|0.25 bioflux|0.375|recycler|
|yumako-mash-spoil|1 yumako-mash|1 spoilage|1|—|
|yumako-mash-recycling|1 yumako-mash|0.25 yumako-mash|0.03125|recycler|
|jelly-spoil|1 jelly|1 spoilage|1|—|
|jelly-recycling|1 jelly|0.25 jelly|0.03125|recycler|
|rocket-fuel-from-jelly|30 water, 30 jelly, 2 bioflux|1 rocket-fuel|10|biochamber|
|biolubricant|60 jelly|20 lubricant|3|biochamber|
|bioplastic|1 bioflux, 4 yumako-mash|3 plastic-bar|2|biochamber|
|biosulfur|5 spoilage, 1 bioflux|2 sulfur|2|biochamber|
|carbon-fiber-recycling|1 carbon-fiber|0.25 carbon-fiber|0.3125|recycler|
|bioflux|15 yumako-mash, 12 jelly|4 bioflux|6|biochamber|
|burnt-spoilage|6 spoilage|1 carbon|12|biochamber|
|carbon-fiber|10 yumako-mash, 1 carbon|1 carbon-fiber|5|biochamber|
|biter-egg|—|5 biter-egg|10|captive-biter-spawner|
|biter-egg-recycling|1 biter-egg|0.25 biter-egg|0.625|recycler|
|pentapod-egg-recycling|1 pentapod-egg|0.25 pentapod-egg|0.9375|recycler|
|wood-processing|2 wood|1 tree-seed|2|biochamber, assembling-machine-2, assembling-machine-3|
|tree-plant|1 tree-seed|4 wood|600|—|
|tree-seed-recycling|1 tree-seed|0.25 tree-seed|0.03125|recycler|
|fish-breeding|2 raw-fish, 100 nutrients, 100 water|3 raw-fish|6|biochamber, chemical-plant|
|nutrients-from-fish|1 raw-fish|20 nutrients|2|biochamber, assembling-machine-2, assembling-machine-3|
|nutrients-from-biter-egg|1 biter-egg|20 nutrients|2|biochamber, assembling-machine-2, assembling-machine-3|
|quantum-processor-recycling|1 quantum-processor|0.25 tungsten-carbide, 0.25 processing-unit, 0.25 superconductor, 0.25 carbon-fiber, 0.5 lithium-plate|1.875|recycler|
|ammoniacal-solution-separation|50 ammoniacal-solution|5 ice, 50 ammonia|1|chemical-plant, cryogenic-plant|
|solid-fuel-from-ammonia|15 ammonia, 6 crude-oil|1 solid-fuel|0.5|chemical-plant, cryogenic-plant|
|ammonia-rocket-fuel|10 solid-fuel, 50 water, 500 ammonia|1 rocket-fuel|10|chemical-plant, cryogenic-plant|
|fluoroketone|50 fluorine, 50 ammonia, 1 solid-fuel, 1 lithium|50 fluoroketone-hot|10|cryogenic-plant|
|fluoroketone-cooling|10 fluoroketone-hot|10 fluoroketone-cold|5|cryogenic-plant|
|lithium|1 holmium-plate, 50 lithium-brine, 50 ammonia|5 lithium|20|chemical-plant, cryogenic-plant|
|lithium-recycling|1 lithium|0.25 lithium|1.25|recycler|
|lithium-plate|1 lithium|1 lithium-plate|6.4|stone-furnace, steel-furnace, electric-furnace|
|lithium-plate-recycling|1 lithium-plate|0.25 lithium-plate|0.4|recycler|
|quantum-processor|1 tungsten-carbide, 1 processing-unit, 1 superconductor, 1 carbon-fiber, 2 lithium-plate, 10 fluoroketone-cold|1 quantum-processor, 5 fluoroketone-hot|30|electromagnetic-plant|
|fusion-power-cell|5 lithium-plate, 1 holmium-plate, 100 ammonia|1 fusion-power-cell|10|cryogenic-plant|
|fusion-power-cell-recycling|1 fusion-power-cell|0.25 fusion-power-cell|0.625|recycler|
|automation-science-pack|1 copper-plate, 1 iron-gear-wheel|1 automation-science-pack|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|automation-science-pack-recycling|1 automation-science-pack|0.25 automation-science-pack|0.3125|recycler|
|logistic-science-pack|1 inserter, 1 transport-belt|1 logistic-science-pack|6|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|logistic-science-pack-recycling|1 logistic-science-pack|0.25 logistic-science-pack|0.375|recycler|
|military-science-pack|1 piercing-rounds-magazine, 1 grenade, 2 stone-wall|2 military-science-pack|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|military-science-pack-recycling|1 military-science-pack|0.25 military-science-pack|0.625|recycler|
|chemical-science-pack|2 engine-unit, 3 advanced-circuit, 1 sulfur|2 chemical-science-pack|24|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|chemical-science-pack-recycling|1 chemical-science-pack|0.25 chemical-science-pack|1.5|recycler|
|production-science-pack|1 electric-furnace, 1 productivity-module, 30 rail|3 production-science-pack|21|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|production-science-pack-recycling|1 production-science-pack|0.25 production-science-pack|1.3125|recycler|
|utility-science-pack|3 low-density-structure, 2 processing-unit, 1 flying-robot-frame|3 utility-science-pack|21|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|utility-science-pack-recycling|1 utility-science-pack|0.25 utility-science-pack|1.3125|recycler|
|space-science-pack|2 iron-plate, 1 carbon, 1 ice|5 space-science-pack|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|space-science-pack-recycling|1 space-science-pack|0.25 space-science-pack|0.9375|recycler|
|metallurgic-science-pack|3 tungsten-carbide, 2 tungsten-plate, 200 molten-copper|1 metallurgic-science-pack|10|foundry|
|metallurgic-science-pack-recycling|1 metallurgic-science-pack|0.25 metallurgic-science-pack|0.625|recycler|
|agricultural-science-pack-spoil|1 agricultural-science-pack|1 spoilage|1|—|
|agricultural-science-pack|1 bioflux, 1 pentapod-egg|1 agricultural-science-pack|4|biochamber|
|agricultural-science-pack-recycling|1 agricultural-science-pack|0.25 agricultural-science-pack|0.25|recycler|
|electromagnetic-science-pack|1 supercapacitor, 1 accumulator, 25 electrolyte, 25 holmium-solution|1 electromagnetic-science-pack|10|electromagnetic-plant|
|electromagnetic-science-pack-recycling|1 electromagnetic-science-pack|0.25 electromagnetic-science-pack|0.625|recycler|
|cryogenic-science-pack|3 ice, 1 lithium-plate, 6 fluoroketone-cold|1 cryogenic-science-pack, 3 fluoroketone-hot|20|cryogenic-plant|
|cryogenic-science-pack-recycling|1 cryogenic-science-pack|0.25 cryogenic-science-pack|1.25|recycler|
|promethium-science-pack|25 promethium-asteroid-chunk, 1 quantum-processor, 10 biter-egg|10 promethium-science-pack|5|cryogenic-plant|
|promethium-science-pack-recycling|1 promethium-science-pack|0.25 promethium-science-pack|0.3125|recycler|
|rocket-silo|1000 steel-plate, 1000 concrete, 100 pipe, 200 processing-unit, 200 electric-engine-unit|1 rocket-silo|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket-part|1 processing-unit, 1 low-density-structure, 1 rocket-fuel|1 rocket-part|3|rocket-silo|
|cargo-landing-pad|200 concrete, 25 steel-plate, 10 processing-unit|1 cargo-landing-pad|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|space-platform-foundation|20 steel-plate, 20 copper-cable|1 space-platform-foundation|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cargo-bay|20 steel-plate, 20 low-density-structure, 5 processing-unit|1 cargo-bay|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|asteroid-collector|20 low-density-structure, 8 electric-engine-unit, 5 processing-unit|1 asteroid-collector|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|crusher|20 low-density-structure, 10 steel-plate, 10 electric-engine-unit|1 crusher|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|thruster|10 steel-plate, 10 processing-unit, 5 electric-engine-unit|1 thruster|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|space-platform-starter-pack|60 space-platform-foundation, 20 steel-plate, 20 processing-unit|1 space-platform-starter-pack|60|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|metallic-asteroid-chunk-recycling|1 metallic-asteroid-chunk|0.25 metallic-asteroid-chunk|0.03125|recycler|
|carbonic-asteroid-chunk-recycling|1 carbonic-asteroid-chunk|0.25 carbonic-asteroid-chunk|0.03125|recycler|
|oxide-asteroid-chunk-recycling|1 oxide-asteroid-chunk|0.25 oxide-asteroid-chunk|0.03125|recycler|
|promethium-asteroid-chunk-recycling|1 promethium-asteroid-chunk|0.25 promethium-asteroid-chunk|0.03125|recycler|
|metallic-asteroid-crushing|1 metallic-asteroid-chunk|20 iron-ore, 0.2 metallic-asteroid-chunk|2|crusher|
|carbonic-asteroid-crushing|1 carbonic-asteroid-chunk|10 carbon, 0.2 carbonic-asteroid-chunk|2|crusher|
|oxide-asteroid-crushing|1 oxide-asteroid-chunk|5 ice, 0.2 oxide-asteroid-chunk|2|crusher|
|metallic-asteroid-reprocessing|1 metallic-asteroid-chunk|0.4 metallic-asteroid-chunk, 0.2 carbonic-asteroid-chunk, 0.2 oxide-asteroid-chunk|2|crusher|
|carbonic-asteroid-reprocessing|1 carbonic-asteroid-chunk|0.4 carbonic-asteroid-chunk, 0.2 metallic-asteroid-chunk, 0.2 oxide-asteroid-chunk|2|crusher|
|oxide-asteroid-reprocessing|1 oxide-asteroid-chunk|0.4 oxide-asteroid-chunk, 0.2 metallic-asteroid-chunk, 0.2 carbonic-asteroid-chunk|1|crusher|
|advanced-metallic-asteroid-crushing|1 metallic-asteroid-chunk|10 iron-ore, 4 copper-ore, 0.05 metallic-asteroid-chunk|5|crusher|
|advanced-carbonic-asteroid-crushing|1 carbonic-asteroid-chunk|5 carbon, 2 sulfur, 0.05 carbonic-asteroid-chunk|5|crusher|
|advanced-oxide-asteroid-crushing|1 oxide-asteroid-chunk|3 ice, 2 calcite, 0.05 oxide-asteroid-chunk|5|crusher|
|thruster-fuel|2 carbon, 10 water|75 thruster-fuel|2|chemical-plant|
|advanced-thruster-fuel|2 carbon, 1 calcite, 100 water|1500 thruster-fuel|10|chemical-plant|
|thruster-oxidizer|2 iron-ore, 10 water|75 thruster-oxidizer|2|chemical-plant|
|advanced-thruster-oxidizer|2 iron-ore, 1 calcite, 100 water|1500 thruster-oxidizer|10|chemical-plant|
|submachine-gun|10 iron-gear-wheel, 5 copper-plate, 10 iron-plate|1 submachine-gun|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|railgun|10 tungsten-plate, 10 superconductor, 20 quantum-processor, 10 fluoroketone-cold|1 railgun|10|cryogenic-plant|
|teslagun|10 holmium-plate, 10 superconductor, 30 plastic-bar, 100 electrolyte|1 teslagun|30|electromagnetic-plant|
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
|artillery-shell|1 radar, 1 calcite, 4 tungsten-plate, 8 explosives|1 artillery-shell|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket|1 explosives, 2 iron-plate|1 rocket|4|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|explosive-rocket|1 rocket, 2 explosives|1 explosive-rocket|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|atomic-bomb|10 processing-unit, 10 explosives, 100 uranium-235|1 atomic-bomb|50|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|capture-robot-rocket|1 flying-robot-frame, 2 steel-plate, 20 bioflux, 2 processing-unit|1 capture-robot-rocket|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|flamethrower-ammo|5 steel-plate, 100 crude-oil|1 flamethrower-ammo|6|chemical-plant|
|flamethrower-ammo-recycling|1 flamethrower-ammo|0.25 flamethrower-ammo|0.375|recycler|
|railgun-ammo|5 steel-plate, 10 copper-cable, 2 explosives|1 railgun-ammo|25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|tesla-ammo|1 supercapacitor, 1 plastic-bar, 10 electrolyte|1 tesla-ammo|30|electromagnetic-plant|
|grenade|5 iron-plate, 10 coal|1 grenade|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|cluster-grenade|7 grenade, 5 explosives, 5 steel-plate|1 cluster-grenade|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|poison-capsule|3 steel-plate, 3 electronic-circuit, 10 coal|1 poison-capsule|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|slowdown-capsule|2 steel-plate, 2 electronic-circuit, 5 coal|1 slowdown-capsule|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|defender-capsule|3 piercing-rounds-magazine, 3 electronic-circuit, 3 iron-gear-wheel|1 defender-capsule|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|distractor-capsule|4 defender-capsule, 3 advanced-circuit|1 distractor-capsule|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|destroyer-capsule|4 distractor-capsule, 4 steel-plate, 1 processing-unit|1 destroyer-capsule|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|light-armor|40 iron-plate|1 light-armor|3|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|heavy-armor|100 copper-plate, 50 steel-plate|1 heavy-armor|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|modular-armor|30 advanced-circuit, 50 steel-plate|1 modular-armor|15|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|power-armor|40 processing-unit, 20 electric-engine-unit, 40 steel-plate|1 power-armor|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|power-armor-mk2|100 efficiency-module, 100 speed-module, 60 processing-unit, 40 electric-engine-unit, 30 low-density-structure|1 power-armor-mk2|25|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|mech-armor|1 power-armor-mk2, 200 holmium-plate, 100 processing-unit, 50 superconductor, 50 supercapacitor|1 mech-armor|60|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|solar-panel-equipment|1 solar-panel, 2 advanced-circuit, 5 steel-plate|1 solar-panel-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fission-reactor-equipment|200 processing-unit, 50 low-density-structure, 4 uranium-fuel-cell|1 fission-reactor-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|fusion-reactor-equipment|1 fission-reactor-equipment, 10 fusion-power-cell, 250 tungsten-plate, 100 carbon-fiber, 25 supercapacitor, 250 quantum-processor|1 fusion-reactor-equipment|30|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|battery-equipment|5 battery, 10 steel-plate|1 battery-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|battery-mk2-equipment|10 battery-equipment, 15 processing-unit, 5 low-density-structure|1 battery-mk2-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|battery-mk3-equipment|5 battery-mk2-equipment, 10 supercapacitor|1 battery-mk3-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|belt-immunity-equipment|5 advanced-circuit, 10 steel-plate|1 belt-immunity-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|exoskeleton-equipment|10 processing-unit, 30 electric-engine-unit, 20 steel-plate|1 exoskeleton-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|personal-roboport-equipment|10 advanced-circuit, 40 iron-gear-wheel, 20 steel-plate, 45 battery|1 personal-roboport-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|personal-roboport-mk2-equipment|5 personal-roboport-equipment, 50 processing-unit, 50 superconductor|1 personal-roboport-mk2-equipment|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|night-vision-equipment|5 advanced-circuit, 10 steel-plate|1 night-vision-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|toolbelt-equipment|3 advanced-circuit, 10 carbon-fiber|1 toolbelt-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|energy-shield-equipment|5 advanced-circuit, 10 steel-plate|1 energy-shield-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|energy-shield-mk2-equipment|10 energy-shield-equipment, 5 processing-unit, 5 low-density-structure|1 energy-shield-mk2-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|personal-laser-defense-equipment|20 processing-unit, 5 low-density-structure, 5 laser-turret|1 personal-laser-defense-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|discharge-defense-equipment|5 processing-unit, 20 steel-plate, 10 laser-turret|1 discharge-defense-equipment|10|assembling-machine-1, assembling-machine-2, assembling-machine-3, electromagnetic-plant|
|stone-wall|5 stone-brick|1 stone-wall|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|gate|1 stone-wall, 2 steel-plate, 2 electronic-circuit|1 gate|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|radar|5 electronic-circuit, 5 iron-gear-wheel, 10 iron-plate|1 radar|0.5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|land-mine|1 steel-plate, 2 explosives|4 land-mine|5|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|gun-turret|10 iron-gear-wheel, 10 copper-plate, 20 iron-plate|1 gun-turret|8|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|laser-turret|20 steel-plate, 20 electronic-circuit, 12 battery|1 laser-turret|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|flamethrower-turret|30 steel-plate, 15 iron-gear-wheel, 10 pipe, 5 engine-unit|1 flamethrower-turret|20|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|artillery-turret|60 tungsten-plate, 60 refined-concrete, 40 iron-gear-wheel, 10 processing-unit|1 artillery-turret|40|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|rocket-turret|4 rocket-launcher, 4 processing-unit, 20 carbon-fiber, 20 steel-plate, 20 iron-gear-wheel|1 rocket-turret|10|assembling-machine-1, assembling-machine-2, assembling-machine-3|
|tesla-turret|1 teslagun, 10 supercapacitor, 10 processing-unit, 50 superconductor, 500 electrolyte|1 tesla-turret|30|electromagnetic-plant|
|railgun-turret|100 quantum-processor, 30 tungsten-plate, 50 superconductor, 20 carbon-fiber, 100 fluoroketone-cold|1 railgun-turret|10|cryogenic-plant|
|water|—|1200 water|1|offshore-pump|
|steam|1 water|10 steam-165|300|boiler|
|heat-exchanger-steam-boil|1 water|10 steam|970|heat-exchanger|
|heavy-oil|—|1200 heavy-oil|1|offshore-pump|
|lava|—|1200 lava|1|offshore-pump|
|ammoniacal-solution|—|1200 ammoniacal-solution|1|offshore-pump|
|accumulator-recycling|1 accumulator|0.5 iron-plate, 1.25 battery|0.625|recycler|
|active-provider-chest-recycling|1 active-provider-chest|0.25 steel-chest, 0.75 electronic-circuit, 0.25 advanced-circuit|0.03125|recycler|
|advanced-circuit-recycling|1 advanced-circuit|0.5 electronic-circuit, 0.5 plastic-bar, 1 copper-cable|0.375|recycler|
|agricultural-tower-recycling|1 agricultural-tower|2.5 steel-plate, 0.75 electronic-circuit, 5 spoilage, 0.25 landfill|0.625|recycler|
|arithmetic-combinator-recycling|1 arithmetic-combinator|1.25 copper-cable, 1.25 electronic-circuit|0.03125|recycler|
|artificial-jellynut-soil-recycling|1 artificial-jellynut-soil|0.05 jellynut-seed, 1.25 nutrients, 0.125 landfill|0.125|recycler|
|artificial-yumako-soil-recycling|1 artificial-yumako-soil|0.05 yumako-seed, 1.25 nutrients, 0.125 landfill|0.125|recycler|
|artillery-shell-recycling|1 artillery-shell|0.25 radar, 0.25 calcite, 1 tungsten-plate, 2 explosives|0.9375|recycler|
|artillery-turret-recycling|1 artillery-turret|15 tungsten-plate, 15 refined-concrete, 10 iron-gear-wheel, 2.5 processing-unit|2.5|recycler|
|artillery-wagon-recycling|1 artillery-wagon|15 engine-unit, 15 tungsten-plate, 15 refined-concrete, 10 iron-gear-wheel, 2.5 processing-unit|0.25|recycler|
|assembling-machine-1-recycling|1 assembling-machine-1|0.75 electronic-circuit, 1.25 iron-gear-wheel, 2.25 iron-plate|0.03125|recycler|
|assembling-machine-2-recycling|1 assembling-machine-2|0.5 steel-plate, 0.75 electronic-circuit, 1.25 iron-gear-wheel, 0.25 assembling-machine-1|0.03125|recycler|
|assembling-machine-3-recycling|1 assembling-machine-3|0.5 assembling-machine-2, 1 speed-module|0.03125|recycler|
|asteroid-collector-recycling|1 asteroid-collector|5 low-density-structure, 2 electric-engine-unit, 1.25 processing-unit|0.625|recycler|
|atomic-bomb-recycling|1 atomic-bomb|2.5 processing-unit, 2.5 explosives, 25 uranium-235|3.125|recycler|
|battery-equipment-recycling|1 battery-equipment|1.25 battery, 2.5 steel-plate|0.625|recycler|
|battery-mk2-equipment-recycling|1 battery-mk2-equipment|2.5 battery-equipment, 3.75 processing-unit, 1.25 low-density-structure|0.625|recycler|
|battery-mk3-equipment-recycling|1 battery-mk3-equipment|1.25 battery-mk2-equipment, 2.5 supercapacitor|0.625|recycler|
|battery-recycling|1 battery|0.25 iron-plate, 0.25 copper-plate|0.25|recycler|
|beacon-recycling|1 beacon|5 electronic-circuit, 5 advanced-circuit, 2.5 steel-plate, 2.5 copper-cable|0.9375|recycler|
|belt-immunity-equipment-recycling|1 belt-immunity-equipment|1.25 advanced-circuit, 2.5 steel-plate|0.625|recycler|
|big-electric-pole-recycling|1 big-electric-pole|2 iron-stick, 1.25 steel-plate, 1 copper-cable|0.03125|recycler|
|big-mining-drill-recycling|1 big-mining-drill|0.25 electric-mining-drill, 5 tungsten-carbide, 2.5 electric-engine-unit, 2.5 advanced-circuit|1.875|recycler|
|biochamber-recycling|1 biochamber|1.25 nutrients, 0.25 pentapod-egg, 5 iron-plate, 1.25 electronic-circuit, 0.25 landfill|1.25|recycler|
|boiler-recycling|1 boiler|0.25 stone-furnace, 1 pipe|0.03125|recycler|
|buffer-chest-recycling|1 buffer-chest|0.25 steel-chest, 0.75 electronic-circuit, 0.25 advanced-circuit|0.03125|recycler|
|bulk-inserter-recycling|1 bulk-inserter|3.75 iron-gear-wheel, 3.75 electronic-circuit, 0.25 advanced-circuit, 0.25 fast-inserter|0.03125|recycler|
|burner-inserter-recycling|1 burner-inserter|0.25 iron-plate, 0.25 iron-gear-wheel|0.03125|recycler|
|burner-mining-drill-recycling|1 burner-mining-drill|0.75 iron-gear-wheel, 0.25 stone-furnace, 0.75 iron-plate|0.125|recycler|
|cannon-shell-recycling|1 cannon-shell|0.5 steel-plate, 0.5 plastic-bar, 0.25 explosives|0.5|recycler|
|capture-robot-rocket-recycling|1 capture-robot-rocket|0.25 flying-robot-frame, 0.5 steel-plate, 5 bioflux, 0.5 processing-unit|0.625|recycler|
|car-recycling|1 car|2 engine-unit, 5 iron-plate, 1.25 steel-plate|0.125|recycler|
|cargo-bay-recycling|1 cargo-bay|5 steel-plate, 5 low-density-structure, 1.25 processing-unit|0.625|recycler|
|cargo-landing-pad-recycling|1 cargo-landing-pad|50 concrete, 6.25 steel-plate, 2.5 processing-unit|1.875|recycler|
|cargo-wagon-recycling|1 cargo-wagon|2.5 iron-gear-wheel, 5 iron-plate, 5 steel-plate|0.0625|recycler|
|centrifuge-recycling|1 centrifuge|25 concrete, 12.5 steel-plate, 25 advanced-circuit, 25 iron-gear-wheel|0.25|recycler|
|chemical-plant-recycling|1 chemical-plant|1.25 steel-plate, 1.25 iron-gear-wheel, 1.25 electronic-circuit, 1.25 pipe|0.3125|recycler|
|cliff-explosives-recycling|1 cliff-explosives|2.5 explosives, 2.5 calcite, 0.25 grenade, 0.25 barrel|0.5|recycler|
|cluster-grenade-recycling|1 cluster-grenade|1.75 grenade, 1.25 explosives, 1.25 steel-plate|0.5|recycler|
|combat-shotgun-recycling|1 combat-shotgun|3.75 steel-plate, 1.25 iron-gear-wheel, 2.5 copper-plate, 2.5 wood|0.625|recycler|
|concrete-recycling|1 concrete|0.125 stone-brick, 0.025 iron-ore|0.625|recycler|
|constant-combinator-recycling|1 constant-combinator|1.25 copper-cable, 0.5 electronic-circuit|0.03125|recycler|
|construction-robot-recycling|1 construction-robot|0.25 flying-robot-frame, 0.5 electronic-circuit|0.03125|recycler|
|crusher-recycling|1 crusher|5 low-density-structure, 2.5 steel-plate, 2.5 electric-engine-unit|0.625|recycler|
|cryogenic-plant-recycling|1 cryogenic-plant|10 refined-concrete, 5 superconductor, 5 processing-unit, 5 lithium-plate|0.625|recycler|
|decider-combinator-recycling|1 decider-combinator|1.25 copper-cable, 1.25 electronic-circuit|0.03125|recycler|
|defender-capsule-recycling|1 defender-capsule|0.75 piercing-rounds-magazine, 0.75 electronic-circuit, 0.75 iron-gear-wheel|0.5|recycler|
|destroyer-capsule-recycling|1 destroyer-capsule|1 distractor-capsule, 1 steel-plate, 0.25 processing-unit|0.9375|recycler|
|discharge-defense-equipment-recycling|1 discharge-defense-equipment|1.25 processing-unit, 5 steel-plate, 2.5 laser-turret|0.625|recycler|
|display-panel-recycling|1 display-panel|0.25 iron-plate, 0.25 electronic-circuit|0.03125|recycler|
|distractor-capsule-recycling|1 distractor-capsule|1 defender-capsule, 0.75 advanced-circuit|0.9375|recycler|
|efficiency-module-2-recycling|1 efficiency-module-2|1 efficiency-module, 1.25 advanced-circuit, 1.25 processing-unit|1.875|recycler|
|efficiency-module-3-recycling|1 efficiency-module-3|1 efficiency-module-2, 1.25 advanced-circuit, 1.25 processing-unit, 1.25 spoilage|3.75|recycler|
|efficiency-module-recycling|1 efficiency-module|1.25 advanced-circuit, 1.25 electronic-circuit|0.9375|recycler|
|electric-engine-unit-recycling|1 electric-engine-unit|0.25 engine-unit, 0.5 electronic-circuit|0.625|recycler|
|electric-furnace-recycling|1 electric-furnace|2.5 steel-plate, 1.25 advanced-circuit, 2.5 stone-brick|0.3125|recycler|
|electric-mining-drill-recycling|1 electric-mining-drill|0.75 electronic-circuit, 1.25 iron-gear-wheel, 2.5 iron-plate|0.125|recycler|
|electromagnetic-plant-recycling|1 electromagnetic-plant|37.5 holmium-plate, 12.5 steel-plate, 12.5 processing-unit, 12.5 refined-concrete|0.625|recycler|
|electronic-circuit-recycling|1 electronic-circuit|0.25 iron-plate, 0.75 copper-cable|0.03125|recycler|
|energy-shield-equipment-recycling|1 energy-shield-equipment|1.25 advanced-circuit, 2.5 steel-plate|0.625|recycler|
|energy-shield-mk2-equipment-recycling|1 energy-shield-mk2-equipment|2.5 energy-shield-equipment, 1.25 processing-unit, 1.25 low-density-structure|0.625|recycler|
|engine-unit-recycling|1 engine-unit|0.25 steel-plate, 0.25 iron-gear-wheel, 0.5 pipe|0.625|recycler|
|exoskeleton-equipment-recycling|1 exoskeleton-equipment|2.5 processing-unit, 7.5 electric-engine-unit, 5 steel-plate|0.625|recycler|
|explosive-cannon-shell-recycling|1 explosive-cannon-shell|0.5 steel-plate, 0.5 plastic-bar, 0.5 explosives|0.5|recycler|
|explosive-rocket-recycling|1 explosive-rocket|0.25 rocket, 0.5 explosives|0.5|recycler|
|explosive-uranium-cannon-shell-recycling|1 explosive-uranium-cannon-shell|0.25 explosive-cannon-shell, 0.25 uranium-238|0.75|recycler|
|express-splitter-recycling|1 express-splitter|0.25 fast-splitter, 2.5 iron-gear-wheel, 2.5 advanced-circuit|0.125|recycler|
|express-transport-belt-recycling|1 express-transport-belt|2.5 iron-gear-wheel, 0.25 fast-transport-belt|0.03125|recycler|
|express-underground-belt-recycling|1 express-underground-belt|10 iron-gear-wheel, 0.25 fast-underground-belt|0.125|recycler|
|fast-inserter-recycling|1 fast-inserter|0.5 electronic-circuit, 0.5 iron-plate, 0.25 inserter|0.03125|recycler|
|fast-splitter-recycling|1 fast-splitter|0.25 splitter, 2.5 iron-gear-wheel, 2.5 electronic-circuit|0.125|recycler|
|fast-transport-belt-recycling|1 fast-transport-belt|1.25 iron-gear-wheel, 0.25 transport-belt|0.03125|recycler|
|fast-underground-belt-recycling|1 fast-underground-belt|5 iron-gear-wheel, 0.25 underground-belt|0.125|recycler|
|fission-reactor-equipment-recycling|1 fission-reactor-equipment|50 processing-unit, 12.5 low-density-structure, 1 uranium-fuel-cell|0.625|recycler|
|flamethrower-recycling|1 flamethrower|1.25 steel-plate, 2.5 iron-gear-wheel|0.625|recycler|
|flamethrower-turret-recycling|1 flamethrower-turret|7.5 steel-plate, 3.75 iron-gear-wheel, 2.5 pipe, 1.25 engine-unit|1.25|recycler|
|fluid-wagon-recycling|1 fluid-wagon|2.5 iron-gear-wheel, 4 steel-plate, 2 pipe, 0.25 storage-tank|0.09375|recycler|
|flying-robot-frame-recycling|1 flying-robot-frame|0.25 electric-engine-unit, 0.5 battery, 0.25 steel-plate, 0.75 electronic-circuit|1.25|recycler|
|foundation-recycling|1 foundation|1 tungsten-plate, 1 lithium-plate, 1 carbon-fiber, 5 stone|1.875|recycler|
|foundry-recycling|1 foundry|12.5 tungsten-carbide, 12.5 steel-plate, 7.5 electronic-circuit, 5 refined-concrete|0.625|recycler|
|fusion-generator-recycling|1 fusion-generator|25 tungsten-plate, 25 superconductor, 12.5 quantum-processor|1.875|recycler|
|fusion-reactor-equipment-recycling|1 fusion-reactor-equipment|0.25 fission-reactor-equipment, 2.5 fusion-power-cell, 62.5 tungsten-plate, 25 carbon-fiber, 6.25 supercapacitor, 62.5 quantum-processor|1.875|recycler|
|fusion-reactor-recycling|1 fusion-reactor|50 tungsten-plate, 50 superconductor, 62.5 quantum-processor|3.75|recycler|
|gate-recycling|1 gate|0.25 stone-wall, 0.5 steel-plate, 0.5 electronic-circuit|0.03125|recycler|
|grenade-recycling|1 grenade|1.25 iron-plate, 2.5 coal|0.5|recycler|
|gun-turret-recycling|1 gun-turret|2.5 iron-gear-wheel, 2.5 copper-plate, 5 iron-plate|0.5|recycler|
|heat-exchanger-recycling|1 heat-exchanger|2.5 steel-plate, 25 copper-plate, 2.5 pipe|0.1875|recycler|
|heat-pipe-recycling|1 heat-pipe|2.5 steel-plate, 5 copper-plate|0.0625|recycler|
|heating-tower-recycling|1 heating-tower|0.5 boiler, 1.25 heat-pipe, 5 concrete|0.625|recycler|
|heavy-armor-recycling|1 heavy-armor|25 copper-plate, 12.5 steel-plate|0.5|recycler|
|inserter-recycling|1 inserter|0.25 electronic-circuit, 0.25 iron-gear-wheel, 0.25 iron-plate|0.03125|recycler|
|lab-recycling|1 lab|2.5 electronic-circuit, 2.5 iron-gear-wheel, 1 transport-belt|0.125|recycler|
|land-mine-recycling|1 land-mine|0.0625 steel-plate, 0.125 explosives|0.3125|recycler|
|laser-turret-recycling|1 laser-turret|5 steel-plate, 5 electronic-circuit, 3 battery|1.25|recycler|
|lightning-collector-recycling|1 lightning-collector|0.25 lightning-rod, 2 supercapacitor, 0.25 accumulator|0.3125|recycler|
|lightning-rod-recycling|1 lightning-rod|3 copper-cable, 2 steel-plate, 1 stone-brick|0.3125|recycler|
|locomotive-recycling|1 locomotive|5 engine-unit, 2.5 electronic-circuit, 7.5 steel-plate|0.25|recycler|
|logistic-robot-recycling|1 logistic-robot|0.25 flying-robot-frame, 0.5 advanced-circuit|0.03125|recycler|
|long-handed-inserter-recycling|1 long-handed-inserter|0.25 iron-gear-wheel, 0.25 iron-plate, 0.25 inserter|0.03125|recycler|
|low-density-structure-recycling|1 low-density-structure|0.5 steel-plate, 5 copper-plate, 1.25 plastic-bar|0.9375|recycler|
|mech-armor-recycling|1 mech-armor|0.25 power-armor-mk2, 50 holmium-plate, 25 processing-unit, 12.5 superconductor, 12.5 supercapacitor|3.75|recycler|
|medium-electric-pole-recycling|1 medium-electric-pole|1 iron-stick, 0.5 steel-plate, 0.5 copper-cable|0.03125|recycler|
|modular-armor-recycling|1 modular-armor|7.5 advanced-circuit, 12.5 steel-plate|0.9375|recycler|
|night-vision-equipment-recycling|1 night-vision-equipment|1.25 advanced-circuit, 2.5 steel-plate|0.625|recycler|
|nuclear-reactor-recycling|1 nuclear-reactor|125 concrete, 125 steel-plate, 125 advanced-circuit, 125 copper-plate|0.5|recycler|
|offshore-pump-recycling|1 offshore-pump|0.75 pipe, 0.5 iron-gear-wheel|0.03125|recycler|
|oil-refinery-recycling|1 oil-refinery|3.75 steel-plate, 2.5 iron-gear-wheel, 2.5 stone-brick, 2.5 electronic-circuit, 2.5 pipe|0.5|recycler|
|overgrowth-jellynut-soil-recycling|1 overgrowth-jellynut-soil|0.5 artificial-jellynut-soil, 1.25 jellynut-seed, 2.5 biter-egg, 12.5 spoilage|0.625|recycler|
|overgrowth-yumako-soil-recycling|1 overgrowth-yumako-soil|0.5 artificial-yumako-soil, 1.25 yumako-seed, 2.5 biter-egg, 12.5 spoilage|0.625|recycler|
|passive-provider-chest-recycling|1 passive-provider-chest|0.25 steel-chest, 0.75 electronic-circuit, 0.25 advanced-circuit|0.03125|recycler|
|personal-laser-defense-equipment-recycling|1 personal-laser-defense-equipment|5 processing-unit, 1.25 low-density-structure, 1.25 laser-turret|0.625|recycler|
|personal-roboport-equipment-recycling|1 personal-roboport-equipment|2.5 advanced-circuit, 10 iron-gear-wheel, 5 steel-plate, 11.25 battery|0.625|recycler|
|personal-roboport-mk2-equipment-recycling|1 personal-roboport-mk2-equipment|1.25 personal-roboport-equipment, 12.5 processing-unit, 12.5 superconductor|1.25|recycler|
|piercing-rounds-magazine-recycling|1 piercing-rounds-magazine|0.25 firearm-magazine, 0.125 steel-plate, 0.25 copper-plate|0.375|recycler|
|piercing-shotgun-shell-recycling|1 piercing-shotgun-shell|0.5 shotgun-shell, 1.25 copper-plate, 0.5 steel-plate|0.5|recycler|
|pipe-to-ground-recycling|1 pipe-to-ground|1.25 pipe, 0.625 iron-plate|0.03125|recycler|
|poison-capsule-recycling|1 poison-capsule|0.75 steel-plate, 0.75 electronic-circuit, 2.5 coal|0.5|recycler|
|power-armor-mk2-recycling|1 power-armor-mk2|25 efficiency-module, 25 speed-module, 15 processing-unit, 10 electric-engine-unit, 7.5 low-density-structure|1.5625|recycler|
|power-armor-recycling|1 power-armor|10 processing-unit, 5 electric-engine-unit, 10 steel-plate|1.25|recycler|
|power-switch-recycling|1 power-switch|1.25 iron-plate, 1.25 copper-cable, 0.5 electronic-circuit|0.125|recycler|
|processing-unit-recycling|1 processing-unit|5 electronic-circuit, 0.5 advanced-circuit|0.625|recycler|
|productivity-module-2-recycling|1 productivity-module-2|1 productivity-module, 1.25 advanced-circuit, 1.25 processing-unit|1.875|recycler|
|productivity-module-3-recycling|1 productivity-module-3|1 productivity-module-2, 1.25 advanced-circuit, 1.25 processing-unit, 0.25 biter-egg|3.75|recycler|
|productivity-module-recycling|1 productivity-module|1.25 advanced-circuit, 1.25 electronic-circuit|0.9375|recycler|
|programmable-speaker-recycling|1 programmable-speaker|0.75 iron-plate, 1 iron-stick, 1.25 copper-cable, 1 electronic-circuit|0.125|recycler|
|pump-recycling|1 pump|0.25 engine-unit, 0.25 steel-plate, 0.25 pipe|0.125|recycler|
|pumpjack-recycling|1 pumpjack|1.25 steel-plate, 2.5 iron-gear-wheel, 1.25 electronic-circuit, 2.5 pipe|0.3125|recycler|
|quality-module-2-recycling|1 quality-module-2|1 quality-module, 1.25 advanced-circuit, 1.25 processing-unit|1.875|recycler|
|quality-module-3-recycling|1 quality-module-3|1 quality-module-2, 1.25 advanced-circuit, 1.25 processing-unit, 0.25 superconductor|3.75|recycler|
|quality-module-recycling|1 quality-module|1.25 electronic-circuit, 1.25 advanced-circuit|0.9375|recycler|
|radar-recycling|1 radar|1.25 electronic-circuit, 1.25 iron-gear-wheel, 2.5 iron-plate|0.03125|recycler|
|rail-chain-signal-recycling|1 rail-chain-signal|0.25 electronic-circuit, 1.25 iron-plate|0.03125|recycler|
|rail-ramp-recycling|1 rail-ramp|25 refined-concrete, 2 rail, 2.5 steel-plate|0.03125|recycler|
|rail-recycling|1 rail|0.125 stone, 0.125 iron-stick, 0.125 steel-plate|0.03125|recycler|
|rail-signal-recycling|1 rail-signal|0.25 electronic-circuit, 1.25 iron-plate|0.03125|recycler|
|rail-support-recycling|1 rail-support|5 refined-concrete, 2.5 steel-plate|0.03125|recycler|
|railgun-ammo-recycling|1 railgun-ammo|1.25 steel-plate, 2.5 copper-cable, 0.5 explosives|1.5625|recycler|
|railgun-recycling|1 railgun|2.5 tungsten-plate, 2.5 superconductor, 5 quantum-processor|0.625|recycler|
|railgun-turret-recycling|1 railgun-turret|25 quantum-processor, 7.5 tungsten-plate, 12.5 superconductor, 5 carbon-fiber|0.625|recycler|
|recycler-recycling|1 recycler|1.5 processing-unit, 5 steel-plate, 10 iron-gear-wheel, 5 concrete|0.1875|recycler|
|refined-concrete-recycling|1 refined-concrete|0.5 concrete, 0.2 iron-stick, 0.025 steel-plate|0.9375|recycler|
|repair-pack-recycling|1 repair-pack|0.5 electronic-circuit, 0.5 iron-gear-wheel|0.03125|recycler|
|requester-chest-recycling|1 requester-chest|0.25 steel-chest, 0.75 electronic-circuit, 0.25 advanced-circuit|0.03125|recycler|
|roboport-recycling|1 roboport|11.25 steel-plate, 11.25 iron-gear-wheel, 11.25 advanced-circuit|0.3125|recycler|
|rocket-launcher-recycling|1 rocket-launcher|1.25 iron-plate, 1.25 iron-gear-wheel, 1.25 electronic-circuit|0.625|recycler|
|rocket-recycling|1 rocket|0.25 explosives, 0.5 iron-plate|0.25|recycler|
|rocket-silo-recycling|1 rocket-silo|250 steel-plate, 250 concrete, 25 pipe, 50 processing-unit, 50 electric-engine-unit|1.875|recycler|
|rocket-turret-recycling|1 rocket-turret|1 rocket-launcher, 1 processing-unit, 5 carbon-fiber, 5 steel-plate, 5 iron-gear-wheel|0.625|recycler|
|selector-combinator-recycling|1 selector-combinator|0.5 advanced-circuit, 1.25 decider-combinator|0.03125|recycler|
|shotgun-recycling|1 shotgun|3.75 iron-plate, 1.25 iron-gear-wheel, 2.5 copper-plate, 1.25 wood|0.625|recycler|
|shotgun-shell-recycling|1 shotgun-shell|0.5 copper-plate, 0.5 iron-plate|0.1875|recycler|
|slowdown-capsule-recycling|1 slowdown-capsule|0.5 steel-plate, 0.5 electronic-circuit, 1.25 coal|0.5|recycler|
|small-electric-pole-recycling|1 small-electric-pole|0.125 wood, 0.25 copper-cable|0.03125|recycler|
|small-lamp-recycling|1 small-lamp|0.25 electronic-circuit, 0.75 copper-cable, 0.25 iron-plate|0.03125|recycler|
|solar-panel-equipment-recycling|1 solar-panel-equipment|0.25 solar-panel, 0.5 advanced-circuit, 1.25 steel-plate|0.625|recycler|
|solar-panel-recycling|1 solar-panel|1.25 steel-plate, 3.75 electronic-circuit, 1.25 copper-plate|0.625|recycler|
|space-platform-foundation-recycling|1 space-platform-foundation|5 steel-plate, 5 copper-cable|0.625|recycler|
|space-platform-starter-pack-recycling|1 space-platform-starter-pack|15 space-platform-foundation, 5 steel-plate, 5 processing-unit|3.75|recycler|
|speed-module-2-recycling|1 speed-module-2|1 speed-module, 1.25 advanced-circuit, 1.25 processing-unit|1.875|recycler|
|speed-module-3-recycling|1 speed-module-3|1 speed-module-2, 1.25 advanced-circuit, 1.25 processing-unit, 0.25 tungsten-carbide|3.75|recycler|
|speed-module-recycling|1 speed-module|1.25 advanced-circuit, 1.25 electronic-circuit|0.9375|recycler|
|spidertron-recycling|1 spidertron|1 exoskeleton-equipment, 0.5 fission-reactor-equipment, 0.25 rocket-turret, 0.5 radar, 0.25 raw-fish|0.625|recycler|
|splitter-recycling|1 splitter|1.25 electronic-circuit, 1.25 iron-plate, 1 transport-belt|0.0625|recycler|
|stack-inserter-recycling|1 stack-inserter|0.25 bulk-inserter, 0.25 processing-unit, 0.5 carbon-fiber, 2.5 jelly|0.03125|recycler|
|steam-engine-recycling|1 steam-engine|2 iron-gear-wheel, 1.25 pipe, 2.5 iron-plate|0.03125|recycler|
|steam-turbine-recycling|1 steam-turbine|12.5 iron-gear-wheel, 12.5 copper-plate, 5 pipe|0.1875|recycler|
|steel-furnace-recycling|1 steel-furnace|1.5 steel-plate, 2.5 stone-brick|0.1875|recycler|
|storage-chest-recycling|1 storage-chest|0.25 steel-chest, 0.75 electronic-circuit, 0.25 advanced-circuit|0.03125|recycler|
|storage-tank-recycling|1 storage-tank|5 iron-plate, 1.25 steel-plate|0.1875|recycler|
|submachine-gun-recycling|1 submachine-gun|2.5 iron-gear-wheel, 1.25 copper-plate, 2.5 iron-plate|0.625|recycler|
|substation-recycling|1 substation|2.5 steel-plate, 1.25 advanced-circuit, 1.5 copper-cable|0.03125|recycler|
|tank-recycling|1 tank|8 engine-unit, 12.5 steel-plate, 3.75 iron-gear-wheel, 2.5 advanced-circuit|0.3125|recycler|
|tesla-ammo-recycling|1 tesla-ammo|0.25 supercapacitor, 0.25 plastic-bar|1.875|recycler|
|tesla-turret-recycling|1 tesla-turret|0.25 teslagun, 2.5 supercapacitor, 2.5 processing-unit, 12.5 superconductor|1.875|recycler|
|teslagun-recycling|1 teslagun|2.5 holmium-plate, 2.5 superconductor, 7.5 plastic-bar|1.875|recycler|
|thruster-recycling|1 thruster|2.5 steel-plate, 2.5 processing-unit, 1.25 electric-engine-unit|0.625|recycler|
|toolbelt-equipment-recycling|1 toolbelt-equipment|0.75 advanced-circuit, 2.5 carbon-fiber|0.625|recycler|
|train-stop-recycling|1 train-stop|1.25 electronic-circuit, 1.5 iron-plate, 1.5 iron-stick, 0.75 steel-plate|0.03125|recycler|
|transport-belt-recycling|1 transport-belt|0.125 iron-plate, 0.125 iron-gear-wheel|0.03125|recycler|
|turbo-splitter-recycling|1 turbo-splitter|0.25 express-splitter, 3.75 tungsten-plate, 0.5 processing-unit|0.125|recycler|
|turbo-transport-belt-recycling|1 turbo-transport-belt|1.25 tungsten-plate, 0.25 express-transport-belt|0.03125|recycler|
|turbo-underground-belt-recycling|1 turbo-underground-belt|5 tungsten-plate, 0.25 express-underground-belt|0.125|recycler|
|underground-belt-recycling|1 underground-belt|1.25 iron-plate, 0.625 transport-belt|0.0625|recycler|
|uranium-cannon-shell-recycling|1 uranium-cannon-shell|0.25 cannon-shell, 0.25 uranium-238|0.75|recycler|
|uranium-rounds-magazine-recycling|1 uranium-rounds-magazine|0.25 piercing-rounds-magazine, 0.25 uranium-238|0.625|recycler|
|iron-ore-mining|—|1 iron-ore|1|burner-mining-drill, electric-mining-drill, big-mining-drill|
|copper-ore-mining|—|1 copper-ore|1|burner-mining-drill, electric-mining-drill, big-mining-drill|
|coal|—|1 coal|1|burner-mining-drill, electric-mining-drill, big-mining-drill|
|stone|—|1 stone|1|burner-mining-drill, electric-mining-drill, big-mining-drill|
|uranium-ore|1 sulfuric-acid|1 uranium-ore|2|electric-mining-drill, big-mining-drill|
|crude-oil|—|10 crude-oil|1|pumpjack|
|tungsten-ore|—|1 tungsten-ore|5|big-mining-drill|
|calcite|—|1 calcite|1|burner-mining-drill, electric-mining-drill, big-mining-drill|
|sulfuric-acid-geyser-mining|—|10 sulfuric-acid|1|pumpjack|
|scrap|—|1 scrap|0.5|burner-mining-drill, electric-mining-drill, big-mining-drill|
|lithium-brine|—|1 lithium-brine|1|pumpjack|
|fluorine|—|1 fluorine|1|pumpjack|
|nauvis-vulcanus|—|0.559309 metallic-asteroid-chunk, 0.293794 carbonic-asteroid-chunk, 0.146897 oxide-asteroid-chunk|1|—|
|nauvis-gleba|—|0.379822 metallic-asteroid-chunk, 0.473541 carbonic-asteroid-chunk, 0.146637 oxide-asteroid-chunk|1|—|
|nauvis-fulgora|—|0.5 metallic-asteroid-chunk, 0.355556 carbonic-asteroid-chunk, 0.144444 oxide-asteroid-chunk|1|—|
|vulcanus-gleba|—|0.435156 metallic-asteroid-chunk, 0.439844 carbonic-asteroid-chunk, 0.125 oxide-asteroid-chunk|1|—|
|gleba-fulgora|—|0.388122 metallic-asteroid-chunk, 0.486878 carbonic-asteroid-chunk, 0.125 oxide-asteroid-chunk|1|—|
|gleba-aquilo|—|0.0954357 metallic-asteroid-chunk, 0.222319 carbonic-asteroid-chunk, 0.682245 oxide-asteroid-chunk|1|—|
|fulgora-aquilo|—|0.176281 metallic-asteroid-chunk, 0.170749 carbonic-asteroid-chunk, 0.65297 oxide-asteroid-chunk|1|—|
|aquilo-solar-system-edge|—|0.389579 metallic-asteroid-chunk, 0.273741 carbonic-asteroid-chunk, 0.33668 oxide-asteroid-chunk|1|—|
|solar-system-edge-shattered-planet|—|0.160615 metallic-asteroid-chunk, 0.14405 carbonic-asteroid-chunk, 0.132092 oxide-asteroid-chunk, 0.563244 promethium-asteroid-chunk|1|—|
|solar-system-edge|—|0.3 metallic-asteroid-chunk, 0.5 carbonic-asteroid-chunk, 0.2 oxide-asteroid-chunk|1|—|
|shattered-planet|—|0.0253378 metallic-asteroid-chunk, 0.0760135 carbonic-asteroid-chunk, 0.0337838 oxide-asteroid-chunk, 0.864865 promethium-asteroid-chunk|1|—|
|nauvis|—|0.5 metallic-asteroid-chunk, 0.333333 carbonic-asteroid-chunk, 0.166667 oxide-asteroid-chunk|1|—|
|vulcanus|—|0.625 metallic-asteroid-chunk, 0.25 carbonic-asteroid-chunk, 0.125 oxide-asteroid-chunk|1|—|
|gleba|—|0.25 metallic-asteroid-chunk, 0.625 carbonic-asteroid-chunk, 0.125 oxide-asteroid-chunk|1|—|
|fulgora|—|0.5 metallic-asteroid-chunk, 0.375 carbonic-asteroid-chunk, 0.125 oxide-asteroid-chunk|1|—|
|aquilo|—|0.0434783 metallic-asteroid-chunk, 0.0869565 carbonic-asteroid-chunk, 0.869565 oxide-asteroid-chunk|1|—|

## Riset

Biaya dan waktu per unit riset, belum dikalikan jumlah unit. Node tanpa biaya di tabel dapat memakai pemicu aksi. Level berulang mengikuti representasi kalkulator.

|ID|Prasyarat langsung|Paket per unit|Detik|
|---|---|---|---:|
|steam-power|—|—|—|
|electronics|—|—|—|
|automation-science-pack-technology|steam-power, electronics|—|—|
|steel-axe|steel-processing|—|—|
|space-science-pack-technology|space-platform|—|—|
|oil-processing|oil-gathering|—|—|
|uranium-processing-technology|uranium-mining|—|—|
|recycling|planet-discovery-fulgora|—|—|
|space-platform|rocket-silo-technology|—|—|
|calcite-processing|planet-discovery-vulcanus|—|—|
|tungsten-carbide-technology|planet-discovery-vulcanus|—|—|
|big-mining-drill-technology|foundry-technology, electric-mining-drill-technology|—|—|
|foundry-technology|calcite-processing, tungsten-carbide-technology|—|—|
|tungsten-steel|big-mining-drill-technology|—|—|
|metallurgic-science-pack-technology|tungsten-steel|—|—|
|agriculture|planet-discovery-gleba|—|—|
|yumako-technology|agriculture|—|—|
|biochamber-technology|yumako-technology, jellynut-technology|—|—|
|jellynut-technology|agriculture|—|—|
|bioflux-technology|biochamber-technology|—|—|
|artificial-soil|yumako-technology, jellynut-technology|—|—|
|bacteria-cultivation|bioflux-technology|—|—|
|bioflux-processing|bioflux-technology|—|—|
|agricultural-science-pack-technology|bioflux-processing, bacteria-cultivation, artificial-soil|—|—|
|biter-egg-handling|captivity|—|—|
|holmium-processing|recycling|—|—|
|electromagnetic-plant-technology|holmium-processing|—|—|
|electromagnetic-science-pack-technology|electromagnetic-plant-technology|—|—|
|heating-tower-technology|planet-discovery-gleba|—|—|
|lithium-processing|planet-discovery-aquilo|—|—|
|cryogenic-plant-technology|lithium-processing|—|—|
|cryogenic-science-pack-technology|cryogenic-plant-technology|—|—|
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
|quality-module-technology|modules|1 automation-science-pack, 1 logistic-science-pack|30|
|fish-breeding-technology|tree-seeding|1 space-science-pack, 1 agricultural-science-pack|60|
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
|rocket-silo-technology|concrete-technology, rocket-fuel-technology, processing-unit-technology, logistic-robotics, low-density-structure-technology, advanced-material-processing-2|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|60|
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
|exoskeleton-equipment-technology|processing-unit-technology, electric-engine, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|personal-roboport-equipment-technology|construction-robotics, solar-panel-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|advanced-oil-processing-technology|chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|uranium-mining|chemical-science-pack-technology, concrete-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|nuclear-power|uranium-processing-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|mining-productivity-2|mining-productivity-1, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|60|
|advanced-combinators|circuit-network, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack|30|
|health|agricultural-science-pack-technology, utility-science-pack-technology, military-science-pack-technology|1 military-science-pack, 1 utility-science-pack, 1 agricultural-science-pack|60|
|physical-projectile-damage-5|physical-projectile-damage-4, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|weapon-shooting-speed-5|weapon-shooting-speed-4, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|laser-shooting-speed-3|laser-shooting-speed-2|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|laser-shooting-speed-4|laser-shooting-speed-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|60|
|follower-robot-count-3|follower-robot-count-2, chemical-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|military-3|chemical-science-pack-technology, military-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|tank-technology|automobilism, military-3, explosives-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
|explosive-rocketry|rocketry, military-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack|30|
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
|nuclear-fuel-reprocessing-technology|nuclear-power, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|mining-productivity-3|mining-productivity-2, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|elevated-rail|concrete-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|30|
|steel-plate-productivity|production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack|60|
|worker-robots-speed-3|worker-robots-speed-2, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|worker-robots-speed-4|worker-robots-speed-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|battery-mk2-equipment-technology|battery-equipment-technology, power-armor-technology, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack|30|
|logistic-system|space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|30|
|speed-module-2-technology|speed-module-technology, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|30|
|productivity-module-2-technology|productivity-module-technology, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|30|
|efficiency-module-2-technology|efficiency-module-technology, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|30|
|kovarex-enrichment-process-technology|uranium-processing-technology, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|30|
|quality-module-2-technology|quality-module-technology, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|30|
|space-platform-thruster|space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|60|
|planet-discovery-vulcanus|space-platform-thruster|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|60|
|planet-discovery-gleba|space-platform-thruster, landfill-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|60|
|planet-discovery-fulgora|space-platform-thruster, electric-energy-accumulators|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack|60|
|physical-projectile-damage-6|physical-projectile-damage-5, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|60|
|stronger-explosives-4|stronger-explosives-3, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|refined-flammables-4|refined-flammables-3, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
|refined-flammables-5|refined-flammables-4|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|60|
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
|power-armor-mk2-technology|power-armor-technology, military-4, speed-module-technology, efficiency-module-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|research-speed-6|research-speed-5, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|30|
|worker-robots-speed-5|worker-robots-speed-4, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|worker-robots-storage-3|worker-robots-storage-2, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack|60|
|fission-reactor-equipment-technology|utility-science-pack-technology, power-armor-technology, military-science-pack-technology, nuclear-power|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|destroyer|military-4, distractor, speed-module-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack|30|
|electric-weapons-damage-1|destroyer|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack|30|
|cliff-explosives-technology|explosives-technology, military-science-pack-technology, metallurgic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|30|
|coal-liquefaction-technology|metallurgic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|30|
|speed-module-3-technology|speed-module-2-technology, metallurgic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|60|
|asteroid-reprocessing|metallurgic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|60|
|low-density-structure-productivity|production-science-pack-technology, metallurgic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 metallurgic-science-pack|60|
|productivity-module-3-technology|productivity-module-2-technology, biter-egg-handling|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|efficiency-module-3-technology|efficiency-module-2-technology, agricultural-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|toolbelt-equipment-technology|power-armor-technology, toolbelt, carbon-fiber-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 agricultural-science-pack|30|
|tree-seeding|agricultural-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|carbon-fiber-technology|agricultural-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|plastic-bar-productivity|agricultural-science-pack-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 agricultural-science-pack|60|
|rocket-fuel-productivity|agricultural-science-pack-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 agricultural-science-pack|60|
|quality-module-3-technology|quality-module-2-technology, electromagnetic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|lightning-collector-technology|electromagnetic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|processing-unit-productivity|electromagnetic-science-pack-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 electromagnetic-science-pack|60|
|scrap-recycling-productivity|electromagnetic-science-pack-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 electromagnetic-science-pack|60|
|rocket-part-productivity|cryogenic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 cryogenic-science-pack|60|
|physical-projectile-damage-7|physical-projectile-damage-6, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|stronger-explosives-5|stronger-explosives-4, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|stronger-explosives-6|stronger-explosives-5|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|refined-flammables-6|refined-flammables-5, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|laser-weapons-damage-7|laser-weapons-damage-6, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|atomic-bomb-technology|military-4, kovarex-enrichment-process-technology, rocketry|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|45|
|electric-weapons-damage-2|electric-weapons-damage-1, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|worker-robots-speed-6|worker-robots-speed-5, space-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack|60|
|turbo-transport-belt-technology|metallurgic-science-pack-technology, logistics-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|60|
|epic-quality|agricultural-science-pack-technology, utility-science-pack-technology, quality-module-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|rocket-turret-technology|rocketry, carbon-fiber-technology, stronger-explosives-2|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 space-science-pack, 1 agricultural-science-pack|30|
|captivity|agricultural-science-pack-technology, military-3, rocketry|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|personal-roboport-mk2-equipment-technology|personal-roboport-equipment-technology, electromagnetic-science-pack-technology, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|30|
|battery-mk3-equipment-technology|battery-mk2-equipment-technology, electromagnetic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|follower-robot-count-5|follower-robot-count-4, space-science-pack-technology, production-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack|30|
|artillery-shell-range-1|artillery|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|60|
|artillery-shell-speed-1|artillery|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|60|
|artillery|military-4, metallurgic-science-pack-technology, radar-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|30|
|artillery-shell-damage-1|artillery|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack|60|
|stronger-explosives-7|stronger-explosives-6, agricultural-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|refined-flammables-7|refined-flammables-6, agricultural-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|stack-inserter-technology|carbon-fiber-technology, production-science-pack-technology, utility-science-pack-technology, bulk-inserter-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|transport-belt-capacity-1|stack-inserter-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|transport-belt-capacity-2|transport-belt-capacity-1|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|overgrowth-soil|biter-egg-handling, production-science-pack-technology, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|advanced-asteroid-processing|agricultural-science-pack-technology, production-science-pack-technology, utility-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|asteroid-productivity|advanced-asteroid-processing|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|energy-shield-mk2-equipment-technology|energy-shield-equipment-technology, military-4, electromagnetic-science-pack-technology, power-armor-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 space-science-pack, 1 utility-science-pack, 1 electromagnetic-science-pack|30|
|electric-weapons-damage-3|electric-weapons-damage-2, tesla-weapons|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|electric-weapons-damage-4|electric-weapons-damage-3|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|worker-robots-speed-7|worker-robots-speed-6, electromagnetic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|mech-armor-technology|electromagnetic-science-pack-technology, power-armor-mk2-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|tesla-weapons|electromagnetic-science-pack-technology, military-4|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack|60|
|railgun-damage-1|railgun-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack|60|
|biolab-technology|biter-egg-handling, production-science-pack-technology, utility-science-pack-technology, uranium-processing-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|60|
|spidertron-technology|rocket-turret-technology, exoskeleton-equipment-technology, fission-reactor-equipment-technology, military-4, production-science-pack-technology, radar-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 agricultural-science-pack|30|
|rail-support-foundations|electromagnetic-science-pack-technology, utility-science-pack-technology, metallurgic-science-pack-technology, elevated-rail|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 electromagnetic-science-pack|30|
|railgun-shooting-speed-1|railgun-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|planet-discovery-aquilo|rocket-turret-technology, advanced-asteroid-processing, heating-tower-technology, asteroid-reprocessing, electromagnetic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack|60|
|legendary-quality|cryogenic-science-pack-technology, epic-quality|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|railgun-technology|quantum-processor-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 electromagnetic-science-pack, 1 agricultural-science-pack, 1 cryogenic-science-pack|60|
|quantum-processor-technology|cryogenic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|fusion-reactor-technology|quantum-processor-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|fusion-reactor-equipment-technology|fusion-reactor-technology, fission-reactor-equipment-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|promethium-science-pack-technology|biter-egg-handling, fusion-reactor-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|foundation-technology|cryogenic-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|captive-biter-spawner-technology|cryogenic-science-pack-technology, biter-egg-handling, kovarex-enrichment-process-technology|1 automation-science-pack, 1 logistic-science-pack, 1 chemical-science-pack, 1 military-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 agricultural-science-pack, 1 electromagnetic-science-pack, 1 cryogenic-science-pack|60|
|research-productivity|promethium-science-pack-technology|1 automation-science-pack, 1 logistic-science-pack, 1 military-science-pack, 1 chemical-science-pack, 1 production-science-pack, 1 utility-science-pack, 1 space-science-pack, 1 metallurgic-science-pack, 1 electromagnetic-science-pack, 1 agricultural-science-pack, 1 cryogenic-science-pack, 1 promethium-science-pack|120|
