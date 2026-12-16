= KAJIAN PUSTAKA

== Steganografi Citra

Steganografi citra (_image steganography_) adalah teknik penyembunyian informasi rahasia ke dalam suatu media citra sehingga keberadaan informasi tersebut tidak terdeteksi oleh pihak yang tidak berwenang @marvel1999spread. Dalam steganografi konvensional, pengirim menyisipkan pesan rahasia ke dalam citra pembawa (_carrier image_ atau _cover image_) untuk menghasilkan citra _stego_ (_stego image_) yang kemudian ditransmisikan kepada penerima. Di sisi penerima, pesan rahasia diekstraksi dari citra _stego_ untuk memulihkan informasi asli. Mekanisme penyamaran ini bertujuan menjaga kerahasiaan komunikasi agar tidak memicu kecurigaan selama proses transmisi di saluran publik.

Metode steganografi tradisional umumnya memodifikasi redundansi spasial atau frekuensi pada citra pembawa berdasarkan aturan penyisipan yang telah disepakati, seperti _Least Significant Bit_ (LSB) atau manipulasi koefisien frekuensi. Meskipun perubahan tersebut dirancang agar tidak kasatmata, modifikasi langsung pada citra pembawa akan meninggalkan jejak statistik atau artefak distorsi. Kelemahan mendasar ini menyebabkan citra _stego_ hasil modifikasi rentan dideteksi oleh algoritma steganalisis modern berbasis _artificial neural network_ @xu2016xunet, melalui analisis statistik, maupun melalui pengamatan visual.

== _Coverless Image Steganography_ (CIS)

_Coverless Image Steganography_ (CIS) atau _Coverless Information Hiding_ (CIH) merupakan teknik penyembunyian informasi yang tidak melakukan modifikasi terhadap citra pembawa. Istilah _coverless_ merujuk ke tidak adanya citra sampul eksternal yang dimodifikasi untuk menampung pesan @zhou2015coverless. Karena tidak mengalami proses penyisipan bit, citra _stego_ pada CIS bebas dari jejak modifikasi statistik yang menjadi sasaran algoritma steganalisis konvensional.

Secara konseptual, paradigma CIS terbagi ke dalam dua pendekatan utama. Pendekatan pertama adalah CIS berbasis pencarian (_retrieval-based_), yaitu teknik yang memetakan segmen bit informasi rahasia ke nilai _hash_ atau fitur intrinsik dari sekumpulan citra alami yang sudah tersedia di dalam suatu basis data @zhou2015coverless. Pendekatan kedua adalah CIS berbasis pembangkitan citra (_generation-based_), yaitu teknik yang memanfaatkan model kecerdasan buatan generatif untuk mengonversi informasi rahasia menjadi representasi atribut semantik guna menyintesis citra _stego_ baru secara langsung tanpa memerlukan basis data citra penampung @liu2017coverless @cao2020coverless.

== Arsitektur Dasar _Deep Learning_

_Deep learning_ merupakan cabang _machine learning_ yang berfokus pada _representation learning_ bertingkat dengan menyusun beberapa lapisan pemrosesan sederhana yang bersifat nonlinier secara berurutan @lecun2015deeplearning. Berbeda dengan metode _machine learning_ konvensional yang bergantung pada rekayasa fitur manual oleh pakar domain, model _deep learning_ mempelajari hierarki fitur secara otomatis langsung dari data mentah. Lapisan awal jaringan mengekstraksi pola sederhana tingkat rendah, lalu lapisan berikutnya menggabungkan pola tersebut menjadi representasi abstrak tingkat tinggi yang relevan dengan tugas prediksi maupun pembangkitan data.

Secara komputasional, _deep neural network_ tersusun atas _input layer_, sejumlah _hidden layers_, dan _output layer_ yang saling terhubung melalui bobot serta bias yang dapat dipelajari @lecun2015deeplearning. Pada tahap _forward propagation_, setiap neuron mengombinasikan masukan secara linier berdasarkan bobotnya dan meneruskannya melalui fungsi aktivasi nonlinier, seperti _Rectified Linear Unit_ (ReLU) atau fungsi _sigmoid_, agar jaringan mampu memodelkan hubungan kompleks antarvariabel. Selisih antara keluaran prediksi jaringan dan nilai target sebenarnya diukur menggunakan _loss function_.

=== _Convolutional Neural Network_ (CNN), VGG-16, ResNet, dan U-Net

_Convolutional Neural Network_ (CNN) merupakan _artificial neural network_ yang dirancang untuk memproses data berstruktur _grid_ spasial seperti citra melalui operasi konvolusi, _pooling_, dan aktivasi nonlinier guna mengekstraksi hierarki fitur visual dari tepi tingkat rendah hingga representasi objek tingkat tinggi. Perkembangan arsitektur CNN memunculkan sejumlah desain yang menjadi dasar model pengenalan visual maupun model generatif modern.

Desain VGG-16 @simonyan2015vgg memperkenalkan pola arsitektur jaringan konvolusi yang dalam dengan menumpuk _filter_ konvolusi seragam berukuran $3 times 3$ secara berurutan. Struktur berurutan ini mampu menangkap pola fitur spasial secara efektif, tetapi penambahan kedalaman lapisan memicu degradasi akurasi akibat kesulitan dalam optimasi gradien. Permasalahan degradasi dan _vanishing gradient_ tersebut diatasi oleh _Residual Network_ (ResNet) @he2016resnet melalui _residual learning_ menggunakan _skip-connection_. Mekanisme _skip-connection_ meneruskan masukan dengan melompati satu atau beberapa blok konvolusi sehingga jaringan hanya mempelajari fungsi residualnya.

Pada ranah pembangkitan citra, arsitektur U-Net @ronneberger2015unet memperkenalkan struktur CNN simetris berbentuk _encoder-decoder_ yang awalnya dikembangkan untuk segmentasi citra. _Encoder_ menurunkan resolusi spasial untuk menangkap konteks semantik, sedangkan _decoder_ memulihkan resolusi spasial secara bertahap. Pada U-Net, _skip-connection_ menghubungkan peta fitur dari _encoder_ langsung ke _decoder_ melewati berbagai level resolusi agar detail spasial beresolusi tinggi tetap terjaga.

=== _Recurrent Neural Network_ (RNN) dan _Long Short-Term Memory_ (LSTM)

_Recurrent Neural Network_ (RNN) merupakan arsitektur _artificial neural network_ untuk pemrosesan data sekuensial yang mempertahankan informasi dari langkah waktu atau urutan sebelumnya. Walaupun efektif pada sekuens pendek, RNN mengalami kendala _vanishing gradient_ dan _exploding gradient_ pada data dengan ketergantungan jarak jauh.

Untuk mengatasi kendala tersebut, #cite(<hochreiter1997lstm>, form: "prose") merancang _Long Short-Term Memory_ (LSTM) yang melengkapi arsitektur RNN dengan mekanisme sel memori dan _gate_ guna mengatasi masalah _vanishing gradient_. Dalam struktur sel LSTM modern sebagaimana ditunjukkan pada @fig-lstm-arch @mohsen2021har, aliran informasi sepanjang pemrosesan sekuensial diatur oleh _cell state_ bersama tiga gerbang utama, yaitu _forget gate_, _input gate_, dan _output gate_.

#figure(
  image("../assets/lstm-architecture.png", width: 80%),
  caption: [Arsitektur sel _Long Short-Term Memory_ (LSTM) @mohsen2021har],
) <fig-lstm-arch>

Kemampuan sel LSTM dalam menjaga informasi ketergantungan jangka panjang menjadikannya arsitektur yang umum digunakan dalam pemodelan data berurutan, termasuk untuk memprediksi distribusi probabilitas elemen berikutnya berdasarkan konteks masukan sebelumnya.

=== _Autoencoder_ dan _Variational Autoencoder_ (VAE)

_Autoencoder_ adalah arsitektur _unsupervised artificial neural network_ yang terdiri atas dua komponen utama, yaitu _encoder_ yang memampatkan data masukan berdimensi tinggi ke dalam representasi ruang laten (_latent space_) berdimensi lebih rendah dan _decoder_ yang merekonstruksi kembali representasi laten ke dimensi ruang asli. Untuk menghasilkan ruang laten yang teratur dan model yang bersifat generatif, _Variational Autoencoder_ (VAE) @kingma2014vae memodelkan ruang laten sebagai distribusi probabilitas kontinu. Berbeda dengan _autoencoder_ deterministik biasa, struktur ruang laten yang kontinu pada VAE memastikan setiap titik di dalam ruang laten dapat didekodekan kembali menjadi citra yang koheren.

=== Mekanisme _Attention_, _Transformer_, _Vision Transformer_, dan CLIP

_Transformer_ diperkenalkan oleh #cite(<vaswani2017attention>, form: "prose") untuk memodelkan ketergantungan global antarelemen sekuensial secara paralel tanpa operasi rekurensi seperti pada RNN. Komponen inti _Transformer_ adalah mekanisme _Scaled Dot-Product Attention_ yang menghitung bobot relevansi antara representasi _Query_ ($Q$), _Key_ ($K$), dan _Value_ ($V$) dengan faktor skala dimensi $d_k$ seperti dinyatakan pada @eq-attention.

$ "Attention"(Q, K, V) = "softmax"((Q K^T) / sqrt(d_k)) V $ <eq-attention>

Mekanisme ini memiliki dua varian utama pada pemrosesan multimodal dan _computer vision_. Varian pertama adalah _Self-Attention_, yaitu kondisi ketika $Q$, $K$, dan $V$ berasal dari sekuens yang sama untuk menangkap hubungan konteks jarak jauh antartoken. Varian kedua adalah _Cross-Attention_, yaitu ketika $Q$ berasal dari satu modalitas (misalnya peta fitur spasial citra), sedangkan $K$ dan $V$ berasal dari modalitas lain (misalnya _embedding_ teks atau _tag_).

Keberhasilan _Transformer_ pada pemrosesan teks mendorong adaptasinya ke domain _computer vision_ melalui _Vision Transformer_ (ViT) @dosovitskiy2021vit. ViT memecah citra masukan menjadi potongan kecil (_image patches_), memproyeksikannya menjadi urutan token linier, menambahkan _positional embedding_, lalu memprosesnya melalui blok _encoder Transformer_ standar dengan _Self-Attention_. Prinsip desain ViT tersebut menginspirasi arsitektur klasifikasi visual modern seperti ConvNeXt dan _Swin Transformer_.

Untuk menjembatani representasi bahasa dan citra secara semantik, #cite(<radford2021clip>, form: "prose") mengembangkan _Contrastive Language-Image Pre-training_ (CLIP). CLIP melatih _image encoder_ dan _text encoder_ secara bersamaan pada ratusan juta pasangan citra-teks untuk menyelaraskan _embedding_ teks dan citra dalam ruang vektor bersama. Pada model pembangkitan citra modern, _text encoder_ CLIP dimanfaatkan untuk mengubah _prompt_ teks atau deretan _tag_ atribut menjadi vektor yang mengarahkan proses sintesis.

== Pembangkitan Citra Berbasis Teks (_Text-to-Image Generation_)

_Text-to-Image Generation_ merupakan pembangkitan citra sintetis berdasarkan masukan teks deskripsi atau kumpulan kata kunci (_tag_). Berbeda dengan model generatif kondisional awal yang hanya menerima vektor kelas diskrit berukuran tetap (seperti label _one-hot_ pada CGAN atau ACGAN), arsitektur _text-to-image_ modern mengonversi masukan teks menjadi urutan token semantik melalui _text encoder_ (seperti CLIP), lalu memasukkan vektor _conditioning_-nya ke dalam jaringan pembangkit melalui lapisan _Cross-Attention_ @rombach2022ldm. Dengan mekanisme ini, model difusi mampu mengarahkan sintesis fitur visual agar sesuai dengan himpunan _tag_ atribut yang diberikan.

== Model Generatif untuk Pembangkitan Karakter Anime

Hingga saat ini, telah banyak model generatif yang dikembangkan secara khusus untuk domain pembangkitan citra karakter anime, baik yang menggunakan arsitektur generasi awal maupun arsitektur modern.

=== _Generative Adversarial Networks_ (GAN) dan _Conditional GAN_ (CGAN)

_Generative Adversarial Networks_ (GAN) @goodfellow2014gan adalah model generatif yang melatih dua _artificial neural network_, yaitu _Generator_ dan _Discriminator_, secara bersamaan melalui interaksi _min-max adversarial_. _Generator_ bertugas mengubah vektor derau acak $z$ menjadi citra sintetis yang menyerupai distribusi data asli $p_"data" (x)$, sedangkan _Discriminator_ bertugas membedakan antara citra asli dari _dataset_ pelatihan dan citra sintetis buatan _Generator_. Fungsi objektif _min-max_ GAN dirumuskan pada @eq-gan.

$ min_G max_D V(D, G) = EE_(x ~ p_"data" (x))[log D(x)] + EE_(z ~ p_z (z))[log(1 - D(G(z)))] $ <eq-gan>

Pada formulasi GAN standar, citra yang dibangkitkan tidak dapat dikendalikan karena hanya bergantung pada vektor derau. Untuk mengarahkan hasil pembangkitan, #cite(<mirza2014cgan>, form: "prose") memperkenalkan _Conditional GAN_ (CGAN) yang menyertakan vektor _conditioning_ eksternal (seperti label kelas atau atribut) sebagai masukan tambahan bagi _Generator_ maupun _Discriminator_. Penambahan _conditioning_ ini memungkinkan _Generator_ menyintesis citra yang spesifik sesuai karakteristik atribut yang diinginkan. Meski demikian, pelatihan _min-max adversarial_ secara umum cenderung tidak stabil dan kerap mengorbankan cakupan distribusi data (_mode coverage_ atau _mode dropping_) demi mengejar ketajaman visual lokal @dhariwal2021diffusion.

=== _Auxiliary Classifier GAN_ (ACGAN)

_Auxiliary Classifier GAN_ (ACGAN) memperluas CGAN dengan memodifikasi peran _Discriminator_ agar tidak hanya memprediksi probabilitas keaslian citra, tetapi juga mengklasifikasikan label kelas atribut dari citra tersebut melalui _auxiliary classifier_ @odena2017acgan. Fungsi objektif ACGAN terdiri atas dua komponen _log-likelihood_, yaitu _log-likelihood_ dari sumber citra yang benar dan _log-likelihood_ dari kelas atribut yang benar.

Dalam penerapannya pada sintesis wajah karakter anime @jin2017anime, ACGAN mampu membangkitkan ilustrasi karakter berdasarkan kombinasi label atribut diskrit. Namun, analisis teoretis dan empiris oleh #cite(<kang2021reacgan>, form: "prose") menunjukkan bahwa penambahan _auxiliary classifier_ pada ACGAN standar memicu ledakan gradien pada tahap awal pelatihan serta mendorong _Generator_ mengalami _intra-class mode collapse_ ke prototipe yang mudah diklasifikasikan, khususnya pada _dataset_ dengan banyak kelas atau distribusi kelas yang tidak seimbang (_class imbalance_).

=== _Super-Resolution GAN_ (SRGAN)

_Super-Resolution GAN_ (SRGAN) @ledig2017srgan merupakan arsitektur berbasis GAN yang dirancang untuk meningkatkan resolusi spasial citra dari masukan beresolusi rendah menjadi citra beresolusi tinggi. _Generator_ pada SRGAN memanfaatkan susunan _residual blocks_ dengan _skip-connection_ yang mengadopsi prinsip ResNet untuk mempertahankan detail fitur spasial antarlapisan.

Berbeda dengan metode interpolasi atau regresi piksel konvensional yang hanya meminimalkan _Mean Squared Error_ (MSE) dan cenderung menghasilkan tekstur citra yang terlalu halus atau kabur, SRGAN mengoptimalkan fungsi _perceptual loss_ yang menggabungkan _adversarial loss_ dengan _content loss_ dari peta fitur jaringan VGG @ledig2017srgan. Pendekatan tersebut memungkinkan SRGAN merekonstruksi tekstur tepi dan detail frekuensi tinggi yang lebih tajam secara perseptual, termasuk merestorasi citra yang mengalami penurunan kualitas atau derau.

Namun, berdasarkan tinjauan #cite(<wang2021sr>, form: "prose"), _single-image super-resolution_ seperti SRGAN ini memiliki sebuah masalah fundamental. Satu citra beresolusi rendah dapat diturunkan dari banyak sekali citra beresolusi tinggi (bukan merupakan korespondensi satu-satu). Akibatnya, SRGAN hanya melakukan rekonstruksi detail frekuensi tinggi berdasarkan informasi piksel masukan tanpa _conditioning_ label semantik sehingga tidak dapat memulihkan atribut visual kecil yang sejak awal gagal dibentuk oleh pembangkit tahap pertama.

=== _Denoising Diffusion Probabilistic Models_ (DDPM)

_Diffusion model_ @ho2020ddpm adalah kelas model generatif _parameterized_ berbasis rantai Markov (_Markov chain_) yang dilatih menggunakan _variational inference_ untuk menghasilkan sampel citra berkualitas tinggi melalui transisi bertahap. Kerangka kerja DDPM terdiri atas dua tahapan utama, yaitu proses maju (_forward/diffusion process_) dan proses mundur (_reverse/denoising process_), sebagaimana diilustrasikan pada @fig-ddpm.

#figure(
  image("../assets/rantai-markov-derau.png", width: 88%),
  caption: [Proses difusi maju (_forward_) dan mundur (_reverse_) berbasis rantai Markov @ho2020ddpm],
) <fig-ddpm>

Pada _forward process_, citra asli dirusak secara bertahap dengan menambahkan derau _Gaussian_ sesuai _variance schedule_ hingga sinyal citra berubah menjadi derau _Gaussian_ murni. Sebaliknya, pada _reverse process_, _artificial neural network_ berarsitektur U-Net dilatih untuk membalikkan proses penambahan derau tersebut secara bertahap hingga merekonstruksi citra yang bersih. Alih-alih memprediksi distribusi citra secara langsung, jaringan U-Net $epsilon_theta$ dilatih untuk mengestimasi komponen derau $epsilon$ yang ditambahkan pada langkah waktu $t$ dengan _variance schedule_ kumulatif $overline(alpha)_t$ menggunakan fungsi objektif pada @eq-ddpm.

$ L_"simple" (theta) = EE_(t, x_0, epsilon)[norm(epsilon - epsilon_theta (sqrt(overline(alpha)_t) x_0 + sqrt(1 - overline(alpha)_t) epsilon, t))^2] $ <eq-ddpm>

Dibandingkan dengan arsitektur GAN, pelatihan model difusi jauh lebih stabil karena berbasis optimasi _likelihood_ langsung tanpa memerlukan penyeimbangan antara _Generator_ dan _Discriminator_, sehingga lebih tahan terhadap fenomena _mode collapse_. Penelitian oleh #cite(<dhariwal2021diffusion>, form: "prose") membuktikan secara empiris bahwa model difusi berarsitektur U-Net yang dilengkapi lapisan _attention_ dan mekanisme _gradient guidance_ mampu melampaui kinerja GAN dalam kualitas visual citra sekaligus mempertahankan cakupan distribusi (_mode coverage_) yang jauh lebih luas.

=== _Latent Diffusion Models_ (LDM) / _Stable Diffusion_

Operasi difusi pada DDPM standar berlangsung langsung di ruang piksel berdimensi tinggi sehingga membutuhkan sumber daya komputasi dan waktu inferensi yang sangat besar. Untuk mengatasi hambatan efisiensi tersebut, #cite(<rombach2022ldm>, form: "prose") memperkenalkan _Latent Diffusion Models_ (LDM) atau yang dikenal sebagai _Stable Diffusion_. LDM menggunakan _Variational Autoencoder_ (VAE) perseptual yang terdiri atas _Encoder_ untuk mengompresi citra masukan ke dalam ruang representasi laten berdimensi lebih rendah, serta _Decoder_ untuk merekonstruksi kembali citra ke ruang piksel.

Untuk mengendalikan proses sintesis citra berdasarkan masukan (seperti _prompt_ teks atau kumpulan _tag_ atribut karakter anime), LDM menyisipkan lapisan _Cross-Attention_ ke dalam arsitektur U-Net @rombach2022ldm. Masukan _conditioning_ tersebut terlebih dahulu diproyeksikan oleh _domain-specific encoder_ (seperti _text encoder_ CLIP), kemudian dipetakan ke lapisan _intermediate_ U-Net melalui mekanisme _Cross-Attention_. Mekanisme ini menyelaraskan setiap token atribut langsung ke area spasial yang relevan pada setiap langkah _denoising_ @rombach2022ldm @hertz2023prompt, dengan fungsi objektif pelatihan pada ruang laten $z_t = cal(E)(x)$ dan representasi _conditioning_ $tau_theta (y)$ yang dirumuskan pada @eq-ldm, sehingga LDM mampu menyintesis citra beresolusi tinggi secara langsung dalam satu tahap.

$ L_"LDM" = EE_(cal(E)(x), y, epsilon ~ cal(N)(0, 1), t)[norm(epsilon - epsilon_theta (z_t, t, tau_theta (y)))_2^2] $ <eq-ldm>

Alih-alih mengandalkan pengklasifikasi terpisah yang rentan memicu ketidakstabilan seperti pada ACGAN, LDM modern menerapkan mekanisme _Classifier-Free Guidance_ (CFG) @ho2022cfg untuk meningkatkan keselarasan antara citra sintetis dan _prompt_ teks. Pada teknik ini, satu jaringan U-Net dilatih secara bersamaan untuk memprediksi derau dengan _conditioning_ $epsilon_theta (z_t, t, tau_theta (y))$ maupun _unconditional_ $epsilon_theta (z_t, t, emptyset)$. Saat inferensi, prediksi derau akhir diekstrapolasi menggunakan _guidance scale_ $w$ seperti dirumuskan pada @eq-cfg, sehingga tingkat kesesuaian citra terhadap himpunan _tag_ atribut dapat dikendalikan secara langsung.

$ tilde(epsilon)_theta (z_t, t, y) = (1 + w) epsilon_theta (z_t, t, tau_theta (y)) - w epsilon_theta (z_t, t, emptyset) $ <eq-cfg>

Arsitektur lengkap LDM yang memperlihatkan hubungan antara ruang piksel, ruang laten, dan mekanisme _conditioning_ berbasis _Cross-Attention_ ditunjukkan pada @fig-ldm.

#figure(
  image("../assets/figure3-rombach-ldm.png", width: 92%),
  caption: [Arsitektur _Latent Diffusion Models_ dengan mekanisme _conditioning_ berbasis _Cross-Attention_ @rombach2022ldm],
) <fig-ldm>

=== Model LDM _Pretrained_ untuk Domain Citra Anime

Model dasar _Stable Diffusion_ (seperti SD v1.4 dan v1.5) dilatih pada _dataset_ foto dan ilustrasi umum sehingga kurang konsisten dalam merepresentasikan gaya ilustrasi anime dua dimensi maupun kosakata atribut _booru_. Untuk kebutuhan sintesis karakter anime beresolusi _native_ $512 times 512$ piksel yang selaras dengan kosakata _tag_ Danbooru pada sisi ekstraktor, diperlukan bobot model LDM _pretrained_ berbasis arsitektur _Stable Diffusion_ 1.4/1.5 yang telah disesuaikan untuk domain ilustrasi anime. Berikut adalah tiga kandidat model LDM domain citra anime _open source_ yang populer, terdokumentasi secara resmi, serta digunakan pada literatur penelitian difusi.

==== _Waifu Diffusion v1.3_

_Waifu Diffusion v1.3_ @mercurio2022waifudiffusion merupakan model LDM domain ilustrasi anime hasil _fine-tuning_ langsung dari _Stable Diffusion_ v1.4 (beresolusi _native_ $512 times 512$ piksel) menggunakan 680.000 pasangan citra-teks dari situs _booru_ selama 10 _epoch_ dengan _learning rate_ $5 times 10^(-6)$ dan format _tag booru_ dipisah koma. Model ini merupakan salah satu bobot difusi anime terbuka yang terdokumentasi secara transparan dan dijadikan rujukan model difusi anime pihak ketiga pada literatur seperti #cite(<chou2023backdoor>, form: "prose").

==== _MeinaMix_

_MeinaMix_ @meina2023meinamix merupakan model LDM domain ilustrasi anime berbasis _Stable Diffusion_ 1.5 yang dirilis secara terbuka dengan tujuan menghasilkan ilustrasi berkualitas baik menggunakan _prompt_ yang ringkas (_little prompting_). Dokumentasi resminya menyertakan rekomendasi parameter inferensi seperti _guidance scale_ sebesar 7, _Clip Skip_ 2, serta penggunaan _negative prompt_. Selain sangat populer di komunitas _open source_, _MeinaMix_ juga dipilih secara eksplisit sebagai _checkpoint_ khusus anime berbasis SD 1.5 dalam evaluasi penelitian #cite(<ju2024brushnet>, form: "prose").

==== _Counterfeit-V2.5_

_Counterfeit-V2.5_ @gsdf2023counterfeit merupakan model LDM domain ilustrasi anime berbasis _Stable Diffusion_ 1.5 yang dirancang untuk kemudahan pembangkitan gaya anime serta kompatibel dengan pustaka _diffusers_. Dokumentasi resminya mencontohkan penggunaan _prompt_ berbasis deretan _tag_ bergaya Danbooru yang dipisah koma bersama _negative prompt embedding_ (_EasyNegative_), dan model ini turut digunakan sebagai salah satu varian resmi SD 1.5 dalam evaluasi penelitian #cite(<shi2024dragdiffusion>, form: "prose").

=== Pengendalian Spasial dengan ControlNet

ControlNet @zhang2023controlnet adalah arsitektur _artificial neural network_ yang menambahkan kendali _spatial conditioning_ eksternal (seperti _edge map_ _Canny_ atau _Lineart_, estimasi pose kerangka _OpenPose_, _depth map_, atau sketsa struktur wajah) ke dalam model difusi _pretrained text-to-image_ berukuran besar. Dalam pembangkitan karakter anime, ControlNet dapat dimanfaatkan untuk menjaga konsistensi proporsi serta orientasi wajah karakter.

Secara arsitektur, ControlNet membekukan bobot parameter blok asal pada model U-Net _Stable Diffusion_ agar kemampuan generatif aslinya tidak rusak, lalu membuat _trainable copy_ dari lapisan-lapisan _encoding_ tersebut. Salinan _trainable_ ini dihubungkan ke blok model asli menggunakan lapisan konvolusi berukuran $1 times 1$ yang bobot dan biasnya diinisialisasi dengan nilai nol, yang disebut sebagai _zero convolution_ @zhang2023controlnet, sebagaimana diilustrasikan pada @fig-controlnet. Strategi ini mencegah derau gradien acak merusak fitur ruang laten _Stable Diffusion_ pada awal _fine-tuning_, sekaligus memastikan struktur spasial karakter anime yang dihasilkan sesuai dengan _spatial conditioning_ yang diberikan.

#figure(
  image("../assets/controlnet.png", width: 62%),
  caption: [Arsitektur blok kendali spasial ControlNet dengan _zero convolution_ @zhang2023controlnet],
) <fig-controlnet>

== _Multi-Label Image Classification_ (_Auto-Tagging_)

Dalam _computer vision_, klasifikasi citra (_image classification_) merupakan tugas fundamental agar data visual dapat dipahami dan dianalisis secara otomatis. Salah satu varian dari klasifikasi citra adalah _multi-label image classification_, yang memungkinkan penetapan lebih dari satu label atau _tag_ secara bersamaan untuk mendeskripsikan sebuah citra. Pendekatan ini menjadi dasar bagi model ekstraksi atribut visual karakter anime (_auto-tagger_) untuk mengenali beberapa atribut wajah sekaligus dalam satu citra.

== Ekstraksi Atribut Visual Karakter Anime (_Auto-Tagging_)

Berbagai model _multi-label image classification_ telah dikembangkan secara khusus untuk domain ilustrasi karakter anime, mulai dari arsitektur CNN generasi awal hingga arsitektur visi komputer modern.

=== _Dataset_ Danbooru dan _Tag_ Anime Danbooru

Danbooru @branwen2015danbooru adalah basis data komunitas berskala besar yang menghimpun jutaan citra ilustrasi anime lengkap dengan anotasi metadata dan _tag_ terstruktur hasil kurasi manusia (_crowdsourced_). Dalam ekosistem Danbooru, setiap citra dikelompokkan berdasarkan taksonomi _tag_ yang meliputi _rating_ konten, nama karakter, serta _tag_ umum yang mendeskripsikan atribut visual spesifik seperti warna mata, gaya dan warna rambut, ekspresi wajah, hingga aksesori kecil (kacamata, pita, topi, dan perhiasan).

Dalam penelitian ekstraksi atribut maupun pembangkitan ilustrasi anime, _dataset_ Danbooru secara luas dijadikan rujukan utama karena tiga faktor. Pertama, skalanya mencakup jutaan citra beranotasi terstruktur sehingga jauh lebih representatif dibandingkan korpus ilustrasi anime berukuran kecil seperti Getchu @jin2017anime @cao2020coverless. Kedua, taksonomi _tag_ Danbooru yang konsisten digunakan bersama sebagai kosakata baku oleh berbagai model pembangkit ilustrasi anime maupun beragam model _auto-tagger_ modern, sehingga menyelaraskan ruang label antara tahap pembangkitan dan tahap pengenalan atribut. Ketiga, _dataset_ ini telah menjadi acuan standar pada berbagai studi klasifikasi dan pengenalan atribut ilustrasi anime @saito2015i2v @kim2019deepdanbooru @lan2023coverless.

=== _Illustration2Vec_

_Illustration2Vec_ @saito2015i2v adalah model CNN _pretrained_ yang mengadopsi konfigurasi lapisan konvolusi VGG-11 (model A pada #cite(<simonyan2015vgg>, form: "prose")) dan dilatih pada sekitar 1,3 juta citra ilustrasi dari Danbooru serta Safebooru. Model ini menyediakan ekstraksi vektor fitur semantik berdimensi 4.096 serta cabang prediksi _tag_ yang mengganti lapisan _fully connected_ dengan lapisan konvolusi dan _average pooling_ untuk memprediksi 1.539 _tag_ (terdiri atas 512 _general tags_, 512 _copyright tags_, 512 _character tags_, dan 3 _rating tags_). Keterbatasan cakupan 512 _general tags_ visual tersebut membatasi ragam atribut wajah yang dapat dikenali secara rinci.

=== Model _Auto-Tagger_ Modern Domain Citra Anime

Seiring berkembangnya ukuran _dataset_ komunitas ilustrasi anime seperti Danbooru @branwen2015danbooru yang memuat jutaan citra beranotasi puluhan ribu _tag_, dikembangkanlah beberapa model _auto-tagger multi-label_ modern yang dilatih menggunakan _loss function_ _Binary Cross-Entropy_ (BCE) untuk $K$ kelas _tag_ atribut sebagaimana dirumuskan pada @eq-bce, dengan $y_k in {0, 1}$ menyatakan label _ground truth_ dan $hat(y)_k$ menyatakan probabilitas prediksi model.

$ cal(L)_"BCE" = - 1/K sum_(k=1)^K (y_k log hat(y)_k + (1 - y_k) log(1 - hat(y)_k)) $ <eq-bce>

Untuk mengevaluasi dampak arsitektur ekstraktor secara adil terhadap keterbacaan atribut wajah karakter anime, penelitian ini meninjau tiga kandidat _auto-tagger_ yang sama-sama dilatih pada kosakata _tag_ Danbooru namun mewakili tiga paradigma arsitektur berbeda, yakni CNN residual klasik (ResNet), CNN modern bergaya _Transformer_ (ConvNeXt), serta _hierarchical Vision Transformer_ (_Swin Transformer_ V2).

==== DeepDanbooru

DeepDanbooru @kim2019deepdanbooru merupakan model estimasi _tag_ (_auto-tagger_) domain ilustrasi anime yang mengadopsi arsitektur ResNet @he2016resnet dan dilatih pada jutaan citra beranotasi dari _dataset_ Danbooru @branwen2015danbooru. Penggunaan _residual skip-connection_ pada ResNet memungkinkan pelatihan jaringan yang jauh lebih dalam tanpa mengalami masalah _vanishing gradient_, sehingga DeepDanbooru mampu mempelajari representasi fitur visual yang lebih kaya dibandingkan _Illustration2Vec_. Model ini juga banyak digunakan pada literatur sebagai anotator _tag_ atribut wajah awal, seperti pada #cite(<liu2023facechain>, form: "prose").

==== WD ConvNeXt v3

Model wd-convnext-tagger-v3 @smilingwolf2024convnext merupakan generasi ketiga seri _Waifu Diffusion Tagger_ yang mengadopsi arsitektur ConvNeXt @liu2022convnext dengan pelatihan pada _dataset_ Danbooru versi terbaru (hingga sekitar 7,2 juta ID citra) serta _loss scaling_ berbasis frekuensi _tag_ untuk mengatasi _class imbalance_ pada atribut jarang. Arsitektur ConvNeXt memodernisasi struktur CNN murni menggunakan prinsip desain _Vision Transformer_, seperti _depthwise separable convolutions_, ukuran _kernel_ besar ($7 times 7$), dan blok _inverted bottleneck_, guna memperluas _receptive field_ serta meningkatkan presisi deteksi atribut visual pada citra anime.

==== WD SwinV2 v3

Model wd-swinv2-tagger-v3 @smilingwolf2024swinv2 merupakan varian generasi ketiga berbasis arsitektur _Swin Transformer_ @liu2021swin yang turut dilatih pada _dataset_ Danbooru v3 dengan strategi _loss scaling_ berbasis frekuensi _tag_. Model ini membangun peta fitur hierarkis dan menghitung _self-attention_ di dalam _local shifted windows_. Mekanisme _shifted window self-attention_ memungkinkan model menangkap hubungan konteks global sekaligus detail lokal beresolusi tinggi, seperti aksesori wajah berukuran kecil, dengan kompleksitas komputasi linier terhadap ukuran citra. Seri _SwinV2 tagger_ yang dilatih pada Danbooru ini juga dimanfaatkan secara luas dalam penelitian sintesis ilustrasi, termasuk untuk membangkitkan _prompt_ pelatihan pada #cite(<lin2024sketch2manga>, form: "prose").

== Metrik Evaluasi Sistem _Coverless Image Steganography_

Terdapat sejumlah metrik kuantitatif yang digunakan untuk mengukur dan mengevaluasi kinerja suatu sistem CIS.

=== Kapasitas Penyembunyian (_Hiding Capacity_)

Kapasitas penyembunyian (_hiding capacity_) menyatakan jumlah total bit informasi rahasia yang dapat ditampung di dalam satu citra _stego_. Pada skema berbasis pembangkitan karakter anime, nilai kapasitas total $C_"total"$ dihitung dari jumlah bit yang diwakili oleh satu citra karakter anime ($B_"char"$) dikalikan dengan jumlah total karakter anime pada matriks _grid_ berukuran $N times N$ seperti pada @eq-capacity @cao2020coverless.

$ C_"total" = B_"char" times N^2 $ <eq-capacity>

Sebaliknya, apabila panjang pesan rahasia yang hendak dikirimkan adalah $C$ bit dan setiap karakter anime mampu mengodekan $B_"char"$ bit, maka dimensi minimum matriks _grid_ $N$ ditentukan oleh @eq-grid-size.

$ N >= ceil(sqrt(C / B_"char")) $ <eq-grid-size>

=== Akurasi Ekstraksi Atribut (_Precision_, _Recall_, dan _F1-Score_)

Akurasi klasifikasi _multi-label_ atribut visual dievaluasi menggunakan _Precision_, _Recall_, dan _F1-Score_ berdasarkan jumlah prediksi benar positif (_True Positive_, $"TP"$), positif palsu (_False Positive_, $"FP"$), serta negatif palsu (_False Negative_, $"FN"$). _Precision_ mengukur ketepatan atribut yang diprediksi hadir sebagaimana dirumuskan pada @eq-precision, sedangkan _Recall_ mengukur proporsi atribut target yang berhasil terdeteksi sebagaimana dinyatakan pada @eq-recall.

$ "Precision" = "TP" / ("TP" + "FP") $ <eq-precision>

$ "Recall" = "TP" / ("TP" + "FN") $ <eq-recall>

Untuk merangkum keseimbangan antara _Precision_ dan _Recall_ menjadi satu nilai tunggal, terutama pada _dataset_ dengan distribusi atribut yang tidak seimbang, digunakan rata-rata harmonis _F1-Score_ seperti pada @eq-f1.

$ "F1-Score" = (2 times "Precision" times "Recall") / ("Precision" + "Recall") $ <eq-f1>

=== Kejelasan Citra (_Image Clarity_)

Metrik kejelasan citra (_image clarity_) tanpa referensi digunakan untuk mengukur ketajaman tepi, kontras, serta kejernihan struktur visual citra tanpa memerlukan citra referensi pembanding. Beberapa metrik kejelasan citra tanpa referensi yang digunakan pada evaluasi kualitas citra CIS @cao2020coverless @rehman2024coverless meliputi:

==== _Tenengrad Gradient Function_

Metrik ini mengukur ketajaman tepi citra dengan mengekstraksi gradien horizontal $G_x (x, y)$ dan vertikal $G_y (x, y)$ menggunakan operator konvolusi Sobel sebagaimana dirumuskan pada @eq-tenengrad.

$ D_"Tenengrad" = sum_x sum_y (G_x (x, y)^2 + G_y (x, y)^2) $ <eq-tenengrad>

==== _Variance Function_

Metrik ini mengukur variasi tingkat keabuan citra $I(x, y)$ terhadap rata-rata intensitas piksel $mu$ seperti pada @eq-variance. Semakin jelas citra, semakin teratur distribusi intensitasnya.

$ D_"Variance" = sum_x sum_y (I(x, y) - mu)^2 $ <eq-variance>

==== _Vollath Function_

Metrik ini mengukur ketajaman fokus citra berbasis autokorelasi piksel tetangga yang lebih tangguh terhadap keberadaan derau dibandingkan fungsi varians biasa, sebagaimana ditunjukkan pada @eq-vollath.

$ D_"Vollath" = sum_x sum_y I(x, y) dot I(x + 1, y) - sum_x sum_y I(x, y) dot I(x + 2, y) $ <eq-vollath>

==== _Sum of Modulus of gray Difference_ (SMD) dan _Entropy Function_

SMD mengukur kejelasan citra berdasarkan akumulasi selisih intensitas piksel yang berdekatan (komponen frekuensi tinggi) seperti dirumuskan pada @eq-smd, sedangkan _Entropy_ ($H$) mengukur keragaman informasi distribusi probabilitas keabuan $p_i$ pada 256 tingkat intensitas sebagaimana dinyatakan pada @eq-entropy.

$ D_"SMD" = sum_x sum_y (|I(x, y) - I(x, y - 1)| + |I(x, y) - I(x + 1, y)|) $ <eq-smd>

$ H = - sum_(i=0)^(255) p_i log_2 p_i $ <eq-entropy>

==== _Edge Density_, _Median Absolute Deviation_, dan _Local Standard Deviation_

Ketiga metrik tanpa referensi ini mengevaluasi ketajaman tepi serta variasi kontras lokal pada citra tanpa memerlukan citra pembanding @rehman2024coverless. _Edge Density_ mengukur kerapatan piksel tepi yang mencerminkan ketegasan garis ilustrasi, sedangkan _Median Absolute Deviation_ dan _Local Standard Deviation_ mengukur sebaran intensitas dan ketajaman kontras lokal citra.

=== Ketahanan (_Robustness_)

Evaluasi ketahanan (_robustness_) mengukur akurasi pemulihan bit pesan rahasia oleh penerima setelah citra _stego_ mengalami berbagai gangguan pemrosesan sinyal selama transmisi, seperti transformasi geometris (rotasi dan _scaling_), penambahan derau (_Gaussian_, _Salt & Pepper_, dan _Speckle noise_), serta penapisan spasial (_Median_, _Mean_, dan _Gaussian filtering_) @cao2020coverless @rehman2024coverless.

Tingkat kesalahan ekstraksi pesan diukur menggunakan metrik _Bit Error Rate_ (BER) yang didefinisikan pada @eq-ber sebagai rasio antara jumlah bit yang salah diekstraksi ($E_b$) terhadap panjang total bit pesan rahasia asli ($N_b$).

$ "BER" = E_b / N_b $ <eq-ber>

Nilai $"BER" = 0$ mengindikasikan bahwa seluruh pesan rahasia berhasil dipulihkan tanpa galat sedikit pun.

=== Keamanan (_Anti-Steganalysis_)

Evaluasi keamanan (_anti-steganalysis_) mengukur kemampuan citra _stego_ dalam menghindari deteksi algoritma steganalisis maupun perangkat forensik citra. Pada steganografi konvensional berbasis penyisipan (seperti LSB), jaringan steganalisis berbasis _deep learning_ seperti Xu-Net @xu2016xunet maupun perangkat uji steganalisis seperti _Unmasking Deception_, _Stegdetect_, _StegExpose_, dan _StegoSuite_ dapat mendeteksi anomali distribusi frekuensi tinggi atau perubahan korelasi antarpiksel tetangga. Sebaliknya, pada sistem CIS berbasis model generatif, citra _stego_ disintesis secara langsung tanpa memodifikasi piksel citra sampul mana pun @cao2020coverless @rehman2024coverless.

== Penelitian Terkait

Perkembangan metode _Coverless Image Steganography_ (CIS) telah melalui sejumlah tahapan perbaikan, mulai dari pendekatan berbasis pencarian citra hingga sintesis wajah karakter anime beresolusi tinggi menggunakan model generatif.

=== CIS Berbasis Pencarian Citra (_Retrieval-Based_)

Konsep CIS pertama kali diperkenalkan oleh #cite(<zhou2015coverless>, form: "prose") melalui pendekatan berbasis pencarian (_retrieval-based_), yaitu memetakan segmen bit informasi rahasia ke nilai _hash_ yang dihitung dari rata-rata intensitas blok non-tumpang-tindih $3 times 3$ pada sekumpulan citra alami di dalam basis data, sebagaimana diilustrasikan pada @fig-retrieval-cis. Untuk meningkatkan ketahanan terhadap kompresi serta menjaga koherensi visual antarcitra yang dikirimkan, #cite(<zhang2018dct>, form: "prose") mengembangkan metode CIS berbasis _Discrete Cosine Transform_ (DCT) dan klasifikasi _Latent Dirichlet Allocation_ (LDA) sehingga kumpulan citra yang dipilih memiliki tema semantik yang seragam.

#figure(
  image("../assets/gambar-2-1-retrieval-cis.png", width: 85%),
  caption: [_Retrieval-based_ CIS @zhou2015coverless],
) <fig-retrieval-cis>

Meskipun efektif menghindari modifikasi piksel, pendekatan CIS berbasis pencarian citra memiliki dua keterbatasan utama. Pertama, sistem memerlukan basis data citra berskala sangat besar pada tahap persiapan untuk menjamin ketersediaan kombinasi nilai _hash_ yang cocok dengan pesan rahasia. Kedua, kapasitas penyembunyian (_payload capacity_) per citra sangat rendah (sekitar 8 hingga 18 bit per citra) sehingga pengiriman pesan berukuran sedang membutuhkan transmisi ratusan hingga ribuan citra sekaligus @cao2020coverless @rehman2024coverless.

=== CIS Berbasis _Auxiliary Classifier GAN_ pada Citra Angka Tulisan Tangan

Penelitian #cite(<liu2017coverless>, form: "prose") merupakan salah satu studi pelopor yang mengintegrasikan arsitektur GAN ke dalam skema _coverless information hiding_. Penelitian tersebut menggunakan _dataset_ angka tulisan tangan MNIST ($28 times 28$ piksel, _grayscale_) dan memanfaatkan sepuluh label kategori angka (0 hingga 9) sebagai masukan kondisional pada ACGAN untuk menyintesis citra angka tulisan tangan yang mewakili entri kamus pemetaan teks rahasia (setiap empat digit dipetakan menjadi 10.000 kombinasi kode), sebagaimana ditunjukkan pada @fig-cis-gan-awal.

#figure(
  image("../assets/gambar-2-2-cis-gan.png", width: 85%),
  caption: [Citra _stego_ CIS generasi awal @liu2017coverless],
) <fig-cis-gan-awal>

Meskipun berhasil membuktikan bahwa citra hasil sintesis GAN dapat membawa informasi rahasia tanpa memodifikasi citra sampul, metode tersebut masih terbatas pada ruang label 10 digit sederhana beresolusi rendah ($28 times 28$ piksel hitam-putih), sehingga pola digitnya mudah dikenali secara visual oleh pengamat dan berisiko menimbulkan kecurigaan apabila ditransmisikan dalam jumlah besar.

=== CIS Berbasis Pembangkitan Karakter Anime Menggunakan ACGAN

#cite(<cao2020coverless>, form: "prose") mengatasi keterbatasan semantik dan kapasitas pada penelitian sebelumnya dengan membangkitkan citra wajah karakter anime berwarna menggunakan arsitektur CIH-GAN (berbasis ACGAN) yang dilatih pada 27.000 citra dari situs Getchu. Dalam skema ini, pesan rahasia dibagi menjadi segmen-segmen biner dan dipetakan ke himpunan label atribut wajah karakter anime (meliputi 5 gaya rambut, 13 warna rambut, 10 warna mata, serta atribut biner seperti _blush_, _smile_, _open mouth_, dan _ribbon_) menggunakan satu jaringan LSTM @cao2020coverless yang mengadaptasi konsep steganografi linguistik RNN-Stega @yang2019rnnstega.

Pada kerangka kerja RNN-Stega @yang2019rnnstega, model bahasa berbasis RNN atau LSTM dilatih pada korpus teks untuk memprediksi distribusi probabilitas kondisional kata berikutnya berdasarkan urutan kata sebelumnya. Alih-alih memodifikasi teks yang sudah ada, sistem membangkitkan teks _stego_ kata demi kata dengan menyandikan segmen bit pesan rahasia ke kandidat kata berprobabilitas tinggi melalui pengodean panjang tetap (_fixed-length coding_) maupun pohon _Huffman_ (_variable-length coding_), sehingga teks yang dihasilkan tetap wajar secara statistik dan dapat didekode kembali oleh penerima menggunakan model yang sama.

#cite(<cao2020coverless>, form: "prose") mengadaptasi mekanisme pemodelan sekuens kata pada RNN-Stega tersebut ke domain urutan label atribut visual dengan melatih satu model LSTM pada dokumen label dari 27.000 citra karakter anime Getchu. Pada tahap pemetaan, atribut pertama $l_1$ ditentukan melalui tabel pemetaan pseudo-acak berbasis kunci rahasia bersama $M = f_M ("Key")$. Untuk setiap slot atribut berikutnya $l_n$ ($n >= 2$) yang mewakili segmen $m$ bit, LSTM memprediksi distribusi probabilitas kondisional $p(l_n | l_1, l_2, dots, l_(n-1))$ sehingga distribusi probabilitas gabungan urutan atribut difaktorisasi sebagaimana dirumuskan pada @eq-lstm-ar. Sebanyak $2^m$ kandidat atribut dengan probabilitas tertinggi (misalnya delapan kandidat teratas warna rambut untuk segmen 3 bit) dipilih sebagai himpunan kandidat, lalu satu atribut dipilih secara deterministik sesuai segmen bit pesan. Pendekatan ini menjaga korelasi ko-okurensi alami antaratribut dengan format susunan label yang tidak statis sehingga dapat disesuaikan oleh pengirim dan penerima, sebagaimana dicontohkan pada @fig-cao-lstm.

$ p(l_1, l_2, dots, l_N) = product_(n=1)^N p(l_n | l_1, l_2, dots, l_(n-1)) $ <eq-lstm-ar>

#figure(
  image("../assets/cao-figure4-lstm-conversion.png", width: 88%),
  caption: [Contoh konversi segmen biner ke label atribut wajah menggunakan LSTM @cao2020coverless],
) <fig-cao-lstm>

Representasi pemetaan informasi rahasia ke atribut visual karakter pada metode #cite(<cao2020coverless>, form: "prose") diperlihatkan pada @fig-cao-anime.

#figure(
  image("../assets/gambar-2-3-cao-anime.png", width: 85%),
  caption: [Representasi informasi rahasia pada citra wajah anime @cao2020coverless],
) <fig-cao-anime>

Citra karakter tunggal yang telah dibangkitkan disusun ke dalam matriks _grid_ $8 times 8$ (64 karakter) dengan pengacakan _position indexing_ menggunakan PRNG kunci rahasia bersama serta pengisian sel pengecoh pada indeks 0. Untuk memastikan atribut yang disintesis sesuai target, #cite(<cao2020coverless>, form: "prose") menerapkan modul _post-verification_ terpisah guna memeriksa ulang atau meregenerasi citra sebelum dikirimkan. Pada sisi penerima, atribut visual diekstraksi kembali dari setiap sub-citra karakter menggunakan model CNN _Illustration2Vec_ @saito2015i2v untuk diterjemahkan menjadi deretan biner oleh model LSTM yang sama.

Pendekatan #cite(<cao2020coverless>, form: "prose") berhasil meningkatkan kapasitas penyembunyian hingga 14 bit per karakter anime (setara dengan 896 bit dalam satu citra _stego_ berformat matriks _grid_ $8 times 8$) serta terbukti tahan terhadap deteksi steganalisis Xu-Net dengan akurasi deteksi sebesar 0,00% pada citra tunggal ($1 times 1$) dan 0,03% pada citra _grid_ ($8 times 8$). Namun, citra yang dihasilkan secara langsung oleh ACGAN masih beresolusi rendah. Pada pengujian ketahanan terhadap serangan penapisan spasial (_Median_, _Mean_, dan _Gaussian filtering_), transformasi geometri, serta derau, sistem masih rentan terhadap serangan _scaling_ ekstrem (BER mencapai 0,8992 pada _scaling_ $0,3$) serta derau ekstrem ($sigma = 0,1$, dengan BER 0,9107 pada _Speckle noise_ dan 0,9638 pada _Gaussian noise_).

=== CIS Karakter Anime Menggunakan _Pipeline_ ACGAN dan SRGAN

#cite(<rehman2024coverless>, form: "prose") menyempurnakan kerangka kerja #cite(<cao2020coverless>, form: "prose") dengan melatih model pada _dataset_ Danbooru serta memperluas ruang atribut wajah menjadi 12 atribut (terdiri atas 3 atribut _multi-label_ _n_-bit dan 9 atribut biner 1 bit yang mencakup topi, kacamata, perhiasan, pita, dan air mata). Untuk mengakomodasi 12 atribut tersebut, arsitektur LSTM dimodifikasi dengan menambahkan 12 _output layer_ terpisah serta melatih dua model LSTM secara terpisah yang masing-masing bekerja langsung sebagai fungsi pemeta (_mapper_) antara deret biner 17 bit dan label atribut wajah. Susunan 64 sub-citra dalam matriks _grid_ $8 times 8$ seperti pada penelitian #cite(<cao2020coverless>, form: "prose") tetap dipertahankan, sebagaimana terlihat pada @fig-rehman-grid.

#figure(
  image("../assets/gambar-2-4-rehman-grid.png", width: 85%),
  caption: [Contoh satu _grid_ citra _stego_ lengkap @rehman2024coverless],
) <fig-rehman-grid>

Pada tahap pembangkitan citra, _Generator_ ACGAN menghasilkan citra wajah anime beresolusi $128 times 128$ piksel, sementara _Discriminator_ dimanfaatkan untuk mengekstraksi dan memverifikasi kecocokan label target tanpa memerlukan modul _post-verification_ terpisah. Untuk meningkatkan resolusi serta ketahanan citra terhadap distorsi transmisi, #cite(<rehman2024coverless>, form: "prose") menerapkan SRGAN di dua sisi sekaligus: SRGAN pada sisi pengirim meningkatkan resolusi citra keluaran ACGAN dari $128 times 128$ menjadi $512 times 512$ piksel, sedangkan SRGAN kedua pada sisi penerima berfungsi merestorasi derau dan distorsi transmisi sebelum citra diekstraksi oleh _Illustration2Vec_. Arsitektur dengan dua model tersebut ditunjukkan pada @fig-rehman-arch.

#figure(
  image("../assets/gambar-2-5-rehman-arch.png", width: 90%),
  caption: [Arsitektur pembangkitan citra _stego_ dan ekstraksi rahasia @rehman2024coverless],
) <fig-rehman-arch>

Inovasi tersebut meningkatkan kapasitas penyembunyian menjadi 17 bit per karakter (1.088 bit pada matriks _grid_ $8 times 8$), menurunkan nilai BER pada skenario serangan rotasi, _scaling_, serta variasi derau (_Gaussian_, _Salt & Pepper_, dan _Speckle noise_), serta tidak terdeteksi sebagai citra _stego_ pada format matriks _grid_ $8 times 8$ saat diuji menggunakan perangkat steganalisis _Unmasking Deception_, _Stegdetect_, _StegExpose_, dan _StegoSuite_.

Meskipun demikian, hasil evaluasi pada #cite(<rehman2024coverless>, form: "prose") masih menyisakan empat celah teknis utama yang menjadi dasar persoalan pada penelitian ini. Pertama, meskipun atribut pita (_ribbon_) membaik dari 0,4973 pada ACGAN menjadi 0,8770 pasca-SRGAN, lima atribut berukuran kecil lainnya tetap mencatat nilai _F1-Score_ rendah pada rentang 0,46 hingga 0,56 pasca-SRGAN, yaitu _hair style_ (0,4678), _glasses_ (0,4939), _hat_ (0,5008), _smile_ (0,5116), dan _jewelry_ (0,5677) akibat _class imbalance_ serta ketiadaan mekanisme _attention_ spasial pada ACGAN. Kedua, pengirim dan penerima harus menjalankan dua jaringan GAN secara berantai (ACGAN diikuti SRGAN) karena pembangkit utama belum mampu menghasilkan citra beresolusi $512 times 512$ piksel secara langsung. Ketiga, penggunaan _Illustration2Vec_ generasi lama yang hanya mengenali 512 _tag_ membatasi presisi pembacaan atribut kecil dan tetap rentan terhadap serangan geometri seperti rotasi. Keempat, skema 12 atribut tersebut membatasi kapasitas maksimal hingga 1.088 bit dalam satu matriks _grid_ $8 times 8$.

=== CIS Berbasis Model Difusi

Penerapan model difusi pada bidang CIS mulai dieksplorasi untuk memanfaatkan stabilitas distribusi dan kealamian visual citra sintetisnya. #cite(<peng2023stegaddpm>, form: "prose") mengusulkan StegaDDPM, yaitu skema steganografi generatif yang menyematkan deretan bit pesan rahasia secara langsung ke dalam proses _reverse sampling_ DDPM dan merekonstruksi lintasan _sampling_ tersebut di sisi penerima menggunakan _seed_ acak bersama. Selanjutnya, #cite(<yu2023cross>, form: "prose") memperkenalkan kerangka kerja CRoSS berbasis _Stable Diffusion_ tanpa pelatihan ulang (_training-free_) yang memetakan citra rahasia ke ruang laten melalui proses inversi _Denoising Diffusion Implicit Model_ (DDIM) untuk membangkitkan citra _container_ yang tampak wajar serta tahan terhadap deteksi steganalisis maupun degradasi transmisi ringan.

Meskipun kedua penelitian tersebut mengonfirmasi potensi keamanan model difusi pada CIS, pendekatannya memiliki karakteristik dan batasan yang berbeda dari kebutuhan penyandian pesan teks. Pada CRoSS @yu2023cross, sistem dirancang untuk menyembunyikan satu citra rahasia utuh (bukan aliran bit teks bebas), menuntut penetapan _guidance scale_ ke nilai 1 demi menjaga _invertibility_ tanpa pelatihan ulang sehingga membatasi fleksibilitas penyuntingan konten global, serta menyisakan celah akurasi piksel karena inversi difusi tanpa pelatihan ulang tidak dijamin secara matematis. Sementara itu, skema berbasis proses _sampling_ seperti StegaDDPM @peng2023stegaddpm bergantung pada pemetaan lintasan distribusi selama tahap pembangkitan di ruang piksel.

Batasan keterbacaan atribut pada ACGAN-SRGAN @rehman2024coverless dan keterbatasan penyandian berbasis inversi difusi tersebut melandasi usulan penelitian ini untuk mengeksplorasi penggabungan pembangkitan satu tahap LDM bersama ControlNet dengan penyandian pesan teks berbasis atribut semantik wajah karakter anime.
