= PENDAHULUAN

== Latar Belakang

Transmisi informasi rahasia melalui saluran publik memerlukan mekanisme perlindungan agar pesan tidak terdeteksi pihak yang tidak berwenang. Steganografi citra tradisional menyembunyikan informasi dengan memodifikasi nilai piksel atau koefisien frekuensi pada citra pembawa (_carrier image_), seperti melalui teknik _Least Significant Bit_ (LSB) @marvel1999spread. Namun, modifikasi tersebut tetap meninggalkan jejak statistik yang membuat citra _stego_ rentan terhadap deteksi steganalisis maupun pengamatan visual. Untuk menghindari jejak modifikasi tersebut, teknik _Coverless Image Steganography_ (CIS) dikembangkan dengan menyamarkan pesan tanpa menyisipkan bit ke dalam citra sampul eksternal @zhou2015coverless.

Generasi awal CIS menggunakan pendekatan pencarian citra pada basis data berdasarkan nilai _hash_, tetapi kapasitas penyembunyiannya sangat kecil dan membutuhkan penyimpanan ribuan citra. Keterbatasan ini mendorong pendekatan berbasis pembangkitan citra, seperti yang diperkenalkan #cite(<cao2020coverless>, form: "prose") melalui sintesis wajah karakter anime menggunakan _Auxiliary Classifier Generative Adversarial Network_ (ACGAN). Deretan bit pesan dipetakan oleh jaringan _Long Short-Term Memory_ (LSTM) menjadi atribut wajah karakter anime (14 bit per karakter) lalu diekstraksi di penerima dengan _Illustration2Vec_, namun citra keluaran masih beresolusi rendah dan buram sehingga rentan terhadap gangguan transmisi.

Penelitian berikutnya oleh #cite(<rehman2024coverless>, form: "prose") memperluas skema tersebut menjadi 12 atribut (17 bit per karakter atau 1.088 bit pada matriks _grid_ $8 times 8$) dan menambahkan _Super-Resolution GAN_ (SRGAN) di kedua sisi transmisi untuk meningkatkan resolusi menjadi $512 times 512$ piksel. Meskipun ketahanan terhadap derau membaik, pendekatan ini masih menyisakan keterbatasan. Arsitektur ACGAN tanpa mekanisme _attention_ spasial kesulitan menggambarkan atribut wajah berukuran kecil secara tajam, penggunaan SRGAN membentuk _pipeline_ ganda yang tidak dapat memulihkan atribut yang sejak awal gagal terbentuk, serta ekstraktor _Illustration2Vec_ berkapasitas terbatas pada 512 _tag_ visual.

Di sisi lain, perkembangan model difusi menawarkan alternatif pembangkitan citra yang lebih stabil dan mampu melampaui GAN dalam kualitas visual sekaligus menjaga keragaman distribusi tanpa _mode collapse_ @dhariwal2021diffusion. Sejumlah studi CIS terbaru telah memanfaatkan model difusi, seperti penyisipan bit pada proses _sampling_ distribusi mundur DDPM @peng2023stegaddpm maupun penyembunyian citra rahasia menggunakan inversi _Denoising Diffusion Implicit Model_ (DDIM) pada _Stable Diffusion_ @yu2023cross. Namun, skema berbasis inversi DDIM tersebut berfokus pada penyembunyian citra utuh (bukan aliran bit teks), menuntut pembatasan parameter panduan demi keterbalikan, serta menyisakan celah akurasi rekonstruksi karena inversi _zero-shot_ tidak dijamin secara eksak @yu2023cross.

Untuk menjawab celah tersebut, penelitian ini mengusulkan penggantian _pipeline_ ganda ACGAN dan SRGAN dengan _Latent Diffusion Models_ (LDM) @rombach2022ldm berbasis _Stable Diffusion_ 1.4/1.5 khusus domain ilustrasi anime (seperti _Waifu Diffusion v1.3_, _MeinaMix_, atau _Counterfeit-V2.5_) yang dipadukan dengan kendali struktur wajah ControlNet @zhang2023controlnet. Melalui lapisan _Cross-Attention_ yang menyelaraskan _tag_ atribut langsung ke area spasial citra, pendekatan satu tahap ini diharapkan mampu menyintesis karakter anime beresolusi $512 times 512$ piksel dengan ketajaman atribut kecil yang lebih baik sekaligus mempertahankan ketahanan skema berbasis atribut semantik.

Pada sisi penerima, penelitian ini akan mengevaluasi kandidat _auto-tagger_ modern domain citra anime berbasis arsitektur ResNet (DeepDanbooru), ConvNeXt (wd-convnext-tagger-v3), dan _Swin Transformer_ (wd-swinv2-tagger-v3) guna menggantikan _Illustration2Vec_. Bersama skema pemetaan satu model LSTM dan kunci rahasia bersama, rancangan yang diusulkan diharapkan mampu memperluas kapasitas penyembunyian hingga minimal 20 bit per karakter, meningkatkan akurasi pembacaan atribut, serta menjaga ketahanan ekstraksi dan keamanan citra _stego_.

== Rumusan Masalah

Rumusan masalah yang dimuat pada penelitian ini adalah sebagai berikut.

+ Bagaimana merancang dan mengimplementasikan modul pembangkitan citra _stego_ karakter anime beresolusi $512 times 512$ piksel secara satu tahap agar mampu memvisualisasikan himpunan atribut wajah secara utuh dan tajam tanpa jaringan _super-resolution_ tambahan?
+ Bagaimana menyusun skema pemetaan sekuens biner menggunakan sebuah model LSTM beserta pembangkit bilangan acak semu berbasis kunci rahasia bersama, serta mengintegrasikan _auto-tagger_ modern domain citra anime pada sisi penerima guna memperluas kapasitas penyembunyian hingga minimal 20 bit per karakter sekaligus meningkatkan akurasi ekstraksi label?
+ Bagaimana ketahanan ekstraksi bit pesan rahasia, kualitas ketajaman visual tanpa referensi, serta keamanan citra _stego_ yang dihasilkan ketika diuji terhadap serangan pemrosesan citra dan deteksi steganalisis dibandingkan metode acuan?

== Tujuan dan Ukuran Keberhasilan Pencapaian

Penelitian ini dilakukan untuk mencapai tujuan sebagai berikut.

+ Merancang dan mengimplementasikan modul pembangkitan citra _stego_ karakter anime beresolusi $512 times 512$ piksel secara satu tahap menggunakan _Latent Diffusion Models_ (LDM) domain citra anime dan pengendalian spasial ControlNet. Ukuran keberhasilan berupa peningkatan skor _F1-Score_ dibandingkan skor pasca-SRGAN pada metode acuan serta nilai metrik ketajaman visual yang melampaui metode acuan.
+ Merancang skema pemetaan biner berbasis satu model LSTM dengan kunci rahasia bersama serta mengintegrasikan _auto-tagger_ modern domain citra anime pada sisi penerima. Ukuran keberhasilan berupa kapasitas penyembunyian minimal 20 bit per karakter ($>= 1.280$ bit pada matriks _grid_ $8 times 8$) dan rata-rata skor _F1-Score_ ekstraksi atribut pada saluran ideal minimal 0,90.
+ Mengevaluasi ketahanan ekstraksi pesan rahasia dan keamanan citra _stego_ yang dihasilkan terhadap gangguan saluran transmisi serta deteksi steganalisis dibandingkan metode acuan. Ukuran keberhasilan berupa diperolehnya pemetaan nilai _Bit Error Rate_ (BER) yang kompetitif atau lebih rendah pada skenario gangguan ringan hingga sedang, batas ketahanan pada gangguan berat, serta tingkat deteksi steganalisis yang rendah dan setara atau lebih aman dibandingkan metode acuan.

== Batasan Masalah

Ruang lingkup kajian pada penelitian ini meliputi hal-hal berikut:

+ Informasi rahasia yang dikaji berupa data teks berformat karakter ASCII yang direpresentasikan ke dalam deretan biner.
+ Media citra _stego_ berupa citra ilustrasi potret wajah karakter anime tunggal berwarna dengan resolusi $512 times 512$ piksel yang disusun ke dalam matriks _grid_ berukuran $8 times 8$ (64 sub-citra karakter) dengan pengacakan indeks posisi dan penentuan sel pengecoh (_dummy_) berbasis kunci rahasia bersama.
+ Kajian model pembangkitan citra berfokus pada pemanfaatan bobot _pretrained_ LDM domain citra anime beserta pengendalian spasial ControlNet melalui mekanisme pengondisian _tag_ atribut (_Text-to-Image_) dan struktur spasial wajah.
+ Kajian ekstraksi atribut visual pada sisi penerima mencakup perbandingan kandidat _auto-tagger_ modern domain citra anime yang dilatih pada _dataset_ Danbooru.
+ Evaluasi ketahanan (_robustness_) mencakup skenario gangguan saluran transmisi citra yang terdiri atas serangan geometri (rotasi dan _scaling_), serangan derau (_Gaussian noise_, _Salt & Pepper noise_, dan _Speckle noise_), serta penapisan spasial (_Median_, _Mean_, dan _Gaussian filtering_).

== Metodologi

Metodologi yang digunakan dalam penelitian ini adalah sebagai berikut.

+ Analisis Masalah dan Kurasi Atribut _Dataset_\
  Tahap ini akan mengidentifikasi faktor penyebab rendahnya keterbacaan atribut berukuran kecil pada sistem acuan berbasis GAN serta mempersiapkan _dataset_ potret wajah karakter anime dari basis data Danbooru dan _dataset_ teks uji. Pada tahap ini akan dilakukan analisis distribusi frekuensi dan keterbacaan _tag_ menggunakan _auto-tagger_ domain citra anime guna menyeleksi himpunan atribut wajah dengan konsistensi visual tinggi untuk mencapai target kapasitas minimal 20 bit per karakter.

+ Perancangan Skema Pemetaan Biner dan Pengindeksan Posisi\
  Tahap ini akan merancang segmentasi deretan biner pesan rahasia beserta skema pemetaan menggunakan satu model LSTM yang memprediksi distribusi probabilitas bersyarat atribut berikutnya pada urutan _tag_ wajah Danbooru. Selanjutnya, akan dirancang pemanfaatan PRNG berbasis kunci rahasia bersama (_shared secret key_) pada dua titik spesifik, yaitu pembentukan tabel pemetaan atribut awal ($M = f_M ("Key")$) serta permutasi indeks posisi sub-citra dan penentuan sel _dummy_ pada matriks _grid_ $8 times 8$ ($I = f_I (I_0, "Key")$).

+ Perancangan _Pipeline_ Pembangkitan dan Ekstraksi Citra _Stego_\
  Tahap ini akan merancang arsitektur penyembunyian pesan pada sisi pengirim dan ekstraksi pesan pada sisi penerima. Pada sisi pengirim, kumpulan label atribut keluaran LSTM dirangkai menjadi _prompt_ teks ke dalam _pipeline_ LDM domain citra anime bersama peta struktur wajah ControlNet untuk menyintesis citra beresolusi $512 times 512$ piksel secara satu tahap. Pada sisi penerima, akan dirancang alur pemotongan matriks _grid_, pemulihan posisi sub-citra, serta ekstraksi probabilitas atribut dengan _auto-tagger_ modern untuk didekode kembali menjadi deretan biner oleh model LSTM yang sama.

+ Implementasi Sistem dan Pelatihan Model LSTM\
  Tahap ini akan membangun sistem CIS sesuai rancangan arsitektur. Kegiatan yang dilakukan meliputi pelatihan dan optimasi satu model LSTM pada urutan _tag_ wajah Danbooru terkurasi, kalibrasi _threshold_ kandidat _auto-tagger_ pada sampel asli Danbooru, integrasi modul pembangkitan LDM dan ControlNet menjadi citra _stego_ $8 times 8$, serta integrasi modul dekode pada sisi penerima.

+ Pengujian Komparatif dan Evaluasi Kinerja\
  Tahap ini akan diawali dengan evaluasi silang antara kandidat LDM dan kandidat _auto-tagger_ modern pada kondisi _clean channel_ untuk memilih satu pasangan kombinasi terbaik. Pasangan terbaik tersebut selanjutnya akan diuji secara komparatif terhadap metode acuan #cite(<cao2020coverless>, form: "prose") dan #cite(<rehman2024coverless>, form: "prose") mencakup kapasitas penyembunyian, akurasi pembacaan atribut (_Precision_, _Recall_, dan _F1-Score_), metrik ketajaman citra tanpa referensi, ketahanan ekstraksi pesan (BER) terhadap serangan penapisan spasial, geometri, serta derau, dan ketahanan terhadap deteksi steganalisis.
