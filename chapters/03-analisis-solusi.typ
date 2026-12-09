= ANALISIS MASALAH DAN RANCANGAN SOLUSI

== Analisis Masalah

Masalah utama pada _Coverless Image Steganography_ (CIS) berbasis pembangkitan wajah karakter anime adalah menyintesis citra _stego_ yang atribut visualnya terbaca akurat di penerima, sembari menjaga kapasitas penyembunyian, ketahanan transmisi, dan keamanan anti-steganalisis. Metode acuan ACGAN-SRGAN masih menghadapi empat kendala teknis:

+ Ketajaman atribut berukuran kecil.\
  ACGAN tanpa mekanisme _attention_ spasial mengalami ketidakseimbangan kelas dan gagal menyintesis lima atribut kecil (_hair style_, _glasses_, _hat_, _smile_, dan _jewelry_) secara tajam, sehingga _F1-Score_ pasca-SRGAN tertahan pada rentang 0,46 hingga 0,56.
+ Efisiensi arsitektur pembangkit.\
  Penambahan SRGAN di dua sisi transmisi untuk menaikkan resolusi dari $128 times 128$ ke $512 times 512$ piksel membentuk _pipeline_ ganda yang kurang efisien dan tidak memulihkan atribut semantik yang gagal dibentuk oleh ACGAN.
+ Keterbatasan kapasitas dan akurasi ekstraksi atribut.\
  Ketergantungan pada _Illustration2Vec_ berarsitektur CNN awal membatasi kosakata hingga 512 _tag_ sehingga kapasitas penyembunyian dan akurasi pembacaan atribut kecil tetap rendah.
+ Kerentanan terhadap gangguan saluran transmisi.\
  Pemulihan atribut di penerima masih rentan terhadap rotasi, _scaling_, dan derau (_Gaussian_, _Salt & Pepper_, _Speckle_) pada metode #cite(<rehman2024coverless>, form: "prose"), serta penapisan spasial (_Median_, _Mean_, _Gaussian filtering_) pada metode #cite(<cao2020coverless>, form: "prose").

Oleh karena itu, diperlukan sistem CIS yang mampu membangkitkan citra karakter anime $512 times 512$ piksel secara satu tahap serta ekstraktor _multi-label_ modern berkapasitas lebih besar.

== Gambaran Umum Solusi

Berdasarkan analisis pada Subbab III.1, solusi yang diusulkan adalah sistem CIS berbasis pembangkitan wajah karakter anime yang memadukan pemetaan satu model LSTM dan PRNG kunci rahasia bersama, pembangkit _Text-to-Image_ berbasis LDM domain citra anime dan ControlNet di pengirim, serta _auto-tagger_ modern domain citra anime di penerima. LDM dengan _Cross-Attention_ dan ControlNet menggantikan _pipeline_ ganda ACGAN-SRGAN agar citra $512 times 512$ piksel disintesis satu tahap dengan ketajaman atribut terjaga, sedangkan _auto-tagger_ modern menggantikan _Illustration2Vec_ untuk memperluas ruang _tag_ dan akurasi ekstraksi.

Pembangkit dan ekstraktor memanfaatkan bobot _pretrained_ kandidat LDM serta kandidat _auto-tagger_ modern (ResNet, ConvNeXt, dan _Swin Transformer_), sedangkan satu model LSTM dilatih pada urutan _tag_ wajah Danbooru terkurasi untuk kapasitas minimal 20 bit per karakter. Sistem dibangun dengan Python, PyTorch, dan OpenCV, serta dievaluasi menggunakan metrik ketajaman tanpa referensi (_Tenengrad_, _Variance_, _Vollath_, SMD, _Entropy_, _Edge Density_, _Median Absolute Deviation_, dan _Local Standard Deviation_) dan perangkat steganalisis Xu-Net, _Unmasking Deception_, _Stegdetect_, _StegExpose_, serta _StegoSuite_. Alur utama sistem ditunjukkan pada @fig-alur-sistem.

#figure(
  image("../assets/gambar-3-1-alur-sistem.svg", width: 100%),
  caption: [Diagram alir proses utama sistem yang diusulkan],
) <fig-alur-sistem>

Pada sisi pengirim, pesan teks ASCII beserta kunci rahasia bersama (_shared secret key_) diubah menjadi deretan bit biner dan dibagi ke dalam segmen minimal 20 bit per karakter. Pemetaan segmen bit ke himpunan _tag_ atribut Danbooru dilakukan secara deterministik menggunakan satu model LSTM dan PRNG yang perannya dibatasi pada dua titik saja. Pada titik pertama, PRNG ber-_seed_ kunci rahasia membentuk tabel pemetaan atribut awal $M = f_M ("Key")$ untuk memetakan segmen bit pertama ke atribut $l_1$. Selanjutnya, untuk tiap slot ke-$n$ ($n >= 2$) pembawa $m$ bit, model LSTM memprediksi distribusi probabilitas bersyarat $p(l_n | l_1, l_2, dots, l_(n-1))$, lalu sistem memilih label dari $2^m$ kandidat teratas sesuai indeks segmen bit pesan.

Himpunan _tag_ keluaran LSTM dirangkai menjadi _prompt_ dan diteruskan ke LDM domain citra anime bersama peta struktur wajah ControlNet guna menghasilkan sub-citra karakter anime $512 times 512$ piksel secara satu tahap. Pada titik kedua, PRNG dengan kunci rahasia yang sama membangkitkan permutasi indeks $I = f_I (I_0, "Key")$ untuk menyusun 64 sub-citra ke dalam matriks _grid_ $8 times 8$ sekaligus menempatkan sel pengecoh (_dummy_) pada indeks 0.

Pada sisi penerima, citra _stego_ dipotong menjadi 64 sub-citra, lalu urutan posisinya dipulihkan dan sel pengecoh pada indeks 0 dipisahkan menggunakan PRNG titik kedua. Setiap sub-citra pembawa pesan diekstraksi probabilitas _tag_-nya oleh _auto-tagger_ modern berambang batas (_threshold_) terkalibrasi. Atribut pertama $l_1$ dibalikkan menjadi bit awal melalui tabel $M = f_M ("Key")$ (titik pertama), sedangkan atribut ke-$2$ hingga ke-$N$ didekode oleh model LSTM yang sama persis dengan pengirim untuk memulihkan teks ASCII asli.

Untuk memilih konfigurasi optimal, penelitian ini menerapkan evaluasi komparatif bertahap. Setelah kalibrasi _threshold_ kandidat _auto-tagger_ pada sampel Danbooru, citra uji dibangkitkan oleh kandidat LDM dan dievaluasi seluruh kandidat _auto-tagger_ pada _clean channel_ untuk memilih satu pasangan terbaik berdasarkan _F1-Score_ dan ketajaman visual. Pengujian berat (geometri, derau, penapisan spasial, dan steganalisis) selanjutnya dijalankan pada pasangan terbaik tersebut.
