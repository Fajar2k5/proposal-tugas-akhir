= ANALISIS MASALAH DAN RANCANGAN SOLUSI

== Analisis Masalah

Masalah utama pada _Coverless Image Steganography_ (CIS) berbasis pembangkitan wajah karakter anime adalah menyintesis citra _stego_ yang atribut visualnya terbaca akurat di penerima, sembari menjaga kapasitas penyembunyian, ketahanan transmisi, dan keamanan anti-steganalisis. Metode acuan ACGAN-SRGAN masih menghadapi empat kendala teknis:

+ Ketajaman atribut berukuran kecil.\
  Interaksi _adversarial_ dengan _auxiliary classifier_ pada ACGAN memicu ketidakstabilan gradien dan _intra-class mode collapse_ saat menghadapi _class imbalance_ @kang2021reacgan, sedangkan ketiadaan _attention_ spasial menyebabkan lima atribut kecil (_hair style_, _glasses_, _hat_, _smile_, dan _jewelry_) tertahan pada _F1-Score_ 0,46 hingga 0,56 pasca-SRGAN.
+ Efisiensi dan batasan _super-resolution_.\
  Penambahan SRGAN di dua sisi transmisi untuk menaikkan resolusi dari $128 times 128$ ke $512 times 512$ piksel membentuk _pipeline_ ganda yang kurang efisien. Karena _super-resolution_ bersifat _ill-posed inverse problem_ @wang2021sr tanpa pengondisian semantik, SRGAN tidak mampu memulihkan atribut wajah yang sejak awal gagal dibentuk oleh ACGAN.
+ Keterbatasan kapasitas dan akurasi ekstraksi atribut.\
  Ketergantungan pada _Illustration2Vec_ berarsitektur CNN awal membatasi kosakata hingga 512 _tag_ sehingga kapasitas penyembunyian dan akurasi pembacaan atribut kecil tetap rendah.
+ Kerentanan terhadap gangguan saluran transmisi.\
  Pemulihan atribut di penerima masih rentan terhadap rotasi, _scaling_, dan derau (_Gaussian_, _Salt & Pepper_, _Speckle_) pada metode #cite(<rehman2024coverless>, form: "prose"), serta penapisan spasial (_Median_, _Mean_, _Gaussian filtering_) pada metode #cite(<cao2020coverless>, form: "prose").

Oleh karena itu, diperlukan sistem CIS yang mampu membangkitkan citra karakter anime $512 times 512$ piksel secara satu tahap serta ekstraktor _multi-label_ modern berkapasitas lebih besar.

== Gambaran Umum Solusi

Berdasarkan analisis pada Subbab III.1, solusi yang diusulkan adalah sistem CIS berbasis pembangkitan wajah karakter anime yang memadukan satu model LSTM, PRNG kunci rahasia bersama, pembangkit LDM domain citra anime dan ControlNet di pengirim, serta _auto-tagger_ modern di penerima. LDM dipilih menggantikan ACGAN-SRGAN dan DDPM ruang piksel karena pelatihan berbasis _likelihood_ yang bebas _mode collapse_ @dhariwal2021diffusion, efisiensi ruang laten VAE, serta _Cross-Attention_ @rombach2022ldm @hertz2023prompt dan CFG @ho2022cfg yang menyelaraskan tiap token _tag_ ke area spasial piksel dalam satu tahap $512 times 512$ piksel. Berbeda dari skema difusi berbasis inversi DDIM @peng2023stegaddpm @yu2023cross yang rentan terhadap galat numerik inversi dan transformasi geometri, penyandian pesan pada atribut semantik wajah bersama ControlNet @zhang2023controlnet menjaga keterbacaan serta konsistensi proporsi wajah antarsel _grid_ $8 times 8$. Pada sisi penerima, _auto-tagger_ modern berbasis ResNet, ConvNeXt, dan _Swin Transformer_ dipilih menggantikan _Illustration2Vec_ @saito2015i2v karena bidang reseptif luas, _attention_ lokal, dan kosakata Danbooru yang lebih kaya guna menekan BER pada fitur kecil @he2016resnet @liu2022convnext @liu2021swin.

Pembangkit dan ekstraktor memanfaatkan bobot _pretrained_ kandidat LDM dan _auto-tagger_ modern, sedangkan satu model LSTM dilatih pada urutan _tag_ Danbooru terkurasi untuk kapasitas minimal 20 bit per karakter. Sistem dibangun menggunakan Python, PyTorch, dan OpenCV, lalu dievaluasi terhadap metode acuan berdasarkan kapasitas, akurasi atribut, ketajaman citra, ketahanan transmisi, dan steganalisis. Alur utama sistem ditunjukkan pada @fig-alur-sistem.

#figure(
  image("../assets/gambar-3-1-alur-sistem.svg", width: 88%),
  caption: [Diagram alir proses utama sistem yang diusulkan],
) <fig-alur-sistem>

Pada sisi pengirim, pesan teks ASCII beserta kunci rahasia bersama (_shared secret key_) diubah menjadi deretan bit dan dibagi ke dalam segmen minimal 20 bit per karakter. Pemetaan ke himpunan _tag_ Danbooru dilakukan secara deterministik menggunakan satu model LSTM yang memprediksi probabilitas bersyarat $p(l_n | l_1, l_2, dots, l_(n-1))$ @yang2019rnnstega @cao2020coverless guna menjaga koherensi visual kombinasi _tag_, sekaligus lebih fleksibel dibandingkan LSTM 12 _output layer_ @rehman2024coverless saat kapasitas diperluas. Peran PRNG dibatasi pada dua titik agar keamanan kunci terjaga tanpa mengganggu determinisme dekode LSTM: pada titik pertama, PRNG ber-_seed_ kunci membentuk tabel $M = f_M ("Key")$ untuk atribut awal $l_1$, sedangkan tiap slot ke-$n$ ($n >= 2$) pembawa $m$ bit dipilih dari $2^m$ kandidat teratas keluaran LSTM sesuai segmen bit pesan.

Himpunan _tag_ dirangkai menjadi _prompt_ menuju LDM dan peta wajah ControlNet guna membangkitkan sub-citra karakter anime $512 times 512$ piksel secara satu tahap. Pada titik kedua, PRNG yang sama membangkitkan permutasi indeks $I = f_I (I_0, "Key")$ untuk menyusun 64 sub-citra pada matriks _grid_ $8 times 8$ beserta sel pengecoh (_dummy_) pada indeks 0.

Pada sisi penerima, citra _stego_ dipotong menjadi 64 sub-citra, lalu urutannya dipulihkan dan sel indeks 0 dipisahkan melalui PRNG titik kedua. Setiap sub-citra pesan diekstraksi _tag_-nya oleh _auto-tagger_ terkalibrasi; atribut $l_1$ didekode melalui tabel $M = f_M ("Key")$, sedangkan atribut ke-$2$ hingga ke-$N$ didekode oleh model LSTM yang sama guna memulihkan teks ASCII asli.

Penentuan konfigurasi optimal dilakukan melalui evaluasi komparatif bertahap: setelah kalibrasi _threshold_ kandidat _auto-tagger_ pada sampel Danbooru, seluruh pasangan LDM dan _auto-tagger_ diuji pada _clean channel_ berdasarkan _F1-Score_ dan ketajaman visual untuk memilih satu pasangan terbaik sebelum menjalani pengujian transmisi dan steganalisis.
