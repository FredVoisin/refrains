# refrains

**Tools for the description and morphological study of musical transcriptions.**
Common Lisp version.

Frédéric Voisin, 2026.

> The reference version of this documentation is the French one,
> [refrains.fr.md](refrains.fr.md), adapted to Common Lisp; this
> English version is translated from it. All examples have been run with SBCL.
> Points still to be updated are listed at the end, in
> [Notes for the update](#notes-for-the-update).
> refrains continues [fv-morphologie](https://github.com/FredVoisin/fv-morphologie).
> The functions, with their arguments and docstrings, are listed in
> [refrains-functions.md](refrains-functions.md); examples of use are
> gathered in [examples.md](examples.md).

## Contents

- [Presentation](#presentation)
  - [History: contrastive analysis and Morphologie](#history-contrastive-analysis-and-morphologie)
  - [Theoretical framework](#theoretical-framework)
  - [Acknowledgements](#acknowledgements)
- [Installation and loading](#installation-and-loading)
- [Menu](#menu)
- [1. Transcription](#1-transcription)
  - [1.1 Transcode](#11-transcode)
  - [1.2 Filter](#12-filter)
  - [1.3 Delineate: graphs](#13-delineate-graphs)
  - [1.4 Interpolate](#14-interpolate)
- [2. Classification](#2-classification)
  - [2.1 Segment](#21-segment)
  - [2.2 Concatenate](#22-concatenate)
  - [2.3 Differentiate](#23-differentiate)
- [3. Evaluation](#3-evaluation)
  - [3.1 Enumerate](#31-enumerate)
  - [3.2 Compare: distances and dissimilarities](#32-compare-distances-and-dissimilarities)
  - [3.3 Quantify: information, diversity](#33-quantify-information-diversity)
- [4. Reading and writing files](#4-reading-and-writing-files)
- [5. Examples](#5-examples)
- [References](#references)
- [List of functions](#list-of-functions)
- [Notes for the update](#notes-for-the-update)

## Presentation

refrains is a collection of tools for analysing musical utterances
represented by sequences of symbols (notations, transcriptions, symbolic or
numerical representations, etc.): segmentation, search for motifs and salient
features, recognition of musical "forms", comparison of structures, automatic
classification…

As in Lisp, an object or a musical sequence is represented or described here
by **lists**, structured or not, in a way made explicit by their context. By
convention, a musical sequence or a sequence of symbols is an ordered list
that begins, on the left, with the oldest item. For example, the list
`(60 65 70 72)` can represent, depending on the analysis, the notes C F B♭ C
(MIDI standard), a four-note chord (arbitrarily from low to high), a
variation of intensity, etc.

This version, started in 2007 for teaching computer music (Conservatoire de
Montbéliard, 2007–2012), is a rewrite of *Morphologie* for OpenMusic (Ircam) with
a port to PWGL (Mikael Laurson, Sibelius Academy). It takes up the code devoted to 
the analysis and classification of data (cf.  Baboni-Schilingi & Voisin, 
*Librairie Morphologie pour OpenMusic*, Ircam Forum, 1997), within a theoretical 
framework that we tried to make explicit, pragmatically.

The analysis operations are grouped in three families, which make up the
structure of the menu: **transcription**, **classification**, **evaluation**.
This grouping itself results from an analysis, with refrains, of the
semantic field covered by these operations (cf. the delineations kept in
[fv-morphologie](https://github.com/FredVoisin/fv-morphologie)):

![Minimum spanning tree of the verbs naming the analysis operations](pictures/morpho-processes.png)

*The operations of refrains: minimum spanning tree of the (French)
verbs naming them, drawn with `graph-span` and `graph>dot` (cf. Voisin, « De la
brousse dans les synthés », in P. Criton & J.-M. Chouvel (eds.), *Gilles
Deleuze : la pensée-musique*, CDMC, 2015).*

### History: contrastive analysis and Morphologie

The analytical part of refrains rests on **contrastive analysis**, a
method of musical analysis designed and tested from about 1992 to 1997 in the
ethnomusicology department of the LACITO-CNRS, directed by Simha Arom. It was
developed on songs of three communities: the Wayana (with Hervé Rivière), the
Ju|'hoansi Bushmen of Namibia (with Emmanuelle Olivier) and the Inuit of
Ammassalik, Greenland, the latter from recordings made in 1935 by Paul-Émile
Victor and Robert Gessain (analysis: Frédéric Voisin).

Contrastive analysis is a systematization and generalization of the
*paradigmatic analysis* of Nicolas Ruwet (Ruwet 1972), in the line of the
musical semiology of Jean-Jacques Nattiez and Jean Molino (Nattiez 1987;
Molino 2009). Relying only on the "neutral level", it aims to be agnostic.
It extracts and describes the structures of sequences of arbitrary symbols (at first, melodies) according to a single criterion: the
repetition of a contrast, or *mark*. Each symbol of a sequence starts segments,
and the repetitions of these segments give a structure (see
[`mark-structure`](#mark-structure-seq-out-key-diss-rem-loc-dup-test)).
Segments that are not strictly identical can be compared with the edit
distance.

Its computer formalization was first done by hand, then about 1994 in the
computer-aided composition environment Patchwork (Mikael Laurson, Ircam), then
in Lisp. In 1997, at Ircam, it became the analytical part of *Morphologie*, a
library for OpenMusic written with Jacopo Baboni-Schilingi, where it was
combined with his generative processes (Baboni-Schilingi & Voisin 1997, 1999;
Voisin 1997). Morphologie was then ported to PWGL (Sibelius Academy), and its
original code is still maintained for OpenMusic 6 and 7
(<https://github.com/openmusic-project/Morphologie>).

The principle of contrast was extended into those of *novelty*
(*New/Old-Analysis*) and *energy* (*Energy-profile*), an energy which results
from the progressive accumulation of contrasts (Paolo Aralla, from the analysis
of scores by Bach, Beethoven and Webern with Morphologie; Aralla 2002). This
development is taken up here in the function
[`inner-dynamic`](#inner-dynamic-seq-optional-test).

See also, on fredvoisin.com:
[« Présentation de l'analyse "contrastive" »](https://fredvoisin.com/articles/50-presentation-de-l-analyse-contrastive.html),
[« Présentation de Morphologie »](https://fredvoisin.com/articles/28-presentation-de-morphologie.html),
[« Autour d'une analyse de chants inuit »](https://fredvoisin.com/articles/20-autour-d-une-analyse-de-chants-inuit.html),
[« Analyse contrastive en Scheme »](https://fredvoisin.com/articles/47-analyse-contrastive-en-scheme.html),
[« cntrst-strct »](https://fredvoisin.com/articles/122-cntrst-strct.html),
[« Analysi morfologica, de Paolo Aralla »](https://fredvoisin.com/articles/264-analysi-morfologica-de-paolo-aralla.html).

### Theoretical framework

The term *morphology* was first inspired by René Thom's idea of morphogenesis
(Thom 1977). Musical morphology is understood here as *the study of the forms
of transcribed musical expressions* — writings or transcriptions of sound
phenomena, but also musical or choreographic gestures (cf.
[LabanOnLisp](https://github.com/FredVoisin/LabanOnLisp)) — and as an
extension of paradigmatic analysis (Ruwet 1972; Nattiez 1987; Molino 2009),
whose main object is to make explicit the criteria
of segmentation and resemblance of musical motifs. The tools apply to
expressions as they are transcribed: the choice of the semiological level and
the relevance of the transcription, i.e. the **encoding**, are left to the
musicologist or the composer, although the tools allow it to be tested.

Other concepts come from André Leroi-Gourhan (the *chaîne opératoire* of
tool-making; Leroi-Gourhan 1964–1965) and from Gilles Deleuze (repetition,
differentiation, machine, rhizome, signature; Deleuze 1968; Deleuze & Guattari
1980). Other principles are borrowed from mathematical morphology, computer
science, information theory and graph theory, and adapted to musical
analysis. The terminology avoids strongly connoted musical terms and was
chosen to be equivalent in French and in English.

See [« Considération terminologiques »](https://fredvoisin.com/articles/188-consideration-terminologiques.html),
[« Schizo-analyse et musicologie »](https://fredvoisin.com/articles/125-schizo-analyse-et-musicologie.html) and
[« Deux machines à musiquer »](https://fredvoisin.com/articles/178-deux-machines-a-musiquer.html) (colloquium *Deleuze et la musique*,
Saint-Étienne, 2011).

About:

- Former fv-morphologie doc page: [« fv-morphologie: documentation »](https://fredvoisin.com/articles/114-fv-morphologie-documentation.html)
- *Dissemblance et espaces compositionnels* (Frédéric Voisin, JIM 2011):
  [« Dissemblance et espaces compositionnels »](https://fredvoisin.com/articles/185-dissemblance-et-espaces-compositionnels.html)
- *Arbres de recouvrement minimal de chants d'oiseaux* (minimum spanning trees of bird songs, Frédéric Voisin, 30 May 2011):
  [« Arbres de recouvrement minimal de chants d'oiseaux »](https://fredvoisin.com/articles/186-arbres-de-recouvrement-minimal-de-chants-d-oiseaux.html)
  (on one page, the trees of the songs of twelve birds: barn owl, house
  martin and barn swallow, tits, robin…; see also the example of the
  [black redstart](examples/black-redstart.md))
- Original code (~1995): <https://github.com/openmusic-project/Morphologie>

### Acknowledgements

I would like to thank [Hervé Rivière](https://lacito.cnrs.fr) and
[Emmanuelle Olivier](http://centregeorgsimmel.ehess.fr/en/membres/membres-statutaires/emmanuelle-olivier/)
(LACITO-CNRS), with whom contrastive analysis was designed, as well as
[Jacopo Baboni-Schilingi](https://ressources.ircam.fr/en/composer/jacopo-baboni-schilingi),
[Giacomo Platini](https://www.villacomposers.org/composers/platini-giacomo-1967-gattinara.php),
[Paolo Aralla](https://www.milanomusica.org/archivio/artisti/paolo-aralla-1960/),
[Carlo Ciceri](https://ensemblevortex.com/members/composer/carlo-ciceri),
[Kilian Sprotte](http://kiliansprotte.de/lisp/),
[Julien Vincenot](https://brahms.ircam.fr/en/julien-vincenot),
[Mikael Laurson](http://www2.siba.fi/PWGL/) ("Mika"),
[Gérard Assayag](https://www.ircam.fr/person/gerard-assayag) and
[Carlos Agon](http://recherche.ircam.fr/equipes/repmus/Rapports/CarlosAgon98/index.html)
for their contributions and our exchanges.

## Installation and loading

The library is an ASDF system with no dependency outside ASDF/UIOP. Clone
or symlink the project directory into `~/quicklisp/local-projects/` (or
`~/common-lisp/` for plain ASDF), then:

```lisp
(ql:quickload :refrains)      ; or (asdf:load-system :refrains)
(in-package :refrains)
```

All the examples below are evaluated in the `:refrains` package.

The symbolic link must have an absolute path
(`ln -s /path/to/refrains ~/quicklisp/local-projects/refrains`): a relative
target such as `ln -s refrains` makes a link that points to itself. If
loading reports `System "refrains" not found`, check the link
(`ls -l ~/quicklisp/local-projects/refrains`), then evaluate
`(ql:register-local-projects)` before `(ql:quickload :refrains)`; in
Emacs/SLIME, a Lisp already running may keep the previous search: evaluate
these forms in it, or restart it (`M-x slime-restart-inferior-lisp`). See
also the [README](../README.md#if-the-system-refrains-is-not-found).

- `graph>dot` needs [Graphviz](https://graphviz.org/) (`neato`) to produce
  images.
- The tests use [FiveAM](https://github.com/lispci/fiveam), only for testing
  the code: `(ql:quickload :refrains/tests)` then
  `(asdf:test-system :refrains)`.

## Menu

```
;;; 1. TRANSCRIPTION
;;  1.1 TRANSCODE : convert, encode, trace
       transcode, num>base, num>alpha, alpha>num, list>sym, str>sym
;;  1.2 FILTER
       filt-median, filt-extrema, filt-mean, filt-lowpass, filt-repeat, filt-noise,
       filt-function, filt-quantize
;;  1.3 DELINEATE : trace graphs
       graph-span, graph-dendrogram, graph>matrix
;;  1.4 INTERPOLATE
       morph-seq
;;; 2. CLASSIFICATION
;;  2.1 SEGMENT : cut, split
       exsample, separate
;;  2.2 CONCATENATE : group, assemble
       motif-group, list>sym
;;  2.3 DIFFERENTIATE : classify, identify
       mark-structure, motif-structure, class-num, class-sym, graph-part
;;; 3. EVALUATION
;;  3.1 ENUMERATE : sample, find, count
       mark-position, mark-list, motif-position, motif-list, graph-nodes, graph-leaves,
       graph-degree, graph-path
;;  3.2 COMPARE : distances and dissimilarities
       dist-euclidean, dist-cityblock, dist-hamming, dist-edit,
       dist-multi-edit, dist-structure, dist-graph, dist-set,
       dist-jaccard-bin
;;  3.3 QUANTIFY : self information, diversity
       histogram, entropy, self-info, inner-dynamic, information-dynamics,
       graph-length
;;; 4. READ/WRITE files
       read-text, write-list, display-list, seq>plot, seq>abc, seq>ly, graph>dot,
       dendrogram>dot
```

In the REPL, `(doc)` lists the documented functions and `(doc 'dist-edit)`
prints the documentation of one of them (from any package: `'dist-edit`,
`:dist-edit` or `"dist-edit"`). `(help 'graph)` looks for a word in the names
and documentations of the functions: it prints the documentation of the
functions found, the most similar first, and returns their names; a second
argument sets the similarity threshold (0.75 by default, from 0 to 1).

The docstrings of the functions, printed by `doc` and `help`, are in English.

## 1. Transcription

### 1.1 Transcode

Different sorts of transcoding: from symbols to numbers and back, between
number bases, from lists to symbols.

#### `transcode (seq table &optional test)`

Replaces each element of `seq` found in `table`, a list of `(old new)` pairs.
Elements not in the table are kept. The default test is `#'eq`.

```lisp
(transcode '(a b c a) '((a x) (c z)))                  ;=> (X B Z X)
(transcode '(c d e) *very-minimalist-midi-notes* #'string-equal)
;=> (72 62 64)
```

#### `num>base (num base)`

Converts a number, or a list of numbers, into base `base` (0 if the base is
lower than 2). If `base` is `nil`, the numbers are written out in English.
If `base` is a list, gives one result per base.

```lisp
(num>base 10 2)          ;=> 1010
(num>base 255 16)        ;=> FF
(num>base 5 '(2 3))      ;=> (101 12)
(num>base 10 nil)        ;=> TEN
```

#### `num>alpha (num)`

Converts non-negative integers to letters: 0 → A, 1 → B, …, 25 → Z, 26 → AA.

```lisp
(num>alpha '(0 1 27))    ;=> (A B AB)
```

#### `alpha>num (char &optional mode)`

Converts symbols or strings to character codes (ASCII). With mode `:midi`,
converts a note name (A to G) to a MIDI pitch.

```lisp
(alpha>num 'abc)         ;=> (65 66 67)
(alpha>num "abc")        ;=> (97 98 99)
(alpha>num "C" :midi)    ;=> 72
```

#### `list>sym (list)`

Concatenates a flat list into one symbol, number or string, depending on the
type of its elements.

```lisp
(list>sym '(a b c))      ;=> ABC
(list>sym '(1 2 3))      ;=> 123
```

#### `str>sym (strings)`

Reads a string (or a list of strings) as a list (or lists) of symbols.

```lisp
(str>sym "a b c")          ;=> (A B C)
(str>sym '("a b" "c"))     ;=> ((A B) (C))
```

### 1.2 Filter

**The windows.** All the functions that work on windows (`filt-median`,
`filt-extrema`, `filt-mean`, `filt-function`, `filt-quantize`, and `entropy`
in 3.3) describe them in the same way:

- `window`: an integer, a number of positions; or a ratio or a float between
  0 (excluded) and 1, a part of the length of the sequence (`1/4`: a quarter;
  at least one position);
- `step`, the step between two windows: an integer, a number of positions;
  or a ratio or a float between 0 (excluded) and 1, a part of the window
  (`1/2`: windows overlapping by half; `1.0`: windows end to end).

Any other value is an error: `3.0` is neither an integer nor a part of the
length. The filters give one value for each element of the sequence, the
window being centred on each element or on each block of `step` elements;
`filt-quantize` and `entropy` give one result for each window, the last
window ending at the last position.

#### `filt-median (seq window)`

Sliding median over `window` values centred on each value: removes the
peaks narrower than half the window, and keeps steps and ramps in place.
The window is odd, so that the median is always the one middle value and
the result is made of values of `seq` only: an even `window` is enlarged to
the next odd size (4 gives 5). At the edges, the first and last values are
repeated (so a peak on the very first or last value is kept). The result has
the same length as `seq`. `window` is a number of positions or a part of the
length (see the windows, above).

```lisp
(filt-median '(1 9 1 1 1 9 1) 3)          ;=> (1 1 1 1 1 1 1)
(filt-median '(1 9 1 1 1 9 1) 3/7)        ;=> (1 1 1 1 1 1 1)   ; 3/7 of 7: 3
(filt-median '(0 0 9 9 0 0 0) 3)          ;=> (0 0 9 9 0 0 0)
(filt-median '(0 0 0 9 9 0 0 0 0) 5)      ;=> (0 0 0 0 0 0 0 0 0)
(filt-median '(9 0 0 0) 3)                ;=> (9 0 0 0)
```

#### `filt-extrema (seq window &optional mode)`

The contrary of the median filter: the maximum (`mode` `:max`, by default)
or the minimum (`:min`) over `window` values centred on each value. The
maximum widens the peaks and narrows the hollows, the minimum does the
opposite: they are the *dilation* and the *erosion* of mathematical
morphology. Their compositions remove the details narrower than the window
while keeping the rest of the profile in place:

- `:open` (opening: minimum then maximum) removes the narrow peaks;
- `:close` (closing: maximum then minimum) fills the narrow hollows.

As with `filt-median`, `window` is a number of positions or a part of the
length, an even window is enlarged to the next odd size, the first and last
values are repeated at the edges, and the result has the same length as
`seq`.

```lisp
(filt-extrema '(1 5 2 8 3 3 9 1 0 4) 3)        ;=> (5 5 8 8 8 9 9 9 4 4)
(filt-extrema '(1 5 2 8 3 3 9 1 0 4) 3 :min)   ;=> (1 1 2 2 3 3 1 0 0 0)
(filt-extrema '(0 0 9 0 0 5 5 5 0 0) 3 :open)  ;=> (0 0 0 0 0 5 5 5 0 0)
(filt-extrema '(5 5 0 5 5 1 1 1 5 5) 3 :close) ;=> (5 5 5 5 5 1 1 1 5 5)
```

#### `filt-mean (seq window &optional step)`

Sliding mean over `window` values: a number of positions or a part of the
length of `seq` (see the windows, at the beginning of the section).

- With `step` 1 (default), the window is centred on each value: an even
  `window` is enlarged to the next odd size, and at the edges the window
  shrinks symmetrically, so the first and last values are kept and ramps are
  left unchanged.
- With a larger `step`, the mean of a window of `window` values centred on
  each block of `step` values is repeated for the whole block; with
  `step` = `window` (or `1.0`), each block is replaced by its mean. A
  fractional `step` is a part of `window`.

The result has the same length as `seq`.

```lisp
(filt-mean '(0 0 0 9 0 0 0) 3)           ;=> (0.0 0.0 3.0 3.0 3.0 0.0 0.0)
(filt-mean '(1 2 3 4 5 6) 3)             ;=> (1.0 2.0 3.0 4.0 5.0 6.0)
(filt-mean '(1 2 3 4 5 6 7 8 9) 3 3)     ;=> (2.0 2.0 2.0 5.0 5.0 5.0 8.0 8.0 8.0)
```

#### `filt-lowpass (seq alpha &optional gamma)`

Exponential smoothing: each value moves by
the fraction `alpha` (between 0 and 1) towards the input:
s(t) = s(t−1) + α (x(t) − s(t−1)), from s(0) = x(0).

With `gamma` (between 0 and 1), double exponential smoothing (Holt), which
also follows the trend b of the sequence:
s(t) = α x(t) + (1 − α) (s(t−1) + b(t−1)) and
b(t) = γ (s(t) − s(t−1)) + (1 − γ) b(t−1), from s(0) = x(0) and
b(0) = x(1) − x(0). A constant or linear sequence is then left unchanged.

The result has the same length as `seq`.

```lisp
(filt-lowpass '(0 10 0 10 0) 0.5)        ;=> (0 5.0 2.5 6.25 3.125)
(filt-lowpass '(0 10 0 10 0) 0.5 0.5)    ;=> (0 10.0 10.0 12.5 8.125)
(filt-lowpass '(0 1 2 3 4 5) 0.5 0.5)    ;=> (0 1.0 2.0 3.0 4.0 5.0)
```

#### `filt-repeat (seq &optional mode test)`

Removes consecutive identical elements (default behaviour, or mode
`:delete`).

With numerical sequences, mode `:linear` (or `:interp`) keeps
the length of the sequence: each run of identical values is replaced by a
ramp from its value to the next different value; the last run is kept as
is. With non-numerical sequences, `:linear` removes the repetitions as
`:delete` does. `seq` itself is never modified; another mode is an error.

`test` defines the identity of elements (`#'equalp` by default), for example
to treat close values as identical.

```lisp
(filt-repeat '(a a b b b c a b b a a))      ;=> (A B C A B A)
(filt-repeat '(0 0 1 2 2 2 3 3 0 0))        ;=> (0 1 2 3 0)
(filt-repeat '(0 0 1 2 2 2 3 3 0 0) :linear)
;=> (0.0 0.5 1 2.0 2.3333333 2.6666667 3.0 1.5 0 0)
```

#### `filt-noise (seq &optional mode val)`

Jitters a sequence or adds noise to it, according to
`mode`, with the amount `val` (0.1 by default) relative to the range
(max − min) of `seq`:

- `:nozero` (default): replaces each zero with a random value in
  ]0, `val` × range[ (]0, `val`[ if all the values are equal); the other
  values are kept;
- `:swap`: swaps `val` × length pairs of elements (an integer `val` is the
  number of swaps);
- `:relative`: adds to each value a random amount in
  [−`val` × range, `val` × range].

`mode` may also be a function of two arguments `(x l)` (`#'name` or a
`lambda`, not a quoted symbol): each element `x` of `seq` is replaced by its
result, `l` being the whole `seq` (a copy of it, shared by all the calls:
the function should not modify it), and `val` is ignored. This
applies any kind of noise, numerical or not, element by element; declare
`(declare (ignore x))` or `(declare (ignore l))` for an argument you do not
use.

A sequence which is not numerical is swapped (`:swap`). Another mode is an
error; `seq` itself is not modified.

```lisp
(filt-noise '(0 5 0 10))                  ;=> (0.10159576 5 0.14144969 10)
(filt-noise '(100 200 0 50) :relative 0.1) ;=> (81.438194 194.18185 -5.740862 65.08263)
(filt-noise '(60 62 64) (lambda (x l) (declare (ignore l)) (+ x (random 2))))
;=> (61 62 65)
;; each element replaced by a random element of the list
(filt-noise '(a b c d) (lambda (x l) (declare (ignore x)) (nth (random (length l)) l)))
;=> (C A C D)
```

#### `filt-function (seq func window &optional step)`

Applies the function `func` to a sliding window of `window` values, by steps of
`step` (1 by default). `window` is a number of positions or a part of the
length of `seq`, `step` a number of positions or a part of `window` (see the
windows, at the beginning of the section). The windows are placed as for
`filt-mean`:

- with `step` 1, the window is centred on each value (an even `window` is
  enlarged to the next odd size) and shrinks symmetrically at the edges;
- with a larger `step`, the window is centred on each block of `step` values.

What `func` returns gives the values of the position or block:

- a value (`nil` included) is repeated for the block;
- a list replaces the block when the window is the block (`step` = `window`),
  whatever its length: `func` may then reorder, add or remove values;
- otherwise, a list must be as long as the window, and its values at the
  positions of the block are kept.

The result has the same length as `seq`, except when lists of another length
replace whole blocks.

```lisp
(filt-function '(0 0 0 9 0 0 0 0) (lambda (w) (apply #'max w)) 3)
;=> (0 0 9 9 9 0 0 0)
(filt-function '(1 2 3 4 5 6 7 8) #'reverse 3 3)
;=> (3 2 1 6 5 4 8 7)
```

#### `filt-quantize (seq levels &key mode thres window step segments out)`

Quantizes a sequence of numbers: each value is replaced by the centre of its
class. The levels are not fixed in advance: they are the centres of
attraction of the sequence, found by `class-num` (see
[2.3](#23-differentiate)). On the whole sequence, `filt-quantize` amounts to
`class-num` (with `:sort t`), each value being replaced by its centre; it
adds windows, segments, and a quantization by the salient points. A `nil` is
a missing value: it stays `nil`.

- `levels`: the number of levels, or the list of their initial centres (see
  `class-num`).
- `:mode`: what counts in the quantization:
  - `:1d-centroids` (by default) or `:centroids`: the dynamic clouds of
    `class-num` on all the values. Each value counts, so the time spent: the
    levels go where the sequence lingers, and a brief passage, such as a
    peak, is absorbed by the next level;
  - a method of `exsample` (`:minmax`, `:minflexmax`, `:major-extrema`,
    `:landmarks`, `:angles`), with its threshold `:thres` (0 by default):
    `class-num` classifies only the salient points given by this method,
    then each value is brought to the nearest centre, the centres staying
    fixed. With `:minmax`, each turn of the sequence (a minimum or a maximum)
    counts once, whatever its duration: a brief peak has its level.
- `:window`: `nil` (by default), the whole sequence; an integer, a sliding
  window of this number of positions; a float or a ratio, a part of the
  length (`1/4`: a quarter). `:step`: an integer, a number of positions; a
  float or a ratio, a part of the window (`1/2` by default); as for
  `filt-function`. The last window ends at the last position. When the
  windows overlap, each value is quantized in the window whose centre is the
  nearest. The levels thus follow the register of the moment.
- `:segments`: `t`, each run of numbers between two `nil`s is quantized
  apart, in its own register (with `:window`, the part of the length is that
  of the segment). Putting `nil`s in the pauses of a melody, for example,
  quantizes it phrase by phrase.
- `:out`: `:values` (by default), the quantized sequence; `:classes`, the
  level of each value, numbered by increasing centre in its window or
  segment; `:all`, three values: the quantized sequence, the levels, and the
  list of `(start end centres)` of each window or segment.

Another mode, `:thres` with the dynamic clouds, a value that is neither a
number nor `nil`, or a window or a step that do not follow the description of
the windows (at the beginning of the section) are errors.

```lisp
(filt-quantize '(0 1 2 10 11 12 20 21 22) 3)
;=> (1.0 1.0 1.0 11.0 11.0 11.0 21.0 21.0 21.0)
(filt-quantize '(0 1 10 11 nil 100 101 110 111) 2 :segments t)
;=> (0.5 0.5 10.5 10.5 NIL 100.5 100.5 110.5 110.5)
;; a rise and a fall repeated (from 0 to 50), with a brief peak at 60:
;; by the time spent, the peak is absorbed; by the turns, it has its level
(filt-quantize s 3)                 ; levels 8.5 26.5 45.137615
(filt-quantize s 3 :mode :minmax)   ; levels 0.0 50.0 60.0
```

See the example [Quantizing an F0: *Hìndèhú*](examples/hindehu.md).

### 1.3 Delineate: graphs

*Delineation: tracings, plans, projections, surveys.*

Graphs are a convenient and powerful way to represent and study large sets of
data, and the relationships and classification of arbitrary objects.

In refrains, an edge (segment) of a graph is a list made of a node,
another node and the distance between them, e.g. `(A B 1.5)`. A graph is a
list of edges:

```lisp
((A B 1.5) (B C 2.1) (B D 3.2) ...)
```

This is the same shape as the *semi-matrix of distances* returned by the
distance functions (see [3.2](#32-compare-distances-and-dissimilarities)),
`(i j d(i,j))`, so the output of a distance function can be used as a graph.

These functions often deal with trees (minimum spanning tree, dendrogram),
but their names begin with `graph`: *graph* was preferred to
*tree*, because the word is common to French and English (*graphe*,
*graph*), because graph theory applies to trees, and because it is also used
in developing refrains.

#### `graph-span (mat-dist &optional verbose)`

Minimum spanning tree of a set of objects, deduced from the semi-matrix of
their distances: the minimal set of edges `(obj-A obj-B distance)` needed to
draw the tree, with the smallest total length. It is computed with Kruskal's
algorithm: the edges are taken by increasing distance, and kept when they join
two parts not yet joined. The result is deterministic: the edges are given by
increasing distance, and among equal distances the first edges of `mat-dist`
are preferred. The objects may be of any kind (compared with `equal`). If the
objects are not all connected, the result is a minimum spanning forest, one
tree for each connected part, and a message says so.

(Earlier versions used Prim's algorithm, after Diday et al., *Éléments
d'analyse de données*, Dunod, 1982, from a random starting object: with equal
distances, the tree could change from one call to the next.)

```lisp
(graph-span '((0 1 1) (0 2 4) (1 2 2) (2 3 1)))
;=> ((0 1 1) (2 3 1) (1 2 2))     ; edge (0 2 4) is not needed
```

For instance, random melodic profiles can be compared with each other by the
edit distance of their signatures: `graph-span` then gives the tree of their
resemblances.

#### `graph-dendrogram (mat-dist &key linkage)`

Dendrogram of the agglomerative hierarchical classification of the objects of
a semi-matrix of distances or of the nodes of a graph: at each step, the two
closest groups are merged. Returns two values:

- the list of the successive fusions `(distance group-a group-b)`, by
  increasing distance, where a group is the list of its nodes;
- the dendrogram, a nested tree where each fusion is
  `(distance tree-a tree-b)` and whose leaves are the objects.

`:linkage` defines the distance between two groups:

- `:single` (by default): single linkage, the smallest distance between
  their objects. The fusions are then the edges of the minimum spanning tree
  (`graph-span`), and cutting the hierarchy at some distance gives the parts
  of `graph-part`. Single linkage tends to make long, "chained" groups. It
  accepts any graph; if the graph is not connected, the dendrogram is the
  list of the dendrograms of its parts.
- `:complete`: complete linkage, the greatest distance between their
  objects; the groups are more compact.
- `:average`: average linkage (UPGMA), the mean of the distances between
  their objects; often the best compromise to compare motifs.
- `:ward`: Ward's linkage, the fusion that increases the least the inertia of
  the groups (see below); the groups are compact and of similar sizes.

`:complete`, `:average` and `:ward` need a complete semi-matrix of distances, such as
those returned by the distance functions (see
[3.2](#32-compare-distances-and-dissimilarities)). For equal distances, the
first objects (in the order of `graph-nodes`) are merged first. The mean
distances of `:average` are exact rationals when the distances are integers.
Experimental.

```lisp
(defparameter *m* '((a b 1) (a c 4) (a d 6) (a e 8) (b c 2)
                    (b d 5) (b e 7) (c d 5) (c e 6) (d e 1)))
(graph-dendrogram *m*)
;=> ((1 (A) (B)) (1 (D) (E)) (2 (A B) (C)) (5 (A B C) (D E)))
;   (5 (2 (1 A B) C) (1 D E))
(nth-value 1 (graph-dendrogram *m* :linkage :complete))
;=> (8 (4 (1 A B) C) (1 D E))
(nth-value 1 (graph-dendrogram *m* :linkage :average))
;=> (37/6 (3 (1 A B) C) (1 D E))
```

The dendrogram is drawn with
[`dendrogram>dot`](#dendrogramdot-dendrogram-key-out-width-step-invert) (see
[4](#4-reading-and-writing-files)), and the graph with
[`graph>dot`](#graphdot-graph-key-out-dis-scale-shape-legend-overlap-invert).

**Ward's linkage.** At each step, Ward's linkage (Ward, 1963) merges the two
groups whose union increases the least the *within-group inertia*, the sum
of the squares of the distances of the objects to the centre of their group.
For two groups A and B, of sizes n<sub>A</sub> and n<sub>B</sub> and centres
a and b, this increase is n<sub>A</sub> n<sub>B</sub> / (n<sub>A</sub> +
n<sub>B</sub>) × d(a, b)². The height of a fusion is the square root of
twice this increase: for two objects, it is their distance, and the heights
stay comparable with the original distances. refrains computes it with Lance
and Williams' formula (1967), on the squares of the distances, without
needing the coordinates of the objects.

Agglomerative hierarchical classification by Ward's criterion is at the core
of the French school of data analysis (*analyse des données*), developed by
Jean-Paul Benzécri (*L'Analyse des données*, 1973), then by Edwin Diday and
his colleagues (*Éléments d'analyse de données*, 1982). In refrains, it
meets `class-num`: Diday's dynamic clouds (moving centres), which `class-num`
follows, look, for a given number of classes, for the partition of minimal
within-group inertia. Ward's linkage is its hierarchical version: it builds
step by step all the partitions, from n classes to one, limiting at each
fusion the growth of this same inertia. refrains also owed to Diday et al.
its first computation of the minimum spanning tree (see `graph-span`).

Ward's linkage supposes euclidean distances, between points
(`dist-euclidean`): the centres of the groups make sense only in a space.
With edit or Jaccard distances, between motifs or words, it still applies,
but empirically.

```lisp
;; five points of the plane, compared by dist-euclidean
(graph-dendrogram (dist-euclidean '((0 0) (1 0) (0 3) (10 10) (11 10)) nil)
                  :linkage :ward)
;=> ((1.0 (0) (1)) (1.0 (3) (4)) (3.5118845 (0 1) (2)) (21.034891 (0 1 2) (3 4)))
;   (21.034891 (3.5118845 (1.0 0 1) 2) (1.0 3 4))
```

#### `graph>matrix (graph)`

The symmetric adjacency matrix of a graph, as a list of rows: rows and
columns are in the order of
[`graph-nodes`](#graph-nodes-graph-graph-leaves-graph), each cell is the distance of the
edge between the two nodes, 0 when there is none (so an edge of length 0
cannot be told from no edge).

```lisp
(graph>matrix '((a b 1) (b c 2)))   ;=> ((0 1 0) (1 0 2) (0 2 0))   ; nodes (A B C)
```

### 1.4 Interpolate

#### `morph-seq (seq1 seq2 &key test random)`

Interpolates the sequence `seq1` to the sequence `seq2` with the minimum of
steps, changing one element at a time (substitution, deletion or insertion)
along an edit path of minimal cost (see `dist-edit`). Returns the list of the
sequences, from `seq1` to `seq2`: there are as many steps as the edit
distance between the two sequences, and each sequence is the beginning of
`seq2` followed by the end of `seq1`. `test` compares the elements
(`#'equalp` by default). For equal costs, substitution is preferred, then
deletion, then insertion, and the result is always the same; with
`:random t`, the path is chosen at random among the paths of minimal cost.
Two strings give strings.

```lisp
(morph-seq '(a m p h o r a) '(p o u l e t))
;=> ((A M P H O R A) (M P H O R A) (P P H O R A) (P O H O R A) (P O U O R A)
;    (P O U L R A) (P O U L E A) (P O U L E T))
(morph-seq "chat" "chien")   ;=> ("chat" "chiat" "chiet" "chien")
(morph-seq '(a b c) '(a b c)) ;=> ((A B C))
```

## 2. Classification

The functions of this group differentiate the elements or motifs of a
sequence according to various criteria or processes:

- **segmentation**, according to
  - variations of intensity (`int-*`),
  - the repetition of marks (`mark-*`),
  - the repetition of motifs (`motif-*`);
- **classification** of (musical) objects represented in a space of
  arbitrary dimension, normed, Euclidean or symbolic (`class-*`);
- **concatenation** of predefined segments, or of segments obtained by
  segmentation or classification.

### 2.1 Segment

#### `exsample (seq method thres &key diff duration out)`

*Exsample*: a variant of the etymological roots of "example", French
"échantillon" and English "sample" and "example". It describes a more or less
continuous variation of intensity by its most significant values. The
resulting compression rate cannot be predicted: it depends both on the
overall shape of the variation and on the method used to define what a
significant variation is.

The scientific literature on time series uses the terms "signature" (Hetland),
"landmarks" (Perng, Parker & Leung) or "important extrema" (Fink & Gandhi).
They cover the same meaning but use different methods: one variation of
intensity does not necessarily have a single signature.

The *signature* of a variation of intensity is the set of its most
characteristic variations — minima, maxima and possibly inflexions — in other
words an anomalous and singular set of salient points, or folds.

Deleuze associates the signature with the *ritournelle* which, "by selecting
components of milieus that it expresses, makes territory, self-posited
intensity, mark, signature" (*Mille plateaux*, p. 390). It can also be seen
as a trace, and so result from processes of erasure (cf. Derrida).

In refrains, each salient point (fold) is described by a list of:

- its position in the original sequence;
- its type: minimum (`-1`), maximum (`1`) or inflexion — or plateau — (`0`);
- the value of the sequence at that position.

`thres` is an absolute amplitude, in the unit of the values of `seq`:
variations smaller than `thres` are ignored (`nil` or 0: no threshold; a
negative `thres` is an error).
Methods:

- `:minflexmax` (default, or `nil`): the minima, maxima and inflexions
  (where a plateau begins and where it ends; see `:duration` below);
- `:minmax`: minima and maxima only, the important extrema of
  `:major-extrema` (with |a − b|);
- `:major-extrema`: the *important extrema* of Fink & Gandhi. A minimum
  `a_m` is important if, on some interval `a_i … a_j` around it, it is the
  lowest value and the sequence rises by at least `thres` on both sides:
  diff(`a_m`, `a_i`) ≥ `thres` and diff(`a_m`, `a_j`) ≥ `thres`; important
  maxima are the same, conversely. With `thres` 0, every strict local
  extremum is important. `:diff` gives the difference (see below; the
  difference between two equal values must be 0).
  Fink & Gandhi's linear algorithm is used, which relaxes the definition at
  the ends of the sequence: an extremum between an end and a variation of at
  least `thres` needs no variation of `thres` on the side of that end
  (`(0 8 1 0 2)` with `thres` 5 gives the maximum 8 and the minimum 0). Of
  equal important extrema with no extremum of the other kind between them,
  the first is given, and an extremum equal to the first value of the
  sequence is that value (it is not given).
- `:landmarks`: the *landmarks* of Perng, Parker & Leung. The first-order
  landmarks are the local extrema; they are then smoothed by MDPP: a pair of
  consecutive landmarks (x₁, y₁), (x₂, y₂) is removed while x₂ − x₁ < D and
  their difference, given by `:diff`, is below `thres`. D is `:duration`, a
  number of positions, not negative (`nil`: no limit). The pair of smallest
  difference is removed first (the left-most of equal differences); after a
  removal, the landmarks before and after the pair become consecutive and may
  form a new pair. `(0 6 4 5 0)` with `thres` 3 gives `((1 1 6))`: the pair
  4, 5 (difference 1) is removed, not 6, 4 (difference 2).

`:diff`, with `:major-extrema` and `:landmarks`, is the difference between
two values a and b:

- `:absolute` (default, or `nil`): |a − b|;
- `:relative`: 2|a − b| / (|a| + |b|), the percentage of Perng et al.;
- a lambda function of `(a b)`.

A key that the method does not use (`:diff` with `:minmax` or `:minflexmax`,
`:duration` with `:minmax` or `:major-extrema`) is an error, as is another
method.

With all the methods, a flat extremum (a plateau which is a minimum or a
maximum) is given once, at its first position; with `:minflexmax`, a plateau
which is not an extremum gives an inflexion where it begins and where it
ends.

With `:minflexmax`, a *plateau* is a stretch of at least `:duration`
positions (`nil`, 0, 1 and 2 mean 2) where the sequence varies by less than
`thres` (where it is constant when `thres` is 0); the plateaus are found from
left to right, each as long as possible. A plateau which contains a minimum or
a maximum is a flat extremum, given once; any other plateau gives two
inflexions (type 0), at its first and last positions, with the values of the
sequence there. A plateau is defined by its whole range: thus a slow drift whose
variation reaches `thres` is not one plateau. A regular rise of less than
`thres` over `:duration` positions is cut into a staircase of plateaus
(discretization); a longer `:duration` avoids it.

`:out` defines the form of the result:

- `:values` (default, or `nil`): the values of the points, with the first and
  last values of `seq`;
- `:positions`: their positions;
- `:all`: `(position value)` pairs;
- `:resampled`: the time proportions between the points are kept, with a
  linear interpolation between them; the result has the same number of values
  as the original sequence. It is a resampling of the sequence based on its
  extreme values and plateaus (its characteristics) or, in other words, its
  caricature;
- `:signature`: the points `(position type value)`, without the first and
  last values.

Another value of `:out` is an error.

```lisp
(exsample '(0 2 4 3 1 2 6 5 0) :minmax 0)                   ;=> (0 4 1 6 0)
(exsample '(0 2 4 3 1 2 6 5 0) :minmax 0 :out :positions)   ;=> (0 2 4 6 8)
(exsample '(0 2 4 3 1 2 6 5 0) :minmax 0 :out :all)
;=> ((0 0) (2 4) (4 1) (6 6) (8 0))
(exsample '(0 2 4 3 1 2 6 5 0) :minmax 0 :out :resampled)
;=> (0 2 4 5/2 1 7/2 6 3 0)
(exsample '(0 2 4 3 1 2 6 5 0) :minmax 0 :out :signature)
;=> ((2 1 4) (4 -1 1) (6 1 6))
(exsample '(0 1 3 2 2.5 1 4 8 7 7.5 3 2 5 1 0) :major-extrema 2.4 :out :signature)
;=> ((7 1 8) (11 -1 2) (12 1 5))
(exsample '(0 1 3 2 2.5 1 4 8 7 7.5 3 2 5 1 0) :landmarks 0.6 :out :signature)
;=> ((2 1 3) (5 -1 1) (7 1 8) (11 -1 2) (12 1 5))
(exsample '(0 1 3 2 2.5 1 4 8 7 7.5 3 2 5 1 0) :landmarks 0.3 :diff :relative :out :signature)
;=> ((2 1 3) (5 -1 1) (7 1 8) (11 -1 2) (12 1 5))
(exsample '(0 2 4 5 5.2 5 5.2 5 7 9) :minflexmax 1 :out :signature)  ; a plateau from 3 to 7
;=> ((3 0 5) (7 0 5))
(exsample '(0 2 4 5 5.2 5 5.2 5 7 9) :minflexmax 1 :duration 6 :out :signature)
;=> nil                                                              ; shorter than 6 positions
(exsample '(0 6 3 3.2 3 3.2 3 6 0) :minflexmax 1 :out :signature)    ; a flat minimum
;=> ((1 1 6) (2 -1 3) (7 1 6))
```

References:

- Deleuze & Guattari, *Mille plateaux*, 1980 (p. 390, the *ritournelle*).
- Derrida, *La différance – de la philosophie*, 1972; *L'animal que donc je
  suis*, 2004.
- Fink & Gandhi, "Important extrema in time series", *Conference on Systems,
  Man and Cybernetics*, 2007.
- Hetland, "A survey of recent methods for efficient retrieval of similar
  time sequences", in *Data Mining in Time Series Databases*, Series in
  Machine Perception and Artificial Intelligence, vol. 57, 2004.
- Perng, Parker & Leung, "Representing time series by landmarks",
  *Conference on Information and Knowledge Management*, 1999.

#### `separate (seq &key marks keep)`

Separates a string at any of the characters in `:marks` (and at blanks), or
a list at its marks: in this case, the elements of the list `:marks`
(compared with `equalp`, so strings or lists can be marks), a single mark, or
the elements for which the predicate `:marks` is true. With `:keep` `nil`
(default), the marks are removed; with `:keep` `t`, each mark begins the
segment that follows it, as in `mark-structure` (the blanks of a string being
always removed). Empty segments are removed. The result is a list of segments
(`nil` for an empty string).

```lisp
(separate "hello big world")                     ;=> ("hello" "big" "world")
(separate "a,b;c" :marks ",;")                   ;=> ("a" "b" "c")
(separate "a,b;c" :marks ",;" :keep t)           ;=> ("a" ",b" ";c")
(separate '(a b x c d x e) :marks '(x))          ;=> ((A B) (C D) (E))
(separate '(a b x c d x e) :marks '(x) :keep t)  ;=> ((A B) (X C D) (X E))
(separate '(1 2 3 4 1 2) :marks (lambda (x) (< x 2)))  ;=> ((2 3 4) (2))
(separate "hello")                               ;=> ("hello")
```

### 2.2 Concatenate

#### `motif-group (seq test &optional key)`

Groups in one list the consecutive elements or motifs of `seq` for which the
comparison `test` succeeds. `test` takes two arguments, the previous element
and the next one (default: `#'equalp`). The optional `key` is applied to each
element or motif before the comparison.

By default, when the elements are symbols, the criterion is their identity.
When they are lists, the criterion is both the identity and the arrangement
of their elements. Elements left alone are not put in a list.

```lisp
;; identical numbers
(motif-group '(1 1 2 2 2 3) #'=)
;=> ((1 1) (2 2 2) 3)
;; close numbers
(motif-group '(1 2 10 11 12 30) (lambda (a b) (< (abs (- a b)) 3)))
;=> ((1 2) (10 11 12) 30)
```

Consecutive lists that have at least one element in common:

```lisp
(motif-group '((a b) (b c) (x) (c y) (y z)) (lambda (a b) (intersection a b)))
;=> ((A B B C) (X) (C Y Y Z))
```

Other possible tests: the next element equals the previous one
+ 1; motifs made of the same symbols whatever their order; motifs with the
same first (or last) element; motifs where the last element of one is the
first of the next.

#### `list>sym (list)`

Concatenates a list into a single symbol, number or string (see
[1.1](#11-transcode)). To group consecutive lists that have an element in
common, see `motif-group`.

### 2.3 Differentiate

#### `mark-structure (seq out &key diss rem-loc-dup test)`

Contrastive analysis (see [History](#history-contrastive-analysis-and-morphologie))
of a sequence of arbitrary symbols: each symbol (mark)
starts segments, and the repetitions of these segments give a structure. The
structures are sorted by length. Three presentations of the result (`out`):

- `:struct` (or `nil`): only the structures;
- `:pos`: each structure with the positions of its segments, followed by the
  segments: `(structure (positions segment-i ... segment-n))`;
- `:raw`: each structure with each different segment, followed by all its
  positions: `(structure ((segment-a position ...) ... (segment-z position ...)))`.

Another value of `out` is an error.

Options:

- `:diss`: tolerance for dissimilarity between segments, as a normalized edit
  distance. Two segments with different initial marks can then be considered
  similar.
- `:test`: identity of elements (default: `#'equalp`). It defines the
  identity of the initial marks, and so the *contrastive* criterion of
  segmentation; it is also used to compare the elements of the segments (edit
  distance) and for `:rem-loc-dup`. For example,
  `(lambda (x y) (< (- y x) 2))` segments only where the marks make a small
  ascending movement.
- `:rem-loc-dup`: if true (default), consecutive identical elements (according
  to `:test`) are removed inside each segment; the positions still refer to
  the original sequence.

```lisp
(mark-structure '(a b c a b d a b) nil)
;=> ((0 1 2) (0 1 2))
(mark-structure '(a b c a b d a b) :pos)
;=> (((0 1 2) ((1 4 7) (B C A) (B D A) (B)))
;    ((0 1 2) ((0 3 6) (A B C) (A B D) (A B))))
(mark-structure '(a b c a b c a b c) :raw)
;=> (((0 0 1) (((C A B) 2 5) ((C) 8)))
;    ((0 0 1) (((B C A) 1 4) ((B C) 7)))
;    ((0 0 0) (((A B C) 0 3 6))))
```

#### `motif-structure (seq &key lengths test diss l-var criteria distance)`

The structure of `seq` in terms of its repeated motifs: a list of two
elements, the positions where motifs begin (each followed by the numbers of
the motifs beginning there), then the motifs. A motif is a segment repeated
at least once, later in `seq` and without overlapping. Among motifs contained
in one another with the same number of repetitions, only one is kept.

- `:lengths`: the lengths of the motifs searched, `(min max)`, or a maximum
  `k` for lengths 2 to `k`. By default, 3 to half the length of `seq`, so
  repetitions of 1 or 2 elements are not found unless asked for.
- `:test`: the identity of elements (default `#'equalp`), for instance
  `(lambda (a b) (<= (abs (- a b)) 1))` for pitches within a semitone.
- `:diss`: the tolerance, the maximum normalized edit distance (0 to 1)
  between a motif and its repetitions (default 0: exact repetitions).
- `:l-var`: the length variation of the repetitions, a fraction of the
  length of the motif (default 0); used with a tolerance.
- `:criteria`: `:length` (default) or `:freq`, to keep the longest or the
  most frequent of motifs contained in one another.
- `:distance`: a function `(a b)` giving the distance between two segments
  (lists), used instead of the edit distance; `:diss` is then a threshold in
  the unit of this function.

With a tolerance (`:test`, `:diss` or `:distance`), the first segment of a
family of similar segments is the motif, and the others are its repetitions;
they are not listed as motifs of their own.

```lisp
(motif-structure '(a b c a b c d))
;=> (((0 0) (3 0)) ((A B C)))
(motif-structure '(x a b y a b z a b) :lengths '(2 2))
;=> (((1 0) (4 0) (7 0)) ((A B)))
(motif-structure '(60 62 64 70 61 62 65 72 60 63 64) :lengths '(3 3)
                 :test (lambda (a b) (<= (abs (- a b)) 1)))
;=> (((0 0) (4 0) (8 0)) ((60 62 64)))
```

#### `class-num (data classes mode &key iter dist sort)`

Classification of numerical data, i.e. data represented in a space where each
dimension is numerically ordered, such as a Euclidean space. In one
dimension, each datum is a number; in N dimensions, each datum is a list of
its coordinates.

The number of classes and the algorithm must be given; there are at least 2
classes (1 or 0 give 2), and no more classes than distinct points. The points
must all be numbers, or lists of the same number of coordinates (else it is an
error). Modes (`:centroids` or `'centroids`; another mode is an error):

- `:centroids` (or `nil`): Diday's dynamic clouds (*nuées dynamiques*;
  moving centres, k-means), from random initial centres.
  With `:iter nil` (default), the result is a list of: the class of each
  point of `data`, the centre of gravity of each class, and the number of
  iterations needed for the algorithm to converge. As the centroids start at
  random, results can vary: with an integer `:iter` *k*, the algorithm runs
  *k* times and returns two values, the most frequent partition and its
  frequency; with `:iter (k)` (a list of one integer), it runs *k* times and
  returns each different partition with its frequency, the most frequent
  first (the frequencies sum to 1); with `:iter t`, it runs classes² times
  and returns the most frequent partition. `:dist` sets the distance
  (Euclidean by default). With numbers (one dimension), the centres are
  numbers.
- `:1d-centroids`: classification of a list of numbers in one dimension
  (e.g. a variation of intensity). The sorted data are cut at their
  `classes − 1` largest successive differences (N+1 − N), and the mean of
  each segment is an initial centre for the dynamic clouds, the same
  algorithm as `:centroids` (an original, empirical method, Fred Voisin
  2010); the result does not depend on random
  starts. There are never more classes than distinct values. `:dist` is then a
  function applied to the successive differences, which changes the metric of
  the differentiation: for pitches, whose differentiation decreases roughly
  logarithmically as they rise, a function such as
  `(lambda (x) (expt x 0.5))` compensates the scale. This method is
  deterministic: `:iter` does not apply to it.

`classes` may also be the list of the initial centres of the classes
(numbers, or lists of coordinates as the points), even approximate ones: the
dynamic clouds then start from these centres, whatever the mode, and the
result is deterministic. The number of distinct centres sets the number of
classes: equal centres (compared with `equalp`, so that `55` and `55.0` are
equal) count once. `:iter` does not apply, nor `:dist` with `:1d-centroids`
(there are no more cuts to place): giving them is an error, as are centres
of another kind than the points. The extrema of a curve (`exsample`) are,
for example, a good start to quantize it.

```lisp
(class-num '(0 1 2 10 11 12 20 21 22) '(3 9 18) :centroids)
;=> ((0 0 0 1 1 1 2 2 2) (1.0 11.0 21.0) 3)
```

The classes are numbered by order of first appearance in `data`: class 0 is
that of the first point. With numbers, `:sort t` numbers them by increasing
centre (class 0 is the lowest) and gives the centres in this order, which is
handy for a quantization. `:sort t` with points in several dimensions, or
with `:iter`, is an error.

```lisp
(class-num '(10 11 0 1 20 21) 3 :1d-centroids)
;=> ((0 0 1 1 2 2) (10.5 0.5 20.5) 3)
(class-num '(10 11 0 1 20 21) 3 :1d-centroids :sort t)
;=> ((1 1 0 0 2 2) (0.5 10.5 20.5) 3)
```

Classification can also be diverted to *quantize* a continuous flow: the
flow is then quantized not on values fixed a priori but on centres of
attraction or zones of stability inherent to the flow, which are not
necessarily equidistant. Computation time grows with the length of the flow
and with the number of classes.

```lisp
(class-num '((0 0) (0 1) (10 10) (10 11)) 2 :centroids)
;=> ((0 0 1 1) ((0.0 0.5) (10.0 10.5)) 3)
(class-num '((0 0) (0 1) (5 5) (5 6) (10 10) (10 11)) 3 :centroids :iter 20)
;=> (0 0 1 1 2 2)
```

#### `class-sym (data classes mode &key sub ins del uncom excluded mst)`

Classification of symbolic forms made of arbitrary symbols. It partitions the
minimum spanning tree built on the dissimilarities between the forms, by
default their edit distances, by cutting its `classes − 1` longest edges
(single linkage; among equal edges, the first one in the tree is cut). An
original and empirical method, Frédéric Voisin.
Returns the class number of each form, from 0, numbered by order of first
appearance; there are never more classes than distinct forms.

- `mode` (a symbol of any package, a keyword or a string; another mode is an
  error): `:edit-nn` (or `nil`), absolute edit distance; `:edit-norm`, edit
  distance relative to the length of the longer form, with or without
  `:excluded`.
- `:sub`, `:ins`, `:del`, `:uncom`: costs of the edit distance (see
  `dist-edit`).
- `:excluded`: forms excluded from the classification. Each excluded form is
  numbered first, from 0, and the classes found follow. Useful for example to
  exclude silences from the classification but keep them in the
  transcription.
- `:mst`: the minimum spanning tree of the forms, already computed, which
  saves its computation. This computation does almost all the work of
  `class-sym`: passing the tree becomes useful from a few hundred forms, for
  instance to try several numbers of classes on the same data (about 3.5 s
  for a thousand forms, against less than a tenth of a second with the
  tree). It is built on the distinct forms, in the order of
  `remove-duplicates`, with the same costs as `class-sym`, the excluded forms
  removed first:
  `(graph-span (dist-edit (remove-duplicates data :test #'equalp) nil :uncom 0.5))`.
  A tree which does not match the data is an error.

```lisp
(class-sym '((a b c) (a b d) (x y z) (x y w) (a b c d)
             (k l m n o p) (k l m n o q))
           3 :edit-norm)
;=> (0 0 1 1 0 2 2)
```

#### `graph-part (graph &optional mode n)`

Partitions a tree by removing its longest edge(s). The only mode is
`:distance` (the default). Experimental.

It is a classification of the nodes by single linkage: applied to the
minimum spanning tree of a set of objects (`graph-span`), it divides them
into groups of close objects. `class-sym` does the same for sequences of
symbols, compared by their edit distance.

- Without `n`, all the edges of maximum length are cut, so the number of
  parts depends on how many edges share that length.
- With an integer `n`, exactly the `n − 1` longest edges are cut (among equal
  edges, the first one in the tree), giving `n` parts — never more than the
  number of nodes.

Returns two values: the edges of each part (`((node))` for a part made of a
single node), and the nodes of each part.

```lisp
(graph-part '((0 1 1) (1 2 2) (2 3 2) (3 4 1)))
;=> (((0 1 1)) ((2)) ((3 4 1)))
;   ((0 1) (2) (3 4))
(graph-part '((0 1 1) (1 2 2) (2 3 2) (3 4 1)) :distance 2)
;=> (((0 1 1)) ((2 3 2) (3 4 1)))
;   ((0 1) (2 3 4))
```

## 3. Evaluation

Measures of distance and resemblance, and measures of inherent information
coming from information theory and graph theory.

### 3.1 Enumerate

#### `mark-position (seq mark &optional test cons)`

Positions of `mark` in `seq`.

```lisp
(mark-position '(a b c a b) 'a)   ;=> (0 3)
```

#### `mark-list (seq mark &key mark-test seg-test)`

The segments starting with each mark, with their positions:
`((segment positions) ...)`. If `mark` is `nil`, each distinct symbol of
`seq` is a mark. With local repetitions, the first occurrence of the symbol
is used.

The segments depend on equivalence classes that can be defined freely:

- `:mark-test`: identity of the marks, a binary predicate (default `#'equalp`).
  For example, a mark can be defined as an ascending movement.
- `:seg-test`: identity of the segments, a binary predicate (default
  `#'equalp`). Segments that are not identical but close can then be grouped
  as one.

```lisp
(mark-list '(a b c a b d) 'a)
;=> (((A B C) (0)) ((A B D) (3)))

;; segments closer than 2 in edit distance count as the same
(mark-list '(a b c d a x y a b e d a w z) 'a
           :seg-test (lambda (a b) (< (dist-edit a b) 2)))
;=> (((A B C D) (0 7)) ((A X Y) (4)) ((A W Z) (11)))
```

#### `motif-position (motif seq &key diss l-var sub ins del uncom test)`

All positions of a motif in a sequence of
symbols, or of a string in a string, as `(start end)` pairs. The occurrences
may overlap: `(a a)` is found at 0, 1 and 2 in `(a a a a)`.

- `:diss`: maximum dissimilarity accepted, measured with the edit distance
  divided by the length of the longer of the motif and the segment compared
  (with `:l-var` 0, the length of the motif). 0: only identical motifs; 0.5:
  motifs differing by at most half of their elements.
- `:l-var`: maximum variation of the length of the motifs found, as a
  fraction of the length of the motif (0, the default: same length only).
- `:test`: identity of the elements (default `#'equalp`). For example, with
  motifs made of pairs, a test on the first element of each pair.
- `:sub`, `:ins`, `:del`, `:uncom`: costs of the edit distance (see
  `dist-edit`).

Numbers are treated as arbitrary symbols: the distance between `(0 2 1 1)`
and `(0 1 1 1)` is the same as between `(0 2 1 1)` and `(0 0 1 1)`, since
only one symbol changes. Motifs can be made of elements that are themselves
lists, e.g. `((a 1) (b 1) (c 1))`.

```lisp
(motif-position '(a b) '(a b c a b d a b))
;=> ((0 1) (3 4) (6 7))
(motif-position '(a b) '(a b c a c d a b))
;=> ((0 1) (6 7))
(motif-position '(a b) '(a b c a c d a b) :diss 0.5)
;=> ((0 1) (3 4) (6 7))
(motif-position "ab" "xabyAB")                   ; strings: case ignored (equalp)
;=> ((1 2) (4 5))
(motif-position "ab" "xabyAB" :test #'char=)
;=> ((1 2))
```

#### `motif-list (seq out &key diss l-var n sub ins del uncom test)`

The list of the motifs repeated in `seq`, with their positions:
`((motif (start end) ...) ...)`.

- `out`: `:length` (or `nil`) sorts by decreasing length of the motifs,
  `:freq` by decreasing frequency; another value is an error.
- When a motif is an exact sub-sequence of a longer motif and always occurs
  inside it, only the positions of the longer motif are given.
- `:diss`: maximum dissimilarity (0–1, relative edit distance). Only the
  first occurrence of each motif is given, followed by the positions of its
  more or less different repetitions; these repetitions are not listed as
  motifs of their own.
- `:l-var`: tolerance on the variation of length of similar motifs, as a
  fraction of their length. It is implicitly linked to `:diss`: allowing a
  variation of length makes little sense if the dissimilarity threshold is 0.
- `:n`: the lengths of the motifs, a maximum `n` (lengths 2 to `n`) or a list
  `(min max)`. By default, 3 to half the length of `seq`, so repetitions of 1
  or 2 elements are not found unless asked for.
- `:sub`, `:ins`, `:del`, `:uncom` and `:test` tune the edit distance
  (see `dist-edit`); `:test` is also the identity of elements for exact
  repetitions.

The search is exhaustive: its time grows quickly with the length of the
sequence. For exact repetitions it takes a few tenths of a second for 120
elements; with a tolerance (`:diss`), each candidate motif is compared with
every window of the sequence (each edit distance stops as soon as it exceeds
the tolerance), which takes longer: a few seconds for 120 elements.

```lisp
(motif-list '(a b c a b c d a b c) nil)
;=> (((A B C) (0 2) (3 5) (7 9)))
```

#### `graph-nodes (graph)`, `graph-leaves (graph)`

All the nodes of a graph (each once, compared with `equal`; sorted: numbers
first, then by name), and its extremities (leaves, the nodes of degree 1),
sorted the same way.

```lisp
(graph-nodes '((a b 1) (b c 2) (b d 1)))    ;=> (A B C D)
(graph-leaves '((a b 1) (b c 2) (b d 1)))   ;=> (A C D)
```

#### `graph-degree (node graph)`

The degree of a node: the number of edges at that node (0 if it is not in
the graph; an edge from a node to itself counts once). A list of nodes gives
the list of their degrees, and `nil` the degrees of all the nodes, in the
order of `graph-nodes`. The leaves (`graph-leaves`) are the nodes of degree
1.

```lisp
(graph-degree 'b '((a b 1) (b c 2) (b d 1)))    ;=> 3
(graph-degree '(b d) '((a b 1) (b c 2) (b d 1))) ;=> (3 1)
(graph-degree nil '((a b 1) (b c 2) (b d 1)))   ;=> (1 3 1 1), for (A B C D)
```

#### `graph-path (from to graph)`

The nodes on the path between two nodes of a tree (`nil` if they are not
connected). In a graph which is not a tree, it is the shortest path by
distance (Dijkstra's algorithm; the distances must be positive or 0). Only
the two nodes of each edge `(node-a node-b distance)` are compared, never the
distance. Nodes are compared with `equal`: strings are case-sensitive, and
nodes cannot be lists (a list stands for several nodes).

- `from` or `to` `nil`: the paths from the other node to each leaf of the
  tree.
- `from` and `to` `nil`: the paths between all the pairs of leaves.
- `from` and/or `to` a list of nodes: the paths for each of them.

```lisp
(graph-path 'a 'c '((a b 1) (b c 2) (b d 1)))   ;=> (A B C)
(graph-path 'a 'b '((a b 1) (b c 2) (b d 1)))   ;=> (A B)
(graph-path 'a nil '((a b 1) (b c 2) (b d 1)))  ;=> ((A B C) (A B D))
(graph-path nil nil '((a b 1) (b c 2) (b d 1))) ;=> ((A B C) (A B D) (C B D))
```

### 3.2 Compare: distances and dissimilarities

For all the distance functions, when the first argument is a list of items
(points or sequences) and the second is `nil`, the result is the
**semi-matrix of distances** between all items, as a list of `(i j d(i,j))`:

```lisp
(dist-euclidean '((0 0) (3 4) (6 8)) nil)
;=> ((0 1 5.0) (0 2 10.0) (1 2 5.0))
```

#### `dist-euclidean (a b)`

Euclidean distance. All points must have the same dimensionality, which is
the length of the list of their coordinates: each rank of the list is the
coordinate of the point on the corresponding dimension.

```lisp
(dist-euclidean '(0 0) '(3 4))   ;=> 5.0
```

#### `dist-cityblock (a b)`

City-block distance: the sum of the absolute differences on each dimension.
As for the Euclidean distance, all points must have the same dimensionality.

```lisp
(dist-cityblock '(0 0) '(3 4))    ;=> 7
```

#### `dist-hamming (a b &optional norm test)`

Hamming distance, used in information theory, between sequences of the same
length: the number of positions where they differ, divided by the length of
the sequences. It is 0 for identical sequences and 1 for completely different
ones.

- `norm`: normalized distance (`t`, default) or raw count (`nil`);
- `test`: identity of the elements (`#'eq` by default). For example, a test
  that considers two letters identical when their ASCII codes differ by at
  most 1.

```lisp
(dist-hamming '(a b c d) '(a x c y))       ;=> 0.5
(dist-hamming '(a b c d) '(a x c y) nil)   ;=> 2
```

#### `dist-edit (seq1 seq2 &key sub ins del uncom norm test)`

Edit distance (Levenshtein distance) between two sequences of symbols: a
measure of dissimilarity equal to the minimal cost of the insertions,
deletions and substitutions that turn one sequence into the other.

- `:sub`, `:ins`, `:del`: cost of substituting, inserting and deleting a
  symbol (1 by default);
- `:uncom`: cost of substituting a symbol that is not common to both
  sequences (0 by default);
- `:norm`: absolute distance (`nil`, default) or relative to the length of
  the longest sequence (`t`);
- `:test`: identity of the elements (`#'equalp`).

The longest sequence's length minus the edit distance gives the length of the
longest common sub-sequence. Works on lists, strings and symbols.

```lisp
(dist-edit '(a b c) '(a b c))            ;=> 0
(dist-edit "kitten" "sitting")           ;=> 3
(dist-edit '(a b c) '(a c))              ;=> 1
(dist-edit '(a b c) '(a c) :sub 0)       ;=> 1   ; a deletion is still needed
(dist-edit '(a b c) '(a c) :del 0)       ;=> 0   ; deleting b is free
(dist-edit '(a b c) '(a c) :del 5)       ;=> 5   ; one deletion is unavoidable
(dist-edit '(a b c) '(a c) :uncom 1)     ;=> 2   ; b is not in (a c)
(dist-edit '(a b c d) '(a b) :norm t)    ;=> 0.5
```

#### `dist-multi-edit (seq1 seq2 wgth &key sub ins del uncom test)`

Multidimensional edit distance. Each element of a sequence is described by
several qualitative descriptors (arbitrary symbols), one per rank of a list,
e.g. `(pitch duration)`. The edit distance is applied to each descriptive
dimension and weighted. All elements must have the same number of
descriptors.

`wgth` gives the weight of each dimension: a number gives the same weight to
all, a list gives one weight per dimension (a list too short is completed
with its last weight, a list too long is cut, with a message). The weights
are normalized to sum to 1; a weight of 0 ignores a dimension, and if all
are 0 the distance is 0. Other options are as for `dist-edit`.

```lisp
(dist-multi-edit '((a 1) (b 2)) '((a 1) (c 2)) 1)            ;=> 0.25
(dist-multi-edit '((a 1 x) (b 2 y)) '((a 1 x) (c 2 z)) '(2 1 1)) ;=> 0.375
```

#### `dist-structure (a b &key w-occ w-rep test)`

Distance (dissimilarity) between sequences from the point of view of their
**structure**. The computation — original, empirical and experimental —
compares the occurrences and repetitions in each sequence, using the edit
distance. It is normalized from 0 (complete resemblance) to 1 (complete
dissimilarity).

- `:w-occ`: weight given to the occurrences of the elements;
- `:w-rep`: weight given to the repetitions;
- `:test`: identity of the elements (`#'equalp` by default); the elements
  may be of any kind (symbols, numbers, strings, lists...).

```lisp
;; same structure: distance 0
(dist-structure '(a b a c a d a e a f g h) '(1 2 1 3 1 4 1 5 1 6 7 8))   ;=> 0.0
;; same elements and frequencies, different arrangement
(dist-structure '(a b a c a d a e a f g h) '(a a a a a b c d e f g h))   ;=> 0.33333334
;; contiguous repetitions: very different
(dist-structure '(a b a c a d a e a f g h) '(x x x x y y y x x y y y))   ;=> 0.875
```

#### `dist-graph (v1 v2 graph)`

Distance between two nodes of a graph: the length of the shortest path
between them (Dijkstra's algorithm, see `graph-path`), 0 from a node to
itself, `nil` if there is no path. A list of nodes `v2` gives the list of
their distances to `v1`, and `nil` the distances of `v1` to all the nodes,
in the order of `graph-nodes`.

```lisp
(dist-graph 'a 'c '((a b 1) (b c 2) (b d 1)))       ;=> 3
(dist-graph 'a '(c d) '((a b 1) (b c 2) (b d 1)))   ;=> (3 2)
(dist-graph 'a nil '((a b 1) (b c 2) (b d 1)))      ;=> (0 1 3 2), for (A B C D)
```

#### `dist-set (a b &key measure test key)`

Distance between **sets**: the order and the repetitions of the elements are
ignored, only the elements present count (for instance the pitches of a
chord, or the vocabulary of two melodies). It is 0 for the same elements (two
empty sets too) and 1 for sets with no common element. To compare sequences
taking their order into account, see `dist-edit` and `dist-structure`.

- `:measure` (a symbol of any package, a keyword or a string):
  - `jaccard` (or `nil`, by default): Jaccard distance,
    1 − |a ∩ b| / |a ∪ b|, the proportion of the elements that are not
    common among all the elements of the two sets;
  - `sorensen`: Sørensen-Dice distance, 1 − 2 |a ∩ b| / (|a| + |b|). It
    counts the common elements twice, and so stays lower than or equal to
    the Jaccard distance;
  - `mountford`: Mountford distance, 1 / (1 + M), with Mountford's index
    M = 2j / (2|a||b| − (|a| + |b|) j), where j = |a ∩ b|. The index M is
    infinite for two identical sets, hence this normalization from 0 to 1;
- `:test`: identity of the elements (`#'equalp` by default);
- `:key`: the part of the elements compared (`#'identity` by default).

As for the other distances, `b` set to `nil` gives the semi-matrix of the
distances between all the sets of `a`.

```lisp
(dist-set '(c e g) '(e g b))                      ;=> 0.5
(dist-set '(c c e g c) '(g e c))                  ;=> 0.0   ; order and repetitions ignored
(dist-set '(c e g) '(e g b) :measure :sorensen)   ;=> 0.3333333
(dist-set '(c e g) '(e g b) :measure :mountford)  ;=> 0.6
(dist-set '((c e g) (e g b) (d f a)) nil)
;=> ((0 1 0.5) (0 2 1.0) (1 2 1.0))
```

#### `dist-jaccard-bin (a b &key test key)`

Jaccard distance between two binary vectors of the same length, which tell
the presence or absence of something at each position (for instance the 12
pitch classes of a chord): among the positions present in `a` or in `b`, the
proportion of those present in only one of them. The positions absent from
both do not count.

`:test` is here a predicate telling if a value is present; by default, any
value other than `nil` and 0 (1 or `t`: present; 0 or `nil`: absent).

```lisp
;; C-E-G and E-G-B as pitch classes (C = 0)
(dist-jaccard-bin '(1 0 0 0 1 0 0 1 0 0 0 0)
                  '(0 0 0 0 1 0 0 1 0 0 0 1))   ;=> 0.5
```

**Reference.** Paul Jaccard proposed his coefficient to compare the flora of
different areas of the Alps: the proportion of the species common to two
areas among all the species present in one or the other (Paul Jaccard,
"Étude comparative de la distribution florale dans une portion des Alpes et
du Jura", *Bulletin de la Société vaudoise des sciences naturelles*, 37,
1901, pp. 547-579). Numerical taxonomy made it the standard measure for
binary data of presence and absence, next to the *simple matching
coefficient*, which also counts the positions absent from both (Peter H. A.
Sneath and Robert R. Sokal, *Numerical Taxonomy*, San Francisco, W. H.
Freeman, 1973). Not counting these positions is precisely the point: two
chords are not alike because neither of them contains F♯.

### 3.3 Quantify: information, diversity

#### `histogram (data &key test thes)`

Histogram of data, as `(element count)`. With numerical data, the result is
sorted by increasing value; with arbitrary symbols, by decreasing frequency,
elements of equal frequency in their order of first appearance (in `data`, or
in `:thes`).

- `:test`: identity of the elements (`#'equalp` by default: strings ignore
  case, `1` and `1.0` are the same; `#'equal` to tell them apart);
- `:thes`: the elements to count, to the exclusion of the others.

```lisp
(histogram '(a b a c a b))           ;=> ((A 3) (B 2) (C 1))
(histogram '(3 1 2 1 3 3))           ;=> ((1 2) (2 1) (3 3))
(histogram '(a b a) :thes '(a b c))  ;=> ((A 2) (B 1) (C 0))
(histogram '("The" "cat" "the"))     ;=> (("The" 2) ("cat" 1))
```

#### `entropy (data &key mode window step test)`

Estimation of the entropy of a set of data or of a sequence.

`:mode` (a symbol of any package, a keyword or a string, such as
`'shannon-2`, `:shannon-2` or `"shannon-2"`; another mode is an error):

- `nil` or `shannon-2` (default): Shannon entropy in base 2;
- `shannon-n`: Shannon entropy in base n, for n distinct symbols;
- `shannon-e`: natural logarithm;
- `conditional`: conditional entropy H(xₜ₊₁ | xₜ), in base 2;
- `cond-sh`: the entropy of the pairs of successive symbols divided by 2, in
  base n (experimental);
- `pir`: the predictive information rate of the first-order Markov model, in
  base 2 (Abdallah & Plumbley 2009).

The Shannon entropy of a random sequence of two symbols tends to 1.0. It is 1
when the symbols are exactly — and globally — equiprobable, and 0 when a
single symbol is repeated, no information being present. With binary
encoding, it is expressed in information per bit. With more than two distinct
symbols, the information can be expressed per bit (`shannon-2`, maximum
log₂ N) or normalized in base N, the number of distinct symbols
(`shannon-n`, maximum 1). Any set or sequence of symbols can be measured,
including lists of symbols.

Shannon entropy is based on the global probability of each symbol and does
not consider their arrangement. The two other modes look at the
**successions** of symbols:

- `conditional` is the conditional entropy of information theory: the
  uncertainty on a symbol when the previous one is known,
  H(pairs) − H(first elements of the pairs). It is 0 when each symbol
  determines the next one (a periodic sequence, such as `abab…` or
  `abcabc…`), and reaches the Shannon entropy when the successions are
  random.
- `cond-sh` is the entropy of the pairs of successive symbols, divided by 2
  (a logarithm in base n² instead of n): an entropy per symbol computed on
  blocks of two. It sees the order too, but does not go below about 0.5 for
  a periodic sequence, and its probabilities are divided by the length of the
  sequence rather than by the number of pairs, which moves it a little away
  from the entropy of the pairs on short sequences.

Mode `pir` measures something else than uncertainty: the **predictive
information rate** (PIR) of Abdallah & Plumbley (2009), H(P²) − H(P), P the
matrix of the transitions estimated on the sequence. It is the information the
present brings about the future when the past is known. It is 0 for a
perfectly predictable sequence (`abcabc…`) as for a random one, and maximal
between the two: a measure of the "interest" of a sequence, between
repetition and noise. The states are weighted by the stationary distribution
of P, as in Abdallah & Plumbley, which makes the PIR always positive or zero;
the row of a symbol never followed by anything (seen only at the end) is
replaced by the frequencies of the symbols, as if the sequence started again.
See also
[`information-dynamics`](#information-dynamics-seq-key-measure-alpha-forget-test),
the same information, event by event.

`:window` and `:step` follow the evolution of the entropy along the sequence:
the entropy of each window is returned, in a list. They are described as for
the filters (see the windows, in 1.2); by default, `:step` is `1.0`, windows
end to end, and a smaller `:step` gives sliding windows that overlap.
`:test` is the identity of the elements (`#'equalp` by default). The result
is always a float (or a list of floats).

```lisp
(entropy '(a a a a))                           ;=> 0.0
(entropy '(a b a b))                           ;=> 1.0
(entropy '(a b c d))                           ;=> 2.0
(entropy '(a b a c) :mode :shannon-n)          ;=> 0.9463947
(entropy '(a b a b a b) :mode :conditional)    ;=> 0.0
(entropy '(a a b b) :mode :conditional)        ;=> 0.66666675
(entropy '(a b a b a b) :mode :cond-sh)        ;=> 0.5141604
(entropy '(a b c a b c a b c) :mode :pir)      ;=> 0.0   ; predictable
(entropy '(a b a c a d a e f g h a b a c a k a m n o) :mode :pir)
;=> 0.489035
(entropy '(a b a b a a a a) :window 1/4)       ;=> (1.0 1.0 0.0 0.0)
(entropy '(a b a b a a a a) :window 4 :step 1/2)
;=> (1.0 0.8112781 0.0)   ; abab, abaa, aaaa
```

#### `self-info (data elt &optional test)`

Self-information of an element: −log₂ of its frequency in `data`, `nil` if
the element is absent (its information is infinite) or `data` is empty. The
element may be of any kind; `test` is the identity of elements (`#'equalp`
by default). With `elt` = `nil`, gives every element, from the most to the
least informative (equal amounts in their order of first appearance).

```lisp
(self-info '(a b a c) 'a)    ;=> 1.0
(self-info '(a b a c) nil)   ;=> ((B 2.0) (C 2.0) (A 1.0))
```

#### `inner-dynamic (seq &optional test)`

A kind of inner dynamic of the distribution of the symbols (marks) in a
sequence, computed by integrating the contrast/mark analysis: novelty of the
marks and their echoes in the sequence, one value for each element.
Rewritten from Paolo Aralla's "energy profile" (cf. also Baboni-Schilingi,
Giacomo Platini). Experimental. `test` is the identity of the elements
(`#'equalp` by default).

It computes Aralla's *Energy-profile* (Aralla 2002, section 5): the absolute
value of the derivative of the absolute value of his *New/Old-Analysis*
(section 3), which weights the order of entry of the events given by the
contrast matrix. The results reproduce the worked examples of the paper; for
instance `(inner-dynamic '(a b c b a))` gives `(20 13 11 10 29)`, as in its
example 9. The values of the silences that frame the sequence are not
returned.

```lisp
(inner-dynamic '(a b a c a d a e))   ;=> (34 24 25 125 17 145 10 154)
```

#### `information-dynamics (seq &key measure alpha forget test)`

The information dynamics of a sequence, event by event, for a listener that
learns it while listening (Abdallah & Plumbley 2009). The listener follows the
sequence with a first-order Markov model that it learns as it goes: at each
element x, after z, it measures with the model learnt so far, then learns the
transition from z to x. One value per element, in bits, according to
`:measure` (a symbol of any package, a keyword or a string):

- `surprise` (default): −log₂ p(x|z), the surprise of x after z;
- `uncertainty`: the entropy of the prediction made after z, before x;
- `predictive-info`: KL(p(Y|x) ‖ p(Y|z)), what x tells about the next
  element Y;
- `all`: the list (surprise uncertainty predictive-info) of each element.

The first element has no value (`nil`): nothing precedes it. The listener
knows the alphabet of the sequence from the start: a new element has the
surprise log₂ n, n the number of distinct elements. `:alpha` (1 by default)
smooths its probabilities: at the start, everything is possible; the smaller
it is, the more the listener trusts what it has heard. `:forget` (1 by
default, at most 1) multiplies its counts at each element: below 1, it
forgets little by little and adapts to changes. `:test` is the identity of the
elements (`#'equalp` by default).

It completes `inner-dynamic`, Aralla's energy profile, which is also one value
per element: `inner-dynamic` measures the novelty with respect to the whole
memory, the surprise the gap to a prediction. On the sequence of the example
below, `inner-dynamic` strongly marks the *return* of `a b` (3218), whereas
the surprise *falls* to 1 bit when the motif `a b a c` is recognized, then
rises above 6 bits on `k` and `m`, which break the motif.

```lisp
(information-dynamics '(a b a c a d a e f g h a b a c a k a m n o) :alpha 0.1)
;=> (NIL 3.5849626 3.5849626 4.4594316 3.5849626 4.9999995 3.5849626 5.3923173
;    3.5849626 3.5849626 3.5849626 3.5849626 2.2410078 1.0 2.4947643 1.0 6.1699247
;    3.5849626 6.357552 3.5849626 3.5849626)
(inner-dynamic '(a b a c a d a e f g h a b a c a k a m n o))
;=> (126 103 107 542 102 735 99 913 1204 78 64 3218 1034 40 153 30 4279 21 1318
;    7279 6)
(information-dynamics '(a b a c a b a c) :alpha 0.1 :measure :uncertainty)
;=> (NIL 1.5849626 1.5849626 0.7732284 1.5849626 1.2145405 0.7732284 1.0961392)
```

Reference: S. A. Abdallah & M. D. Plumbley, "Information Dynamics and the
Perception of Temporal Structure", in Mayor, Ruh & Plunkett (ed.),
*Connectionist Models of Behaviour and Cognition II*, World Scientific, 2009,
p. 179-190. The functions come from neuromuse (`src/maths.lisp`), which gives
the same values, in nats.

#### `graph-length (graph)`

The total length of a graph: the sum of the lengths of its edges. For the
minimum spanning tree of a set of objects (`graph-span`), it is a measure of
their diversity: the more the objects differ, the longer the tree. It thus
completes the measures of information of this section.

```lisp
(graph-length '((a b 1) (b c 2) (b d 1)))       ;=> 4
```

## 4. Reading and writing files

#### `read-text (file &key mode sep rem-test)`

Imports data from a text file into a list. Modes:

- `t` (*lines*, default): each line becomes a list of symbols or numbers,
  even a line of one word (`((1) (2) (3))` for one number per line); empty
  lines are ignored;
- `nil` (*flat*): one flat list of strings;
- `:charcode`: the segments of the file as lists of character codes (Unicode
  code points), for an analysis character by character.

Another mode is an error. UTF-8 files are read directly.

`:sep` is a string of separator characters, besides blanks (spaces,
tabulations, newlines), or `t` for the usual punctuation marks. With
`:charcode`, it may also be a list of characters or codes, or
`(:ignore c ...)` to separate at every character which is not a letter or a
digit (in any alphabet), except `c ...`. `:rem-test` is a predicate for words
to remove (e.g. words of less than four letters), in all the modes: it
receives the words as they are returned (symbols or numbers in lines mode,
where a line whose words are all removed gives `()`; strings in flat mode;
lists of codes with `:charcode`).

In lines mode, the words are read as Lisp symbols or numbers, with
`*read-eval*` false: the reader macro `#.` of a text file is never evaluated.
A word which cannot be read in this way (`#.(...)`, or signs such as `)` or
`#`) is kept as a string.

```lisp
;; alist.txt contains lines such as "0, 1 2;"
(read-text "alist.txt" :sep ",;")   ;=> ((0 1 2) (1 3 4) (2 5 6))
;; a file containing "été, ça" (two lines: "été," and "ça")
(read-text "words.txt" :mode :charcode :sep ",")   ;=> ((233 116 233) (231 97))
```

#### `write-list (list file &optional mode)`

Writes a list to a file, one element per line. Sub-lists are written without
parentheses, so `read-text` reads them back. Modes: `:lisp` writes the whole
list inside parentheses; `:coll` writes a Max `coll` file, one line
`index, data;` for each element, from index 0 (sub-lists are flattened,
numbers other than integers are written as decimals, symbols in lower case
for Max (unless their name has lower-case letters, such as `|Ab|`), and
strings, or symbols with spaces, commas or semicolons, are quoted).

```lisp
(write-list '((a b c) (1 2 3)) "out.txt")   ; out.txt: "A B C" / "1 2 3"
(read-text "out.txt")                       ;=> ((A B C) (1 2 3))
(write-list '((60 62 64) 72 (a b)) "notes.txt" :coll)
;; notes.txt: "0, 60 62 64;" / "1, 72;" / "2, a b;"
```

#### `display-list (list &optional recursive)`

Prints each element of a list on its own line, indented by depth.

#### `seq>plot (seq &key out dimension start duration low high width height mode labels)`

Draws a sequence, with characters to see its shape in the listener
(Emacs/SLIME) or in a terminal, for example through ssh, or in an SVG image,
without any other dependency. `seq` is a list of events sorted by time, each
a list `(time value₀ value₁ …)`. The time is drawn in x, proportionally
(columns stay empty where there is no event), and the value of the dimension
`:dimension` (0 by default, `(nth dimension (cdr event))`, a number) in y,
between its maximum (written above) and its minimum (written below); under
the plot are written the times of the beginning and of the end of the
window. With characters, each column marks all the events of its time span:
when there are more events than columns, it shows their whole range, and no
extremum is lost.

- `:out`: `nil` (by default) or `t` draws with characters in the listener; a
  stream, into this stream; a path (string or pathname) writes an SVG image
  in this file (of type `svg` when it has no type) and returns its name;
- `:start` and `:duration`: the window to draw, from the time `:start` (the
  first event by default), during `:duration` (until the last event by
  default);
- `:low` and `:high`: the bottom and the top of the plot, to zoom in y (the
  minimum and the maximum of the values by default); the values outside them
  are not drawn;
- `:width` and `:height`: the size of the plot, in characters (72 and 16 by
  default), or in pixels for SVG (720 and 240 by default);
- `:mode`: for SVG, `:line` (by default) joins the events, `:points` draws a
  point by event;
- `:labels`: `t` (by default) writes the top, the bottom, and the times
  of the beginning and of the end of the window; `nil` leaves the plot alone.

An event that is not a list, a time or a value that is not a number, a
window without events, a bound `:low` or `:high` that is not a number, a
bottom above the top, or another `:mode` are errors.

```lisp
(seq>plot '((0 60) (1 62) (2 64) (3 62) (5 67) (6 65) (7 64) (8 60))
          :width 18 :height 5)
```
```
67
           *      
             *    
    *          *  
  *   *           
*                *
60
0                8
```

```lisp
(seq>plot '((0 60 0.2) (1 62 0.8) (2 64 0.5) (3 62 0.9))
          :dimension 1 :width 8 :height 3)
```
```
0.9
  *    *
     *  
*       
0.2
0      3
```

```lisp
(seq>plot '((0 60) (1 62) (2 64) (3 62) (5 67) (6 65) (7 64) (8 60))
          :out "doc/pictures/seq-plot.svg")
;=> "doc/pictures/seq-plot.svg"
```

![The sequence, in SVG](pictures/seq-plot.svg)

`seq` may also be a list of numbers, a flow described by a single value (as
for `class-num :1d-centroids`): each number is drawn at its rank, taken as
time, and a `nil` is a missing value, left empty (the SVG line is broken
there).

```lisp
(seq>plot '(60 62 64 nil nil 67 65 64 60) :width 18 :height 5)
```
```




67
           *      
             *    
    *          *  
  *               
*                *
60
0                8
```

#### `seq>abc (seq &key out title rhythm unit)`

Writes a sequence of notes in the [ABC notation](https://abcnotation.com/), a
text format read by many programs (abcm2ps, EasyABC, MuseScore with a
plugin…), to see it as a score or to listen to it. `seq` is a list of MIDI
notes (60 is middle C); a note that is not an integer is rounded to the
semitone, a list of notes is a chord, and a `nil` is a rest. Consecutive
equal notes or chords make one. The accidentals are sharps, with naturals
where needed (in ABC, an accidental lasts until the end of the bar, here of
the tune). There is no meter (`M:none`), so no bar line.

- `:out`: `nil` (by default) returns the ABC text; `t` prints it in the
  listener; a stream receives it; a path (string or pathname) writes it in
  this file and returns its name;
- `:title`: the title of the tune (`T:`, "refrains" by default);
- `:rhythm`: `nil` (by default), no rhythm: each note without length; `t`,
  each note lasts its number of positions divided by `:unit` (1 by default),
  in sixteenths (`L:1/16`).

A value that is neither a number, nor a list of numbers, nor `nil` is an
error.

```lisp
(seq>abc '(60 62 64 64 nil 66 65 72 48))
;=> "X:1
;    T:refrains
;    M:none
;    L:1/4
;    K:C
;    C D E z ^F =F c C,
;    "
(seq>abc '(60 60 60 60 62 nil nil) :rhythm t)   ; ... C4 D z2
(seq>abc '((60 64) (64 60) 62))                 ; ... [CE] D
```

A quantized sequence (by `class-num` or `filt-quantize`) thus becomes a
melody: see the example [Quantizing an F0: *Hìndèhú*](examples/hindehu.md).

#### `seq>ly (seq &key out title rhythm unit)`

Writes a sequence of notes for [LilyPond](https://lilypond.org/), to the
quarter tone, and can make a score of it (SVG, PDF or PNG). `seq` is a list of
MIDI notes (60 is middle C, `c'`), a list of notes being a chord and a `nil` a
rest; each note is rounded to the quarter tone, not to the semitone: a
quarter tone higher is written `ih` (74.5 is `dih''`, a D a quarter tone
higher). This is useful for a scale that is not tempered. Consecutive equal
notes or chords make one. There is no meter (`\cadenzaOn`), so no bar line;
an accidental is written on each note.

- `:out`: `nil` (by default) returns the LilyPond text; `t` prints it in the
  listener; a stream receives it; a path (string or pathname) writes the text
  in a file of type `ly` and, unless the type is `ly`, runs `lilypond` to make
  the score in the format of the type (`svg`, `pdf` or `png`), cropped to the
  music (an SVG on a white background), and returns its name. If `lilypond`
  cannot be run, the `.ly` file is still written, and an error says so;
  another type is an error;
- `:title`: the title of the score ("refrains" by default);
- `:rhythm`: `nil` (by default), no rhythm: each note a quarter note, without
  stem; `t`, each note lasts its number of positions divided by `:unit` (1 by
  default), in sixteenths, in tied values where needed (9 sixteenths:
  `2~ 16`).

```lisp
(seq>ly '(60 62 64 nil 74.5))
;=> "... c'4 d'4 e'4 r4 dih''4 ..."
(seq>ly '(60 60 60 60 60 60 60 60 60 62) :rhythm t)   ; ... c'2~ c'16 d'16
(seq>ly melody :out "score.svg")                       ; score.ly and score.svg
```

`lilypond` is needed only for the score; refrains does not depend on it. See
the example [Quantizing an F0: *Hìndèhú*](examples/hindehu.md).

#### `graph>dot (graph &key out dis scale shape legend overlap invert)`

Draws an undirected graph in the **dot** format.

Drawing large graphs automatically, in a readable and pleasant way, is a
complex problem and still a research subject. The dot language describes
graphs (directed or not) in text files (`.dot`); it is used by several free
programs on all platforms.

`neato` (Stephen C. North, AT&T labs) draws undirected graphs. It is based on
a physical model that iteratively looks for stable or metastable equilibria
between forces attached to the nodes (cf. Kamada & Kawai, *Information
Processing Letters* 31:1, 1989). The computation can be long and, as its
initial state is random, the drawing may differ from one run to the next.
neato can write png, gif or svg files; svg is preferable for large graphs.
neato is part of [Graphviz](https://graphviz.org/)
([neato guide](https://graphviz.org/pdf/neatoguide.pdf)).

Arguments:

- `:out`: `nil` (by default) or `t` prints the dot text to the listener; a
  stream writes to it; a pathname writes a `.dot` file and, unless its type is
  `dot`, also runs `neato` to make the image in the format of its type (`svg`,
  `pdf`, `png`, `gif`..., `png` without type). If `neato` cannot be run, the
  `.dot` file is still written, and an error says so.
- `:dis`: how much the drawing may distort the lengths (0.0–1.0), passed to
  `neato` as the `w` attribute of the edges.
- `:scale`: scale of the shortest edge, for drawing the edges of length 0
  (a number; `t` is 1, `nil` 0.2).
- `:shape`: node shape (a Graphviz shape name such as `"ellipse"`,
  `"plaintext"`, `"point"`), or a list of two shapes: ordinary nodes, and
  nodes joined by zero-length edges.
- `:legend`: label the edges with their lengths (`t` by default).
- `:overlap`: `t` (by default) lets the nodes overlap; `nil` makes `neato`
  move them apart (graph attribute `overlap=false`), useful when the lengths
  are short compared with the names of the nodes, such as distances from 0
  to 1; a string is the value of the Graphviz `overlap` attribute
  (`"scale"`, `"prism"`…).
- `:invert`: `t` draws white on black instead of black on white (`nil` by
  default); the edges of length 0 are then light blue.

Edges of length 0 are drawn in blue, with the length of the shortest other
edge times `:scale` (or `:scale` if all the edges have length 0).

```lisp
(graph>dot '((a b 1) (a c 2) (b d 0)) :out "/tmp/graph.png")
;=> "/tmp/graph.png"     ; writes /tmp/graph.dot and /tmp/graph.png
```

The dot file can also be drawn by hand: `neato -Tpng graph.dot -o graph.png`.

#### `dendrogram>dot (dendrogram &key out width step invert)`

Draws a dendrogram, as returned by `graph-dendrogram`
(`(distance tree-a tree-b)`), or a list of dendrograms (for a graph not
connected). The leaves are on the left, one by line, in the order of the
dendrogram; each fusion is placed at the abscissa of its distance, and a
scale of the distances, graduated by 1, 2 or 5 times a power of 10, is drawn
under the leaves. The dot file gives the position of each point: it is drawn
with `neato -n2`.

- `:out`: as for `graph>dot`, `nil` (by default) or `t` prints the dot text, a
  stream is written into, and a path writes a `.dot` file and, unless its type
  is `dot`, runs `neato -n2` to make the image in the format of its type (`png`
  without type).
- `:width`: width of the scale, in points (700 by default).
- `:step`: space between two leaves, in points (16 by default).
- `:invert`: `t` draws white on black (`nil` by default).

```lisp
(dendrogram>dot (nth-value 1 (graph-dendrogram *m*)) :out "/tmp/dendrogram.png")
;=> "/tmp/dendrogram.png"   ; writes /tmp/dendrogram.dot and .png
```

The dot file can also be drawn by hand:
`neato -n2 -Tpng dendrogram.dot -o dendrogram.png`.

## 5. Examples

Examples of use of refrains are gathered in [examples.md](examples.md):
the function trees of refrains, computed with refrains, and the analyses by
Frédéric Voisin (contrastive analysis, *Zoboko*, delineations of a text,
fundamental frequency, sonogram of the black redstart).

## References

### Contrastive analysis, Morphologie and refrains

- Aralla, Paolo, « Analisi morfologica. Un modello matematico per descrivere
  la relazione fra struttura morfologica del messaggio, attività
  mnemonico-percettiva e risposta psichica », *Prisma 01*, Euresis Edizioni,
  2002 ([« Analysi morfologica, de Paolo Aralla »](https://fredvoisin.com/articles/264-analysi-morfologica-de-paolo-aralla.html)).
- Baboni-Schilingi, Jacopo & Voisin, Frédéric, *Morphologie*, Ircam Forum
  documentation, Paris, Ircam, 1997; 3rd edition, 1999
  ([Morphologie-2-Doc.pdf](http://support.ircam.fr/docs/om-libraries/old/Morphologie-2-Doc.pdf)).
- Voisin, Frédéric, « Morphologie et l'analyse musicale », in *Morphologie:
  an OpenMusic Library*, Ircam Forum documentation, Paris, 1997.
- Voisin, Frédéric & Meier, Robin, « On Analytical vs. Schizophrenic
  Procedures for Computing Music », *Contemporary Music Review* 28(2), 2009,
  pp. 205–219, doi:[10.1080/07494460903322489](https://doi.org/10.1080/07494460903322489).
- Voisin, Frédéric, « Dissemblance et espaces compositionnels », *Actes des
  Journées d'Informatique Musicale (JIM 2011)*, Saint-Étienne, 2011,
  pp. 191–197 (HAL [hal-01612263](https://hal.science/hal-01612263v1)).
- Voisin, Frédéric, « De la brousse dans les synthés », in P. Criton &
  J.-M. Chouvel (eds.), *Gilles Deleuze : la pensée-musique*, Paris, CDMC,
  2015, pp. 231–240 (HAL [hal-01611947](https://hal.science/hal-01611947v1)).

### Musicology, semiology and ethnomusicology

- Arom, Simha, *Polyphonies et polyrythmies instrumentales d'Afrique
  centrale*, Paris, Selaf, 1985 (the *Zoboko* example).
- Dehoux, V., Fürniss, S., Le Bomin, S., Olivier, E., Rivière, H. et al.
  (eds.), *Ndroje Balendro. Musiques, terrains et disciplines. Textes offerts
  à Simha Arom*, Paris, Peeters-SELAF, 1995.
- Molino, Jean, *Le singe musicien : sémiologie et anthropologie de la
  musique*, preceded by *Introduction à l'œuvre musicologique de Jean
  Molino*, ed. Jean-Jacques Nattiez with Jonathan Goldman, Arles, Actes Sud /
  INA, 2009.
- Nattiez, Jean-Jacques, *Musicologie générale et sémiologie*, Paris,
  Christian Bourgois, coll. « Musique/Passé/Présent », 1987.
- Olivier, Emmanuelle & Rivière, Hervé, « Reflections on Musical
  Categorization », *Ethnomusicology* 45(3), 2001, pp. 480–488.
- Olivier, Emmanuelle, « Musical Categorization: From Cognition to Action »,
  in M. Mans, *Living in Worlds of Music*, Springer, 2009, pp. 63 sq.,
  doi:[10.1007/978-90-481-2706-1_3](https://doi.org/10.1007/978-90-481-2706-1_3).
- Ruwet, Nicolas, *Langage, musique, poésie*, Paris, Seuil, 1972.
- Voisin, Frédéric & Arom, Simha, « Theory and Technology in African Music »,
  in R. M. Stone (ed.), *The Garland Encyclopedia of World Music*, vol. 1,
  *Africa*, New York, Garland, 1998, pp. 254–270.

### Philosophy and theory

- Deleuze, Gilles, *Différence et répétition*, Paris, PUF, 1968.
- Deleuze, Gilles & Guattari, Félix, *Mille plateaux*, Paris, Minuit, 1980.
- Derrida, Jacques, *La différance – de la philosophie*, 1972; *L'animal que
  donc je suis*, 2004.
- Leroi-Gourhan, André, *Le geste et la parole*, Paris, Albin Michel, vol. 1,
  1964; vol. 2, 1965.
- Thom, René, *Stabilité structurelle et morphogénèse : essai d'une théorie
  générale des modèles*, 2nd ed., Paris, InterÉditions, 1977.

### Algorithms

- Benzécri, Jean-Paul et al., *L'Analyse des données*, vol. 1: *La
  Taxinomie*, Paris, Dunod, 1973 (agglomerative hierarchical classification,
  `graph-dendrogram`).
- Diday, E. et al., *Éléments d'analyse de données*, Paris, Dunod, 1982
  (dynamic clouds, `class-num`; Ward's criterion; earlier spanning tree).
- Fink & Gandhi, "Important extrema in time series", *Conference on Systems,
  Man and Cybernetics*, 2007 (`exsample :major-extrema`).
- Hetland, "A survey of recent methods for efficient retrieval of similar time
  sequences", in *Data Mining in Time Series Databases*, vol. 57, 2004.
- Kamada & Kawai, *Information Processing Letters* 31(1), 1989 (neato,
  `graph>dot`).
- Lance, G. N. & Williams, W. T., "A general theory of classificatory
  sorting strategies. 1. Hierarchical systems", *The Computer Journal* 9(4),
  1967, pp. 373–380 (`graph-dendrogram`).
- Perng, Parker & Leung, "Representing time series by landmarks",
  *Conference on Information and Knowledge Management*, 1999
  (`exsample :landmarks`).
- Ward, Joe H., "Hierarchical grouping to optimize an objective function",
  *Journal of the American Statistical Association* 58(301), 1963,
  pp. 236–244 (`graph-dendrogram :linkage :ward`).

## List of functions

The list of the 59 exported functions, with their arguments and docstrings, is
in [refrains-functions.md](refrains-functions.md).

Two minimum spanning trees link these functions by their names and by their
documentation, with their dendrograms, computed with refrains by
[refrains-trees.lisp](lisp/refrains-trees.lisp): see
[Function trees](refrains-functions.md#function-trees).

## Notes for the update

- **Language**: the French version ([refrains.fr.md](refrains.fr.md))
  is the reference; this English version is to be updated from it.
- **Behaviour**: several results differ from the versions of fv-morphologie
  before 0.2.0 (`read-text`,
  filters, `graph-span` with Kruskal, `graph-path` with Dijkstra, nodes
  compared with `equal`, `class-num`, `class-sym`, `histogram`…): see
  [CHANGELOG.md](../CHANGELOG.md).
- **Entropy windows**: the legacy doc describes sliding windows with 50 %
  overlap (size 2L/n), which the code did not offer; `:window` and `:step`
  now give them, for instance `(entropy d :window 1/4 :step 1/2)`.
- **The examples** ([examples.md](examples.md)) are still to be converted
  into Common Lisp examples, except the function trees.
- **Contrastive analysis**: Frédéric Voisin, *L'analyse musicale contrastive*,
  cited by Aralla (2002) as published in *Prisma 01*, is still to be found and
  added to the references.
- **Figures**: `1-Transcription/span-tree.bmp` (a spanning tree drawn with
  neato) is not used yet.

---

This documentation is licensed under the
[Creative Commons Attribution 4.0 International License (CC BY 4.0)](LICENSE).
The refrains code is licensed under GPL-3.0-only; the Lisp files of
[doc/lisp/](lisp/README.md), examples of this documentation, are licensed
under CC BY 4.0.
