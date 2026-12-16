= RENCANA PELAKSANAAN

Bab ini menguraikan rencana pelaksanaan tugas akhir yang mencakup jadwal pengerjaan untuk setiap tahapan teknis serta identifikasi lima risiko tertinggi beserta rencana mitigasinya.

== Jadwal

Pelaksanaan tugas akhir direncanakan berlangsung selama 16 minggu, dimulai pada minggu ketiga Januari hingga minggu kedua Mei, yang terbagi ke dalam tahapan teknis sesuai metodologi pada Subbab I.5 serta penyusunan laporan akhir dan persiapan sidang. Rincian jadwal pengerjaan disajikan pada @tab-jadwal.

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
        table.cell(colspan: 2, align: center)[*Jan*],
        table.cell(colspan: 4, align: center)[*Februari*],
        table.cell(colspan: 4, align: center)[*Maret*],
        table.cell(colspan: 4, align: center)[*April*],
        table.cell(colspan: 2, align: center)[*Mei*],
        [3], [4], [1], [2], [3], [4], [1], [2], [3], [4], [1], [2], [3], [4], [1], [2],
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

+ Kegagalan sintesis atribut wajah berukuran kecil atau kemunculan atribut yang tidak diminta pada _prompt_ sehingga diperlukan penyusunan _prompt_ yang lebih baik, penggunaan _negative prompt_, atau perbaikan penggunaan ControlNet, maupun kalibrasi model.
+ Pergeseran karakteristik atau distribusi visual citra sintetis LDM dari citra asli Danbooru yang dapat menurunkan akurasi _auto-tagger_ sehingga diperlukan kalibrasi _threshold_ per kategori atribut pada sampel validasi serta pemilihan pasangan kombinasi LDM dan _auto-tagger_ terbaik.
+ Terdapat kemungkinan _error propagation_ pada proses dekode satu model LSTM akibat kesalahan pembacaan label awal sehingga diperlukan pengurutan slot atribut berdasarkan tingkat keandalan deteksi tertinggi pada posisi awal serta kurasi ketat urutan _tag_ pelatihan LSTM.
+ Keterbatasan sumber daya komputasi dan tingginya waktu inferensi pembangkitan 64 sub-citra beresolusi $512 times 512$ piksel per citra _stego_ sehingga diperlukan layanan penyedia GPU untuk melakukan pembangkitan citra, _auto-tagger_, maupun pelatihan model LSTM.
+ Tingginya nilai BER pada skenario serangan geometri ekstrem dan derau berat sehingga diperlukan pemilihan himpunan atribut dengan kejelasan visual tinggi saat kurasi serta penanggulangan lain untuk menjaga ketahanan dari serangan.
