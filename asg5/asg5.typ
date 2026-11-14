#import "../template/pset.typ": pset

#show: pset.with(
  class: "E9 241: Digital Image Processing",
  title: "Assignment 5",
  student: "Adheesh Trivedi",
  date: datetime.today(),
  subproblems: "1. (a). (i)"
)

#set enum(numbering: "(a)")
#show enum.item: it => {
  block(it)
}

= Multilayer Perceptron vs. Convolutional Neural Network

1. *Models*: Train an MLP (two hidden layers, 128 and 64 neurons) and a CNN (two conv layers,
  16 and 32 filters, each with ReLU and $2 times 2$ max pooling, followed by a 64-neuron
  hidden layer) from scratch on the provided training set.
2. *Comparison*: Plot training and validation loss curves, and compare test accuracy and
  parameter count.

I use the provided `setup.py` (seeding, data loading, and evaluation utilities) for both
models, and train each with the Adam optimizer, a learning rate of $10^(-3)$, batch size 64,
and 8 epochs, as specified in the setup script.

== Training and Validation Loss Curves

#figure(
  image("figs/1_loss_curves.png", width: 100%),
  caption: [Training and validation cross-entropy loss per epoch for the MLP (left) and CNN (right).]
)

Both models' training and validation losses decrease steadily over the 8 epochs with no
sign of divergence, though the MLP's validation loss flattens out earlier (around epoch 5)
while the CNN's continues to drop, suggesting the CNN generalizes slightly better on this
dataset.

== Test Accuracy and Parameter Count

#align(center)[
#table(
  columns: (auto, auto, auto, auto),
  align: (left, center, center, center),
  [*Model*], [*Test Accuracy*], [*Test Macro F1*], [*Parameters*],
  [MLP], [83.8%], [0.836], [109,386],
  [CNN], [84.3%], [0.845], [105,866],
)
]

*Comparison:* The CNN achieves a slightly higher test accuracy and macro F1 than the MLP,
while using about 3,500 *fewer* parameters. The CNN's convolutional filters share weights
across spatial locations and exploit the 2D structure of the images (local patterns like
edges and textures), so it needs fewer parameters than an MLP to represent useful features
from a $28 times 28$ image, where every pixel is an independent input. This parameter
efficiency, combined with the slower rise in validation loss observed above, suggests the
CNN is both more accurate and less prone to overfitting than the MLP on this task.

= Learning from Class-Imbalanced Data

1. *Imbalanced Training Set*: Using the provided imbalance configuration, retain 40 training
  samples each from classes 0 (T-shirt/top) and 6 (Shirt), keeping all 400 samples from the
  remaining classes.
2. *Three Training Regimes*: Train the CNN from Question 1 independently with (i) a baseline
  using standard cross-entropy, (ii) weighted cross-entropy with class weights inversely
  proportional to training class frequencies, and (iii) inverse-frequency oversampling with
  standard cross-entropy.
3. *Evaluation*: Compare overall and per-class accuracy for all three cases on the unchanged
  test set.

I build the imbalanced training set with `FashionSubset`, restricting it to the file list in
`imbalance_config.json` (3,280 images total: 40 each for classes 0 and 6, 400 each for the
remaining 8 classes). For the weighted-loss model, I set class weight
$w_c = N \/ (K dot.c n_c)$, where $N$ is the total number of training samples, $K = 10$ is
the number of classes, and $n_c$ is the number of training samples in class $c$ -- this
gives the two minority classes about 10x the weight of the majority classes. For
oversampling, I use a `WeightedRandomSampler` with per-sample weight $1 \/ n_c$ (sampling
with replacement), so that, in expectation, each class is drawn about equally often per
epoch, while the loss itself stays unweighted cross-entropy. All three models use the same
architecture, seed, optimizer, batch size, and number of epochs as Question 1, and are
evaluated on the unmodified validation/test sets.

== Overall and Per-Class Accuracy

#align(center)[
#table(
  columns: (auto, auto, auto),
  align: (left, center, center),
  [*Method*], [*Test Accuracy*], [*Test Macro F1*],
  [Baseline], [78.7%], [0.755],
  [Weighted Loss], [81.0%], [0.798],
  [Oversampling], [81.0%], [0.811],
)
]

#figure(
  image("figs/2_per_class_accuracy.png", width: 100%),
  caption: [Per-class test accuracy (recall) for each imbalance-handling method. The shaded columns mark the two minority classes (T-shirt/top and Shirt).]
)

#align(center)[
#table(
  columns: (auto, auto, auto, auto),
  align: (left, center, center, center),
  [*Class*], [*Baseline*], [*Weighted Loss*], [*Oversampling*],
  [T-shirt/top #sym.ast], [67%], [78%], [53%],
  [Trouser], [98%], [98%], [97%],
  [Pullover], [93%], [78%], [68%],
  [Dress], [85%], [83%], [82%],
  [Coat], [75%], [78%], [83%],
  [Sandal], [92%], [91%], [91%],
  [Shirt #sym.ast], [0%], [24%], [56%],
  [Sneaker], [92%], [88%], [88%],
  [Bag], [97%], [96%], [96%],
  [Ankle boot], [88%], [96%], [96%],
)
#sym.ast #text(size: 0.9em)[Minority classes (40 training samples).]
]

*Observations:* The baseline model, trained with plain cross-entropy on the imbalanced set,
almost completely ignores class 6 (Shirt): it gets 0% recall on it, predicting other visually
similar classes (such as Pullover and Coat) instead, since with only 40 examples the gradient
contribution from Shirt is negligible next to the 400-example majority classes. It also does
noticeably worse on T-shirt/top (67%) than the majority classes typically achieve.

Both weighted loss and oversampling substantially recover minority-class accuracy -- Shirt
rises to 24% and 56% recall respectively, and both raise overall test accuracy and macro F1
above the baseline, confirming that correcting for frequency imbalance (whether in the loss
or the sampling) helps the model attend to the minority classes. However, this comes at some
cost to the majority classes that are visually closest to the minority ones: Pullover
accuracy drops from 93% (baseline) to 78% (weighted) and 68% (oversampling), since the model
now more readily predicts Shirt/T-shirt-top for ambiguous upper-body garments. Oversampling
recovers Shirt accuracy more aggressively than weighted loss, at a slightly larger cost to
Pullover and T-shirt/top accuracy -- likely because the model now literally trains on far more
repeated views of the same 40 minority images per epoch, which also increases its risk of
overfitting to those few examples. Overall, both strategies give a better accuracy/macro-F1
trade-off than the baseline, but neither fully closes the gap to the majority classes, since
40 examples are inherently less diverse than 400 and no amount of reweighting or resampling
can add new information to the minority classes.
