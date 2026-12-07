#!/usr/bin/env python3
"""
Exporter: Typst Proposal IF4091 to Complete ITB Informatics LaTeX Project
Diselaraskan dengan Template-Proposal-IF4091-Reguler-Individu-2026.docx.
"""

import os
import re
import shutil
import subprocess
import tempfile


def convert_svg_to_png(svg_path, png_path, root_dir, ppi=300):
    """Render SVG to high-DPI PNG using Typst CLI."""
    rel_svg = os.path.relpath(svg_path, root_dir)
    wrapper = f'#set page(width: auto, height: auto, margin: 0pt)\n#image("/{rel_svg}")\n'
    tmp_path = os.path.join(os.path.dirname(png_path), "_tmp_svg.typ")
    with open(tmp_path, "w", encoding="utf-8") as tmp:
        tmp.write(wrapper)
    try:
        subprocess.run(
            ["typst", "compile", "--root", root_dir, "--format", "png", "--ppi", str(ppi), tmp_path, png_path],
            check=True,
        )
    finally:
        if os.path.exists(tmp_path):
            os.remove(tmp_path)


def extract_bib_keys(bib_path):
    if not os.path.exists(bib_path):
        return set()
    with open(bib_path, "r", encoding="utf-8") as f:
        return set(re.findall(r"@\w+\s*\{\s*([^,\s]+)", f.read()))


def preprocess_typst_for_pandoc(typ_text, bib_keys):
    """Replace Typst citations with unambiguous markers before Pandoc conversion."""
    # 1. #cite(<key>, form: "prose") -> @@TEXTCITE:key@@
    typ_text = re.sub(
        r'#cite\(\s*<([A-Za-z0-9_:-]+)>\s*,\s*form:\s*"prose"\s*\)',
        r"ZTEXTCITEZ\1Z",
        typ_text,
    )

    # 2. Group consecutive @bibkey citations into ZPARENCITEZk1,k2Z
    def repl_cite_group(match):
        keys = re.findall(r"@([A-Za-z0-9_:-]+)", match.group(0))
        if all(k in bib_keys for k in keys):
            return "ZPARENCITEZ" + ",".join(keys) + "Z"
        return match.group(0)

    if bib_keys:
        key_alt = "|".join(re.escape(k) for k in sorted(bib_keys, key=len, reverse=True))
        typ_text = re.sub(
            rf"(?:@(?:{key_alt})(?:\s+@(?:{key_alt}))*)",
            repl_cite_group,
            typ_text,
        )

    return typ_text


def postprocess_latex(tex_content):
    """Clean Pandoc artifacts and restore biblatex citations & figure labels."""
    tex_content = tex_content.replace("\\def\\LTcaptype{none}", "% LTcaptype")
    tex_content = tex_content.replace("\\ul{", "\\underline{")

    # Restore citations
    tex_content = re.sub(r"ZTEXTCITEZ([A-Za-z0-9_:-]+)Z", r"\\textcite{\1}", tex_content)
    tex_content = re.sub(r"ZPARENCITEZ([A-Za-z0-9_,:-]+)Z", r"\\parencite{\1}", tex_content)

    # Restore figure/equation references
    tex_content = re.sub(
        r"\\hyperref\[(fig-[A-Za-z0-9_-]+)\]\{\{\[\}\1\{\]\}\}",
        r"Gambar~\\ref{\1}",
        tex_content,
    )
    tex_content = re.sub(
        r"\\hyperref\[(eq-[A-Za-z0-9_-]+)\]\{\{\[\}\1\{\]\}\}",
        r"Persamaan~(\\ref{\1})",
        tex_content,
    )

    # Fix image paths and convert .svg -> .png
    tex_content = tex_content.replace("chapters/../assets/", "assets/")
    tex_content = tex_content.replace("../assets/", "assets/")
    tex_content = re.sub(
        r"\\includesvg(\[[^\]]*\])?\{([^}]+)\.svg\}",
        r"\\includegraphics[width=\\linewidth]{\2.png}",
        tex_content,
    )
    tex_content = re.sub(
        r"\\includegraphics\[width=([0-9.]+)\\linewidth,height=\\textheight,keepaspectratio\]",
        r"\\includegraphics[width=\1\\linewidth]",
        tex_content,
    )
    tex_content = re.sub(r"\\pandocbounded\{([^}]*)\}", r"\1", tex_content)

    # Move \protect\phantomsection\label{fig-...}{} inside \begin{figure}...\end{figure}
    tex_content = re.sub(
        r"(\\end\{figure\})\s*(?:\\protect\\phantomsection)?\\label\{(fig-[A-Za-z0-9_-]+)\}\{\}",
        r"\\label{\2}\n\1",
        tex_content,
    )

    # Center figures and add [htbp] placement
    tex_content = tex_content.replace(
        "\\begin{figure}\n",
        "\\begin{figure}[htbp]\n\\centering\n",
    )

    # Ensure equation labels work if Pandoc placed them outside \[ ... \]
    tex_content = re.sub(
        r"\\\[\s*(.*?)\s*\\\]\s*(?:\\protect\\phantomsection)?\\label\{(eq-[A-Za-z0-9_-]+)\}\{\}",
        r"\\begin{equation}\n\\label{\2}\n\1\n\\end{equation}",
        tex_content,
        flags=re.DOTALL,
    )

    return tex_content


def extract_glossary_rows(main_typ_content):
    """Extract (abbr, desc) pairs from glossary table in main.typ."""
    m = re.search(r"glossary:\s*\[\s*#table\((.*?)\)\s*\]", main_typ_content, re.DOTALL)
    if not m:
        return []
    body = m.group(1)
    pairs = re.findall(r"\[([^\[\]]+)\]\s*,\s*\[([^\[\]]+)\]", body)
    rows = []
    for k, v in pairs:
        if "Singkatan" in k or "Keterangan" in v:
            continue
        v_tex = re.sub(r"_([^_]+)_", r"\\emph{\1}", v.strip())
        rows.append((k.strip(), v_tex))
    return rows


def main():
    root_dir = os.path.dirname(os.path.abspath(__file__))
    export_dir = os.path.join(root_dir, "latex-export")
    if os.path.exists(export_dir):
        shutil.rmtree(export_dir)
    os.makedirs(os.path.join(export_dir, "chapters"), exist_ok=True)
    os.makedirs(os.path.join(export_dir, "assets"), exist_ok=True)

    # 1. Copy assets & render SVGs to PNG
    assets_src_dir = os.path.join(root_dir, "assets")
    if os.path.exists(assets_src_dir):
        for f in os.listdir(assets_src_dir):
            src_f = os.path.join(assets_src_dir, f)
            if not os.path.isfile(src_f):
                continue
            if f.endswith(".svg"):
                png_name = f[:-4] + ".png"
                print(f"  - Merender assets/{f} -> latex-export/assets/{png_name}")
                convert_svg_to_png(src_f, os.path.join(export_dir, "assets", png_name), root_dir)
            else:
                shutil.copy2(src_f, os.path.join(export_dir, "assets", f))

    bib_src = os.path.join(root_dir, "references.bib")
    if os.path.exists(bib_src):
        shutil.copy2(bib_src, os.path.join(export_dir, "references.bib"))
    bib_keys = extract_bib_keys(bib_src)

    # 2. Extract metadata & active chapter includes from main.typ
    main_typ_path = os.path.join(root_dir, "main.typ")
    with open(main_typ_path, "r", encoding="utf-8") as f:
        main_content = f.read()

    def extract_field(field, default=""):
        m_str = re.search(rf'\b{field}:\s*"([^"]*)"', main_content)
        if m_str:
            return m_str.group(1)
        m_blk = re.search(rf"\b{field}:\s*\[(.*?)\]", main_content, re.DOTALL)
        if m_blk:
            val = m_blk.group(1).strip()
            return re.sub(r"_([^_]+)_", r"\\emph{\1}", val)
        return default

    metadata = {
        "title": extract_field("title", "<JUDUL PROPOSAL TUGAS AKHIR>"),
        "author": extract_field("author", "<NAMA MAHASISWA>"),
        "nim": extract_field("nim", "<NIM MAHASISWA>"),
        "advisor1": extract_field("advisor1", "<Nama Pembimbing>"),
        "nip1": extract_field("nip1", "<NIP Pembimbing>"),
        "advisor2": extract_field("advisor2", "none"),
        "nip2": extract_field("nip2", "none"),
        "date": extract_field("date", "<tanggal>"),
        "month_year": extract_field("month-year", "<Bulan> <Tahun>"),
    }
    glossary_rows = extract_glossary_rows(main_content)

    # Parse active #include "chapters/..." in order
    all_includes = re.findall(r'#include\s+"(chapters/[^"]+\.typ)"', main_content)
    exported_main_chapters = []
    exported_appendix_chapters = []

    for rel_path in all_includes:
        cf = os.path.basename(rel_path)
        cpath = os.path.join(root_dir, rel_path)
        out_name = cf[:-4] + ".tex"
        out_path = os.path.join(export_dir, "chapters", out_name)
        print(f"  - Mengonversi {rel_path} -> chapters/{out_name}")

        with open(cpath, "r", encoding="utf-8") as f:
            raw_typ = f.read()
        prep_typ = preprocess_typst_for_pandoc(raw_typ, bib_keys)

        res = subprocess.run(
            ["pandoc", "--from", "typst", "--to", "latex", "--top-level-division=chapter"],
            input=prep_typ,
            text=True,
            capture_output=True,
            check=True,
        )
        tex_content = postprocess_latex(res.stdout)

        with open(out_path, "w", encoding="utf-8") as f:
            f.write(tex_content)

        if cf.startswith("99") or "lampiran" in cf:
            exported_appendix_chapters.append(f"chapters/{out_name}")
        else:
            exported_main_chapters.append(f"chapters/{out_name}")

    # 3. Advisor block
    if metadata["advisor2"] and metadata["advisor2"] != "none":
        advisor_block = f"""
  \\begin{{minipage}}{{0.45\\textwidth}}
    \\centering
    Pembimbing I,\\\\[2.4cm]
    \\underline{{{metadata['advisor1']}}}\\\\
    NIP. {metadata['nip1']}
  \\end{{minipage}}
  \\hfill
  \\begin{{minipage}}{{0.45\\textwidth}}
    \\centering
    Pembimbing II,\\\\[2.4cm]
    \\underline{{{metadata['advisor2']}}}\\\\
    NIP. {metadata['nip2']}
  \\end{{minipage}}
"""
    else:
        advisor_block = f"""
  Bandung, {metadata['date']}\\\\
  Mengetahui,\\\\
  Pembimbing,\\\\[2.4cm]
  \\underline{{{metadata['advisor1']}}}\\\\
  NIP. {metadata['nip1']}
"""

    # Glossary table LaTeX
    if glossary_rows:
        rows_tex = "\n".join([f"    {k} & {v} \\\\" for k, v in glossary_rows])
        glossary_tex = f"""\\begin{{longtable}}{{|p{{3.2cm}}|p{{\\dimexpr\\textwidth-3.2cm-4\\tabcolsep-3\\arrayrulewidth\\relax}}|}}
  \\hline
  \\textbf{{Singkatan}} & \\textbf{{Keterangan}} \\\\
  \\hline
  \\endhead
{rows_tex}
  \\hline
\\end{{longtable}}"""
    else:
        glossary_tex = "\\begin{center}<jika diperlukan>\\end{center}"

    main_inputs = "\n".join([f"\\input{{{c}}}" for c in exported_main_chapters])
    appendix_inputs = "\n".join([f"\\input{{{c}}}" for c in exported_appendix_chapters])

    main_tex = f"""\\documentclass[12pt, a4paper, onecolumn, oneside, final]{{report}}

% ==============================================================================
% Template Proposal Tugas Akhir (IF4091) Program Studi Teknik Informatika ITB
% Diselaraskan dengan Template-Proposal-IF4091-Reguler-Individu-2026.docx
% ==============================================================================

\\usepackage[top=3cm, bottom=3cm, left=4cm, right=3cm, footskip=0.6cm]{{geometry}}
\\usepackage{{fontspec}}
\\setmainfont{{Times New Roman}}

\\usepackage{{setspace}}
\\setstretch{{1.43}}
\\setlength{{\\parindent}}{{0pt}}
\\setlength{{\\parskip}}{{6pt}}

\\usepackage[english,indonesian]{{babel}}
\\usepackage{{amsmath, amssymb}}
\\usepackage{{graphicx}}
\\usepackage{{longtable, booktabs, array}}
\\usepackage{{titlesec}}
\\usepackage{{tocloft}}
\\usepackage{{caption}}
\\usepackage{{hyperref}}
\\hypersetup{{colorlinks=true, linkcolor=black, citecolor=black, urlcolor=black}}

\\usepackage[style=authoryear, backend=biber, maxcitenames=2, maxbibnames=99, uniquename=false, uniquelist=false, language=english]{{biblatex}}
\\DefineBibliographyStrings{{english}}{{andothers = {{dkk.}}}}
\\renewbibmacro*{{name:andothers}}{{%
  \\ifboolexpr{{
    test {{\\ifnumequal{{\\value{{listcount}}}}{{\\value{{liststop}}}}}}
    and
    test \\ifmorenames
  }}
    {{\\ifnumgreater{{\\value{{liststop}}}}{{1}}
       {{\\finalandcomma}}
       {{}}%
     \\andothersdelim\\printtext{{dkk.}}}}
    {{}}}}
\\addbibresource{{references.bib}}

\\providecommand{{\\tightlist}}{{\\setlength{{\\itemsep}}{{0pt}}\\setlength{{\\parskip}}{{0pt}}}}

% Kedalaman penomoran & Daftar Isi
\\setcounter{{secnumdepth}}{{3}}
\\setcounter{{tocdepth}}{{2}}

% Penomoran Bab & Subbab (Romawi-Arab)
\\renewcommand{{\\thechapter}}{{\\Roman{{chapter}}}}
\\renewcommand{{\\thesection}}{{\\thechapter.\\arabic{{section}}}}
\\renewcommand{{\\thesubsection}}{{\\thesection.\\arabic{{subsection}}}}
\\renewcommand{{\\thesubsubsection}}{{\\thesubsection.\\arabic{{subsubsection}}}}

% Penomoran Gambar, Tabel, dan Persamaan berbasis Romawi Bab
\\renewcommand{{\\thefigure}}{{\\thechapter.\\arabic{{figure}}}}
\\renewcommand{{\\thetable}}{{\\thechapter.\\arabic{{table}}}}
\\renewcommand{{\\theequation}}{{\\thechapter.\\arabic{{equation}}}}
\\captionsetup{{labelsep=period, font=normalsize, justification=centering}}

% Format Judul Bab & Subbab
\\titleformat{{\\chapter}}[display]
  {{\\fontsize{{14pt}}{{18pt}}\\selectfont\\centering\\bfseries}}
  {{BAB \\thechapter}}
  {{4pt}}
  {{\\MakeUppercase}}
\\titlespacing*{{\\chapter}}{{0pt}}{{-30pt}}{{38pt}}

\\titleformat{{\\section}}
  {{\\normalfont\\normalsize\\bfseries}}
  {{\\thesection}}
  {{1em}}
  {{}}
\\titlespacing*{{\\section}}{{0pt}}{{16pt}}{{4pt}}

\\titleformat{{\\subsection}}
  {{\\normalfont\\normalsize\\bfseries}}
  {{\\thesubsection}}
  {{1em}}
  {{}}
\\titlespacing*{{\\subsection}}{{0pt}}{{14pt}}{{6pt}}

\\titleformat{{\\subsubsection}}
  {{\\normalfont\\normalsize\\bfseries}}
  {{\\thesubsubsection}}
  {{1em}}
  {{}}
\\titlespacing*{{\\subsubsection}}{{0pt}}{{12pt}}{{6pt}}

% Format Daftar Isi, Daftar Gambar, Daftar Tabel (Kapital semua & rata tengah)
\\addto\\captionsindonesian{{%
  \\renewcommand{{\\contentsname}}{{DAFTAR ISI}}%
  \\renewcommand{{\\listfigurename}}{{DAFTAR GAMBAR}}%
  \\renewcommand{{\\listtablename}}{{DAFTAR TABEL}}%
}}
\\renewcommand{{\\contentsname}}{{DAFTAR ISI}}
\\renewcommand{{\\listfigurename}}{{DAFTAR GAMBAR}}
\\renewcommand{{\\listtablename}}{{DAFTAR TABEL}}
\\renewcommand{{\\cfttoctitlefont}}{{\\hfill\\fontsize{{14pt}}{{17pt}}\\selectfont\\bfseries}}
\\renewcommand{{\\cftaftertoctitle}}{{\\hfill\\mbox{{}}}}
\\renewcommand{{\\cftloftitlefont}}{{\\hfill\\fontsize{{14pt}}{{17pt}}\\selectfont\\bfseries}}
\\renewcommand{{\\cftafterloftitle}}{{\\hfill\\mbox{{}}}}
\\renewcommand{{\\cftlottitlefont}}{{\\hfill\\fontsize{{14pt}}{{17pt}}\\selectfont\\bfseries}}
\\renewcommand{{\\cftafterlottitle}}{{\\hfill\\mbox{{}}}}
\\renewcommand{{\\cftchappresnum}}{{BAB }}
\\setlength{{\\cftchapnumwidth}}{{1.8cm}}
\\renewcommand{{\\cftchapleader}}{{\\cftdotfill{{\\cftdotsep}}}}
\\setlength{{\\cftfignumwidth}}{{2.8cm}}
\\setlength{{\\cfttabnumwidth}}{{2.6cm}}
\\renewcommand{{\\cftfigpresnum}}{{Gambar }}
\\renewcommand{{\\cftfigaftersnum}}{{.}}
\\renewcommand{{\\cfttabpresnum}}{{Tabel }}
\\renewcommand{{\\cfttabaftersnum}}{{.}}

\\begin{{document}}

% ==============================================================================
% SECTION 1: HALAMAN SAMPUL / COVER (Tanpa Nomor Halaman)
% ==============================================================================
\\newgeometry{{top=2.54cm, bottom=2.54cm, left=3.17cm, right=3.17cm}}
\\thispagestyle{{empty}}
\\begin{{center}}
  \\vspace*{{0.5cm}}
  {{\\fontsize{{14pt}}{{19pt}}\\selectfont\\bfseries {metadata['title']}}}
  \\vfill
  {{\\normalsize\\bfseries Disusun sebagai syarat kelulusan mata kuliah\\\\IF4091/Penyusunan Proposal}}
  \\vfill
  {{\\normalsize\\bfseries Oleh}}\\\\[0.4cm]
  {{\\fontsize{{14pt}}{{18pt}}\\selectfont\\bfseries {metadata['author']}\\\\NIM: {metadata['nim']}}}
  \\vfill
  \\includegraphics[height=3.6cm]{{assets/logo-itb-template.png}}
  \\vfill
  {{\\fontsize{{14pt}}{{19pt}}\\selectfont\\bfseries
  PROGRAM STUDI TEKNIK INFORMATIKA\\\\
  SEKOLAH TEKNIK ELEKTRO \\& INFORMATIKA\\\\
  INSTITUT TEKNOLOGI BANDUNG\\\\
  {metadata['month_year']}}}
\\end{{center}}
\\clearpage
\\restoregeometry

% ==============================================================================
% SECTION 2: BAGIAN DEPAN / FRONTMATTER (Romawi Kecil: i, ii, ...)
% ==============================================================================
\\pagenumbering{{roman}}
\\setcounter{{page}}{{1}}

% --- HALAMAN i: LEMBAR PENGESAHAN ---
\\begin{{center}}
  \\vspace*{{0.3cm}}
  {{\\fontsize{{14pt}}{{19pt}}\\selectfont\\bfseries {metadata['title']}}}
  \\vspace{{2.0cm}}

  {{\\normalsize\\bfseries Oleh}}\\\\[0.4cm]
  {{\\fontsize{{14pt}}{{18pt}}\\selectfont\\bfseries {metadata['author']}\\\\NIM: {metadata['nim']}}}\\\\[0.3cm]
  {{\\normalsize\\bfseries Program Studi Teknik Informatika}}\\\\
  {{\\normalsize Sekolah Teknik Elektro dan Informatika\\\\Institut Teknologi Bandung}}
  \\vspace{{2.2cm}}

{advisor_block}
\\end{{center}}
\\clearpage

% --- DAFTAR ISI ---
\\tableofcontents
\\clearpage

% --- DAFTAR GAMBAR ---
\\listoffigures
\\clearpage

% --- DAFTAR TABEL ---
\\listoftables
\\clearpage

% --- DAFTAR SINGKATAN ---
\\begin{{center}}
  {{\\fontsize{{14pt}}{{17pt}}\\selectfont\\bfseries DAFTAR SINGKATAN}}
\\end{{center}}
\\vspace{{0.5cm}}
{glossary_tex}
\\clearpage

% --- DAFTAR ISTILAH ---
\\begin{{center}}
  {{\\fontsize{{14pt}}{{17pt}}\\selectfont\\bfseries DAFTAR ISTILAH}}
\\end{{center}}
\\vspace{{0.5cm}}
\\begin{{center}}<jika diperlukan>\\end{{center}}
\\clearpage

% ==============================================================================
% SECTION 3: BAGIAN UTAMA (Angka Arab: 1, 2, ...)
% ==============================================================================
\\pagenumbering{{arabic}}
\\setcounter{{page}}{{1}}

{main_inputs}

% ==============================================================================
% DAFTAR PUSTAKA
% ==============================================================================
\\clearpage
\\printbibliography[heading=bibintoc, title={{DAFTAR PUSTAKA}}]

% ==============================================================================
% LAMPIRAN
% ==============================================================================
\\appendix
\\renewcommand{{\\thechapter}}{{\\Alph{{chapter}}}}
\\titleformat{{\\chapter}}[hang]
  {{\\fontsize{{14pt}}{{17pt}}\\selectfont\\bfseries}}
  {{Lampiran \\thechapter.}}
  {{0.5em}}
  {{}}
\\titlespacing*{{\\chapter}}{{0pt}}{{0pt}}{{12pt}}

{appendix_inputs}

\\end{{document}}
"""

    with open(os.path.join(export_dir, "main.tex"), "w", encoding="utf-8") as f:
        f.write(main_tex)

    print(f"==> Selesai! Dokumen LaTeX lengkap tersimpan di: {export_dir}")


if __name__ == "__main__":
    main()
