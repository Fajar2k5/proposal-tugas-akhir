= ANALISIS MASALAH DAN RANCANGAN SOLUSI

== Analisis Masalah

Masalah utama pada _Coverless Image Steganography_ (CIS) berbasis pembangkitan wajah karakter anime adalah menyintesis citra _stego_ yang atribut visualnya terbaca akurat di penerima, sembari menjaga kapasitas penyembunyian, ketahanan transmisi, dan keamanan anti-steganalisis. Metode acuan ACGAN-SRGAN masih menghadapi empat kendala teknis:

+ Ketajaman atribut berukuran kecil.\
  ACGAN tanpa mekanisme _attention_ spasial mengalami ketidakstabilan pelatihan saat menghadapi distribusi kelas yang tidak seimbang, sehingga gagal menyintesis lima atribut kecil (_hair style_, _glasses_, _hat_, _smile_, dan _jewelry_) secara tajam dengan nilai _F1-Score_ tertahan pada rentang 0,46 hingga 0,56 pasca-SRGAN.
+ Efisiensi dan batasan _super-resolution_.\
  Penambahan SRGAN di kedua sisi transmisi untuk menaikkan resolusi dari $128 times 128$ ke $512 times 512$ piksel membentuk _pipeline_ ganda yang kurang efisien. Karena proses _super-resolution_ hanya memperjelas tekstur dari citra beresolusi rendah tanpa pengondisian semantik, SRGAN tidak dapat memulihkan atribut wajah yang sejak awal gagal dibentuk oleh ACGAN.
+ Keterbatasan kapasitas dan akurasi ekstraksi atribut.\
  Ketergantungan pada _Illustration2Vec_ membatasi kosakata pengenalan hingga 512 _tag_ sehingga kapasitas penyembunyian dan akurasi pembacaan atribut kecil tetap rendah.
+ Kerentanan terhadap gangguan saluran transmisi.\
  Pemulihan atribut di penerima masih rentan terhadap rotasi, _scaling_, dan derau (_Gaussian_, _Salt & Pepper_, _Speckle_) pada metode #cite(<rehman2024coverless>, form: "prose"), serta penapisan spasial (_Median_, _Mean_, _Gaussian filtering_) pada metode #cite(<cao2020coverless>, form: "prose").

Oleh karena itu, diperlukan sistem CIS yang mampu membangkitkan citra karakter anime $512 times 512$ piksel secara satu tahap serta ekstraktor _multi-label_ modern berkapasitas lebih besar.

== Gambaran Umum Solusi

Berdasarkan analisis pada Subbab III.1, penelitian ini mengusulkan sistem CIS berbasis pembangkitan wajah karakter anime yang memadukan satu model LSTM, PRNG kunci rahasia bersama, pembangkit LDM domain citra anime dan ControlNet di pengirim, serta _auto-tagger_ modern di penerima. LDM dipilih sebagai pengganti ACGAN-SRGAN karena pelatihannya lebih stabil tanpa _mode collapse_, berjalan efisien pada ruang laten, serta dilengkapi _Cross-Attention_ dan _Classifier-Free Guidance_ untuk menyintesis citra $512 times 512$ piksel secara satu tahap.

Pendekatan penyandian pesan pada atribut semantik wajah yang dikendalikan ControlNet turut dipertahankan agar sistem terhindar dari galat inversi maupun kerentanan transformasi geometri seperti pada skema difusi berbasis inversi DDIM. Pada sisi penerima, _auto-tagger_ modern berbasis ResNet, ConvNeXt, dan _Swin Transformer_ dipilih menggantikan _Illustration2Vec_ karena memiliki kosakata Danbooru yang jauh lebih luas dan diharapkan lebih peka terhadap detail atribut berukuran kecil.

Pembangkit dan ekstraktor akan memanfaatkan bobot _pretrained_ kandidat LDM serta kandidat _auto-tagger_ modern, sedangkan satu model LSTM akan dilatih pada urutan _tag_ Danbooru terkurasi untuk target kapasitas minimal 20 bit per karakter. Sistem akan dibangun menggunakan Python, PyTorch, dan OpenCV, serta dievaluasi terhadap metode acuan berdasarkan kapasitas, akurasi atribut, ketajaman citra, ketahanan transmisi, dan steganalisis. Alur utama sistem ditunjukkan pada @fig-alur-sistem.

#figure(
  image("../assets/gambar-3-1-alur-sistem.svg", width: 92%),
  caption: [Diagram alir proses utama sistem yang diusulkan],
) <fig-alur-sistem>

Pada sisi pengirim, pesan teks ASCII beserta kunci rahasia bersama (_shared secret key_) akan diubah menjadi deretan bit dan dibagi ke dalam segmen minimal 20 bit per karakter. Pemetaan ke himpunan _tag_ Danbooru dirancang secara deterministik menggunakan satu model LSTM yang memprediksi probabilitas bersyarat $p(l_n | l_1, l_2, dots, l_(n-1))$ guna menjaga kewajaran kombinasi visual _tag_, sekaligus lebih fleksibel dibandingkan LSTM dengan 12 _output layer_ terpisah saat kapasitas diperluas. Peran PRNG dibatasi pada dua titik: titik pertama membentuk tabel pemetaan atribut awal $M = f_M ("Key")$ untuk atribut $l_1$, sedangkan tiap slot ke-$n$ ($n >= 2$) pembawa $m$ bit dipilih dari $2^m$ kandidat teratas keluaran LSTM sesuai segmen bit pesan.

Himpunan _tag_ yang terbentuk akan dirangkai menjadi _prompt_ teks menuju LDM domain citra anime bersama peta struktur wajah ControlNet untuk membangkitkan sub-citra beresolusi $512 times 512$ piksel secara satu tahap. Pada titik kedua, PRNG dengan kunci yang sama akan membangkitkan permutasi indeks $I = f_I (I_0, "Key")$ untuk menyusun 64 sub-citra ke dalam matriks _grid_ $8 times 8$ beserta sel pengecoh (_dummy_) pada indeks 0.

Pada sisi penerima, citra _stego_ akan dipotong menjadi 64 sub-citra, lalu urutannya dipulihkan dan sel indeks 0 dipisahkan melalui PRNG titik kedua. Setiap sub-citra pesan diekstraksi probabilitas _tag_-nya oleh _auto-tagger_ modern berambang batas (_threshold_) terkalibrasi. Atribut pertama $l_1$ didekode melalui tabel $M = f_M ("Key")$, sedangkan atribut ke-$2$ hingga ke-$N$ didekode oleh model LSTM yang sama guna memulihkan teks ASCII asli.

Pemilihan konfigurasi optimal akan dilakukan melalui evaluasi bertahap: setelah kalibrasi ambang batas kandidat _auto-tagger_ pada sampel Danbooru, seluruh kombinasi LDM dan _auto-tagger_ akan diuji pada kondisi _clean channel_ berdasarkan _F1-Score_ dan ketajaman visual untuk menentukan satu pasangan terbaik sebelum menjalani pengujian ketahanan dan steganalisis.
