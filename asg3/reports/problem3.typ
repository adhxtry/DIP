= DFT Magnitude vs. Phase

== Magnitude and Phase Decomposition

Two images of the same size ($512 times 512$) were used: $I_1$ (Will Smith) and $I_2$ (Chris Rock).
The 2D DFT is decomposed into magnitude $M[u, v]$ and phase $P[u, v]$:

$
  F[u, v] = M[u, v] e^(j P[u, v])
$

The magnitude spectra show energy concentrated at low frequencies. The phase spectra appear random.

#figure(
  image("../figs/3_images_mag_phase_original.png", width: 90%),
  caption: [Original images ($I_1, I_2$), log-magnitude spectra, and phase spectra.]
)

== Retaining Phase with Constant Magnitude

Setting the magnitude to the average value ($M_(1, text("avg")) = 5518.01$, $M_(2, text("avg")) = 14058.37$) while keeping the phase gives:

$
  F_(i, text("phase-only"))[u, v] = M_(i, text("avg")) e^(j P_i[u, v]), quad
  i_(i, text("phase-only")) = "Re" { "IDFT" { F_(i, text("phase-only")) } }
$

#figure(
  image("../figs/3_images_avg_mag.png"),
  caption: [Reconstruction using original phase and constant average magnitude.]
)

*Observation:*
Both people are clearly recognizable, with sharp edges and facial features. Phase preserves the points where sinusoids align constructively (phase congruency). Replacing the decaying magnitude with a constant acts like a high-pass filter, emphasizing edges.

#pagebreak()
== Retaining Magnitude with Zero Phase

Keeping the original magnitude while setting phase to zero gives:

$
  F_(i, text("mag-only"))[u, v] = M_i[u, v], quad
  i_(i, text("mag-only")) = "Re" { "IDFT" { M_i } }
$

#figure(
  image("../figs/3_images_zero_phase.png"),
  caption: [Reconstruction using original magnitude and zero phase.]
)

*Observation:*
The images are unrecognizable, appearing as a bright spot at the origin with faint rings. Without phase, all frequencies peak at $(0, 0)$, yielding the spatial autocorrelation of the image rather than its spatial structure.

#pagebreak()
== Swapping Magnitude and Phase

Taking the cross combinations:
- $(M_1, P_2)$ (Magnitude of Will Smith, Phase of Chris Rock)
- $(M_2, P_1)$ (Magnitude of Chris Rock, Phase of Will Smith)

#figure(
  image("../figs/3_images_magnitude_phase_swap.png"),
  caption: [Cross-reconstructions: $(M_1, P_2)$ on the left, $(M_2, P_1)$ on the right.]
)

*Observation:*
$(M_1, P_2)$ shows Chris Rock, and $(M_2, P_1)$ shows Will Smith.
The perceived image follows the phase. Phase determines edges and shapes, while magnitude determines contrast and energy distribution across frequencies.
