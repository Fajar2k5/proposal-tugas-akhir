#!/usr/bin/env bash
# Script ekspor Proposal/Laporan Typst ke LaTeX resmi Teknik Informatika ITB
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
cd "$DIR"

echo "==> Mengekspor naskah Typst ke LaTeX lengkap standar IF ITB..."
python3 export_latex.py

echo "==> Mengompilasi naskah LaTeX (xelatex + biber + xelatex x2)..."
cd latex-export
xelatex -interaction=nonstopmode main.tex >/dev/null
biber main
xelatex -interaction=nonstopmode main.tex >/dev/null
xelatex -interaction=nonstopmode main.tex >/dev/null
echo "==> Selesai! Berkas PDF LaTeX tersimpan di: $DIR/latex-export/main.pdf"
