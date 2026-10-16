= Understanding Fourier Transforms (`np.fft.fft2`)

== Signals and their Transforms

The 2D Discrete Fourier Transform (DFT) for an $M times N$ image is:

$
  F[u, v] = sum_(m=0)^(M-1) sum_(n=0)^(N-1) f[m, n]
            e^(-j 2 pi ( (u m) / M + (v n) / N ))
$

`np.fft.fft2` places the zero frequency $(0, 0)$ at the top-left index `[0, 0]`.
`np.fft.fftshift` swaps quadrants to center the zero frequency at $(floor(M/2), floor(N/2))$ for visualization.

For $M = 512$ and $N = 256$, the three signals evaluate as follows:

1. $f_1[m, n] = 1$:
   The transform is a single DC impulse at $(0, 0)$ with magnitude $M N = 131072$, and zero elsewhere.
   $
     F_1[u, v] = M N delta[u, v]
   $

2. $f_2[m, n] = sin((20 pi m) / M) + cos((6 pi n) / N)$:
   The row component has frequency $u = 10$, and the column component has frequency $v = 3$.
   By linearity, the spectrum has four impulses located on the axes at $(plus.minus 10, 0)$ and $(0, plus.minus 3)$, each with magnitude $(M N) / 2 = 65536$.

3. $f_3[m, n] = sin((20 pi m) / M) cos((6 pi n) / N)$:
   Using $sin(A) cos(B) = 1/2 [sin(A+B) + sin(A-B)]$, spatial multiplication shifts energy off the axes.
   The transform has four peaks at $(plus.minus 10, plus.minus 3)$ with magnitude $(M N) / 4 = 32768$, with no energy on the coordinate axes.

#figure(
  image("../figs/1_a_fft_visualizations.png", width: 90%),
  caption: [Signals $f_1, f_2, f_3$ and their centered Fourier magnitude spectra.]
)

== Gaussian Filtering in the Frequency Domain

=== Zero-Padding and Filter Transform

We use the $9 times 9$ Gaussian filter ($mu = 4, sigma = 1.5$) from assignment 2, padded with zeros to $512 times 512$ to match `peppers.png`.

The filter is rolled by `(-4, -4)` using `np.roll` to place its center at index `[0, 0]`.
Without rolling, the filter center at $(4, 4)$ acts as a spatial delay, introducing a phase ramp $e^(-j 2 pi (4 u / M + 4 v / N))$ that shifts the filtered image by 4 pixels. Rolling makes the filter symmetric around `[0, 0]`, producing a purely real, zero-phase transform.

#figure(
  image("../figs/1_image_and_filter_original.png"),
  caption: [Original `peppers.png`, zero-padded Gaussian filter, and zoom at origin `[0, 0]` showing wrap-around.]
)

#figure(
  image("../figs/1_image_and_filter_fft.png"),
  caption: [Magnitude spectra of image, rolled filter, and their product.]
)

=== Filtering via DFT and Boundary Artifacts

The filtered image is obtained by multiplying the transforms and taking the inverse DFT:

$
  g[m, n] = "Re" { "IDFT" { F[u, v] dot H[u, v] } }
$

The result matches spatial separable convolution in the interior (difference $< 10^(-13)$).

Boundary artifacts occur because DFT multiplication corresponds to circular convolution. The image is treated as periodic, so the filter samples pixels from the opposite edge near boundaries (for example, bottom pixels bleed into the top). Avoiding this requires zero-padding the image to at least $(M + K - 1) times (N + L - 1) = 520 times 520$.

#figure(
  image("../figs/1_filtered_images.png"),
  caption: [Filtered image via FFT, spatial convolution, and their difference.]
)
