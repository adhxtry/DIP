#import "../template/pset.typ": pset

#show: pset.with(
  class: "E9 241: Digital Image Processing",
  title: "Assignment 2",
  student: "Adheesh Trivedi",
  date: datetime.today(),
  subproblems: "1. (a). (i)"
)

#set enum(numbering: "(a)")
#show enum.item: it => {
  block(it)
}

= Histogram Operations

1. *Histogram equalization*:
  Equalize `low_contrast.bmp` to get an approximately flat histogram.
  Compare with 4-bit quantized equalization.
2. *Histogram transfer*:
  Transform the histogram of `image1.bmp` to approximate that of `image2.bmp`.
3. *Color image equalization*:
  Explain why independent RGB equalization is problematic,
  suggest a proper method, and verify on a color image.

== Histogram Equalization

=== Unquantized 8-bit Equalization

#figure(
  grid(
    columns: (1.1fr, 1fr),
    align: center + horizon,
    gutter: 5pt,
    image("figs/1_low_contrast.png"),
    image("figs/1_histogram_low_contrast.png"),
  ),
  caption: [Original `low_contrast.bmp` and its histogram.]
)

The discrete histogram equalization transformation is given
by#footnote[https://en.wikipedia.org/wiki/Histogram_equalization]:

$
  s_k = "round"(( "#"(k) - "#"_"min" ) /
        (N - "#"_"min") dot (L - 1))
$

where $"#"(k) = sum_(i=0)^k n_i$, $N$ is total pixels,
and $L = 256$ for an 8-bit image.


In discrete images, all pixels with input intensity $n_k$
map to the same output intensity $s_k$. Bins cannot be split.
Heavily populated input bins produce tall spikes in the output,
and gaps appear between sparsely populated levels.

#figure(
  grid(
    columns: (1.1fr, 1fr),
    align: center + horizon,
    gutter: 5pt,
    image("figs/1_equalized_image.png"),
    image("figs/1_histogram_equalized.png"),
  ),
  caption: [Eqaulized `low_contrast.bmp` and its histogram.]
)


=== 4-bit Quantization and Equalization

The image is quantized to 4 bits ($L = 16$) using $I' = floor(I / 16)$,
then equalized:

#figure(
  grid(
    columns: (1.1fr, 1fr),
    align: center + horizon,
    gutter: 5pt,
    image("figs/1_quantized_image.png"),
    image("figs/1_histogram_quantized.png"),
  ),
  caption: [4-bit quantized `low_contrast.bmp` and its histogram.]
)

#figure(
  grid(
    columns: (1.1fr, 1fr),
    align: center + horizon,
    gutter: 5pt,
    image("figs/1_equalized_quantized_image.png"),
    image("figs/1_histogram_equalized_quantized.png"),
  ),
  caption: [Equalized 4-bit quantized `low_contrast.bmp` and its histogram.]
)

*Performance comparison:*
The number of color levels used in 4-bit equalized image is way less (only 5)
compared to 8-bit equalized image.
The 4-bit equalized image has a lot of color contouring and looks unnatural,
while the 8-bit equalized image looks more natural and smooth.


== Histogram Transfer

Given source image 1 ($N_1$ pixels, CDF $"#"_1$) and
target image 2 ($N_2$ pixels, CDF $"#"_2$),
each source level $k$ is mapped to target level $m(k)$ by matching
cumulative probabilities
#footnote[https://en.wikipedia.org/wiki/Histogram_matching]:

$
  m(k) = limits(arg min)_(m in {0, dots, 255}) |"#"_2(m) - "#"_1(k)|
$

#figure(
  image("figs/1_two_images.png", width: 90%),
  caption: [Input images: `image1.bmp` (source) and `image2.bmp` (target).]
)

#figure(
  image("figs/1_histogram_image1_image2.png", width: 90%),
  caption: [Histograms of `image1.bmp` and `image2.bmp`.]
)

#figure(
  image("figs/1_transformed_image1.png", width: 50%),
  caption: [Transformed `image1.bmp` to approximate the histogram of `image2.bmp`.]
)

#figure(
  image("figs/1_histogram_transformed_image1.png", width: 80%),
  caption: [Histogram of transformed `image1.bmp` and target `image2.bmp`.]
)

== Histogram Equalization for Color Images

*Issue with independent RGB equalization:*
Equalizing R, G, and B independently applies different
non-linear stretches to each channel, affecting $R:G:B$ ratios at each pixel.
Because visual appearance of color depends on these ratios,
it could cause unnatural color shifts.

One approach is to convert RGB to HSV,
equalize only the value channel, and convert back to RGB.
The value channel represents brightness,
while hue and saturation represent color information.
This improves brightness contrast without altering hue ($H$) or saturation ($S$).

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 5pt,
    image("figs/1_peppers_color.png"),
    image("figs/1_peppers_color_equalized.png"),
  ),
  caption: [Original `peppers_color.png` vs. V-channel equalized image.]
)

#grid(
  columns: (1fr, 1fr),
  gutter: 5pt,
  align: horizon,
  [The result illuminates shadow detail across
  the peppers while preserving their natural colors.
  For comparison, the RGB equalized image is shown aside.],
  figure(
    image("figs/1_peppers_color_rgb_equalized.png", width: 80%),
    caption: [RGB equalized for comparison.]
  )
)


= Convolution and Filter Separability

#grid(
  columns: (1.2fr, 1fr),
  align: horizon,
  column-gutter: 10pt,
  [
    Consider the bivariate Gaussian kernel:
    $
      f(x, y) = 1 / (2 pi sigma_x sigma_y)
        e^(- ((x - mu_x)^2 / (2 sigma_x^2) + (y - mu_y)^2 / (2 sigma_y^2)))
    $
    with $mu_x = mu_y = 4$ and $sigma_x = sigma_y = 1.5$
    on a $9 times 9$ grid.
  ],
  figure(
    image("figs/2_peppers_original.png", width: 200pt),
    caption: [`peppers.png`],
  )
)

== Discrete 2D Gaussian Kernel Construction

The continuous Gaussian is evaluated on $x, y in {0, dots, 8}$
and normalized so elements sum to $1.0$.

#grid(
  columns: (1.2fr, 1fr),
  align: horizon,
  gutter: 10pt,
  [
    *Multiplications per pixel (Direct 2D):*
    Convolving with a $9 times 9$ kernel directly requires:
    - *Multiplications per pixel:* $9 times 9 = 81$
    - *Additions per pixel:* $9 times 9 - 1 = 80$
  ],
  figure(
    image("figs/2_gaussian_filter.png", width: 150pt),
    caption: [Normalized $9 times 9$ Gaussian kernel],
  )
)

== Filter Separability and 1D Decomposition

Because the exponential factors as $e^(a + b) = e^a dot e^b$:

$
  f(x, y) = (1 / (sqrt(2 pi) sigma_x) e^(- (x - mu_x)^2 / (2 sigma_x^2)))
            dot
            (1 / (sqrt(2 pi) sigma_y) e^(- (y - mu_y)^2 / (2 sigma_y^2)))
          = f_x (x) dot f_y (y)
$

Thus, $h[m, n] = h_x [m] dot h_y [n]$, or in matrix notation, $H = h_x h_y^T$.

Since $H$ is the outer product of two 1D vectors,
it has matrix rank 1 (`np.linalg.matrix_rank(GF) == 1`).

The normalized 1D kernel vector is:
$
  h_x = h_y =
  mat(0.0102, 0.0381, 0.1158, 0.2255, 0.2807, 0.2255, 0.1158, 0.0381, 0.0102)^top
$

*Multiplications per pixel (separable):*
Filtering row-wise ($1 times 9$) then column-wise ($9 times 1$) requires:
- *Multiplications per pixel:* $9 + 9 = 18$ ($81 / 18 = 4.5 times$ reduction)
- *Additions per pixel:* $8 + 8 = 16$ ($80 / 16 = 5.0 times$ reduction)

== Separable Convolution and Runtime Verification

Filtering `peppers.png` with both methods produced identical results
(`np.allclose` returned `True`).

#figure(
  image("figs/2_peppers_blurred.png"),
  caption: [Peppers blurred using direct 2D convolution
    vs separable 1D convolution.]
)

#align(center)[
#table(
  columns: (auto, auto, auto, auto),
  align: (center, center, center, center),
  [*Method*], [*Multiplications / Pixel*], [*Additions / Pixel*], [*Runtime*],
  [Direct 2D Convolution ($9 times 9$)], [81], [80], [72.25 ms],
  [Separable 1D Convolution ($1 times 9 + 9 times 1$)], [18], [16], [13.84 ms],
  [*Empirical Speedup*], [$-$], [$-$], [*5.22x*],
)
]

The measured speedup of $5.22 times$ matches the theoretical operation reductions
($4.5 times$ for multiplications, $5.0 times$ for additions),
with extra gain from sequential memory access and lower loop overhead.

#pagebreak()

== Image Sharpening via Unsharp Masking

Unsharp masking isolates high frequencies by subtracting the blurred image
from the original, then adds them back with $alpha = 1$
#footnote[https://en.wikipedia.org/wiki/Unsharp_masking]:

$
  I_"mask" (x, y) = I(x, y) - I_"blur" (x, y)
                  = I(x, y) - (I * H)(x, y)
$
$
  I_"sharp" (x, y) = I(x, y) + alpha dot I_"mask" (x, y)
                   = 2 I(x, y) - I_"blur" (x, y)
$

Pixel values are clipped to $[0, 255]$.

#figure(
  image("figs/2_peppers_sharpened.png"),
  caption: [Unsharp mask $I_"mask"$ (left)
  and sharpened image $I_"sharp"$ (right).]
)

- In flat regions, $I approx I_"blur"$, so the mask is near zero.
  Along edges, strong positive/negative excursions confirm high-frequency content.
- The sharpened image visibly enhances edge contrast along pepper boundaries
  and stems without introducing noise in flat areas.
