// ==============================================================================
// Template Proposal Tugas Akhir (IF4091) Program Studi Teknik Informatika
// Sekolah Teknik Elektro dan Informatika (STEI)
// Institut Teknologi Bandung (ITB)
// Diselaraskan dengan Template-Proposal-IF4091-Reguler-Individu-2026.docx
// ==============================================================================

#let in-appendix = state("in-appendix", false)

#let appendix(body) = {
  in-appendix.update(true)
  [#metadata("appendix-start") <appendix-start>]
  counter(heading).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  counter(math.equation).update(0)

  set heading(numbering: (..nums) => {
    let list = nums.pos()
    if list.len() == 1 {
      "Lampiran " + numbering("A", ..nums) + "."
    } else {
      numbering("A.1", ..list)
    }
  })

  show heading.where(level: 1): it => {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    pagebreak(weak: true)
    block(width: 100%, above: 12pt, below: 12pt, sticky: true)[
      #set par(first-line-indent: 0pt, justify: false)
      #text(size: 14pt, weight: "bold")[
        #if it.numbering != none {
          counter(heading).display(it.numbering)
          [ ]
        }
        #it.body
      ]
    ]
  }

  show heading.where(level: 2): it => block(width: 100%, above: 12pt, below: 6pt, sticky: true)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 12pt, weight: "bold")[
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        [ ]
      }
      #it.body
    ]
  ]

  show heading.where(level: 3): it => block(width: 100%, above: 12pt, below: 6pt, sticky: true)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 12pt, weight: "bold")[
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        [ ]
      }
      #it.body
    ]
  ]

  body
}

#let if-thesis(
  title: "<JUDUL PROPOSAL TUGAS AKHIR>",
  title-en: none,
  author: "<NAMA MAHASISWA>",
  nim: "<NIM MAHASISWA>",
  advisor1: "<Nama Pembimbing>",
  nip1: "<NIP Pembimbing>",
  advisor2: none,
  nip2: none,
  date: "<tanggal>",
  month-year: "<Bulan> <Tahun>",
  abstract-id: none,
  keywords-id: (),
  abstract-en: none,
  keywords-en: (),
  preface: none,
  glossary: none,
  terms: none,
  font: ("Nimbus Roman", "Times New Roman"),
  body
) = {
  // --- 1. Pengaturan Kertas & Margin Utama (Kiri 4cm, Atas/Kanan/Bawah 3cm) ---
  set page(
    paper: "a4",
    margin: (left: 4cm, top: 3cm, right: 3cm, bottom: 3cm),
    footer-descent: 0.25cm,
  )

  // --- 2. Tipografi (Times/Nimbus Roman 12pt, Spasi 1.5 Word/Docs, Justified, tanpa inden) ---
  set text(
    font: font,
    size: 12pt,
    lang: "id",
  )
  set par(
    justify: true,
    leading: 12.4pt,
    spacing: 18.4pt,
    first-line-indent: 0pt,
  )
  show "et al.": "dkk."

  // --- 3. Format Penomoran Gambar, Tabel, dan Persamaan (Angka Romawi Bab) ---
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Gambar])
  show figure.where(kind: table): set figure(supplement: [Tabel])
  set figure.caption(separator: [. ])
  set math.equation(supplement: [Persamaan])

  show figure.caption: it => {
    set par(justify: false, leading: 0.8em, first-line-indent: 0pt)
    set text(size: 12pt)
    it
  }

  set figure(numbering: n => context {
    let loc = here()
    let is-app = in-appendix.at(loc)
    let ch = counter(heading).get().first()
    let ch-str = if is-app { numbering("A", ch) } else if ch > 0 { numbering("I", ch) } else { "" }
    if ch-str != "" { [#ch-str.#n] } else { [#n] }
  })

  set math.equation(numbering: n => context {
    let loc = here()
    let is-app = in-appendix.at(loc)
    let ch = counter(heading).get().first()
    let ch-str = if is-app { numbering("A", ch) } else if ch > 0 { numbering("I", ch) } else { "" }
    if ch-str != "" { [(#ch-str.#n)] } else { [(#n)] }
  })

  // --- 4. List & Enum ---
  set list(indent: 0.6cm, body-indent: 0.4cm, spacing: 1.0em)
  set enum(indent: 0.6cm, body-indent: 0.4cm, spacing: 1.0em)
  show list: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)

  // --- 5. Format Daftar Isi, Daftar Lampiran, Daftar Gambar, Daftar Tabel ---
  set outline.entry(fill: repeat[.])
  show outline: it => {
    set par(first-line-indent: 0pt, justify: false, leading: 1.05em, spacing: 0.65em)
    it
  }

  show outline.entry.where(level: 1): it => block(above: 0.9em, below: 0.2em, strong(it))

  show outline.entry: it => context {
    if it.element.func() == figure and (it.element.kind == image or it.element.kind == table) {
      let fig = it.element
      let loc = fig.location()
      let is-app = in-appendix.at(loc)
      let ch = counter(heading).at(loc).first()
      let ch-str = if is-app { numbering("A", ch) } else if ch > 0 { numbering("I", ch) } else { "" }
      let k = if fig.kind == image { "Gambar" } else { "Tabel" }
      let n = counter(figure.where(kind: fig.kind)).at(loc).first()
      let num = if ch-str != "" { ch-str + "." + str(n) } else { str(n) }
      let label-text = k + " " + num + "."

      block(width: 100%, breakable: false, below: 0.6em)[
        #set par(first-line-indent: 0pt, hanging-indent: 2.6cm, justify: false)
        #link(loc)[#box(width: 2.6cm)[#label-text]#fig.caption.body]
        #box(width: 1fr, it.fill)
        #it.page()
      ]
    } else {
      it
    }
  }

  // --- 6. Format Penomoran Bab & Subbab (Romawi-Arab sesuai Template IF4091) ---
  set heading(numbering: (..nums) => {
    let list = nums.pos()
    if list.len() == 1 {
      "BAB " + numbering("I", ..nums)
    } else {
      numbering("I.1", ..list)
    }
  })

  show heading.where(level: 1): it => {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    pagebreak(weak: true)
    align(center)[
      #set par(first-line-indent: 0pt, justify: false, leading: 1.6em)
      #text(size: 14pt, weight: "bold")[
        #if it.numbering != none {
          counter(heading).display(it.numbering)
          [\ ]
        }
        #upper(it.body)
      ]
    ]
    v(2.6em)
  }

  show heading.where(level: 2): it => block(width: 100%, above: 18pt, below: 16pt, sticky: true)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 12pt, weight: "bold")[
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.8em)
      }
      #it.body
    ]
  ]

  show heading.where(level: 3): it => block(width: 100%, above: 18pt, below: 16pt, sticky: true)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 12pt, weight: "bold")[
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.8em)
      }
      #it.body
    ]
  ]

  show heading.where(level: 4): it => block(width: 100%, above: 18pt, below: 16pt, sticky: true)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 12pt, weight: "bold")[
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.8em)
      }
      #it.body
    ]
  ]

  // ==========================================
  // SECTION 1: HALAMAN SAMPUL / COVER (Tanpa Nomor Halaman)
  // Margin DOCX Section 1: top/bottom 2.54cm, left/right 3.17cm
  // ==========================================
  page(
    margin: (top: 2.54cm, bottom: 2.54cm, left: 3.17cm, right: 3.17cm),
    numbering: none,
  )[
    #set par(first-line-indent: 0pt, leading: 1.35em, justify: false)
    #align(center + top)[
      #v(0.5cm)
      #text(size: 14pt, weight: "bold")[
        #upper(title)
      ]

      #v(1fr)
      #text(size: 12pt, weight: "bold")[
        Disusun sebagai syarat kelulusan mata kuliah\
        IF4091/Penyusunan Proposal
      ]

      #v(1fr)
      #text(size: 12pt, weight: "bold")[
        Oleh
      ]\
      #v(0.4cm)
      #text(size: 14pt, weight: "bold")[
        #upper(author)\
        NIM: #nim
      ]

      #v(1fr)
      #image("../assets/logo-itb-template.png", height: 3.6cm)

      #v(1fr)
      #text(size: 14pt, weight: "bold")[
        PROGRAM STUDI TEKNIK INFORMATIKA\
        SEKOLAH TEKNIK ELEKTRO & INFORMATIKA\
        INSTITUT TEKNOLOGI BANDUNG\
        #month-year
      ]
    ]
  ]

  // ==========================================
  // SECTION 2: BAGIAN DEPAN / FRONTMATTER (Romawi Kecil: i, ii, iii, ...)
  // Margin: Kiri 4cm, Atas/Kanan/Bawah 3cm
  // ==========================================
  set page(
    numbering: "i",
    number-align: center + bottom,
  )
  counter(page).update(1)

  // --- HALAMAN i: LEMBAR PENGESAHAN ---
  [
    #set par(first-line-indent: 0pt, leading: 1.35em, justify: false)
    #align(center + top)[
      #v(0.3cm)
      #text(size: 14pt, weight: "bold")[
        #upper(title)
      ]

      #v(2.0cm)
      #text(size: 12pt, weight: "bold")[
        Oleh
      ]\
      #v(0.4cm)
      #text(size: 14pt, weight: "bold")[
        #upper(author)\
        NIM: #nim
      ]\
      #v(0.3cm)
      #text(size: 12pt, weight: "bold")[
        Program Studi Teknik Informatika\
      ]
      #text(size: 12pt)[
        Sekolah Teknik Elektro dan Informatika\
        Institut Teknologi Bandung
      ]

      #v(2.2cm)
      #if advisor2 != none [
        #text(size: 12pt)[
          Bandung, #date\
          Mengetahui,
        ]
        #v(0.6cm)
        #grid(
          columns: (1fr, 1fr),
          align(center)[
            Pembimbing I,
            #v(2.6cm)
            #underline(advisor1)\
            NIP. #nip1
          ],
          align(center)[
            Pembimbing II,
            #v(2.6cm)
            #underline(advisor2)\
            NIP. #nip2
          ]
        )
      ] else [
        #align(center)[
          Bandung, #date\
          Mengetahui,\
          Pembimbing,
          #v(2.6cm)
          #underline(advisor1)\
          NIP. #nip1
        ]
      ]
    ]
  ]

  // --- OPSIONAL: ABSTRAK & KATA PENGANTAR (Hanya jika diisi) ---
  if abstract-id != none [
    #pagebreak()
    #align(center)[
      #set par(justify: false)
      #text(size: 14pt, weight: "bold")[ABSTRAK]
      #v(0.5em)
      #text(size: 12pt, weight: "bold")[#upper(title)]
      #v(0.5em)
      #text(size: 12pt)[
        Oleh\
        #upper(author)\
        NIM: #nim
      ]
    ]
    #v(1.2em)
    #set par(leading: 0.9em, justify: true)
    #abstract-id
    #v(1em)
    *Kata Kunci:* #keywords-id.join(", ")
  ]

  if abstract-en != none [
    #pagebreak()
    #align(center)[
      #set par(justify: false)
      #text(size: 14pt, weight: "bold")[ABSTRACT]
      #v(0.5em)
      #if title-en != none [
        #text(size: 12pt, weight: "bold")[#upper(title-en)]
        #v(0.5em)
      ]
      #text(size: 12pt)[
        By\
        #upper(author)\
        NIM: #nim
      ]
    ]
    #v(1.2em)
    #set par(leading: 0.9em, justify: true)
    #abstract-en
    #v(1em)
    *Keywords:* #keywords-en.join(", ")
  ]

  if preface != none [
    #pagebreak()
    #align(center)[
      #text(size: 14pt, weight: "bold")[KATA PENGANTAR]
    ]
    #v(1.2em)
    #preface
  ]

  // --- DAFTAR ISI ---
  pagebreak()
  align(center)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 14pt, weight: "bold")[DAFTAR ISI]
  ]
  v(2.2em)
  context {
    let app-markers = query(<appendix-start>)
    let target = if app-markers.len() > 0 {
      selector(heading).before(<appendix-start>)
    } else {
      selector(heading)
    }
    outline(title: none, depth: 3, indent: 1.5em, target: target)
  }

  // --- DAFTAR LAMPIRAN (tampil otomatis jika ada lampiran) ---
  context {
    let app-markers = query(<appendix-start>)
    if app-markers.len() > 0 {
      pagebreak()
      align(center)[
        #set par(first-line-indent: 0pt, justify: false)
        #text(size: 14pt, weight: "bold")[DAFTAR LAMPIRAN]
      ]
      v(2.2em)
      outline(title: none, depth: 3, indent: 1.5em, target: selector(heading).after(<appendix-start>))
    }
  }

  // --- DAFTAR GAMBAR ---
  pagebreak()
  align(center)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 14pt, weight: "bold")[DAFTAR GAMBAR]
  ]
  v(2.2em)
  context {
    if query(figure.where(kind: image)).len() > 0 {
      outline(title: none, target: figure.where(kind: image))
    } else {
      align(center)[\<jika diperlukan\>]
    }
  }

  // --- DAFTAR TABEL ---
  pagebreak()
  align(center)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 14pt, weight: "bold")[DAFTAR TABEL]
  ]
  v(2.2em)
  context {
    if query(figure.where(kind: table)).len() > 0 {
      outline(title: none, target: figure.where(kind: table))
    } else {
      align(center)[\<jika diperlukan\>]
    }
  }

  // --- DAFTAR SINGKATAN ---
  pagebreak()
  align(center)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 14pt, weight: "bold")[DAFTAR SINGKATAN]
  ]
  v(2.2em)
  if glossary != none {
    glossary
  } else {
    align(center)[\<jika diperlukan\>]
  }

  // --- DAFTAR ISTILAH ---
  pagebreak()
  align(center)[
    #set par(first-line-indent: 0pt, justify: false)
    #text(size: 14pt, weight: "bold")[DAFTAR ISTILAH]
  ]
  v(2.2em)
  if terms != none {
    terms
  } else {
    align(center)[\<jika diperlukan\>]
  }

  // ==========================================
  // SECTION 3: BAGIAN UTAMA (Angka Arab 1, 2, 3, ...)
  // ==========================================
  pagebreak()
  set page(
    numbering: "1",
    number-align: center + bottom,
  )
  counter(page).update(1)

  body
}
