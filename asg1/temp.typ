#import "../template/pset.typ": pset

#show: pset.with(
	class: "EE9 241: Digital Image Processing",
	title: "Lab Assignment #1",
	student: "Adheesh Trivedi",
	date: datetime(year: 2026, month: 8, day: 24),
	collaborators: (),
)

#set enum(numbering: "(a)")
#set figure(supplement: [Figure])
#set table(stroke: 0.5pt + luma(180), inset: (x: 8pt, y: 6pt))

= YCbCr Color Space

Consider the 8-bit RGB image `fabric.png` of spatial dimensions $480 times 640 times 3$. In this problem, we analyze the representation of color images in the $Y C_b C_r$ color space, examine per-channel statistics, perform chroma sub-sampling, and study the resulting perceptual and numerical artifacts.

+ *Color Space Conversion ($"RGB" arrow.r Y C_b C_r$)*

  The $Y C_b C_r$ color space separates image information into an achromatic luminance component ($Y$) and two color-difference chrominance components ($C_b$ for blue-difference and $C_r$ for red-difference). The conversion from 8-bit standard RGB follows the ITU-R BT.601 standard:
  $
    Y   &= 0.299 thin R + 0.587 thin G + 0.114 thin B \
    C_r &= (R - Y) times 0.713 + 128 = 0.500 thin R - 0.419 thin G - 0.081 thin B + 128 \
    C_b &= (B - Y) times 0.564 + 128 = -0.169 thin R - 0.331 thin G + 0.500 thin B + 128
  $
  where the luminance weights ($0.299, 0.587, 0.114$) reflect the spectral luminous efficiency of the Human Visual System (HVS), which is most sensitive to green, followed by red and blue. The offset $+128$ centers the chrominance values around the midpoint of the 8-bit unsigned range $[0, 255]$.

  #figure(
    grid(
      columns: (1fr, 1fr, 1fr, 1fr),
      gutter: 6pt,
      image("res/p1_rgb.png", width: 100%),
      image("res/p1_y.png", width: 100%),
      image("res/p1_cb.png", width: 100%),
      image("res/p1_cr.png", width: 100%),
    ),
    caption: [Decomposition of `fabric.png`: (left to right) Original RGB, Luminance ($Y$), Chroma-Blue ($C_b$), and Chroma-Red ($C_r$).],
  ) <fig:p1_channels>

+ *Per-Channel Variance Analysis and Observations*

  For each channel $X in {Y, C_b, C_r}$, the sample variance across all $N = 480 times 640 = 307,200$ pixels is computed as:
  $
    sigma_X^2 = frac(1, N) sum_(i=1)^N (X_i - mu_X)^2, quad "where" quad mu_X = frac(1, N) sum_(i=1)^N X_i
  $

  #align(center)[
    #table(
      columns: (2.5fr, 2fr, 2fr),
      align: (center, center, center),
      table.header([*Channel*], [*Mean ($mu$)*], [*Variance ($sigma^2$)*]),
      [Luminance ($Y$)], [98.54], [*1658.15*],
      [Chroma Blue ($C_b$)], [125.72], [*236.15*],
      [Chroma Red ($C_r$)], [148.96], [*542.22*],
    )
  ]

  *Observations & Inferences:*
  - The luminance channel $Y$ possesses significantly higher variance ($sigma_Y^2 = 1658.15$) compared to the chrominance channels ($sigma_(C_r)^2 = 542.22$ and $sigma_(C_b)^2 = 236.15$). Specifically, $sigma_Y^2$ is roughly $7 times$ larger than $sigma_(C_b)^2$ and $3 times$ larger than $sigma_(C_r)^2$.
  - This large variance disparity indicates that the primary energy, contrast, edge information, and fine structural patterns of the textured fabric reside in the luminance component.
  - The chrominance channels capture relatively smooth spatial variations with low dynamic variance.
  - This property provides the fundamental justification for *chroma sub-sampling*: because the human eye is far more sensitive to spatial variations in luminance than in chrominance, we can compress or sub-sample the chroma channels with negligible perceptual quality degradation.

+ *Chroma Sub-Sampling Implementation*

  Chroma sub-sampling ($4:2:0$ scheme) was implemented by partitioning each of the $C_b$ and $C_r$ channels into non-overlapping $2 times 2$ spatial blocks. For each block $B_(m,n) = { (2m+u, 2n+v) : u, v in {0, 1} }$, the 4 pixel values are replaced with their arithmetic mean:
  $
    overline(C)_(m,n) = frac(1, 4) sum_(u=0)^1 sum_(v=0)^1 C(2m+u, 2n+v)
  $
  The subsampled chrominance channels $tilde(C)_b$ and $tilde(C)_r$ are then merged with the untouched original luminance channel $Y$, and the resulting image is converted back to RGB color space.

  ```python
  def sub_sample_channel(channel: np.ndarray, size: int = 2) -> np.ndarray:
      h, w = channel.shape
      h_size = (h // size) * size
      w_size = (w // size) * size
      out = channel.copy()
      blocks = out[:h_size, :w_size].reshape(
          h_size // size, size, w_size // size, size
      )
      means = blocks.mean(axis=(1, 3), keepdims=True).astype(channel.dtype)
      blocks[:, :, :, :] = means
      return out
  ```

  #figure(
    grid(
      columns: (1fr, 1fr, 1fr),
      gutter: 8pt,
      image("res/p1_rgb.png", width: 100%),
      image("res/p1_subsampled.png", width: 100%),
      image("res/p1_diff_amp.png", width: 100%),
    ),
    caption: [Visual comparison: (left) Original RGB, (middle) Chroma sub-sampled RGB ($4:2:0$), and (right) Amplified difference image ($5 times |I_"orig" - I_"sub"|$).],
  ) <fig:p1_subsampled>

+ *Artifact Analysis and Intuition*

  *Where artifacts occur:*
  - Artifacts are concentrated along *sharp chromatic boundaries*—specifically at the high-contrast edges between saturated floral petals (magenta, red, purple) and the dark/green foliage where color changes abruptly across adjacent pixels.
  - Fine color textures, thin colored lines, and sharp colored edges exhibit subtle color bleeding and staircasing/pixelation.

  *Intuition and Cause:*
  - Block averaging functions as a 2D box low-pass filter (spatial decimation) on the color channels. At sharp color transitions, averaging over a $2 times 2$ window mixes distinct color values, producing intermediate unnatural hues (color bleeding/fringing) and 2-pixel block boundaries.
  - In contrast, in regions where color changes smoothly or where edges are defined purely by luminance ($Y$), no visible artifacts occur because $Y$ is preserved at full resolution.
  - The amplified difference image $5 times |I_"orig" - I_"sub"|$ (@fig:p1_subsampled, right) explicitly confirms that numerical errors are strictly localized along fine floral contours and high-frequency chromatic edges.

= Image Histogram Computation

Consider the grayscale image `coins.png` ($203 times 248$ pixels, total $N = 50,344$ pixels), quantized to 8 bits ($L = 256$ intensity levels in $[0, 255]$).

+ *8-Bit Histogram Computation and Observations*

  The unnormalized image histogram $h(k)$ records the absolute frequency of occurrence for each intensity level $k in [0, 255]$:
  $
    h(k) = sum_(x=0)^(H-1) sum_(y=0)^(W-1) delta(I(x, y) - k), quad k in {0, 1, dots, 255}
  $

  #figure(
    grid(
      columns: (1fr, 1.2fr),
      gutter: 10pt,
      image("res/p2_coins_original.png", width: 100%),
      image("res/p2_hist_8bit.png", width: 100%),
    ),
    caption: [(left) Original `coins.png` grayscale image, and (right) Computed 8-bit intensity histogram.],
  ) <fig:p2_hist8>

  *Observations:*
  - The histogram shows a pronounced *bimodal distribution*, reflecting two distinct spatial regions in the scene:
    1. A sharp, dominant lower peak spanning intensities $[50, 75]$ corresponding to the uniform dark gray background surface.
    2. A broader, multi-modal upper distribution spanning $[150, 210]$ corresponding to the metallic, specularly reflective surfaces and embossed textures of the coins.
  - A deep valley exists in the intensity interval $[90, 120]$, making this image well-suited for global thresholding and segmentation.

+ *Expectation and Variance from Histogram vs. Actual Spatial Statistics*

  Let $p(k) = frac(h(k), N)$ denote the empirical Probability Mass Function (PMF). The mean $mu_"hist"$ and variance $sigma_"hist"^2$ derived from the histogram are:
  $
    mu_"hist" = sum_(k=0)^(255) k thin p(k) = frac(sum_(k=0)^(255) k thin h(k), sum_(k=0)^(255) h(k)), quad
    sigma_"hist"^2 = sum_(k=0)^(255) (k - mu_"hist")^2 thin p(k) = frac(sum_(k=0)^(255) (k - mu_"hist")^2 thin h(k), sum_(k=0)^(255) h(k))
  $
  The direct spatial statistics across all image pixels $I(x, y)$ are:
  $
    mu_"actual" = frac(1, N) sum_(x, y) I(x, y), quad sigma_"actual"^2 = frac(1, N) sum_(x, y) (I(x, y) - mu_"actual")^2
  $

  #align(center)[
    #table(
      columns: (2.5fr, 2fr, 2fr, 2fr),
      align: (center, center, center, center),
      table.header([*Metric*], [*From Histogram*], [*Direct Spatial*], [*Absolute Error*]),
      [Expectation ($mu$)], [103.3050], [103.3050], [*0.0000*],
      [Variance ($sigma^2$)], [3130.8042], [3130.8042], [*0.0000*],
      [Standard Deviation ($sigma$)], [55.9536], [55.9536], [*0.0000*],
    )
  ]

  *Verification:* The histogram-derived expectation and variance match the direct spatial computations exactly (error $= 0$). This occurs because the histogram is an exact, lossless count of discrete intensity values; grouping by intensity is purely a change in the order of summation:
  $
    sum_(x, y) f(I(x, y)) = sum_(k=0)^(255) f(k) sum_(x, y) delta(I(x, y) - k) = sum_(k=0)^(255) f(k) thin h(k)
  $

+ *6-Bit Quantization and Histogram Aggregation Analysis*

  When reducing the intensity resolution from 8 bits ($256$ levels) to 6 bits ($64$ levels), each pixel's intensity is divided by $4 = 2^(8-6)$:
  $
    I_6(x, y) = floor(frac(I_8(x, y), 4)) = I_8(x, y) "shr" 2, quad I_6(x, y) in {0, 1, dots, 63}
  $

  #figure(
    grid(
      columns: (1fr, 1.2fr),
      gutter: 10pt,
      image("res/p2_coins_quantized.png", width: 100%),
      image("res/p2_hist_6bit.png", width: 100%),
    ),
    caption: [(left) 6-bit quantized image, and (right) Resulting 64-bin histogram.],
  ) <fig:p2_hist6>

  *Is it necessary to re-quantize the entire image to compute the 6-bit histogram?*
  - *No, it is not necessary.*
  - *Mathematical Proof:* Uniform 6-bit quantization partitions the 256 original intensity levels into 64 contiguous, disjoint bins of width 4:
    $
      "Bin" j = { 4j, 4j+1, 4j+2, 4j+3 } quad "for" quad j in {0, 1, dots, 63}
    $
    Therefore, the 6-bit histogram $h_6(j)$ can be obtained directly by summing adjacent sets of 4 bins from the precomputed 8-bit histogram $h_8$:
    $
      h_6(j) = sum_(k=4j)^(4j+3) h_8(k) = h_8(4j) + h_8(4j+1) + h_8(4j+2) + h_8(4j+3)
    $
  - *Computational Efficiency:*
    - Re-quantizing and scanning the image requires $O(H times W) = 50,344$ operations.
    - Summing the 8-bit histogram bins takes only $O(L) = 256$ additions—a *speedup of over $196 times$*.
  - *Verification:* `freq_8.reshape(64, 4).sum(axis=1)` produces an array identically equal to `np.histogram(coins // 4, bins=64)[0]`.

= Otsu's Binarization

Otsu's method is a non-parametric, unsupervised global thresholding technique that determines the optimal binarization threshold $t h^*$ by maximizing the between-class variance (or equivalently, minimizing the within-class variance) of the two pixel classes.

+ *Optimal Thresholding via Variance Criterion*

  Let the pixels be divided into two classes by a threshold $t in [0, 255]$:
  - Class $C_0$ (Background): Pixels with intensities in $[0, t]$.
  - Class $C_1$ (Foreground): Pixels with intensities in $[t+1, 255]$.

  Let $p(k) = frac(h(k), N)$ be the normalized histogram. The cumulative class probabilities and means are:
  $
    omega_0(t) = sum_(k=0)^t p(k), quad & omega_1(t) = sum_(k=t+1)^(255) p(k) = 1 - omega_0(t) \
    mu_0(t) = frac(1, omega_0(t)) sum_(k=0)^t k thin p(k) = frac(mu(t), omega_0(t)), quad & mu_1(t) = frac(1, omega_1(t)) sum_(k=t+1)^(255) k thin p(k) = frac(mu_T - mu(t), 1 - omega_0(t))
  $
  where $mu_T = sum_(k=0)^(255) k thin p(k)$ is the total mean intensity.

  The total variance $sigma_T^2$ decomposes into within-class variance $sigma_"intra"^2(t)$ and between-class variance $sigma_"inter"^2(t)$:
  $
    sigma_T^2 = sigma_"intra"^2(t) + sigma_"inter"^2(t) = "constant"
  $
  where $sigma_"intra"^2(t) = omega_0(t) sigma_0^2(t) + omega_1(t) sigma_1^2(t)$ and $sigma_"inter"^2(t) = omega_0(t) omega_1(t) (mu_0(t) - mu_1(t))^2$.

  Because $sigma_T^2$ is independent of $t$, minimizing within-class variance is mathematically equivalent to maximizing between-class variance:
  $
    t h^* = "argmin"_t sigma_"intra"^2(t) = "argmax"_t sigma_"inter"^2(t) = "argmax"_t frac((mu_T omega_0(t) - mu(t))^2, omega_0(t)(1 - omega_0(t)))
  $

  #figure(
    grid(
      columns: (1.2fr, 1fr),
      gutter: 10pt,
      image("res/p3_sigma_curve.png", width: 100%),
      image("res/p3_coins_bin.png", width: 100%),
    ),
    caption: [(left) Otsu between-class variance curve $sigma_B^2(t)$ peaking at optimal $t h^* = 125$, and (right) Resulting binarized `coins.png` image ($I > 125$).],
  ) <fig:p3_otsu>

  *Result:* The optimal threshold obtained for `coins.png` is *$t h^* = 125$*. As seen in @fig:p3_otsu, this threshold cleanly segments the foreground coins from the background surface.

+ *Pixel Inversion ($p_i arrow.r 255 - p_i$)*

  *Theoretical Derivation:*
  Let $I'(x, y) = 255 - I(x, y)$ be the inverted image. The new histogram satisfies $p'(k) = p(255 - k)$.
  In the original image, a threshold $t$ partitions pixels into:
  - Class $C_0$: $I(x, y) <= t$
  - Class $C_1$: $I(x, y) > t$

  Applying the inversion transformation:
  $
    I(x, y) <= t quad &arrow.r.double quad 255 - I'(x, y) <= t quad &arrow.r.double quad I'(x, y) >= 255 - t \
    I(x, y) > t quad &arrow.r.double quad 255 - I'(x, y) > t quad &arrow.r.double quad I'(x, y) <= 255 - t - 1
  $
  Under the standard convention that the lower class in the inverted image contains pixels with $I' <= t'$, the partition boundary directly maps to:
  $
    t h_"inv"^* = 255 - t h^* - 1
  $
  For the original threshold $t h^* = 125$:
  $
    t h_"inv"^* = 255 - 125 - 1 = *129*
  $

  *Verification:* Executing Otsu's method on $255 - I$ yields $t h_"inv" = 129$, verifying the theoretical identity $129 == 255 - 125 - 1$.

+ *Constant Positive Offset $+20$ (with Saturation Clipping at 255)*

  Consider shifting all pixel values by $+20$ with clipping at the maximum 8-bit value:
  $
    I_"offset"(x, y) = min(I(x, y) + 20, 255)
  $

  #figure(
    grid(
      columns: (1fr, 1fr, 1fr),
      gutter: 8pt,
      image("res/p3_coins_bin.png", width: 100%),
      image("res/p3_coins_inv_bin.png", width: 100%),
      image("res/p3_coins_offset_bin.png", width: 100%),
    ),
    caption: [Binarization results under transformations: (left) Original ($t h^* = 125$), (middle) Inverted ($t h^* = 129$), and (right) Offset $+20$ ($t h^* = 145$).],
  ) <fig:p3_transforms>

  *Analytical Investigation:*
  1. *Shift Invariance without Clipping:*
     If no clipping occurred, the transformation $I' = I + c$ with $c = 20$ represents a rigid translation of the histogram along the intensity axis: $p'(k) = p(k - c)$.
     The class weights remain identical: $omega_0'(t+c) = omega_0(t)$, $omega_1'(t+c) = omega_1(t)$.
     The class means translate by $+c$: $mu_0'(t+c) = mu_0(t) + c$, $mu_1'(t+c) = mu_1(t) + c$.
     The mean difference is invariant: $(mu_1'(t+c) - mu_0'(t+c)) = (mu_1(t) - mu_0(t))$.
     Therefore, the between-class variance satisfies $sigma_B'^2(t+c) = sigma_B^2(t)$, causing an exact shift:
     $
       t h_"offset"^* = t h^* + 20 = 125 + 20 = 145
     $

  2. *Effect of Saturation Clipping at 255:*
     In `coins.png`, exactly *439 pixels* ($0.87\%$ of the image) have initial intensities $> 235$ (i.e. $I + 20 > 255$). These pixels are clamped to 255 rather than spreading across $[236, 275]$.
     Because these pixels all belong to the upper foreground class ($t h^* approx 125 thin "«" thin 235$), clipping slightly compresses the upper class mean $mu_1(t)$ toward 255.
     Evaluating the exact between-class variance values near the peak:
     $
       sigma_B^2(144) = 2852.8611, quad sigma_B^2(145) = 2852.9563
     $
     Because the clipped fraction is small ($0.87\%$), the global maximum remains robustly at *$t h^* = 145$*.

  3. *Implementation Caution (Unsigned Integer Overflow):*
     If $+20$ is performed directly on 8-bit unsigned integers (`uint8`) without prior casting to `int32`, values exceeding 255 wrap around modulo 256 (e.g., $240 + 20 = 260 equiv 4$). These wrapped pixels corrupt the background class $[0, 19]$, causing the numerical threshold to shift to $144$. Casting to signed integer before clipping prevents overflow and yields the true optimal threshold of $145$.

= Connected Components Labeling

In this problem, we segment the document image `quote.png` ($610 times 674$ pixels), perform connected component analysis using 8-connectivity, identify the largest character component, and highlight it in red.

+ *Document Binarization*

  The quote image contains dark text on a light gray, textured background. Computing Otsu's threshold on the grayscale image yields $t h^* = 142$. Because character strokes have lower intensity than the paper background, the binary foreground is defined as:
  $
    I_"binary"(x, y) = cases(1 quad &"if" thin I(x, y) < 142 quad &"(Character stroke)", 0 quad &"if" thin I(x, y) >= 142 quad &"(Background)")
  $

  #figure(
    grid(
      columns: (1fr, 1fr),
      gutter: 10pt,
      image("res/p4_quote_orig.png", width: 100%),
      image("res/p4_quote_bin.png", width: 100%),
    ),
    caption: [(left) Original document image `quote.png`, and (right) Otsu-binarized foreground text mask ($t h^* = 142$).],
  ) <fig:p4_binarized>

+ *Two-Pass Connected Component Algorithm with 8-Connectivity*

  Connected component labeling was implemented using the classical two-pass raster scan algorithm equipped with a Disjoint Set Union (Union-Find with path compression) data structure for equivalence resolution:

  #figure(
    ```python
    def connected_components_8(binary_image: np.ndarray) -> np.ndarray:
        h, w = binary_image.shape
        labels = np.zeros((h, w), dtype=np.int32)
        parent = [0]

        def make_label() -> int:
            lbl = len(parent)
            parent.append(lbl)
            return lbl

        def find(x: int) -> int:
            while parent[x] != x:
                parent[x] = parent[parent[x]]  # Path compression
                x = parent[x]
            return x

        def union(a: int, b: int) -> None:
            root_a, root_b = find(a), find(b)
            if root_a != root_b:
                parent[max(root_a, root_b)] = min(root_a, root_b)

        # Pass 1: Assign provisional labels and record neighbor equivalences
        for i in range(h):
            for j in range(w):
                if binary_image[i, j] == 0:
                    continue
                nbrs = []
                # Check already-visited 8-neighbors: (top-left, top, top-right, left)
                if i > 0 and j > 0 and labels[i - 1, j - 1] > 0:
                    nbrs.append(labels[i - 1, j - 1])
                if i > 0 and labels[i - 1, j] > 0:
                    nbrs.append(labels[i - 1, j])
                if i > 0 and j < w - 1 and labels[i - 1, j + 1] > 0:
                    nbrs.append(labels[i - 1, j + 1])
                if j > 0 and labels[i, j - 1] > 0:
                    nbrs.append(labels[i, j - 1])

                if not nbrs:
                    labels[i, j] = make_label()
                else:
                    min_lbl = min(nbrs)
                    labels[i, j] = min_lbl
                    for n_lbl in nbrs:
                        union(min_lbl, n_lbl)

        # Pass 2: Canonical label resolution
        for i in range(h):
            for j in range(w):
                if labels[i, j] != 0:
                    labels[i, j] = find(labels[i, j])
        return labels
    ```,
    caption: [Two-pass 8-connected component labeling implementation with Union-Find equivalence resolution.],
  ) <code:p4_ccl>

  *Algorithm Execution Details:*
  - *Pass 1 (Raster Scan):* For each foreground pixel $(i, j)$, examine the 4 previously scanned neighbors in its 8-neighborhood: top-left $(i-1, j-1)$, top $(i-1, j)$, top-right $(i-1, j+1)$, and left $(i, j-1)$. If none are labeled, create a new label. Otherwise, assign the minimum neighbor label and merge all neighbor labels into the same equivalence class using `union()`.
  - *Pass 2 (Label Resolution):* Re-scan the image and replace each label with its canonical root label via `find()`.
  - *Result:* Exactly *67 connected components* (corresponding to 65 individual alphabetic characters and 2 punctuation marks: a comma and a period) were segmented.

+ *Identification and Highlighting of the Largest Character Component*

  The areas (pixel counts) of all 67 segmented components were computed and ranked:

  #align(center)[
    #table(
      columns: (1fr, 2fr, 2.5fr, 1.8fr, 2.2fr),
      align: (center, center, center, center, center),
      table.header([*Rank*], [*Character*], [*Word / Line*], [*Area (pixels)*], [*Bounding Box ($x, y, w, h$)*]),
      [1], [*'N'*], [*CULTIVATION* (Line 3)], [*545*], [$(592, 338, 32, 37)$],
      [2], ['A'], [AND (Line 3)], [539], [$(112, 338, 31, 37)$],
      [3], ['N'], [AND (Line 3)], [497], [$(151, 338, 31, 37)$],
      [4], ['O'], [CULTIVATION (Line 3)], [497], [$(549, 337, 38, 38)$],
      [5], ['B'], [BEAUTIFUL (Line 4)], [497], [$(116, 477, 37, 38)$],
    )
  ]

  #figure(
    grid(
      columns: (1fr, 1fr),
      gutter: 10pt,
      image("res/p4_cc_segmented.png", width: 100%),
      image("res/p4_largest_overlay.png", width: 100%),
    ),
    caption: [(left) Color-coded 8-connected components segmentation (67 components), and (right) Modified image with the largest connected component (letter 'N' in "CULTIVATION", 545 pixels) highlighted in bright red (`RGB: (255, 0, 0)`) over the original document.],
  ) <fig:p4_results>

  #figure(
    grid(
      columns: (1.5fr, 1fr),
      gutter: 10pt,
      image("res/p4_largest_bin_overlay.png", width: 100%),
      image("res/p4_crop_char_highlighted.png", width: 55%),
    ),
    caption: [(left) Largest component highlighted in red on the binary text image, and (right) Pixel-level zoom on the highlighted letter 'N' ($32 times 37$ pixels).],
  ) <fig:p4_zoom>

  *Key Findings & Spatial Insights:*
  - The single largest connected component is the capital letter *'N'* at the end of the word *"CULTIVATION"* located on the third line, with an area of *545 pixels* and bounding box $(x=592, y=338, "width"=32, "height"=37)$.
  - The second largest component is the letter *'A'* in *"AND"* (539 pixels), followed by *'N'* in *"AND"* (497 pixels).
  - *Why do identical font characters vary in area?* The original scanned document exhibits subtle spatial illumination gradients (vignetting/fading towards the right edge) and anti-aliasing along stroke contours. During global thresholding at $t h^* = 142$, characters in slightly darker background regions retain thicker binarized stroke contours, causing slight area variations among identical glyphs.
  - The highlighted output image has the largest component rendered in vibrant red (`RGB: (255, 0, 0)`) overlaid directly on the original document image (@fig:p4_results, right), fulfilling all assignment specifications.
