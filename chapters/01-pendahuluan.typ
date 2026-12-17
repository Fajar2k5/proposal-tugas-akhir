= PENDAHULUAN

== Latar Belakang

Transmisi informasi rahasia melalui saluran publik memerlukan mekanisme perlindungan agar pesan tidak terdeteksi oleh pihak yang tidak berwenang. Steganografi citra tradisional menyembunyikan informasi dengan memodifikasi nilai piksel atau koefisien frekuensi pada citra pembawa (_carrier image_), seperti melalui teknik _Least Significant Bit_ (LSB) @marvel1999spread. Namun, modifikasi tersebut tetap meninggalkan jejak statistik yang membuat citra _stego_ rentan terhadap deteksi steganalisis maupun pengamatan visual. Untuk menghindari jejak modifikasi tersebut, dikembangkan teknik bernama _Coverless Image Steganography_ (CIS) dengan menyamarkan pesan rahasia tanpa perlu menyisipkan bit pesan ke dalam sebuah citra sampul eksternal @zhou2015coverless.

Generasi awal CIS menggunakan pendekatan pencarian citra pada suatu basis data untuk menemukan citra yang nilai _hash_-nya sesuai dengan deretan segmen bit pesan rahasia. Namun, teknik ini memiliki kapasitas penyembunyian yang sangat kecil dan membutuhkan penyimpanan ribuan citra agar dapat menyediakan berbagai nilai _hash_ yang diperlukan. Keterbatasan ini mendorong pendekatan berbasis pembangkitan citra, seperti yang diperkenalkan #cite(<cao2020coverless>, form: "prose") melalui pembangkitan wajah karakter anime menggunakan _Auxiliary Classifier Generative Adversarial Network_ (ACGAN).

Pada penelitian #cite(<cao2020coverless>, form: "prose"), deretan bit pesan rahasia dipetakan oleh jaringan _Long Short-Term Memory_ (LSTM) menjadi kumpulan atribut wajah karakter anime. Kemudian, ACGAN membangkitkan citra wajah yang mengandung atribut tersebut. Citra tersebut selanjutnya diekstraksi oleh penerima dengan _auto-tagger_ _Illustration2Vec_ menjadi kumpulan atribut wajah yang akan dipetakan kembali dengan LSTM menjadi bit pesan rahasia. Namun, citra _stego_ yang dihasilkan masih beresolusi rendah dan kurang _robust_ sehingga rentan terhadap gangguan transmisi. Selain itu, kapasitas penyembunyian informasi rahasia masih rendah.

Penelitian berikutnya oleh #cite(<rehman2024coverless>, form: "prose") memperluas skema pemetaan atribut wajah tersebut sehingga mampu menyembunyikan lebih banyak pesan rahasia dan menambahkan _Super-Resolution GAN_ (SRGAN) untuk meningkatkan resolusi citra _stego_. Meskipun ketahanan terhadap _noise_ berhasil meningkat, pendekatan ini masih memiliki keterbatasan. Arsitektur ACGAN tanpa mekanisme _attention_ spasial kesulitan menggambar atribut wajah berukuran kecil secara tajam. Lalu, penggunaan SRGAN tidak dapat memulihkan atribut yang sejak awal gagal digambar oleh ACGAN. Selain itu, ekstraktor _Illustration2Vec_ hanya mengenali 512 _tag_ visual sehingga membatasi potensi peningkatan kapasitas penyembunyian pesan rahasia.

Untuk mengatasi keterbatasan pembangkitan berbasis ACGAN dan SRGAN tersebut, penelitian ini mengusulkan penggunaan _Stable Diffusion_ sebagai implementasi _Latent Diffusion Models_ (LDM) @rombach2022ldm khusus domain ilustrasi anime. Model difusi memiliki proses pelatihan yang lebih stabil dibandingkan GAN serta mampu menghasilkan kualitas visual dan keragaman distribusi yang lebih baik tanpa _mode collapse_ @dhariwal2021diffusion. Dengan operasi difusi pada ruang laten terkompresi dan lapisan _Cross-Attention_ yang mengaitkan setiap _token_ di dalam _prompt_ ke area spasial citra, pendekatan satu tahap ini diharapkan mampu menyintesis karakter anime beresolusi tinggi tanpa SRGAN sekaligus mempertahankan ketajaman atribut semantik pada citra yang dibangkitkan.

Pada sisi penerima, penelitian ini akan mengevaluasi kandidat _auto-tagger_ modern domain citra anime untuk menggantikan _Illustration2Vec_ dengan model yang lebih akurat dan dapat mengenali lebih banyak atribut visual. Dengan memanfaatkan LDM dan _auto-tagger_ modern tersebut, rancangan yang diusulkan diharapkan mampu memperluas kapasitas penyembunyian informasi, meningkatkan akurasi pembacaan atribut, serta menjaga ketahanan ekstraksi dan keamanan citra _stego_.

== Rumusan Masalah

Rumusan masalah yang dimuat pada penelitian ini adalah sebagai berikut.

+ Bagaimana merancang dan mengimplementasikan modul pembangkitan citra _stego_ karakter anime beresolusi $512 times 512$ piksel agar mampu memvisualisasikan himpunan atribut visual secara utuh dan tajam tanpa jaringan _super-resolution_ tambahan?
+ Bagaimana menyusun skema pemetaan deret biner ke atribut visual wajah anime menggunakan sebuah model LSTM serta mengintegrasikan _auto-tagger_ di sisi penerima guna memperluas kapasitas penyembunyian hingga minimal 20 bit per karakter dan meningkatkan akurasi ekstraksi label?
+ Bagaimana ketahanan ekstraksi bit pesan rahasia, kualitas ketajaman visual tanpa referensi, serta keamanan citra _stego_ yang dihasilkan ketika diuji terhadap serangan pemrosesan citra dan deteksi steganalisis dibandingkan metode acuan?

== Tujuan dan Ukuran Keberhasilan Pencapaian

Penelitian ini dilakukan untuk mencapai tujuan sebagai berikut.

+ Merancang dan mengimplementasikan modul pembangkitan citra _stego_ karakter anime beresolusi $512 times 512$ piksel menggunakan _Latent Diffusion Models_ (LDM) domain citra anime. Ukuran keberhasilan berupa peningkatan skor _F1-Score_ dibandingkan skor pasca-SRGAN pada metode acuan serta nilai metrik ketajaman visual yang melampaui metode acuan.
+ Merancang skema pemetaan biner dengan sebuah model LSTM serta mengintegrasikan _auto-tagger_ modern domain citra anime pada sisi penerima. Ukuran keberhasilan berupa kapasitas penyembunyian minimal 20 bit per karakter ($>= 1.280$ bit pada matriks _grid_ $8 times 8$) dan skor _F1-Score_ ekstraksi semua atribut pada saluran ideal minimal 0,80.
+ Mengevaluasi ketahanan ekstraksi pesan rahasia dan keamanan citra _stego_ yang dihasilkan terhadap gangguan saluran transmisi serta deteksi steganalisis dibandingkan metode acuan. Ukuran keberhasilan berupa diperolehnya nilai _Bit Error Rate_ (BER) dan tingkat deteksi steganalisis yang setara atau lebih rendah dibandingkan metode acuan.

== Batasan Masalah

Ruang lingkup kajian pada penelitian ini meliputi hal-hal berikut:

+ Informasi rahasia yang dikaji berupa data teks berformat karakter ASCII yang direpresentasikan ke dalam deretan biner.
+ Media citra _stego_ berupa sebuah matriks $8 times 8$ yang berisi 64 subcitra ilustrasi potret wajah karakter anime tunggal berwarna yang masing-masing beresolusi $512 times 512$ piksel. Matriks tersebut disusun dengan pengacakan indeks posisi subcitra berdasarkan kunci rahasia bersama.
+ Kajian model pembangkitan citra berfokus pada pemanfaatan LDM domain citra anime dengan bobot _pretrained_ melalui mekanisme _conditioning_ _tag_ atribut (_Text-to-Image_).
+ Konvensi penamaan atribut visual wajah karakter anime mengikuti _tag_ yang digunakan pada basis data Danbooru.
+ Kajian ekstraksi atribut visual pada sisi penerima mencakup perbandingan kandidat _auto-tagger_ modern domain citra anime yang dilatih pada _dataset_ Danbooru.
+ Evaluasi ketahanan (_robustness_) mencakup skenario gangguan saluran transmisi citra yang terdiri atas serangan geometri (rotasi dan _scaling_), serangan derau (_Gaussian noise_, _Salt & Pepper noise_, dan _Speckle noise_), serta _spatial filtering_ (_Median_, _Mean_, dan _Gaussian filtering_).

== Metodologi

Metodologi yang digunakan dalam penelitian ini adalah sebagai berikut.

+ Kurasi Atribut _Dataset_\
  Tahap ini akan mempersiapkan _dataset_ potret wajah karakter anime dari basis data Danbooru. Pada tahap ini akan dilakukan analisis distribusi frekuensi dan keterbacaan _tag_ menggunakan _auto-tagger_ domain citra anime guna menyeleksi himpunan atribut wajah dengan konsistensi visual tinggi untuk mencapai target kapasitas minimal 20 bit per karakter.

+ Perancangan Skema Pemetaan Biner dan Pengindeksan Posisi\
  Tahap ini akan merancang segmentasi deretan biner pesan rahasia beserta skema pemetaan menggunakan satu model LSTM yang memprediksi distribusi probabilitas bersyarat atribut berikutnya pada urutan _tag_ wajah Danbooru. Selanjutnya, akan dirancang PRNG berbasis kunci rahasia bersama (_shared secret key_) pada dua titik, yaitu pembentukan tabel pemetaan atribut awal ($M = f_M ("Key")$) serta permutasi indeks posisi sub-citra pada matriks _grid_ $8 times 8$ ($I = f_I (I_0, "Key")$).

+ Perancangan _Pipeline_ Pembangkitan dan Ekstraksi Citra _Stego_\
  Tahap ini akan merancang arsitektur penyembunyian pesan pada sisi pengirim dan ekstraksi pesan pada sisi penerima. Pada sisi pengirim, kumpulan label atribut keluaran LSTM dirangkai menjadi _prompt_ teks ke dalam _pipeline_ LDM domain citra anime untuk menyintesis citra beresolusi $512 times 512$ piksel. Pada sisi penerima, akan dirancang alur pemotongan matriks _grid_, pemulihan posisi sub-citra, serta ekstraksi probabilitas atribut dengan _auto-tagger_ modern untuk didekode kembali menjadi deretan biner oleh model LSTM yang sama.

+ Implementasi Sistem dan Pelatihan Model LSTM\
  Tahap ini akan membangun sistem CIS sesuai rancangan arsitektur. Kegiatan yang dilakukan meliputi pelatihan dan optimasi model LSTM pada urutan _tag_ wajah Danbooru terkurasi, kalibrasi _threshold_ kandidat _auto-tagger_ pada sampel asli Danbooru, integrasi modul pembangkitan LDM menjadi citra _stego_ $8 times 8$, serta integrasi modul dekode pada sisi penerima.

+ Pengujian Komparatif dan Evaluasi Kinerja\
  Tahap ini diawali evaluasi silang antara kandidat LDM dan kandidat _auto-tagger_ modern pada kondisi _clean channel_ untuk memilih satu pasangan kombinasi terbaik. Pasangan terbaik tersebut selanjutnya diuji secara komparatif terhadap metode acuan #cite(<cao2020coverless>, form: "prose") dan #cite(<rehman2024coverless>, form: "prose"). Evaluasi mencakup kapasitas penyembunyian, akurasi pembacaan atribut (_Precision_, _Recall_, dan _F1-Score_), ketajaman citra tanpa referensi, ketahanan ekstraksi pesan (BER) terhadap _spatial filtering_, serangan geometri, dan derau, serta ketahanan terhadap deteksi steganalisis.
