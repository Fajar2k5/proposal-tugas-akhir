#import "template/if-thesis.typ": if-thesis, appendix

#show: if-thesis.with(
  title: [PENYEMBUNYIAN INFORMASI RAHASIA DENGAN _COVERLESS IMAGE STEGANOGRAPHY_ MELALUI PEMBANGKITAN CITRA KARAKTER ANIME DENGAN _LATENT DIFFUSION MODEL_],
  author: "FAJAR KURNIAWAN",
  nim: "13523027",
  advisor1: "Prof. Dr. Ir. Rinaldi, M.T.",
  nip1: "196512101994021001",
  advisor2: none,
  nip2: none,
  date: "<tanggal>",
  month-year: "<Bulan> <Tahun>",
  glossary: [
    #table(
      columns: (3.2cm, 1fr),
      align: (left, left),
      stroke: 0.5pt + gray,
      inset: 6pt,
      table.header([*Singkatan*], [*Keterangan*]),
      [ACGAN], [_Auxiliary Classifier Generative Adversarial Network_],
      [ASCII], [_American Standard Code for Information Interchange_],
      [BCE], [_Binary Cross-Entropy_],
      [BER], [_Bit Error Rate_],
      [CFG], [_Classifier-Free Guidance_],
      [CGAN], [_Conditional Generative Adversarial Network_],
      [CIH], [_Coverless Information Hiding_],
      [CIS], [_Coverless Image Steganography_],
      [CLIP], [_Contrastive Language-Image Pre-training_],
      [CNN], [_Convolutional Neural Network_],
      [DCT], [_Discrete Cosine Transform_],
      [DDIM], [_Denoising Diffusion Implicit Model_],
      [DDPM], [_Denoising Diffusion Probabilistic Model_],
      [GAN], [_Generative Adversarial Network_],
      [LDA], [_Latent Dirichlet Allocation_],
      [LDM], [_Latent Diffusion Model_],
      [LSB], [_Least Significant Bit_],
      [LSTM], [_Long Short-Term Memory_],
      [MSE], [_Mean Squared Error_],
      [PRNG], [_Pseudo-Random Number Generator_],
      [ReLU], [_Rectified Linear Unit_],
      [ResNet], [_Residual Network_],
      [RNN], [_Recurrent Neural Network_],
      [SMD], [_Sum of Modulus of gray Difference_],
      [SRGAN], [_Super-Resolution Generative Adversarial Network_],
      [T2I], [_Text-to-Image_],
      [VAE], [_Variational Autoencoder_],
      [ViT], [_Vision Transformer_],
    )
  ],
  terms: [
    #set text(size: 11pt)
    #set par(leading: 0.8em, justify: false)
    #table(
      columns: (4.4cm, 1fr),
      align: (left, left),
      stroke: 0.5pt + gray,
      inset: 6pt,
      table.header([*Istilah*], [*Keterangan*]),
      [_Auto-Tagger_], [Model klasifikasi _multi-label_ yang secara otomatis memprediksi himpunan _tag_ atribut visual pada citra.],
      [_Carrier Image_], [Citra pembawa atau citra sampul yang dimodifikasi pada steganografi konvensional untuk menyisipkan pesan.],
      [_Clean Channel_], [Kondisi saluran transmisi ideal tanpa gangguan pemrosesan citra, derau, maupun serangan geometri.],
      [_Cross-Attention_], [Mekanisme _attention_ yang menyelaraskan fitur spasial citra dengan representasi token teks atau _tag_ atribut.],
      [_Denoising_], [Proses pembalikan derau secara bertahap pada model difusi untuk merekonstruksi citra bersih.],
      [_Dummy Cell_], [Sel citra karakter acak pada posisi indeks 0 matriks _grid_ yang berfungsi sebagai pengecoh pola distribusi pesan.],
      [_Mode Collapse_], [Kegagalan model generatif tipe GAN yang hanya menghasilkan variasi citra yang terbatas atau seragam.],
      [_Stego Image_], [Citra keluaran yang membawa informasi rahasia dan ditransmisikan melalui saluran komunikasi publik.],
    )
  ],
)

// ==========================================
// DAFTAR BAB PROPOSAL TUGAS AKHIR (IF4091)
// ==========================================

#include "chapters/01-pendahuluan.typ"
#include "chapters/02-kajian-pustaka.typ"
#include "chapters/03-analisis-solusi.typ"
#include "chapters/04-rencana-pelaksanaan.typ"

// ==========================================
// DAFTAR PUSTAKA
// ==========================================

#pagebreak()
#bibliography("references.bib", style: "apa", title: [DAFTAR PUSTAKA])

// ==========================================
// LAMPIRAN
// ==========================================

#show: appendix
#include "chapters/99-lampiran.typ"
