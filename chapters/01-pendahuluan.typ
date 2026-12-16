= PENDAHULUAN

== Latar Belakang

Transmisi informasi rahasia melalui saluran publik memerlukan mekanisme perlindungan agar pesan tidak terdeteksi oleh pihak yang tidak berwenang. Steganografi citra tradisional menyembunyikan informasi dengan memodifikasi nilai piksel atau koefisien frekuensi pada citra pembawa (_carrier image_), seperti melalui teknik _Least Significant Bit_ (LSB) @marvel1999spread. Namun, modifikasi tersebut tetap meninggalkan jejak statistik yang membuat citra _stego_ rentan terhadap deteksi steganalisis maupun pengamatan visual. Untuk menghindari jejak modifikasi tersebut, dikembangkan teknik bernama _Coverless Image Steganography_ (CIS) dengan menyamarkan pesan rahasia tanpa perlu menyisipkan bit pesan ke dalam sebuah citra sampul eksternal @zhou2015coverless.

Generasi awal CIS menggunakan pendekatan pencarian citra pada suatu basis data untuk menemukan citra _stego_ yang nilai _hash_-nya sesuai dengan deretan segmen bit pesan rahasia, tetapi teknik ini memiliki kapasitas penyembunyian yang sangat kecil dan membutuhkan penyimpanan ribuan citra agar dapat menyediakan berbagai nilai _hash_ yang diperlukan. Keterbatasan ini mendorong pendekatan berbasis pembangkitan citra, seperti yang diperkenalkan #cite(<cao2020coverless>, form: "prose") melalui pembangkitan wajah karakter anime menggunakan _Auxiliary Classifier Generative Adversarial Network_ (ACGAN).

Pada penelitan #cite(<cao2020coverless>, form: "prose"), deretan bit pesan rahasia dipetakan oleh jaringan _Long Short-Term Memory_ (LSTM) menjadi kumpulan atribut wajah karakter anime. Kemudian, ACGAN membangkitkan citra wajah yang memiliki atribut tersebut. Citra tersebut selanjutnya diekstraksi oleh penerima dengan _auto-tagger_ _Illustration2Vec_ menjadi kumpulan atribut wajah yang kemudian dipetakan kembali dengan LSTM menjadi bit pesan rahasia. Namun, citra _stego_ yang dihasilkan masih beresolusi rendah dan kurang _robust_ sehingga rentan terhadap gangguan transmisi. Selain itu, kapasitas penyembunyiannya hanya 14 bit per karakter (896 bit dalam grid $8 times 8$).

Penelitian berikutnya oleh #cite(<rehman2024coverless>, form: "prose") memperluas skema pemetaan tersebut menjadi 12 atribut wajah sehingga mampu menyembunyikan 17 bit pesan rahasia per karakter (1.088 bit pada matriks _grid_ $8 times 8$) dan menambahkan _Super-Resolution GAN_ (SRGAN) untuk meningkatkan resolusi citra stego menjadi $512 times 512$ piksel. Meskipun ketahanan terhadap derau membaik, pendekatan ini masih memiliki keterbatasan. Arsitektur ACGAN tanpa mekanisme _attention_ spasial kesulitan menggambar atribut wajah berukuran kecil secara tajam. Lalu, penggunaan SRGAN tidak dapat memulihkan atribut yang sejak awal gagal digambar oleh ACGAN. Selain itu, ekstraktor _Illustration2Vec_ hanya mengenali 512 _tag_ visual sehingga membatasi potensi peningkatan kapasitas penyembunyian pesan rahasia.

Perkembangan model difusi menyediakan pendekatan pembangkitan citra yang lebih stabil dan mampu melampaui GAN dalam kualitas visual sekaligus menjaga keragaman distribusi tanpa _mode collapse_ @dhariwal2021diffusion. Meskipun model difusi mulai dieksplorasi untuk CIS melalui manipulasi proses _sampling_ maupun inversi ruang laten, pemanfaatannya untuk menyempurnakan skema CIS penyandian pesan teks berbasis atribut semantik wajah karakter anime masih terbuka untuk dikaji.

Untuk menjawab celah tersebut, penelitian ini mengusulkan penggantian _pipeline_ ganda ACGAN dan SRGAN dengan _Latent Diffusion Models_ (LDM) @rombach2022ldm berbasis _Stable Diffusion_ khusus domain ilustrasi anime (seperti _Waifu Diffusion v1.3_, _MeinaMix_, atau _Counterfeit-V2.5_) dan pengendalian fitur wajah dengan ControlNet @zhang2023controlnet. Dengan adanya lapisan _Cross-Attention_ yang mengaitkan _tag_ atribut visual di dalam _prompt_ ke area spasial citra, pendekatan satu tahap ini diharapkan mampu menyintesis karakter anime beresolusi $512 times 512$ piksel dengan ketajaman atribut yang lebih baik sekaligus mempertahankan atribut semantik pada citra yang dibangkitkan.

Pada sisi penerima, penelitian ini akan mengevaluasi kandidat _auto-tagger_ modern domain citra anime (seperti model DeepDanbooru yang berbasis ResNet, wd-convnext-tagger-v3 berbasis ConvNeXt, dan wd-swinv2-tagger-v3 berbasis _Swin Transformer_) guna menggantikan _auto-tagger_ _Illustration2Vec_ dalam mengenali atribut visual yang terdapat pada citra _stego_. Atribut visual tersebut dipetakan dari segmen bit pesan rahasia melalui LSTM dan kunci rahasia bersama. Rancangan yang diusulkan diharapkan mampu memperluas kapasitas penyembunyian hingga minimal 20 bit per karakter, meningkatkan akurasi pembacaan atribut, serta menjaga ketahanan ekstraksi dan keamanan citra _stego_.

== Rumusan Masalah

Rumusan masalah yang dimuat pada penelitian ini adalah sebagai berikut.

+ Bagaimana merancang dan mengimplementasikan modul pembangkitan citra _stego_ karakter anime beresolusi $512 times 512$ piksel dalam satu tahap agar mampu memvisualisasikan himpunan atribut visual secara utuh dan tajam tanpa jaringan _super-resolution_ tambahan?
+ Bagaimana menyusun skema pemetaan deret biner ke atribut visual menggunakan satu model LSTM bersama _Pseudo-Random Number Generator_ (PRNG) berbasis kunci rahasia, serta mengintegrasikan _auto-tagger_ modern domain citra anime di sisi penerima guna memperluas kapasitas hingga minimal 20 bit per karakter dan meningkatkan akurasi ekstraksi label?
+ Bagaimana ketahanan ekstraksi bit pesan rahasia, kualitas ketajaman visual tanpa referensi, serta keamanan citra _stego_ yang dihasilkan ketika diuji terhadap serangan pemrosesan citra dan deteksi steganalisis dibandingkan metode acuan?

== Tujuan dan Ukuran Keberhasilan Pencapaian

Penelitian ini dilakukan untuk mencapai tujuan sebagai berikut.

+ Merancang dan mengimplementasikan modul pembangkitan citra _stego_ karakter anime beresolusi $512 times 512$ piksel secara satu tahap menggunakan _Latent Diffusion Models_ (LDM) domain citra anime dan pengendalian spasial ControlNet. Ukuran keberhasilan berupa peningkatan skor _F1-Score_ dibandingkan skor pasca-SRGAN pada metode acuan serta nilai metrik ketajaman visual yang melampaui metode acuan.
+ Merancang skema pemetaan biner dengan sebuah model LSTM dengan kunci rahasia bersama serta mengintegrasikan _auto-tagger_ modern domain citra anime pada sisi penerima. Ukuran keberhasilan berupa kapasitas penyembunyian minimal 20 bit per karakter ($>= 1.280$ bit pada matriks _grid_ $8 times 8$) dan skor _F1-Score_ ekstraksi semua atribut pada saluran ideal minimal 0,80.
+ Mengevaluasi ketahanan ekstraksi pesan rahasia dan keamanan citra _stego_ yang dihasilkan terhadap gangguan saluran transmisi serta deteksi steganalisis dibandingkan metode acuan. Ukuran keberhasilan berupa diperolehnya nilai _Bit Error Rate_ (BER) dan tingkat deteksi steganalisis yang setara atau lebih rendah dibandingkan metode acuan.

== Batasan Masalah

Ruang lingkup kajian pada penelitian ini meliputi hal-hal berikut:

+ Informasi rahasia yang dikaji berupa data teks berformat karakter ASCII yang direpresentasikan ke dalam deretan biner.
+ Media citra _stego_ berupa citra ilustrasi potret wajah karakter anime tunggal berwarna beresolusi $512 times 512$ piksel. Sebanyak 64 sub-citra tersebut disusun ke dalam matriks _grid_ $8 times 8$ dengan pengacakan indeks posisi dan penentuan _dummy cell_ berbasis kunci rahasia bersama.
+ Kajian model pembangkitan citra berfokus pada pemanfaatan bobot _pretrained_ LDM domain citra anime beserta pengendalian spasial ControlNet melalui mekanisme _conditioning_ _tag_ atribut (_Text-to-Image_) dan struktur spasial wajah.
+ Kajian ekstraksi atribut visual pada sisi penerima mencakup perbandingan kandidat _auto-tagger_ modern domain citra anime yang dilatih pada _dataset_ Danbooru.
+ Evaluasi ketahanan (_robustness_) mencakup skenario gangguan saluran transmisi citra yang terdiri atas serangan geometri (rotasi dan _scaling_), serangan derau (_Gaussian noise_, _Salt & Pepper noise_, dan _Speckle noise_), serta _spatial filtering_ (_Median_, _Mean_, dan _Gaussian filtering_).

== Metodologi

Metodologi yang digunakan dalam penelitian ini adalah sebagai berikut.

+ Kurasi Atribut _Dataset_\
  Tahap ini akan mempersiapkan _dataset_ potret wajah karakter anime dari basis data Danbooru dan _dataset_ teks uji. Pada tahap ini akan dilakukan analisis distribusi frekuensi dan keterbacaan _tag_ menggunakan _auto-tagger_ domain citra anime guna menyeleksi himpunan atribut wajah dengan konsistensi visual tinggi untuk mencapai target kapasitas minimal 20 bit per karakter.

+ Perancangan Skema Pemetaan Biner dan Pengindeksan Posisi\
  Tahap ini akan merancang segmentasi deretan biner pesan rahasia beserta skema pemetaan menggunakan satu model LSTM yang memprediksi distribusi probabilitas bersyarat atribut berikutnya pada urutan _tag_ wajah Danbooru. Selanjutnya, akan dirancang pemanfaatan PRNG berbasis kunci rahasia bersama (_shared secret key_) pada dua titik spesifik, yaitu pembentukan tabel pemetaan atribut awal ($M = f_M ("Key")$) serta permutasi indeks posisi sub-citra pada matriks _grid_ $8 times 8$ ($I = f_I (I_0, "Key")$).

+ Perancangan _Pipeline_ Pembangkitan dan Ekstraksi Citra _Stego_\
  Tahap ini akan merancang arsitektur penyembunyian pesan pada sisi pengirim dan ekstraksi pesan pada sisi penerima. Pada sisi pengirim, kumpulan label atribut keluaran LSTM dirangkai menjadi _prompt_ teks ke dalam _pipeline_ LDM domain citra anime bersama peta struktur wajah ControlNet untuk menyintesis citra beresolusi $512 times 512$ piksel. Pada sisi penerima, akan dirancang alur pemotongan matriks _grid_, pemulihan posisi sub-citra, serta ekstraksi probabilitas atribut dengan _auto-tagger_ modern untuk didekode kembali menjadi deretan biner oleh model LSTM yang sama.

+ Implementasi Sistem dan Pelatihan Model LSTM\
  Tahap ini akan membangun sistem CIS sesuai rancangan arsitektur. Kegiatan yang dilakukan meliputi pelatihan dan optimasi model LSTM pada urutan _tag_ wajah Danbooru terkurasi, kalibrasi _threshold_ kandidat _auto-tagger_ pada sampel asli Danbooru, integrasi modul pembangkitan LDM dan ControlNet menjadi citra _stego_ $8 times 8$, serta integrasi modul dekode pada sisi penerima.

+ Pengujian Komparatif dan Evaluasi Kinerja\
  Tahap ini diawali evaluasi silang antara kandidat LDM dan kandidat _auto-tagger_ modern pada kondisi _clean channel_ untuk memilih satu pasangan kombinasi terbaik. Pasangan terbaik tersebut selanjutnya diuji secara komparatif terhadap metode acuan #cite(<cao2020coverless>, form: "prose") dan #cite(<rehman2024coverless>, form: "prose"). Evaluasi mencakup kapasitas penyembunyian, akurasi pembacaan atribut (_Precision_, _Recall_, dan _F1-Score_), ketajaman citra tanpa referensi, ketahanan ekstraksi pesan (BER) terhadap _spatial filtering_, serangan geometri, dan derau, serta ketahanan terhadap deteksi steganalisis.
