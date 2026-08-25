#import "../template/pset.typ": pset

#show: pset.with(
	class: "EE9 241: Digital Image Processing",
	title: "Assignment 1",
	student: "Adheesh Trivedi",
	date: datetime.today(),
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
  column-gutter: 5pt,
  [
    Consider the image `fabric.png`, which is in RGB format, quantized to 8 bits.
    1. Convert it to *YCbCr* format
    2. For *YCbCr* image, compute per channel variance. Note your observation/s.
    3. Do _Chroma Sub-sampling_ on *ChanCb* and *ChanCr* channels using *4:2:0 scheme*,
      i.e., downsample by factor of 2 in both horizontal and vertical directions.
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
#footnote[https://en.wikipedia.org/wiki/YCbCr#JPEG_conversion]<1>:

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

Where R, G, B, Y, ChanCb and ChanCr all range from 0 to 255.
Since, the matrix is such that the range for ChanCb, and ChanCr is [-128, 127],
we add 128 to shift the range to [0, 255].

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

Thus, the real world images usually have lower variance in ChanCb and ChanCr channels
than the Y channel.
The channel ChanCb represents how much blue vs yellow is present at the pixel,
and the channel ChanCr represents how much red vs cyan is present at the pixel.

== Chroma Sub-sampling

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 5pt,
    image("figs/p1_c_chroma_subsampled.png"),
    image("figs/p1_fabric_original.png"),
  ),
  caption: [Chroma sub-sampled image vs original image]
)

The image obtained after chroma sub-sampling is shown above against the original image.

== Artifacts due to Chroma Sub-sampling

Chroma sub-sampling can lead to artifacts in the image,
especially in areas with high color contrast. The colors may also bleed into each other,
or outside the object's borders, which can be amplified in low resolution images.

Blow image shows the artifacts caused due to chroma sub-sampling in the image.
This is plotted by taking the difference of the original image and
the chroma sub-sampled image.
Notice that the image highlights the boundaries of the objects in the image,
especially where colors are changing.

#figure(
  image("figs/p1_d_artifacts_diff.png", width: 220pt),
  caption: [Artifacts caused due to chroma sub-sampling]
)

= Image Histogram Computation

// Write content here, part-wise

= Otsu's Binarization

// Write content here, part-wise

= Connected Components Labeling

// Write content here, part-wise