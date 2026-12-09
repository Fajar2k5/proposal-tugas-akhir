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
      [4], [Pelatihan model LSTM dan kalibrasi _auto-tagger_],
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

== Risiko

Berikut merupakan lima risiko tertinggi yang dapat muncul selama pengerjaan tugas akhir beserta rencana mitigasinya.

+ Kegagalan sintesis atribut wajah berukuran kecil (_attribute omission_), kemunculan atribut yang tidak diminta pada _prompt_ (_hallucination_), atau kebocoran warna antaratribut (_prompt bleeding_) saat banyak _tag_ dikondisikan bersamaan pada LDM, sehingga diperlukan penyusunan urutan dan pembobotan _prompt_ yang konsisten, penggunaan _negative prompt_ terstruktur, kalibrasi _guidance scale_ serta langkah _denoising_, pemanfaatan ControlNet, dan verifikasi ulang dengan _seed_ berbeda.
+ Pergeseran distribusi visual (_domain shift_) antara citra asli Danbooru dan citra sintetis LDM yang dapat menurunkan akurasi _auto-tagger_, sehingga diperlukan kalibrasi ambang batas (_threshold_) per kategori atribut pada sampel validasi serta pemilihan pasangan kombinasi LDM dan _auto-tagger_ terbaik melalui evaluasi silang pada _clean channel_.
+ Propagasi galat (_error propagation_) pada proses dekode sekuensial satu model LSTM akibat kesalahan pembacaan label awal, sehingga diperlukan pengurutan slot atribut berdasarkan tingkat keandalan deteksi tertinggi pada posisi awal serta kurasi ketat urutan _tag_ pelatihan LSTM.
+ Keterbatasan sumber daya komputasi GPU dan tingginya waktu inferensi pembangkitan 64 sub-citra beresolusi $512 times 512$ piksel per citra _stego_, sehingga diperlukan inferensi presisi campuran (_FP16_), _scheduler_ difusi cepat (20 hingga 30 langkah), pemrosesan _batch_ sesuai kapasitas VRAM, serta akses GPU laboratorium atau _cloud GPU_ sejak tahap implementasi.
+ Lonjakan nilai BER pada skenario serangan geometri ekstrem (rotasi, _scaling_) dan derau berat yang merusak batas sub-citra _grid_ $8 times 8$, sehingga diperlukan pemilihan himpunan atribut berdaya pembeda visual tinggi saat kurasi, prapemrosesan normalisasi ukuran sub-citra di penerima, serta uji sensitivitas parameter serangan secara bertahap.
