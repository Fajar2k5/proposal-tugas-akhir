= RENCANA PELAKSANAAN

Bab ini menguraikan rencana pelaksanaan tugas akhir yang mencakup jadwal pengerjaan untuk setiap tahapan teknis serta identifikasi lima risiko tertinggi beserta rencana mitigasinya.

== Jadwal

Pelaksanaan tugas akhir direncanakan berlangsung selama 16 minggu (empat bulan) yang terbagi ke dalam tahapan teknis sesuai metodologi pada Subbab I.5 serta penyusunan laporan akhir dan persiapan sidang. Rincian jadwal pengerjaan disajikan pada @tab-jadwal.

#figure(
  {
    set text(size: 9.5pt)
    set par(leading: 0.7em, justify: false)
    let mark = table.cell(fill: luma(175))[]
    table(
      columns: (0.7cm, 1fr, ..((0.46cm,) * 16)),
      align: (center, left, ..((center,) * 16)),
      stroke: 0.5pt + black,
      inset: 3pt,
      table.header(
        table.cell(rowspan: 2, align: center + horizon)[*No*],
        table.cell(rowspan: 2, align: center + horizon)[*Kegiatan*],
        table.cell(colspan: 4, align: center)[*Bulan 1*],
        table.cell(colspan: 4, align: center)[*Bulan 2*],
        table.cell(colspan: 4, align: center)[*Bulan 3*],
        table.cell(colspan: 4, align: center)[*Bulan 4*],
        [1], [2], [3], [4], [5], [6], [7], [8], [9], [10], [11], [12], [13], [14], [15], [16],
      ),
      [1], [Analisis masalah dan kurasi atribut _dataset_],
        mark, mark, [], [], [], [], [], [], [], [], [], [], [], [], [], [],
      [2], [Perancangan skema pemetaan biner (LSTM & PRNG)],
        [], mark, mark, mark, [], [], [], [], [], [], [], [], [], [], [], [],
      [3], [Perancangan _pipeline_ pembangkitan dan ekstraksi],
        [], [], [], mark, mark, [], [], [], [], [], [], [], [], [], [], [],
      [4], [Pelatihan model LSTM autoregresif dan kalibrasi _auto-tagger_],
        [], [], [], [], mark, mark, mark, mark, [], [], [], [], [], [], [], [],
      [5], [Integrasi modul LDM, ControlNet, dan _grid_ $8 times 8$],
        [], [], [], [], [], [], mark, mark, mark, mark, [], [], [], [], [], [],
      [6], [Evaluasi komparatif pasangan model pada _clean channel_],
        [], [], [], [], [], [], [], [], [], mark, mark, [], [], [], [], [],
      [7], [Pengujian ketahanan serangan, ketajaman, dan steganalisis],
        [], [], [], [], [], [], [], [], [], [], mark, mark, mark, [], [], [],
      [8], [Analisis hasil, penyusunan laporan akhir, dan sidang],
        [], [], [], [], [], [], [], [], [], [], [], [], mark, mark, mark, mark,
    )
  },
  caption: [Jadwal pelaksanaan tugas akhir],
) <tab-jadwal>

Berdasarkan @tab-jadwal, pelaksanaan tugas akhir dibagi ke dalam empat fase bulanan yang berkesinambungan. Pada bulan pertama (minggu ke-1 hingga ke-4), pekerjaan difokuskan pada kurasi _dataset_ potret wajah karakter anime dari basis data Danbooru, analisis keterbacaan atribut untuk mencapai kapasitas minimal 20 bit per karakter, perancangan skema pemetaan satu model LSTM autoregresif beserta dua titik PRNG kunci rahasia bersama, serta awal perancangan _pipeline_ pembangkitan dan ekstraksi citra _stego_.

Pada bulan kedua (minggu ke-5 hingga ke-8), perancangan _pipeline_ diselesaikan dan dilanjutkan dengan pelatihan model LSTM autoregresif pada urutan _tag_ atribut wajah terkurasi serta kalibrasi ambang batas (_threshold_) kandidat _auto-tagger_ modern pada sampel _dataset_ asli. Memasuki minggu ke-7, integrasi modul inferensi LDM domain citra anime, pengendalian spasial ControlNet, dan penyusunan matriks _grid_ $8 times 8$ mulai dikerjakan secara paralel hingga minggu ke-10 pada bulan ketiga.

Pada bulan ketiga (minggu ke-9 hingga ke-12), setelah integrasi sistem pengirim dan penerima selesai, dilakukan evaluasi komparatif bertahap antara kandidat LDM dan kandidat _auto-tagger_ pada kondisi saluran bersih (_clean channel_) di minggu ke-10 hingga ke-11 guna memilih satu pasangan kombinasi terbaik. Pasangan terbaik tersebut kemudian menjalani pengujian ketahanan (penapisan spasial, transformasi geometri, dan derau), pengukuran ketajaman tanpa referensi, serta uji deteksi steganalisis mulai minggu ke-11 hingga minggu ke-13.

Pada bulan keempat (minggu ke-13 hingga ke-16), seluruh data eksperimen dianalisis dan dibandingkan secara kuantitatif terhadap metode acuan untuk memvalidasi ketercapaian ukuran keberhasilan. Tiga minggu terakhir dialokasikan untuk finalisasi penulisan buku laporan tugas akhir, verifikasi artefak kode, dan persiapan sidang tugas akhir.

== Risiko

Pelaksanaan tugas akhir berbasis model generatif difusi dan ekstraksi atribut visual memiliki sejumlah potensi kendala teknis maupun operasional yang dapat memengaruhi jadwal dan ketercapaian target kinerja. Lima risiko tertinggi beserta dampak dan rencana mitigasinya dirangkum pada @tab-risiko.

#figure(
  {
      set text(size: 10pt)
      set par(leading: 0.75em, justify: false)
      show table.cell: set block(breakable: false)
      table(
        columns: (0.7cm, 3.6cm, 3.4cm, 1fr),
        align: (center, left, left, left),
        stroke: 0.5pt + black,
        inset: 5pt,
        table.header(
          [*No*],
          [*Risiko*],
          [*Dampak*],
          [*Rencana Mitigasi*],
        ),
        [1],
        [Kegagalan sintesis atau hilangnya atribut wajah berukuran kecil (_attribute omission_) saat banyak _tag_ dikondisikan bersamaan pada LDM.],
        [Skor _F1-Score_ lima atribut lemah gagal melampaui target $> 0,56$ dan memicu kesalahan pemulihan bit pada sisi penerima.],
        [Menyusun urutan dan pembobotan _prompt_ yang konsisten, mengkalibrasi parameter _guidance scale_ serta langkah _denoising_, memanfaatkan ControlNet untuk menjaga proporsi wajah, dan menerapkan verifikasi ulang dengan _seed_ berbeda apabila atribut target tidak terdeteksi.],
        [2],
        [Pergeseran distribusi visual (_domain shift_) antara citra asli Danbooru dan citra sintetis LDM yang menurunkan akurasi _auto-tagger_.],
        [Rata-rata _F1-Score_ ekstraksi atribut pada saluran ideal gagal mencapai target $>= 0,90$.],
        [Melakukan kalibrasi _threshold_ per kategori atribut menggunakan sampel citra asli dan citra sintetis validasi, serta memilih pasangan kombinasi kandidat LDM dan _auto-tagger_ terbaik melalui evaluasi silang pada _clean channel_.],
        [3],
        [Propagasi galat (_error propagation_) pada proses dekode sekuensial satu model LSTM autoregresif.],
        [Kesalahan prediksi satu label atribut pada posisi awal menggeser probabilitas bersyarat langkah berikutnya sehingga menaikkan nilai BER secara drastis.],
        [Mengurutkan slot atribut berdasarkan keandalan deteksi tertinggi pada posisi awal (atribut makro seperti warna rambut dan mata di awal, aksesori kecil di posisi akhir) serta mengurasi urutan _tag_ pelatihan LSTM secara ketat.],
        [4],
        [Keterbatasan sumber daya komputasi GPU dan tingginya waktu inferensi pembangkitan 64 sub-citra beresolusi $512 times 512$ piksel per citra _stego_.],
        [Proses eksperimen komparatif dan pengujian ratusan skenario serangan melambat sehingga mengancam ketepatan jadwal bulan ketiga.],
        [Menggunakan inferensi presisi campuran (_FP16_), _scheduler_ difusi cepat (20 hingga 30 langkah), pemrosesan _batch_ sesuai kapasitas VRAM, serta mengamankan akses GPU laboratorium atau _cloud GPU_ sejak tahap implementasi.],
        [5],
        [Lonjakan nilai BER pada skenario serangan geometri ekstrem (rotasi, _scaling_) dan derau berat yang merusak batas sub-citra _grid_ $8 times 8$.],
        [Ketahanan sistem gagal mengungguli metode acuan pada sebagian skenario gangguan saluran transmisi.],
        [Memilih himpunan atribut dengan daya pembeda visual tinggi saat kurasi, menerapkan prapemrosesan normalisasi ukuran sub-citra pada sisi penerima, dan menjalankan uji sensitivitas parameter serangan secara bertahap untuk memetakan batas ketahanan sistem.],
      )
    },
  caption: [Daftar lima risiko tertinggi pelaksanaan tugas akhir dan rencana mitigasinya],
) <tab-risiko>

Kelima risiko pada @tab-risiko akan dipantau secara berkala pada setiap pergantian fase bulanan. Apabila indikator risiko muncul pada tahap evaluasi awal, langkah mitigasi yang telah ditetapkan akan segera diterapkan agar target kapasitas, akurasi ekstraksi, ketahanan, dan keamanan sistem tetap terpenuhi sesuai jadwal pelaksanaan.
