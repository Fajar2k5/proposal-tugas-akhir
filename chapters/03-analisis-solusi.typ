= ANALISIS MASALAH DAN RANCANGAN SOLUSI

== Analisis Masalah

Masalah utama pada _Coverless Image Steganography_ (CIS) berbasis pembangkitan wajah karakter anime adalah menyintesis citra _stego_ yang atribut visualnya terbaca akurat di penerima, sambil menjaga atau meningkatkan kapasitas penyembunyian, ketahanan transmisi, dan keamanan anti-steganalisis. Metode acuan ACGAN-SRGAN @rehman2024coverless yang menyempurnakan pendekatan #cite(<cao2020coverless>, form: "prose") masih menghadapi tiga kendala teknis utama:

+ Ketajaman atribut berukuran kecil.\
  ACGAN rentan mengalami ketidakstabilan pelatihan akibat ledakan gradien pada _auxiliary classifier_ saat menghadapi distribusi kelas yang tidak seimbang, serta tidak memiliki mekanisme _attention_ spasial untuk memfokuskan sintesis pada detail atribut kecil. Hal ini menyebabkan ACGAN gagal membangkitkan sejumlah atribut wajah secara tajam sehingga menurunkan akurasi ekstraksi di sisi penerima.
+ Efisiensi dan batasan _super-resolution_.\
  Penambahan SRGAN di kedua sisi transmisi untuk menaikkan resolusi dari $128 times 128$ ke $512 times 512$ piksel membentuk _pipeline_ ganda yang kurang efisien. Karena proses _super-resolution_ hanya memperjelas tekstur dari citra beresolusi rendah, SRGAN tidak dapat memulihkan atribut wajah yang sejak awal gagal dibentuk oleh ACGAN.
+ Keterbatasan kapasitas dan akurasi ekstraksi atribut.\
  Penggunaan _Illustration2Vec_ membatasi lingkup pengenalan atribut visual hingga hanya 512 _tag_ sehingga kapasitas penyembunyian dan akurasi pembacaan atribut tetap rendah.

Oleh karena itu, diperlukan sistem CIS yang mampu membangkitkan citra karakter anime $512 times 512$ piksel tanpa _upscaling_ SRGAN serta ekstraktor _multi-label_ modern yang berkapasitas lebih besar dan lebih akurat.

== Gambaran Umum Solusi

Berdasarkan analisis pada Subbab III.1, penelitian ini mengusulkan sistem CIS berbasis pembangkitan wajah karakter anime yang terdiri dari sebuah model LSTM, PRNG kunci rahasia bersama, model LDM domain citra anime di pengirim, serta _auto-tagger_ modern di penerima. Alternatif dari model LDM, yaitu pengembangan GAN modern seperti StyleGAN @karras2019stylegan umumnya dirancang bersifat _unconditional_ tanpa _text encoder_, sehingga penerapannya untuk penelitian ini memerlukan pelatihan ulang dari awal pada resolusi $512 times 512$ piksel. Sebaliknya, LDM @rombach2022ldm dipilih sebagai pengganti ACGAN-SRGAN karena pelatihannya stabil tanpa _mode collapse_ @dhariwal2021diffusion, telah memiliki bobot _pretrained_ domain anime $512 times 512$ piksel, serta dilengkapi _text encoder_, _Cross-Attention_, dan _Classifier-Free Guidance_ untuk membantu menyintesis atribut wajah anime.

Pendekatan penyandian pesan rahasia melalui atribut semantik wajah dengan LSTM, seperti pada penelitian terdahulu, tetap dipertahankan. Pada sisi penerima, _auto-tagger_ modern domain citra anime yang dilatih pada _dataset_ Danbooru dipilih menggantikan _Illustration2Vec_ karena memiliki kosakata yang jauh lebih luas dan diharapkan lebih peka terhadap detail atribut berukuran kecil.

Modul pembangkitan dan ekstraksi akan memanfaatkan bobot _pretrained_ kandidat LDM serta kandidat _auto-tagger_ modern sehingga sudah siap pakai, sedangkan model LSTM yang digunakan akan dilatih pada urutan _tag_ Danbooru terkurasi untuk target kapasitas minimal 20 bit per karakter. Sistem akan dibangun menggunakan Python dan PyTorch, serta dievaluasi terhadap metode acuan berdasarkan kapasitas, akurasi atribut, ketajaman citra, ketahanan transmisi, dan steganalisis. Alur utama sistem ditunjukkan pada @fig-alur-sistem.

#figure(
  image("../assets/gambar-3-1-alur-sistem.svg", width: 92%),
  caption: [Diagram alir proses utama sistem yang diusulkan],
) <fig-alur-sistem>

Pada sisi pengirim, pesan rahasia diubah menjadi deretan bit dan dibagi ke dalam segmen minimal 20 bit per karakter. Pemetaan ke himpunan _tag_ Danbooru dirancang dengan mengadopsi skema satu model LSTM @cao2020coverless yang memprediksi probabilitas bersyarat $p(l_n | l_1, l_2, dots, l_(n-1))$ untuk menjaga kewajaran kombinasi visual _tag_. PRNG dengan _shared secret key_ digunakan untuk membentuk tabel pemetaan atribut awal $M = f_M ("Key")$ bagi atribut $l_1$, sedangkan tiap slot ke-$n$ ($n >= 2$) pembawa $m$ bit dipilih dari $2^m$ kandidat teratas keluaran LSTM sesuai segmen bit pesan.

Himpunan _tag_ yang terbentuk akan dirangkai menjadi _prompt_ teks menuju LDM domain citra anime untuk membangkitkan sub-citra beresolusi $512 times 512$ piksel. Sebelum disusun ke matriks _grid_, setiap sub-citra melewati tahap _post-verification_ menggunakan _auto-tagger_ modern yang sama untuk memeriksa kecocokan atribut target dan membangkitkan ulang dengan _seed_ berbeda hingga batas percobaan maksimum apabila ada atribut yang terlewat. Pada tahap ini, PRNG digunakan dengan kunci rahasia yang sama untuk membangkitkan permutasi indeks $I = f_I (I_0, "Key")$ guna menyusun 64 sub-citra ke dalam matriks _grid_ $8 times 8$.

Pada sisi penerima, citra _stego_ akan dipotong menjadi 64 sub-citra, lalu urutannya dipulihkan. Setiap sub-citra pesan diekstraksi probabilitas _tag_-nya oleh _auto-tagger_ modern dengan _threshold_ terkalibrasi. Atribut pertama $l_1$ didekode melalui tabel $M = f_M ("Key")$, sedangkan atribut ke-$2$ hingga ke-$N$ didekode oleh model LSTM yang sama untuk memulihkan pesan rahasia asli.

Pemilihan konfigurasi pasangan model LDM dan _auto-tagger_ optimal akan dilakukan melalui evaluasi bertahap. Setelah kalibrasi _threshold_ kandidat _auto-tagger_ pada sampel Danbooru, kombinasi kandidat LDM dan _auto-tagger_ akan diuji menggunakan himpunan pesan uji yang sama pada kondisi _clean channel_ sebelum _post-verification_. Penentuan satu pasangan terbaik didasarkan pada nilai _F1-Score_ ekstraksi atribut, nilai BER pada _clean channel_, serta ketajaman visual sebelum pasangan tersebut menjalani pengujian ketahanan transmisi dan steganalisis.
