#import "../template/pset.typ": pset

#show: pset.with(
	class: "EE9 241: Digital Image Processing",
	title: "Assignment 1",
	student: "Adheesh Trivedi",
	date: datetime.today(),
  subproblems: "1. (a). (i)"
)

#set enum(numbering: "(a)")
#show enum.item: it => {
  block(it)
}

= YCbCr Color Space

#show "ChanCb": [C#sub("b")]
#show "ChanCr": [C#sub("r")]
#show "YCbCr": [YC#sub("b")C#sub("r")]

#grid(
  columns: (1fr, auto),
  align: horizon,
  column-gutter: 5pt,
  [
    Consider the image `fabric.png`, which is in RGB format, quantized to 8 bits.
    1. Convert it to *YCbCr* format
    2. For *YCbCr* image, compute per channel variance. Note your observation/s.
    3. Do _Chroma Sub-sampling_ on *ChanCb* and *ChanCr* channels,
      replacing every $2 times 2$ block with its average.
    4. Infer and explain if any artifacts can be caused due to chroma sub-sampling.
  ],
  figure(
    image("images/fabric.png", width: 200pt),
    caption: [Original `fabric.png`],
  )
)

== Convert RGB to YCbCr

This is done using the `cv2.cvtColor` function from the OpenCV library.
The conversion formula is as follows
#footnote[https://en.wikipedia.org/wiki/YCbCr#JPEG_conversion]:

$
  mat(
    "Y"; C_b; C_r
  ) = mat(
    0.299, 0.587, 0.114;
    -0.169, -0.331, 0.5;
    0.5, -0.419, -0.081
  ) dot mat(
    "R"; "G"; "B"
  ) + mat(
    0; 128; 128
  )
$

Where R, G, B, Y, ChanCb and ChanCr all range from $0$ to $255$.
Since, the matrix is such that the range for ChanCb, and ChanCr is $[-128, 127]$,
we add 128 to shift the range to $[0, 255]$.

#figure(
  image("figs/p1_a_ycrcb_channels.png"),
  caption: [YCbCr channels of `fabric.png`]
)

== Per channel variance

The computed per channel variance for the Y, ChanCb and ChanCr channels are as follows:

- Variance of Y channel: 1658.15
- Variance of ChanCb channel: 236.15
- Variance of ChanCr channel: 542.22

ChanCb and ChanCr channels have significantly lower variance than
the Y channel for the given image. But this doesn't generalize to all images.

- High saturation in the image can lead to higher variance in ChanCb and ChanCr channels.
  However, in real world images, saturation is usually low,
  and hence the variance in ChanCb and ChanCr channels is usually lower than
  that of Y channel.
- High contrast in the colors can lead to higher variance in ChanCb and ChanCr channels.
  For example digital artwork and cartoon animations.

For this image, the chromatic channels have significantly lower variance than the luminance channel, indicating that chromatic information is spatially less variable than luminance information in this fabric pattern.
The channel ChanCb represents how much blue vs yellow is present at the pixel,
and the channel ChanCr represents how much red vs cyan is present at the pixel.

== Chroma Sub-sampling

#figure(
  grid(
    columns: (1fr, 1fr),
    image("figs/p1_c_chroma_subsampled.png"),
    image("figs/p1_fabric_original.png"),
  ),
  caption: [Chroma sub-sampled image vs original image]
)

The image obtained after replacing every $2 times 2$ block in the ChanCb and ChanCr channels by its block average (modeling 4:2:0 chroma sub-sampling#footnote[https://en.wikipedia.org/wiki/Chroma_subsampling#4:2:0] while preserving spatial dimensions) is shown above against the original image.

== Artifacts due to Chroma Sub-sampling

#grid(
  columns: (1.2fr, 1fr),
  align: (left, right+horizon),
  column-gutter: 5pt,
  [
    Chroma sub-sampling can lead to artifacts in the image,
    especially in areas with high color contrast. The colors may also bleed into each other,
    or outside the object's borders, which can be amplified in low resolution images.

    When a $2 times 2$ block straddles a sharp chromatic boundary, averaging blends distinct colors together into a single mean value. This causes high-frequency color detail loss and noticeable color bleeding along high-contrast object boundaries.

    The following plot shows the artifacts caused due to chroma sub-sampling in the image,
    plotted by taking the absolute difference of the original image and
    the chroma sub-sampled image (amplified by $5 times$).
  ],
  figure(
    image("figs/p1_d_artifacts_diff.png", width: 200pt),
    caption: [Artifacts caused due to chroma sub-sampling ($5 times$ difference)]
  )
)

= Image Histogram Computation

#grid(
  columns: (1fr, auto),
  column-gutter: 5pt,
  [
    Consider the image `coins.png`, which is a gray scale image quantized to 8 bits.
    1. Compute and plot the histogram of the image `coins.png`,
    2. Find the expectation and variance of the intensity using the histogram.
      Verify the result with the actual values.
    3. Compute and plot the histogram of the new image.
      Is it necessary to take the image, quantize the pixels to 6 bits and
      then compute the histogram?
  ],
  figure(
    image("figs/p2_coins_original.png", width: 200pt),
    caption: [Original `coins.png`],
  )
)

== Histogram Computation and Observations

The histogram of the grayscale image is computed by finding the frequency $h(k)$ of each discrete intensity level $k in {0, 1, dots, 255}$.

#figure(
  image("figs/p2_a_coins_histogram.png", width: 280pt),
  caption: [Histogram of `coins.png`]
)

*Observations:*
- The histogram shows two distinct intensity distributions (*bimodal*).
- The tall and sharp peak at low intensity values
  ($approx 50 - 80$) corresponds to the dark background pixels.
- The wider distribution spread across higher intensity values ($approx 150 - 220$)
  corresponds to the brighter coins.
- There is a deep valley between $80$ and $130$,
  which suggests that a global threshold in this range will easily separate
  the foreground coins from the background.

== Expectation and Variance using Histogram

Using the normalized histogram probabilities $p(k) = frac(h(k), N) = $
fraction of pixels with intensity $k$ in the image,
and $N = sum_(k=0)^(255) h(k)$ is the total number of pixels in the image.
The expectation (mean) of pixel intensity is:
$
  EE[r] = mu = sum_(k=0)^(255) k dot p(k) =
  (sum_(k=0)^(255) k dot h(k)) / (sum_(k=0)^(255) h(k))
$

The variance of pixel intensity is:
$
  "Var"(r) = sigma^2 = sum_(k=0)^(255) (k - mu)^2 dot p(k)
  = (sum_(k=0)^(255) (k - mu)^2 dot h(k)) / (sum_(k=0)^(255) h(k))
$

The computed values from the histogram and actual numpy values from the raw image are:

#align(center)[
#table(
  columns: (auto, auto, auto),
  align: (center, center, center),
  [*Metric*], [*From Histogram*], [*Actual (From image)*],
  [Mean ($mu$)], [103.31], [103.31],
  [Variance ($sigma^2$)], [3130.80], [3130.80],
)
]

== 6-bit Quantization and Histogram Computation

The 8-bit image has $256$ intensity levels $[0, 255]$.
To quantize it to 6 bits ($64$ levels $[0, 63]$),
each pixel value is divided by 4 using integer floor division:

$
  I_6(x, y) = floor(frac(I_8(x, y), 4))
$

#figure(
  grid(
    columns: (1.12fr, 1fr),
    align: center + horizon,
    image("figs/p2_c_quantized_histogram.png"),
    image("figs/p2_c_coins_quantized.png"),
  ),
  caption: [6-bit quantized image and its corresponding histogram]
)

*Is it necessary to quantize image pixels first to compute the 6-bit histogram?*

*No*, it is not necessary to modify or quantize the original image pixels first.
Since 6-bit quantization simply maps every 4 consecutive 8-bit intensity bins $[4k, 4k+3]$ into a single 6-bit bin $k$ ($k in {0, 1, dots, 63}$), one can also use histogram bin aggregation to compute the 6-bit histogram directly from the 8-bit histogram as follows:

$
  h_6(k) = sum_(j=0)^3 h_8(4k + j) = h_8(4k) + h_8(4k+1) + h_8(4k+2) + h_8(4k+3)
$

This direct histogram bin aggregation requires only $O(L)$ operations ($256$ additions), which is much faster than iterating over the entire $203 times 248$ image array ($O(M N)$ operations).

= Otsu's Binarization

Consider again the image `coins.png`:
1. Binarize the image `coins.png` by finding the optimal threshold
  $t^*$ by minimizing within class variance $sigma_"intra"^2(t)$.
2. Flip each pixel $p_i$ to $255 - p_i$ to obtain a new image.
  Predict and verify the new threshold.
3. Add a constant positive offset 20 to every pixel (clip to 255 above).
  Find the new threshold.
  Analyze the results and describe how the modification of the
  pixel value altered the threshold.

== Optimal Threshold via Within-Class Variance Minimization

Otsu's algorithm finds an optimal threshold $t^*$ that splits the image pixels
into two classes:
background $C_0 = {0, 1, dots, t}$ and foreground $C_1 = {t+1, dots, 255}$.

Let $p_k = frac(h(k), N)$ be the normalized histogram probabilities.
The class probabilities and means are:

$
  omega_0(t) = sum_(k=0)^t p_k, quad omega_1(t) =
  sum_(k=t+1)^(255) p_k = 1 - omega_0(t)
$
$
  mu_0(t) = sum_(k=0)^t k p_k / (omega_0(t)) = mu(t) / (omega_0(t)),
  quad mu_1(t) = sum_(k=t+1)^(255) k p_k / (omega_1(t)) =
  (mu_T - mu(t)) / (1 - omega_0(t))
$

where $mu(t) = sum_(k=0)^t k p_k$ is the cumulative mean and
$mu_T = sum_(k=0)^(255) k p_k$ is the global mean.

The within-class (intra-class) variance is:

$
  sigma_"intra"^2(t) = omega_0(t) sigma_0^2(t) + omega_1(t) sigma_1^2(t)
$

It can be shown that $sigma_T^2 = sigma_"intra"^2(t) + sigma_"inter"^2(t)$
for two class split.
Thus, the problem of minimizing within-class variance is equivalent to
maximizing between-class variance:

#grid(
  columns: (1fr, auto),
  column-gutter: 5pt,
  [
    #align(center, rect()[
      $
        "maximize" quad sigma_"inter"^2(t) =
        omega_0(t) omega_1(t) (mu_0(t) - mu_1(t))^2
      $
    ])
    Evaluating this for `coins.png`:
    - The optimal Otsu threshold obtained is *$t^* = 125$*.
    - Pixels with intensity $> 125$ are classified as foreground (coins),
      and pixels $<= 125$ are classified as background.
    - The binarized result cleanly separates the coins from the background.
      Except for one coin, which was poorly lit.
  ],
  figure(
    image("figs/p3_a_otsu_thresholded.png", width: 200pt),
    caption: [Binarized `coins.png`]
  )
)

== Inverted Image ($255 - p_i$)

When each pixel value $p_i$ is replaced by $p_i' = 255 - p_i$,
the histogram is reflected horizontally:

$
  p_"inv"(k) = p(255 - k)
$

In the original image, a pixel is in class $C_0$ if $p_i <= t$. In the inverted image, this becomes:

$
  255 - p_i' <= t arrow.r.double p_i' >= 255 - t
$

This means the original class $C_0$ becomes the upper class (foreground)
in the inverted image.
For standard $<=$ thresholding on discrete integer levels,
pixels with $p_i' <= 255 - t - 1$ form the new lower class $C_0'$.
Therefore, the new optimal threshold $t_"inv"^*$ from Otsu's method satisfies:

$
  t_"inv"^* = 255 - t^* - 1
$

*Verification:*

- Original threshold: $t^* = 125$.
- Predicted inverted threshold: $255 - 125 - 1 = 129$.
- Computed threshold from code on inverted image: *$t_"inv"^* = 129$*.

== Per pixel addition to image

=== Theoretical Shift (Without Clipping)

If no pixel values exceed 255 (i.e., no clipping needed),
adding a constant offset $c = 20$ simply translates the entire histogram
to the right by $20$ bins without changing its shape ($p'_(k + 20) = p_k$).
Henceforth, the threshold $t_"new"^*$ should also shift by $+20$ to
$t_"new"^* = t^* + 20$.

=== Clipping Effect Analysis

Values exceeding $255$ are clipped to $255$,
affecting pixels with original values $p_i > 235$.

In `coins.png`, only $439$ out of $50344$ pixels ($approx 0.87%$) exceed $235$.
Because of this slight clipping at the upper bound,
the maximum between-class variance drops slightly from
$2865.70$ (original) to $2852.96$ (offset image).
However, since less than $1%$ of the pixels are affected,
the variance curve is only slightly perturbed and its maximizing peak threshold remains shifted by $+20$.
In the code, evaluating Otsu's threshold on the clipped offset image gives
*$t_"add"^* = 145$*, which is exactly $t^* + 20$.

As shown below, when we plot the inter-class variance curve of
the offset image shifted back by $-20$ (`bins - 20`),
it overlaps almost perfectly with the original image's curve.
The binarized image obtained with $t=145$ also produces
identical segmentation to the original image.

#figure(
  grid(
    columns: (1.15fr, 1fr),
    align: center + horizon,
    image("figs/p3_a_otsu_inter_class_variance.png"),
    image("figs/p3_a_otsu_add_thresholded.png"),
  ),
  caption: [Inter-class variance comparison (shifted by $-20$) and
  binarized image at $t=145$]
)

= Binarization of Quote Image

The image `quote.png` contains dark text on a light paper background.
Using Otsu's binarization, the optimal threshold computed is *$t = 142$*.

Since the text characters are darker than the paper, the foreground binary mask is obtained by selecting pixels with intensity below the threshold:
$
  B(x, y) = cases(
    1 & "if" I(x, y) <= 142,
    0 & "otherwise"
  )
$

#figure(
  image("figs/p4_quote_binarized.png"),
  caption: [Original `quote.png` and its binarized version]
)

== Connected Component Analysis Algorithm

Connected Component Labeling (CCL) is implemented using the *Two-Pass Algorithm* with a *Disjoint-Set (Union-Find)* data structure#footnote[https://en.wikipedia.org/wiki/Connected-component_labeling#Two-pass]<3> for resolving label equivalences.

For 8-connectedness, each foreground pixel $(i, j)$ examines its four causal (previously visited) neighbors in raster scan order:
- Top-Left: $(i-1, j-1)$
- Top: $(i-1, j)$
- Top-Right: $(i-1, j+1)$
- Left: $(i, j-1)$

#align(center)[
#table(
  columns: (auto, auto, auto),
  align: (center, center, center),
  [$(i-1, j-1)$], [$(i-1, j)$], [$(i-1, j+1)$],
  [$(i, j-1)$], [*$(i, j)$*], [$-$],
  [$-$], [$-$], [$-$],
)
]

*Algorithm Steps:*
1. *First Pass (Labeling & Equivalence Recording):*
  - Iterate through all pixels $(i, j)$ in raster scan order.
  - If $B(i, j) == 1$:
    - Collect non-zero labels among the visited 8-neighbors (top-left, top, top-right, left).
    - If no neighbors have a label: assign a new unique label using `make_label()`.
    - If one or more neighbors have labels:
      assign the minimum label among them to $(i, j)$
      (`labels[i, j] = min(nbrs)`),
      and union all neighbor labels into the same disjoint set
      (calling `union(min_label, n)` for each $n in "nbrs"$).

2. *Second Pass (Label Resolution):*
  - Iterate through the labeled array again.
  - For each labeled pixel,
    replace its label with the representative root of
    its set using `find(labels[i, j])`.

```py
def connected_components(binary_image: np.ndarray) -> np.ndarray:
  """
  Returns a labeled image where each 8-connected component
  is assigned a unique positive integer label.
  """
  # first pass
  for i in range(h):
    for j in range(w):
      if binary_image[i, j] == 0:
        continue
      nbrs = []
      if i > 0:
        if j > 0 and labels[i - 1, j - 1] > 0:
          nbrs.append(labels[i - 1, j - 1])
        if labels[i - 1, j] > 0:
          nbrs.append(labels[i - 1, j])
        if j + 1 < w and labels[i - 1, j + 1] > 0:
          nbrs.append(labels[i - 1, j + 1])
      if j > 0 and labels[i, j - 1] > 0:
        nbrs.append(labels[i, j - 1])
      if not nbrs:
        labels[i, j] = make_label()
        continue
      min_label = min(nbrs)
      labels[i, j] = min_label
      for n in nbrs:
        union(min_label, n)

  # second pass
  for i in range(h):    for j in range(w):
      if labels[i, j] != 0:
        labels[i, j] = find(labels[i, j])

  return labels
```

A total of $67$ individual character components (excluding the background)
were segmented in the quote image.

#figure(
  image("figs/p4_connected_components.png", width: 230pt),
  caption: [Segmented 8-connected components with random color assignments]
)

== Largest Character Component Identification

The letter "N" in CULTIVATION was identified as
the largest character component in the image (with $545$ pixels).
It is highlighted in pure red over the original quote image.

#figure(
  image("figs/p4_largest_component_highlighted.png", width: 230pt),
  caption: [Largest character component]
)