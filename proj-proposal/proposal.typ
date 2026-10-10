#set document(title: "Neural Image Compression for Fast, Low-Memory Pixel Access")
#set page(paper: "a4", margin: (x: 2cm, top: 1.8cm, bottom: 1.6cm))
#set text(size: 11pt)
#set par(justify: true, leading: 0.55em, spacing: 0.75em)
#show heading: set text(size: 11.5pt)
#show heading: set block(above: 0.85em, below: 0.4em)
#show link: set text(fill: rgb("#1a4f8b"))

#align(center)[
  #text(size: 16pt, weight: "bold")[
    Neural Image Compression for Fast, Low-Memory Pixel Access
  ]
  #v(0.15em)
  #text(size: 9.5pt)[
    Course Project Proposal \ Adheesh Trivedi (28427)
  ]
]

#show heading: set block(below: .7em, above: 1em)
#show heading: set text(size: 14pt, weight: "bold")
#set heading(numbering: "I.")
#set text(size: 12pt, spacing: 0.5em)

= Memory crunch hitting the Game industry

AI data centers are absorbing the world's memory supply.
DRAM contract prices rose 80–90% in Q1 2026,
with further rises projected for Q3 @techaiwire2026,
and Gartner expects DRAM and SSD prices to be about 130% higher
by the end of 2026 @azterion2026. Gaming is hit hard:
larger texture sets, richer materials and
open worlds keep pushing VRAM use and install sizes up,
while the hardware to hold them gets pricier.
Industry is already adopting neural compression.
NVIDIA showed a demo scene shrinking from about
6.5 GB of VRAM to 970 MB with Neural Texture Compression
at GTC 2026 @nvidiagtc2026,
and Intel and AMD are pursuing similar tools @pcworld2026.
What games need is imagery that is small to store,
cheap to keep in memory, and fast to read on demand,
ideally one pixel at a time.
This also helps reducing game size at distribution,
if standardized.

= Adventures in neural texture compression

I want to *study neural image compression* for exactly this setting.
I was introduced to *Image-GS* @zhang2025imagegs
by the Two Minute Papers video
"Intel Just Changed Computer Graphics Forever!" @twominutepapers:
an image is stored as a set of soft, coloured 2D Gaussian blobs.
Digging further, I found *Instant GaussianImage* @zeng2025instantgi,
which uses a network to produce a first guess of
the blobs so that encoding is much faster,
building on GaussianImage @zhang2024gaussianimage.
I will also survey other neural compression methods,
such as tiny per-image networks
(Cool-chic @ladune2023coolchic, C3 @kim2024c3), and compare them.

I think Gaussians are a good first candidate
for the per-pixel read test.
A pixel's colour depends on only a handful of nearby blobs,
with no sequential decoding or network pass,
so a read is cheap:
about 0.3K operations per pixel for Image-GS versus
3K for C3 @zhang2025imagegs.
The blobs sit in memory as explicit, random-access data,
and one fit gives several quality levels.
*If this goes wrong* (for example,
GPU block formats such as BC7 and ASTC @nystad2012astc
are decoded by dedicated hardware and read faster,
or blobs struggle on noisy natural textures,
as Image-GS itself reports),
I will switch to other methods from my survey, or to hybrids.

= Plan

*Hypothesis:*
Gaussian representations give better quality per unit of VRAM
than block formats at low bitrates,
at the price of more compute per pixel read;
I want to measure where this holds and where it breaks.
I will not just run models.
The analysis uses core image processing tools:
*Fourier analysis*
(error spectra showing which frequencies each method loses),
*quantization* (reducing blob parameters from float16 to fewer bits,
and bit allocation),
and *rate–distortion analysis*.
I will separate on-disk size (with entropy coding)
from in-VRAM size (random-access friendly),
since games care about both.

+ *Speed.* Compare fitting time versus quality for Image-GS and
  Instant GaussianImage on the same images,
  and test a hybrid that starts Image-GS refinement
  from Instant GaussianImage's network guess.
+ *Cost map.* Plot size versus quality versus decode cost
  (operations per pixel, read latency) for Gaussian codecs,
  Cool-chic and C3-style codecs, JPEG and GPU block formats.
+ *Game-style test.* Measure random per-pixel read throughput and
  GPU memory on texture sets, judged by _PSNR_,
  the graphics-oriented FLIP metric @andersson2020flip,
  and visual artifact inspection.

*Expected outcome:* a benchmark and findings on which method gives the smallest memory footprint with fast per-pixel reads, and where each one breaks.

#pagebreak()

#bibliography("refs.bib", title: "References", style: "ieee", full: true)
