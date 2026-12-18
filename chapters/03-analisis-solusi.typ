= ANALISIS MASALAH DAN RANCANGAN SOLUSI

== Analisis Masalah

Masalah utama pada _Coverless Image Steganography_ (CIS) berbasis pembangkitan wajah karakter anime adalah menyintesis citra _stego_ yang atribut visualnya terbaca akurat di penerima, sambil menjaga atau meningkatkan kapasitas penyembunyian, ketahanan transmisi, dan keamanan anti-steganalisis. Metode acuan dengan ACGAN-SRGAN masih menghadapi tiga kendala teknis utama:

+ Ketajaman atribut berukuran kecil.\
  ACGAN rentan mengalami ketidakstabilan pelatihan akibat ledakan gradien pada _auxiliary classifier_ saat menghadapi distribusi kelas yang tidak seimbang, serta tidak memiliki mekanisme _attention_ spasial untuk memfokuskan pembangkitan pada detail atribut kecil. Hal ini menyebabkan ACGAN gagal membangkitkan sejumlah atribut wajah secara tajam sehingga menurunkan akurasi ekstraksi di sisi penerima.
+ Efisiensi dan batasan _super-resolution_.\
  Penambahan SRGAN di kedua sisi transmisi untuk menaikkan resolusi dari $128 times 128$ ke $512 times 512$ piksel membentuk _pipeline_ ganda yang kurang efisien. Karena proses _super-resolution_ hanya memperjelas tekstur dari citra beresolusi rendah, SRGAN tidak dapat memulihkan atribut wajah yang sejak awal gagal dibentuk oleh ACGAN.
+ Keterbatasan kapasitas dan akurasi ekstraksi atribut.\
  Penggunaan _Illustration2Vec_ membatasi lingkup pengenalan atribut visual hingga hanya 512 _tag_ sehingga kapasitas penyembunyian dan akurasi pembacaan atribut tetap rendah.

Oleh karena itu, diperlukan sistem CIS yang mampu membangkitkan citra karakter anime $512 times 512$ piksel tanpa _upscaling_ SRGAN serta ekstraktor _multi-label_ modern yang berkapasitas lebih besar dan lebih akurat.

== Gambaran Umum Solusi

Berdasarkan analisis pada Subbab III.1, penelitian ini mengusulkan sistem CIS berbasis pembangkitan wajah karakter anime yang terdiri dari sebuah model LSTM, PRNG kunci rahasia bersama, model LDM domain citra anime di pengirim, serta _auto-tagger_ modern di penerima. Alternatif dari model LDM, yaitu pengembangan GAN modern seperti StyleGAN @karras2019stylegan umumnya dirancang bersifat _unconditional_ tanpa _text encoder_, sehingga penerapannya untuk penelitian ini memerlukan pelatihan ulang dari awal pada resolusi $512 times 512$ piksel. LDM @rombach2022ldm dipilih sebagai pengganti ACGAN-SRGAN karena pelatihannya stabil tanpa _mode collapse_ @dhariwal2021diffusion, telah memiliki bobot _pretrained_ domain anime $512 times 512$ piksel, serta dilengkapi _text encoder_, _Cross-Attention_, dan _Classifier-Free Guidance_ untuk membantu menyintesis atribut wajah anime.

Pendekatan penyandian pesan rahasia melalui atribut semantik wajah dengan LSTM, seperti pada penelitian terdahulu, tetap dipertahankan. Pada sisi penerima, _auto-tagger_ modern domain citra anime yang dilatih pada _dataset_ Danbooru dipilih menggantikan _Illustration2Vec_ karena memiliki kosakata yang jauh lebih luas dan diharapkan lebih peka terhadap detail atribut berukuran kecil.

Modul pembangkitan dan ekstraksi akan memanfaatkan bobot  LDM _pretrained_ serta satu model _auto-tagger_ modern sehingga sudah siap pakai. Model LSTM yang digunakan akan dilatih pada urutan _tag_ Danbooru terkurasi untuk target kapasitas minimal 20 bit per karakter. Sistem akan dibangun menggunakan Python dan PyTorch, serta dievaluasi terhadap metode acuan berdasarkan kapasitas, akurasi atribut, ketajaman citra, ketahanan transmisi, dan steganalisis. Alur utama sistem ditunjukkan pada @fig-alur-sistem.

#figure(
  image("../assets/gambar-3-1-alur-sistem.svg", width: 96%),
  caption: [Diagram alir proses utama sistem yang diusulkan],
) <fig-alur-sistem>

Pada sisi pengirim, pesan rahasia diubah menjadi deretan bit dan dibagi ke segmen minimal 20 bit per karakter. Pemetaan ke _tag_ Danbooru mengadopsi skema satu model LSTM @cao2020coverless yang memprediksi probabilitas bersyarat $p(l_n | l_1, l_2, dots, l_(n-1))$ untuk menjaga kewajaran kombinasi atribut. PRNG berbasis _shared secret key_ membentuk tabel pemetaan awal $M = f_M ("Key")$ untuk atribut pertama $l_1$, sedangkan tiap slot ke-$n$ ($n >= 2$) pembawa $m$ bit dipilih dari $2^m$ kandidat teratas keluaran LSTM sesuai segmen bit pesan.

Himpunan _tag_ dirangkai menjadi _prompt_ teks bagi LDM domain anime untuk membangkitkan sub-citra $512 times 512$ piksel. Setiap sub-citra melewati _post-verification_ menggunakan _auto-tagger_ modern yang sama dan dibangkitkan ulang dengan _seed_ berbeda hingga batas percobaan maksimum bila ada atribut terlewat. Selanjutnya, PRNG dengan kunci yang sama membangkitkan permutasi indeks $I = f_I (I_0, "Key")$ untuk menyusun 64 sub-citra ke matriks _grid_ $8 times 8$.

Pada sisi penerima, citra _stego_ dipotong menjadi 64 sub-citra lalu urutannya dipulihkan. Probabilitas _tag_ tiap sub-citra diekstraksi oleh _auto-tagger_ modern dengan _threshold_ terkalibrasi, kemudian $l_1$ didekode melalui tabel $M = f_M ("Key")$ sedangkan $l_2$ hingga $l_N$ didekode oleh model LSTM yang sama untuk memulihkan pesan asli.

Pemilihan model LDM optimal dilakukan melalui evaluasi bertahap. Setelah dilakukan kalibrasi _threshold_ _auto-tagger_ modern pada sampel validasi terpisah, seluruh kandidat LDM diuji menggunakan himpunan pesan uji yang sama pada kondisi _clean channel_ sebelum _post-verification_. Penentuan satu model LDM terbaik didasarkan pada _F1-Score_ ekstraksi atribut, BER _clean channel_, serta ketajaman visual sebelum sistem menjalani pengujian ketahanan transmisi dan steganalisis.
