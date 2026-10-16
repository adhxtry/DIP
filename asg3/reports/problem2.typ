= Aliasing

== Downsampling

`barbara.png` ($512 times 512$) was downsampled by factors of 2, 4, and 8 using spatial subsampling `[::2, ::2]`.

=== Observations

Noticeable aliasing starts at factor $K = 2$ on the diagonal stripes of Barbara's pants and scarf. The stripes turn into low-frequency moiré patterns.
At factor 4 and factor 8, the stripes degrade further into coarse wavy bands, and fine details are lost.

=== Explanation from Sampling Theory

The Nyquist-Shannon theorem requires a sampling rate $f_s >= 2 f_text("max")$.
Downsampling by $K$ reduces the sampling rate by $K$, lowering the Nyquist frequency to $pi / K$ and replicating the spectrum at intervals of $(2 pi) / K$:

$
  F_text("down")[u, v] = 1 / K^2 sum_(p=0)^(K-1) sum_(q=0)^(K-1)
                         F[ (u - p M / K) mod M, (v - q N / K) mod N ]
$

Frequencies in the pants stripes exceeding $pi / K$ overlap with adjacent replicas and fold back into lower frequencies. This frequency folding causes the moiré pattern.

== Anti-Aliasing with Gaussian Filter

Applying a Gaussian blur ($sigma = 1.0$) before downsampling acts as a low-pass anti-aliasing filter. It removes frequencies above the new Nyquist limit, eliminating the moiré patterns on the pants and scarf.

#figure(
  image("../figs/2_barbara_down.png", width: 70%),
  caption: [Iterative downsampling of `barbara.png` and Fourier magnitude spectra.]
)

#figure(
  image("../figs/2_gauss_barbara_down.png", width: 70%),
  caption: [Downsampling with Gaussian blur ($sigma = 1.0$) and corresponding magnitude spectra.]
)
