= RENCANA PELAKSANAAN

// Bab ini menguraikan rencana pelaksanaan tugas akhir yang mencakup jadwal pengerjaan untuk setiap tahapan teknis serta identifikasi lima risiko tertinggi beserta rencana mitigasinya.

== Jadwal

Pelaksanaan tugas akhir direncanakan berlangsung selama 26 minggu, dimulai pada minggu ketiga Januari hingga minggu keempat Juli, yang terbagi ke dalam tahapan teknis sesuai metodologi pada Subbab I.5 serta penyusunan laporan akhir dan persiapan sidang. Alokasi waktu terbesar diberikan pada tahap pelatihan LSTM dan kalibrasi _auto-tagger_, integrasi modul LDM beserta _post-verification_, serta pengujian ketahanan serangan karena tahapan tersebut memiliki tingkat iterasi dan potensi kegagalan tertinggi. Rincian jadwal pengerjaan disajikan pada @tab-jadwal-1 untuk periode Januari hingga April dan @tab-jadwal-2 untuk periode Mei hingga Juli.

#figure(
  {
    set text(size: 9.5pt)
    set par(leading: 0.7em, justify: false)
    let mark = table.cell(fill: luma(175))[]
    table(
      columns: (0.7cm, 1fr, ..((0.52cm,) * 14)),
      align: (center, left, ..((center,) * 14)),
      stroke: 0.5pt + black,
      inset: 3pt,
      table.header(
        table.cell(rowspan: 2, align: center + horizon)[*No*],
        table.cell(rowspan: 2, align: center + horizon)[*Kegiatan*],
        table.cell(colspan: 2, align: center)[*Jan*],
        table.cell(colspan: 4, align: center)[*Februari*],
        table.cell(colspan: 4, align: center)[*Maret*],
        table.cell(colspan: 4, align: center)[*April*],
        [3], [4], [1], [2], [3], [4], [1], [2], [3], [4], [1], [2], [3], [4],
      ),
      [1], [Analisis masalah dan kurasi atribut _dataset_],
        mark, mark, [], [], [], [], [], [], [], [], [], [], [], [],
      [2], [Perancangan skema pemetaan biner (LSTM & PRNG)],
        [], mark, mark, mark, [], [], [], [], [], [], [], [], [], [],
      [3], [Perancangan _pipeline_ pembangkitan, _post-verification_, dan ekstraksi],
        [], [], [], mark, mark, mark, [], [], [], [], [], [], [], [],
      [4], [Pelatihan model LSTM dan kalibrasi _threshold_ _auto-tagger_],
        [], [], [], [], [], mark, mark, mark, mark, mark, [], [], [], [],
      [5], [Integrasi modul LDM, _post-verification_, dan _grid_ $8 times 8$],
        [], [], [], [], [], [], [], [], mark, mark, mark, mark, mark, mark,
      [6], [Evaluasi komparatif kandidat LDM pada _clean channel_],
        [], [], [], [], [], [], [], [], [], [], [], [], [], mark,
    )
  },
  caption: [Jadwal pelaksanaan tugas akhir periode Januari hingga April],
) <tab-jadwal-1>

#figure(
  {
    set text(size: 9.5pt)
    set par(leading: 0.7em, justify: false)
    let mark = table.cell(fill: luma(175))[]
    table(
      columns: (0.7cm, 1fr, ..((0.58cm,) * 12)),
      align: (center, left, ..((center,) * 12)),
      stroke: 0.5pt + black,
      inset: 3pt,
      table.header(
        table.cell(rowspan: 2, align: center + horizon)[*No*],
        table.cell(rowspan: 2, align: center + horizon)[*Kegiatan*],
        table.cell(colspan: 4, align: center)[*Mei*],
        table.cell(colspan: 4, align: center)[*Juni*],
        table.cell(colspan: 4, align: center)[*Juli*],
        [1], [2], [3], [4], [1], [2], [3], [4], [1], [2], [3], [4],
      ),
      [5], [Integrasi modul LDM, _post-verification_, dan _grid_ $8 times 8$],
        mark, [], [], [], [], [], [], [], [], [], [], [],
      [6], [Evaluasi komparatif kandidat LDM pada _clean channel_],
        mark, mark, mark, [], [], [], [], [], [], [], [], [],
      [7], [Pengujian ketahanan serangan, ketajaman, dan steganalisis],
        [], [], mark, mark, mark, mark, mark, [], [], [], [], [],
      [8], [Analisis hasil, penyusunan laporan akhir, dan sidang],
        [], [], [], [], [], mark, mark, mark, mark, mark, mark, mark,
    )
  },
  caption: [Jadwal pelaksanaan tugas akhir periode Mei hingga Juli],
) <tab-jadwal-2>

== Risiko

Berikut merupakan lima risiko tertinggi yang dapat muncul selama pengerjaan tugas akhir beserta rencana mitigasinya.

+ Kegagalan sintesis atribut pada model LDM, seperti kesalahan semantik atau warna yang tertukar, pengabaian atribut tertentu, kemunculan atribut yang tidak diminta, maupun tidak konsistennya komposisi dan orientasi wajah (misalnya karakter menoleh ke samping, terpotong, atau terlalu jauh dari bingkai) sehingga proses _post-verification_ berulang kali gagal. Mitigasi dilakukan melalui kurasi himpunan atribut wajah yang lebih baik, pengaturan _prompt weighting_ dan _negative prompt_, penyesuaian batas percobaan _post-verification_, serta penambahan kendali spasial seperti ControlNet @zhang2023controlnet apabila pengaturan _prompt_ belum mencukupi.
+ Pergeseran karakteristik atau distribusi visual citra sintetis LDM dari citra asli Danbooru yang dapat menurunkan akurasi _auto-tagger_ sehingga diperlukan kalibrasi _threshold_ per kategori atribut pada sampel validasi, pemilihan model LDM terbaik, atau penyesuaian ke model _auto-tagger_ Danbooru alternatif apabila kendala distribusi atau sumber daya komputasi terjadi.
+ Terdapat kemungkinan _error propagation_ pada proses dekode dengan model LSTM akibat kesalahan pembacaan label awal sehingga diperlukan pengurutan slot atribut berdasarkan tingkat keandalan/akurasi serta kurasi yang lebih ketat pada _tag_ atribut visual untuk pelatihan LSTM.
+ Keterbatasan sumber daya komputasi dan tingginya waktu inferensi pembangkitan 64 sub-citra beresolusi $512 times 512$ piksel per citra _stego_ sehingga diperlukan layanan penyedia GPU untuk melakukan pembangkitan citra, _auto-tagger_, maupun pelatihan model LSTM.
+ Tingginya nilai BER pada skenario serangan geometri ekstrem dan derau berat sehingga diperlukan pemilihan himpunan atribut dengan kejelasan dan ketahanan visual tinggi saat kurasi serta penanggulangan lain untuk menjaga ketahanan dari serangan.
