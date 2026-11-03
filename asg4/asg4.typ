#import "../template/pset.typ": pset

#show: pset.with(
  class: "E9 241: Digital Image Processing",
  title: "Assignment 4",
  student: "Adheesh Trivedi",
  date: datetime.today(),
  subproblems: "1. (a). (i)"
)

#set enum(numbering: "(a)")
#show enum.item: it => {
  block(it)
}

= KLT and Comparison with DFT and DCT

1. *Karhunen-Loève Transform (KLT)*:
  Design separable row and column transforms $T_r$ and $T_c$ on $8 times 8$ blocks of `goldhill.png` and verify perfect reconstruction.
2. *DFT and DCT Transforms*:
  Transform each $8 times 8$ block using 2D DFT and 2D DCT.
3. *Energy Compaction and Reconstruction*:
  Retain top $M in {8, 16, 32}$ coefficients per block, tabulate energy retention ratios, reconstruct images for $M = 8, 32$, and compare energy compaction.

== Karhunen-Loève Transform (KLT)

#grid(
  columns: (1.3fr, 1fr),
  align: horizon,
  gutter: 12pt,
  [
    For KLT, I split `goldhill.png` ($512 times 512$) into 4096 non-overlapping $8 times 8$ blocks.

    I treat rows and columns as separate collections of vectors. Each collection contains $32768$ vectors of length 8.

    For each collection, I compute the sample covariance matrix and order its eigenvectors by descending eigenvalue. I use the resulting orthonormal bases to define the row and column transforms. For each block, the forward and inverse transforms are:
    $
      Y = T_c X T_r, quad "with inverse" quad hat(X) = T_c^top Y T_r^top
    $
  ],
  figure(
    image("figs/1_original_image.png", width: 180pt),
    caption: [`goldhill.png` ($512 times 512$)]
  )
)

The transforms are orthonormal, so the inverse recovers the original blocks. I checked this with `np.allclose`; it returned `True`, with a maximum reconstruction error of about $3.41 times 10^(-13)$.

== Discrete Fourier and Cosine Transforms

For DFT and DCT, I transform each block with the corresponding 2D transform. I center the DFT spectrum with `np.fft.fftshift` and use orthonormal scaling for the DCT. The DFT is unnormalized, so I divide its coefficient energy by 64 when comparing it with spatial image energy.

== Energy Compaction and Image Reconstruction

For energy retention, I keep the $M$ coefficients with the largest magnitudes in each block and sum their squared magnitudes across all blocks. I divide by the total image energy, accounting for the unnormalized DFT by dividing its coefficient energy by 64. The table gives the resulting ratios for $M = 8, 16, 32$.

#align(center)[
#table(
  columns: (auto, auto, auto, auto),
  align: (center, center, center, center),
  [*Transform*], [*M = 8 (12.5%)*], [*M = 16 (25.0%)*], [*M = 32 (50.0%)*],
  [DFT], [0.995949 (99.59%)], [0.998122 (99.81%)], [0.999476 (99.95%)],
  [DCT], [0.997576 (99.76%)], [0.999021 (99.90%)], [0.999797 (99.98%)],
  [KLT], [0.997571 (99.76%)], [0.999022 (99.90%)], [0.999799 (99.98%)],
)
]

#pagebreak()

#figure(
  image("figs/1_top_m_reconstructions.png", width: 92%),
  caption: [Reconstructed images retaining $M=8$ (top row) and $M=32$ (bottom row) coefficients per block.]
)

*Reconstruction quality:* With $M = 8$, all three images preserve the main structure but lose fine detail. I can see more ringing and block-boundary artifacts in the DFT result, while the DCT and KLT results look similar. With $M = 32$, all three transforms retain over 99.9% of the energy, and the images look close to the original. The differences are subtle.

*Comparison and energy compaction:* In my results, KLT and DCT retain almost the same energy, while DFT retains slightly less. KLT derives its basis from the image, while DCT uses a fixed basis that is more practical for compression. DFT treats each block as periodic, so differences at opposite block boundaries can spread energy into higher frequencies.

= Edge Detection

1. *Canny Edge Detector Implementation*:
  Implement Gaussian smoothing ($5 times 5$, $sigma = 1.4$), Sobel gradients, gradient magnitude and direction, non-maximum suppression (NMS), and hysteresis thresholding ($T_"low" = 0.1 M_"max"$, $T_"high" = 0.2 M_"max"$).
2. *Robustness to Gaussian Noise*:
  Test detector performance on images corrupted with zero-mean Gaussian noise ($sigma_n = 20$).
3. *Comparison with OpenCV*:
  Compare the custom implementation against OpenCV's `cv.Canny`.

== Canny Edge Detector Implementation

For Canny, I smooth each image with a $5 times 5$ Gaussian kernel with $sigma = 1.4$, then compute Sobel gradients, magnitude, and direction. I apply non-maximum suppression to thin the edges, then use double-thresholding and 8-connected hysteresis to keep weak edges that connect to strong ones. My thresholds are 0.1 and 0.2 times the maximum suppressed magnitude.

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 6pt,
    image("figs/2_Checkerboard_canny.png", width: 100%),
    image("figs/2_Coins_canny.png", width: 100%),
    image("figs/2_MainBuilding_canny.png", width: 100%),
    image("figs/2_flowers_canny.png", width: 100%),
  ),
  caption: [Custom Canny edge detection pipeline: original image, gradient magnitude, non-maximum suppression, and hysteresis output.]
)

#pagebreak()

== Robustness to Gaussian Noise

For the noise test, I add zero-mean Gaussian noise with standard deviation 20 to each image and clip intensities to $[0, 255]$. I then run the same Canny steps and thresholds.

The smoothing and hysteresis remove most isolated responses in these noisy examples. The checkerboard edges stay clean and the sky in `MainBuilding` is mostly rejected, though I can still see fine responses in textured areas. Some thin or low-contrast details also look less continuous than in the clean-image results. A larger Gaussian kernel or adjusted thresholds could reduce more noise, but might also remove weak edges.

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 6pt,
    image("figs/2_Checkerboard_noisy_canny.png", width: 100%),
    image("figs/2_Coins_noisy_canny.png", width: 100%),
    image("figs/2_MainBuilding_noisy_canny.png", width: 100%),
    image("figs/2_flowers_noisy_canny.png", width: 100%),
  ),
  caption: [Canny edge detection under additive Gaussian noise ($sigma_n = 20$).]
)

#pagebreak()

== Comparison with OpenCV Canny

For comparison, I now blur the image with the same Gaussian kernel before calling OpenCV's `cv.Canny`. I convert the blurred image to 8-bit pixels for OpenCV. Both results therefore include Gaussian smoothing, though the OpenCV input is rounded to integer values.

The edges at the diagonals appears broken in my implementation because of less numbers of bins given to the gradient directions (look at the `coins` results).

However, OpenCV gives more continuous edges around the coins and building, and picks up more of the fine detail in the flowers. The two implementations still do not use identical edge decisions: my thresholds are based on the custom detector's maximum gradient magnitude, but my detector applies them after non-maximum suppression. These differences can change which weak edges survive, so the comparison shows how the implementations behave with these settings rather than that one result is universally better.


#figure(
  grid(
    columns: (1fr),
    gutter: 6pt,
    image("figs/2_Checkerboard_comparison.png", width: 80%),
    image("figs/2_Coins_comparison.png", width: 80%),
    image("figs/2_MainBuilding_comparison.png", width: 80%),
    image("figs/2_flowers_comparison.png", width: 80%),
  ),
  caption: [Comparison between custom implementation (left) and OpenCV `cv.Canny` (right).]
)
