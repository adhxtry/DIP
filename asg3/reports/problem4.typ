= Image Reconstruction

== Progressive Reconstruction

The real 2D inverse Fourier transform can be written as a sum of 2D cosine basis functions:

$
  f[m, n] = 1 / (M N) sum_(u=0)^(M-1) sum_(v=0)^(N-1) |F[u, v]|
            cos(2 pi ( (u m) / M + (v n) / N ) + phi[u, v])
$

where each basis function is:
$
  b_(u, v)[m, n] = cos(2 pi ( (u m) / M + (v n) / N ) + phi[u, v])
$
weighted by $|F[u, v]| / (M N)$ and phase-shifted by $phi[u, v] = angle F[u, v]$.

For `goldhill.png` ($512 times 512$, $262144$ coefficients):
1. The 2D Fourier transform was computed, and coefficients were sorted by magnitude in descending order. The DC coefficient at $(0, 0)$ is largest ($2.94 times 10^7$).
2. Function `generate_basis(u, v, phase)` generates the real part of the 2D sinusoid with the phase adjustment $+phi$.
3. Each basis function was multiplied by $|F(u, v)| / (M N)$ and accumulated.

#figure(
  image("../figs/4_goldhill_spectrum.png", width: 70%),
  caption: [`goldhill.png` and its centered Fourier magnitude spectrum.]
)

#figure(
  image("../figs/4_basis_examples.png", width: 70%),
  caption: [Sample 2D basis functions.]
)

== Checkpoints and Video

The image was reconstructed by adding basis functions from highest to lowest energy:

- $n = 1$: DC component gives a flat image with uniform intensity equal to the mean ($112.2$).
- $n = 10$: First few sinusoids form a vertical gradient (brighter sky, darker ground).
- $n = 100$: General shapes of the hillside and cottages appear ($>95%$ total energy).
- $n = 1000$: Buildings, roofs, and road become clear.
- $n = 10000$: Window frames, roof tiles, and wall textures become sharp.
- $n = 100000$: Fully detailed, matching the original image.

A video demo was created at 10 fps (`figs/4_goldhill_video.mp4`) showing the progressive reconstruction on the left and the current basis on the right. For the first 100 basis functions, every frame is plotted. After 100, update steps increase logarithmically ($10, 100, 1000$) to keep the video concise as lower-energy coefficients add diminishing visual change.

#figure(
  image("../figs/4_goldhill_checkpoints.png", width: 90%),
  caption: [Reconstruction checkpoints at $n in {1, 10, 100, 1000, 10000, 100000}$ basis functions.]
)