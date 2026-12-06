;;;; This file is part of refrains.
;;;; Copyright (C) 1992-2026 Frederic Voisin
;;;;
;;;; refrains is derived from fv-morphologie
;;;; (https://github.com/FredVoisin/fv-morphologie), itself derived from
;;;; Morphologie (https://github.com/openmusic-project/Morphologie), released
;;;; under GPL-3.0.
;;;;
;;;; This program is free software: you can redistribute it and/or modify
;;;; it under the terms of the GNU General Public License version 3
;;;; as published by the Free Software Foundation.
;;;;
;;;; This program is distributed in the hope that it will be useful,
;;;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;;; GNU General Public License for more details.
;;;;
;;;; You should have received a copy of the GNU General Public License
;;;; along with this program.  If not, see <https://www.gnu.org/licenses/>.
;;;;
;;;; SPDX-License-Identifier: GPL-3.0-only

;;;; information.lisp
;;;;
;;;; Statistics and information: histograms, Shannon entropy, conditional
;;;; entropy, self-information.

(in-package :refrains)

;;;
;; stats

(defun histogramme (data &key (test #'equalp) (thes nil))
  "The list of (element count) of data, for the different elements (or those of thes): sorted by
increasing value for numbers, else by decreasing count, elements of equal count in their order of
first appearance (in data, or in thes)."
  (let ((histo (if thes
                   (mapcar #'(lambda (c) (list c (count-if #'(lambda (x) (funcall test c x)) data))) thes)
                   (frequencies data test))))
    (if (every #'numberp (mapcar #'first histo))
        (stable-sort histo #'< :key #'car)
        (stable-sort histo #'> :key #'cadr))))

;;;
;; info theory

(defun counts-entropy (counts base &optional (total (reduce #'+ counts)))
  "The Shannon entropy, in base base, of the distribution given by the counts, the probabilities being
the counts divided by total (their sum by default); the counts of 0 are ignored."
  ;; (- 0 x) and not (- x): 0.0 for a single element, not -0.0
  (- 0 (reduce #'+ (mapcar #'(lambda (c) (if (zerop c) 0 (let ((p (/ c total))) (* p (log p base)))))
                           counts))))

(defun successive-pairs (data)
  "The list of the pairs (x y) of successive elements of the sequence data."
  (loop for tail on (coerce data 'list)
        while (cdr tail)
        collect (list (first tail) (second tail))))

(defun pair-test (test)
  "The identity of two pairs: test on their first elements and on their second elements."
  #'(lambda (p q) (and (funcall test (first p) (first q)) (funcall test (second p) (second q)))))

(defun e-shannon (data &optional (base nil) (test #'equalp))
  "The Shannon entropy of data, in base base (nil: the number of distinct elements, at least 2):
from 0 to (log n base) for n distinct elements."
  (let ((counts (mapcar #'second (frequencies data test))))
    (counts-entropy counts (or base (max 2 (length counts))))))

(defun kind-of-entropie-conditionnelle (data &optional (base nil) (test #'equalp))
  "The entropy of the pairs of successive elements of data divided by 2 (a logarithm in base n^2, n the
number of distinct elements, or base^2), the probabilities of the pairs being divided by the length of data
(not by the number of pairs). Experimental: see the mode cond-sh of entropy."
  (let ((b (or base (max 2 (length (frequencies data test))))))
    (counts-entropy (mapcar #'second (frequencies (successive-pairs data) (pair-test test)))
                    (* b b)
                    (length data))))

(defun conditional-entropy (data &optional (base 2) (test #'equalp))
  "The conditional entropy H(x(t+1) | x(t)) of the sequence data: the uncertainty on an element knowing the
previous one, H(pairs) - H(first elements of the pairs), over the pairs of successive elements.
0 when each element determines the next one (a periodic sequence), up to the entropy of the elements
when the successions are random."
  (let ((pairs (successive-pairs data)))
    (if (null pairs)
        0
        (- (counts-entropy (mapcar #'second (frequencies pairs (pair-test test))) base)
           (counts-entropy (mapcar #'second (frequencies (mapcar #'first pairs) test)) base)))))

(defun self-information (data elt &optional (test #'equalp))
  "Amount of information of the element elt in data: -log2 of its frequency, nil if it is absent from data
(the information is infinite) or if data is empty. Element elt may be of any kind (symbol, number,
string, list...). If elt is null, the amount of information of each element of data, sorted in decreasing
order (equal amounts in the order of first appearance)."
  (let ((test (or test #'equalp))
        (n (length data)))
    (flet ((info (count) (- 0 (log (/ count n) 2))))
      (if elt
          (let ((count (count-if #'(lambda (x) (funcall test x elt)) data)))
            (unless (zerop count) (info count)))
          (stable-sort (mapcar #'(lambda (f) (list (first f) (info (second f)))) (frequencies data test))
                       #'> :key #'second)))))

;;;
;; information dynamics (Abdallah & Plumbley 2009)
;;
;; S. A. Abdallah & M. D. Plumbley, "Information Dynamics and the Perception of
;; Temporal Structure", in Mayor, Ruh & Plunkett (ed.), Connectionist Models of
;; Behaviour and Cognition II, World Scientific, 2009, p. 179-190.
;; Ported from neuromuse (src/maths.lisp, "Dynamique de l'information"), with the
;; conventions of refrains: bits by default, any test, the elements numbered by
;; renum. A listener follows a sequence with a first-order Markov model that it
;; learns while listening; at each event x, after z:
;;   uncertainty        H(X|z), the entropy of its prediction;
;;   surprise           -log p(x|z);
;;   predictive info    KL(p(Y|x) || p(Y|z)), Y the next event: what x tells
;;                      about what follows.
;; For a whole sequence: the entropy rate H(P) and the predictive information
;; rate PIR = H(P^2) - H(P), 0 for a perfectly predictable sequence as for a
;; white noise, maximal between the two.

(defun markov-codes (data test)
  "The elements of data numbered 0..n-1 in their order of first appearance, and n."
  (let ((codes (mapcar #'1- (renum (coerce data 'list) test))))
    (values codes (if codes (1+ (reduce #'max codes)) 0))))

(defun transition-counts (codes n)
  "The n x n array of the counts of the transitions a -> b in the list codes."
  (let ((c (make-array (list n n) :initial-element 0)))
    (loop for (a b) on codes while b do (incf (aref c a b)))
    c))

(defun normalize-counts (counts &optional (alpha 0))
  "The probability distribution of the list counts, each count plus alpha
(Dirichlet smoothing); uniform if all are null."
  (let* ((c (mapcar #'(lambda (x) (+ x alpha)) counts))
         (s (reduce #'+ c)))
    (if (zerop s)
        (make-list (length c) :initial-element (/ 1.0 (length c)))
        (mapcar #'(lambda (x) (/ x (float s))) c))))

(defun array-row (m i)
  (loop for j below (array-dimension m 1) collect (aref m i j)))

(defun transition-probabilities (counts &optional (alpha 0))
  "P[a][b] = p(b|a), an n x n array, from the transition counts, smoothed by alpha."
  (let* ((n (array-dimension counts 0))
         (p (make-array (list n n))))
    (dotimes (a n p)
      (loop for x in (normalize-counts (array-row counts a) alpha)
            for b from 0 do (setf (aref p a b) x)))))

(defun distribution-entropy (distribution base)
  "The Shannon entropy of a list of probabilities, in base base."
  (- 0 (loop for p in distribution when (plusp p) sum (* p (log p base)))))

(defun state-weights (counts)
  "The weight of each state: the frequency of its outgoing transitions in counts
(the states of the pairs (z x) observed). A state never followed by anything,
such as a symbol seen only at the end, weighs 0: its row of P is not
estimated. With these weights, the entropy rate is the conditional entropy of
the sequence."
  (normalize-counts (loop for a below (array-dimension counts 0)
                          collect (reduce #'+ (array-row counts a)))))

(defun square-matrix (p)
  (let* ((n (array-dimension p 0))
         (q (make-array (list n n) :initial-element 0)))
    (dotimes (a n q)
      (dotimes (b n)
        (setf (aref q a b) (loop for y below n sum (* (aref p a y) (aref p y b))))))))

(defun weighted-entropy-rate (p weights base)
  "The sum over the states a of weights(a) H(P[a,.]), in base base."
  (loop for w in weights for a from 0
        sum (* w (distribution-entropy (array-row p a) base))))

(defun stationary-distribution (p &key (iterations 500))
  "The distribution pi such that pi = pi P: power iteration, from the uniform one,
of the lazy chain (P + I) / 2, which has the same stationary distribution but
converges also when P is periodic (a -> b or c -> a: the iteration of P itself
oscillates)."
  (let* ((n (array-dimension p 0))
         (pi* (make-list n :initial-element (/ 1.0 n))))
    (dotimes (k iterations pi*)
      (setf pi* (loop for b below n for pb in pi*
                      collect (* 0.5 (+ pb (loop for a below n for pa in pi* sum (* pa (aref p a b))))))))))

(defun fill-unobserved-rows (p counts codes)
  "P, its rows never observed in counts (a state never followed by anything, such as
a symbol seen only at the end) replaced by the frequencies of the symbols in codes:
the sequence starts again. Without this, such a row is uniform, and it depends on
the size of the alphabet."
  (let* ((n (array-dimension p 0))
         (freq (normalize-counts (loop for a below n collect (count a codes)))))
    (dotimes (a n p)
      (when (zerop (reduce #'+ (array-row counts a)))
        (loop for f in freq for b from 0 do (setf (aref p a b) f))))))

(defun markov-information (data &key (alpha 0) (test #'equalp) (base 2))
  "The entropy rate H(P) and the predictive information rate PIR = H(P^2) - H(P)
of the first-order Markov model P estimated on all of data (transitions smoothed
by alpha). Returns (values H PIR), in base base.
H weighs each state by the frequency of its outgoing transitions (state-weights):
it is the conditional entropy of data. The PIR weighs them by the stationary
distribution of P, as Abdallah & Plumbley, which makes it >= 0 (other weights give
negative values on short sequences); the rows of P never observed are first filled
by fill-unobserved-rows."
  (multiple-value-bind (codes n) (markov-codes data test)
    (if (< n 1)
        (values 0 0)
        (let* ((counts (transition-counts codes n))
               (p (transition-probabilities counts alpha))
               (h (weighted-entropy-rate p (state-weights counts) base))
               (q (fill-unobserved-rows (transition-probabilities counts alpha) counts codes))
               (pi* (stationary-distribution q)))
          (values h (max 0 (- (weighted-entropy-rate (square-matrix q) pi* base)
                              (weighted-entropy-rate q pi* base))))))))

;; the listener: the model learnt while listening, one event at a time

(defstruct (listener (:constructor %make-listener))
  size (alpha 1) (forget 1.0) counts previous)

(defun make-listener (size &key (alpha 1) (forget 1.0))
  "A listener of sequences of size symbols (0..size-1): alpha smooths its
probabilities (at the start, everything is possible), forget (<= 1) multiplies
its counts at each event (1: it forgets nothing; < 1: it adapts to changes)."
  (%make-listener :size size :alpha alpha :forget forget
                  :counts (make-array (list size size) :initial-element 0)))

(defun listener-hear (listener x &optional (base 2))
  "Presents the symbol x to the listener. Returns (values surprise uncertainty
predictive-information), in base base, measured with the model from BEFORE x,
then learns the transition. At the first symbol nothing is measurable: nil."
  (let ((z (listener-previous listener))
        (c (listener-counts listener))
        (n (listener-size listener)))
    (multiple-value-prog1
        (if (null z)
            (values nil nil nil)
            (let* ((p (transition-probabilities c (listener-alpha listener)))
                   (pz (array-row p z))
                   (px (array-row p x))
                   ;; p(Y|z) = sum_y p(y|z) p(Y|y): the prediction two steps ahead
                   (pyz (loop for b below n
                              collect (loop for y below n for py in pz sum (* py (aref p y b))))))
              (values (- 0 (log (max 1e-12 (nth x pz)) base))
                      (distribution-entropy pz base)
                      (loop for a in px for b in pyz
                            when (plusp a) sum (* a (log (/ a (max 1e-12 b)) base))))))
      (when (< (listener-forget listener) 1)
        (dotimes (i (array-total-size c))
          (setf (row-major-aref c i) (* (row-major-aref c i) (listener-forget listener)))))
      (when z (incf (aref c z x)))
      (setf (listener-previous listener) x))))

(defun information-dynamics-of (data &key (alpha 1) (forget 1.0) (test #'equalp) (base 2) size)
  "The information dynamics of data for a listener that learns it while
listening: for each element, the list (surprise uncertainty predictive-info),
nil for the first one. The listener knows the alphabet from the start: size
symbols, by default the number of distinct elements of data (a new symbol then
has the surprise log(size), not an infinite one). Returns also the listener."
  (multiple-value-bind (codes n) (markov-codes data test)
    (let ((l (make-listener (max 1 (or size n)) :alpha alpha :forget forget)))
      (values (loop for x in codes
                    collect (multiple-value-bind (s u i) (listener-hear l x base)
                              (and s (list s u i))))
              l))))
