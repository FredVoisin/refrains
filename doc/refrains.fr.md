# refrains

**Outils pour la description et l'étude morphologique de transcriptions musicales.**
Version Common Lisp.

Frédéric Voisin, 2026.

> Ce document est la version de référence de la documentation. Tous les exemples ont été exécutés avec SBCL. Les points restant
> à mettre à jour sont listés à la fin, dans les [Notes pour la mise à jour](#notes-pour-la-mise-à-jour).
> refrains est la continuation de [fv-morphologie](https://github.com/FredVoisin/fv-morphologie).
> Les fonctions, avec leurs arguments et leur documentation, sont listées dans
> [refrains-fonctions.fr.md](refrains-fonctions.fr.md) ; des exemples
> d'utilisation sont réunis dans [exemples.md](exemples.md).
> In English, see: [refrains.md](refrains.md).

## Sommaire

- [Présentation](#présentation)
  - [Historique et cadre théorique](#historique-et-cadre-théorique)
  - [Remerciements](#remerciements)
- [Installation et chargement](#installation-et-chargement)
- [Menu](#menu)
- [1. Transcription](#1-transcription)
  - [1.1 Transcoder](#11-transcoder)
  - [1.2 Filtrer](#12-filtrer)
  - [1.3 Délinéer : graphes](#13-délinéer--graphes)
  - [1.4 Interpoler](#14-interpoler)
- [2. Classification](#2-classification)
  - [2.1 Segmenter](#21-segmenter)
  - [2.2 Concaténer](#22-concaténer)
  - [2.3 Différencier](#23-différencier)
- [3. Évaluation](#3-évaluation)
  - [3.1 Énumérer](#31-énumérer)
  - [3.2 Comparer : distances et dissimilarités](#32-comparer--distances-et-dissimilarités)
  - [3.3 Quantifier : information, diversité](#33-quantifier--information-diversité)
- [4. Lecture et écriture de fichiers](#4-lecture-et-écriture-de-fichiers)
- [5. Exemples](#5-exemples)
- [Références](#références)
- [Liste des fonctions](#liste-des-fonctions)
- [Notes pour la mise à jour](#notes-pour-la-mise-à-jour)

## Présentation

refrains est une collection d'outils pour l'analyse d'énoncés musicaux
représentés par des suites de symboles (notations, transcriptions,
représentations symboliques ou numériques, etc.) : segmentation, recherche de
motifs et de traits saillants, reconnaissance de « formes » musicales,
comparaison de structures, classification automatique…

Comme en Lisp, un objet ou une séquence musicale est représenté ou décrit ici
par des **listes**, structurées ou non, de manière plus ou moins explicitée par
leur contexte. Par convention, une séquence musicale ou une suite de symboles
est une liste ordonnée qui commence, à gauche, par l'élément le plus ancien.
Par exemple, la liste `(60 65 70 72)` peut représenter, selon l'analyse, les
notes do fa si♭ do (standard MIDI), un accord de quatre notes (arbitrairement
du grave à l'aigu), une variation d'intensité, etc.

Les opérations d'analyse sont regroupées en trois familles, qui forment la
structure du menu : **transcription**, **classification**, **évaluation**. Ce
regroupement résulte lui-même d'une analyse, avec refrains, du champ
sémantique couvert par ces opérations (cf. les délinéations conservées dans
[fv-morphologie](https://github.com/FredVoisin/fv-morphologie)) :

![Arbre de recouvrement minimal des verbes qui nomment les opérations d'analyse](pictures/morpho-processes.png)

*Les opérations de refrains : arbre de recouvrement minimal des verbes
qui les nomment, tracé avec `graph-span` et `graph>dot` (cf. Voisin, « De la
brousse dans les synthés », in P. Criton & J.-M. Chouvel (éd.), *Gilles
Deleuze : la pensée-musique*, CDMC, 2015).*

### Historique et cadre théorique

#### Analyse musicale et ethnomusicologie

La partie analytique de refrains repose, à l'origine, sur une analyse dite « contrastive », une
méthode d'analyse musicale expérimentée dès 1992 au
département d'ethnomusicologie du LACITO (Langues et civilisations à tradition
orale, CNRS), dirigé par Simha Arom. Elle est donc née dans un laboratoire où
l'ethnomusicologie côtoyait la linguistique des langues de tradition orale, et
où l'analyse des musiques empruntait volontiers ses procédures à celle des
langues : recherche des unités pertinentes, commutation, mise au jour d'un
système sous-jacent aux réalisations. Elle a été expérimentée avec des chants de
trois communautés : les Wayana (avec Hervé Rivière), les Bochimans Ju|'hoansi
de Namibie (avec Emmanuelle Olivier) et les Inuit d'Ammassalik, au Groenland,
ces derniers à partir d'enregistrements réalisés en 1935 par Paul-Émile Victor
et Robert Gessain (avec Frédéric Voisin).

#### Filiations : linguistique structurale et sémiologie de la musique

L'« analyse contrastive » se voulait être une systématisation et une généralisation de
l'*analyse paradigmatique* de Nicolas Ruwet (Ruwet 1972), qui transposait à la
musique les méthodes de la linguistique structurale et faisait de la
répétition le critère premier de la segmentation. Elle s'inscrit dans la
lignée de la sémiologie musicale de Jean Molino et de Jean-Jacques Nattiez
(Nattiez 1987 ; Molino 2009). Dans le cadre de leur tripartition, l'analyse
porte sur le *niveau neutre*, la trace matérielle, ici la transcription ; elle
se veut en cela agnostique. Mais ses critères peuvent provenir des niveaux
*poïétique* (la production) ou *esthésique* (la perception), comme nous
l'avons expérimenté au sein du groupe de recherche. Les outils s'appliquent
donc aux expressions telles qu'elles sont transcrites : le choix du niveau
sémiologique et la pertinence de la transcription, autrement dit de
l'**encodage**, sont laissés au musicologue ou au compositeur, même si les
outils permettent de les mettre à l'épreuve.

Elle extrait et décrit les structures de suites de symboles arbitraires
(d'abord des mélodies) selon un critère unique : la répétition d'un contraste,
ou *marque*. Le terme rejoint le *trait distinctif* de la phonologie
structurale, ce qui fait différence. Chaque symbole d'une séquence ouvre des
segments, et les répétitions de ces segments donnent une structure (voir
[`mark-structure`](#mark-structure-seq-out-key-diss-rem-loc-dup-test)). Des
segments qui ne sont pas strictement identiques peuvent être comparés au moyen
de la distance d'édition : la répétition admet alors la différence.

#### Formalisation : de Patchwork à Morphologie (1994–1999)

Sa formalisation informatique s'est faite d'abord à la main, vers 1994
par Frédéric Voisin dans l'environnement de composition assistée par ordinateur Patchwork (Mikael
Laurson, Ircam), puis en Lisp. En 1997, à l'Ircam, elle est devenue la partie
analytique de *Morphologie*, librairie pour OpenMusic écrite avec le compositeur Jacopo
Baboni-Schilingi, où elle s'est alliée à ses procédés génératifs
(Baboni-Schilingi & Voisin 1997, 1999 ; Voisin 1997). Morphologie a ensuite
été portée dans PWGL (Académie Sibelius), et son code original est toujours
maintenu pour OpenMusic 6 et 7
(<https://github.com/openmusic-project/Morphologie>).

Le terme de *morphologie* s'inspire d'abord de l'idée de morphogenèse de René
Thom (Thom 1977). La morphologie musicale est entendue ici comme *l'étude de
formes d'expressions musicales transcrites* — écritures ou transcriptions de
phénomènes sonores, mais aussi gestes musicaux, voire chorégraphiques (cf.
[LabanOnLisp](https://github.com/FredVoisin/LabanOnLisp)) — et comme une
extension de l'analyse paradigmatique, dont l'un des principaux objets est
d'expliciter les critères de segmentation et de ressemblance des motifs
musicaux.

Le principe de contraste a été étendu en ceux de *nouveauté*
(*New/Old-Analysis*) et d'*énergie* (*Energy-profile*), une énergie qui
résulte du cumul progressif des contrastes (Paolo Aralla, à partir de
l'analyse de partitions de Bach, Beethoven et Webern avec Morphologie ;
Aralla 2002). Ce développement est repris ici dans la fonction
[`inner-dynamic`](#inner-dynamic-seq-optional-test).

#### De fv-morphologie à refrains (2007–2026)

La présente librairie a été commencée en 2007, sous le nom de
*fv-morphologie*, pour l'enseignement de l'informatique musicale
(Conservatoire de Montbéliard, 2007–2012), notamment pour en développer les
principes de manière plus explicite. Réécriture de la partie analytique
de Morphologie, elle reprend le code consacré à l'analyse et à la
classification de données. Portée en Common Lisp standard en 2026,
elle prend le nom de *refrains*.

Aux sources précédentes s'ajoutent alors d'autres concepts, venus d'André
Leroi-Gourhan (la *chaîne opératoire* du façonnage des outils ;
Leroi-Gourhan 1964–1965), et des principes empruntés à la morphologie
mathématique, à l'informatique, à la théorie de l'information et à la théorie
des graphes, adaptés à l'analyse musicale. La terminologie évite les termes
musicaux fortement connotés et a été choisie pour être équivalente en français
et en anglais.

Ce code met en œuvre les notions de marque, de dissemblance et de structure.
Leurs critères (ce qui vaut comme identique, ce qui fait contraste, à partir de
quel seuil ou critère deux segments sont tenus pour les mêmes) ne sont pas figés : ce
sont des fonctions Lisp, passées en argument, que l'analyste peut (re)définir
à volonté. Le « point de vue » de l'analyse est ainsi lui-même exprimé en
Lisp, et peut être mis à l'épreuve.

#### Répétition du non-même : pourquoi « refrains »

Le nom résume ce qui relie ces différentes traditions : une répétition du (non-)même.

- En ethnomusicologie, Simha Arom montre que les polyphonies d'Afrique
  centrale reposent sur un *modèle* que les musiciens ne jouent jamais tel
  quel, mais réalisent par des variations périodiques (*ostinato* à
  variations ; Arom 1985, trad. angl. 1991).
- Dans les études culturelles, James A. Snead oppose la répétition qui
  progresse à celle qui revient délibérément au point de départ, qu'il appelle
  *the cut* (Snead 1981).
- En philosophie, Gilles Deleuze pense la répétition comme production de
  différence, et non comme retour du même (Deleuze 1968). Avec Félix Guattari,
  il en fait un concept musical, la *ritournelle* (Deleuze & Guattari 1980),
  que la traduction anglaise de Brian Massumi rend par *refrain*
  (« Of the Refrain », 1987).

Le mot *refrain*, identique en français et en anglais, vient de l'ancien
français *refraindre*, du latin *refringere*, « briser » : ce qui revient en
rompant le cours du chant. D'autres concepts deleuziens sont mis en œuvre dans
la librairie : différenciation, machine, rhizome, signature (Deleuze 1968 ;
Deleuze & Guattari 1980).

#### Voir aussi

Sur fredvoisin.com :

- [« Présentation de l'analyse "contrastive" »](https://fredvoisin.com/articles/50-presentation-de-l-analyse-contrastive.html)
- [« Présentation de Morphologie »](https://fredvoisin.com/articles/28-presentation-de-morphologie.html)
- [« Autour d'une analyse de chants inuit »](https://fredvoisin.com/articles/20-autour-d-une-analyse-de-chants-inuit.html)
- [« Analyse contrastive en Scheme »](https://fredvoisin.com/articles/47-analyse-contrastive-en-scheme.html)
- [« cntrst-strct »](https://fredvoisin.com/articles/122-cntrst-strct.html)
- [« Analysi morfologica, de Paolo Aralla »](https://fredvoisin.com/articles/264-analysi-morfologica-de-paolo-aralla.html)
- [« Considération terminologiques »](https://fredvoisin.com/articles/188-consideration-terminologiques.html)
- [« Schizo-analyse et musicologie »](https://fredvoisin.com/articles/125-schizo-analyse-et-musicologie.html)
- [« Deux machines à musiquer »](https://fredvoisin.com/articles/178-deux-machines-a-musiquer.html) (colloque *Deleuze et la musique*, Saint-Étienne, 2011)
- [« Dissemblance et espaces compositionnels »](https://fredvoisin.com/articles/185-dissemblance-et-espaces-compositionnels.html) (JIM 2011)
- [« Arbres de recouvrement minimal de chants d'oiseaux »](https://fredvoisin.com/articles/186-arbres-de-recouvrement-minimal-de-chants-d-oiseaux.html) (30 mai 2011) : sur une même page, les arbres des chants de douze oiseaux (chouette effraie, hirondelles de fenêtre et rustique, mésanges, rouge-gorge…) ; voir aussi l'exemple du [rougequeue noir](exemples/rougequeue-noir.md)
- Ancienne page de documentation de fv-morphologie : [« fv-morphologie: documentation »](https://fredvoisin.com/articles/114-fv-morphologie-documentation.html)

Code original de Morphologie (~1995) : <https://github.com/openmusic-project/Morphologie>

### Remerciements

Je tiens à remercier [Hervé Rivière](https://lacito.cnrs.fr) et
[Emmanuelle Olivier](http://centregeorgsimmel.ehess.fr/en/membres/membres-statutaires/emmanuelle-olivier/)
(LACITO-CNRS), avec qui l'analyse contrastive a été conçue, ainsi que
[Jacopo Baboni-Schilingi](https://ressources.ircam.fr/en/composer/jacopo-baboni-schilingi),
[Giacomo Platini](https://www.villacomposers.org/composers/platini-giacomo-1967-gattinara.php),
[Paolo Aralla](https://www.milanomusica.org/archivio/artisti/paolo-aralla-1960/),
[Carlo Ciceri](https://ensemblevortex.com/members/composer/carlo-ciceri),
[Kilian Sprotte](http://kiliansprotte.de/lisp/),
[Julien Vincenot](https://brahms.ircam.fr/en/julien-vincenot),
[Mikael Laurson](http://www2.siba.fi/PWGL/) (« Mika »),
[Gérard Assayag](https://www.ircam.fr/person/gerard-assayag) et
[Carlos Agon](http://recherche.ircam.fr/equipes/repmus/Rapports/CarlosAgon98/index.html)
pour leurs contributions et nos échanges.

## Installation et chargement

La librairie est un système ASDF sans autre dépendance qu'ASDF/UIOP. Clonez
le dossier du projet, ou créez-en un lien symbolique, dans
`~/quicklisp/local-projects/` (ou `~/common-lisp/` pour ASDF seul), puis :

```lisp
(ql:quickload :refrains)      ; ou (asdf:load-system :refrains)
(in-package :refrains)
```

Tous les exemples ci-dessous sont évalués dans le paquet `:refrains`.

Le lien symbolique doit avoir un chemin absolu
(`ln -s /chemin/vers/refrains ~/quicklisp/local-projects/refrains`) : une
cible relative comme `ln -s refrains` crée un lien qui pointe sur lui-même.
Si le chargement signale `System "refrains" not found`, vérifiez le lien
(`ls -l ~/quicklisp/local-projects/refrains`), puis évaluez
`(ql:register-local-projects)` avant `(ql:quickload :refrains)` ; dans
Emacs/SLIME, un Lisp déjà lancé peut garder l'ancienne recherche : évaluez-y
ces formes, ou redémarrez-le (`M-x slime-restart-inferior-lisp`). Voir aussi
le [README](../README.md#if-the-system-refrains-is-not-found).

- `graph>dot` a besoin de [Graphviz](https://graphviz.org/) (`neato`) pour
  produire des images.
- Les tests utilisent [FiveAM](https://github.com/lispci/fiveam), uniquement
  pour tester le code : `(ql:quickload :refrains/tests)` puis
  `(asdf:test-system :refrains)`.

## Menu

```
;;; 1. TRANSCRIPTION
;;  1.1 TRANSCODER : convertir, encoder, tracer
       transcode, num>base, num>alpha, alpha>num, list>sym, str>sym
;;  1.2 FILTRER
       filt-median, filt-extrema, filt-mean, filt-lowpass, filt-repeat, filt-noise,
       filt-function, filt-quantize
;;  1.3 DÉLINÉER : tracer des graphes
       graph-span, graph-dendrogram, graph>matrix
;;  1.4 INTERPOLER
       morph-seq
;;; 2. CLASSIFICATION
;;  2.1 SEGMENTER : couper, scinder
       exsample, separate
;;  2.2 CONCATÉNER : grouper, assembler
       motif-group, list>sym
;;  2.3 DIFFÉRENCIER : classer, identifier
       mark-structure, motif-structure, class-num, class-sym, graph-part
;;; 3. ÉVALUATION
;;  3.1 ÉNUMÉRER : échantillonner, trouver, compter
       mark-position, mark-list, motif-position, motif-list, graph-nodes, graph-leaves,
       graph-degree, graph-path
;;  3.2 COMPARER : distances et dissimilarités
       dist-euclidean, dist-cityblock, dist-hamming, dist-edit,
       dist-multi-edit, dist-structure, dist-graph, dist-set,
       dist-jaccard-bin
;;  3.3 QUANTIFIER : information propre, diversité
       histogram, entropy, self-info, inner-dynamic, information-dynamics,
       graph-length
;;; 4. LIRE/ÉCRIRE des fichiers
       read-text, write-list, display-list, seq>plot, seq>abc, seq>ly, graph>dot,
       dendrogram>dot
```

Dans le REPL, `(doc)` liste les fonctions documentées et `(doc 'dist-edit)`
affiche la documentation de l'une d'elles (depuis n'importe quel paquet :
`'dist-edit`, `:dist-edit` ou `"dist-edit"`). `(help 'graph)` cherche un mot
dans les noms et la documentation des fonctions : elle affiche la
documentation des fonctions trouvées, les plus proches d'abord, et renvoie
leurs noms ; un second argument fixe le seuil de similarité (0,75 par défaut,
de 0 à 1).

Les docstrings des fonctions, affichées par `doc` et `help`, sont en anglais.

## 1. Transcription

### 1.1 Transcoder

Différentes sortes de transcodage : des symboles aux nombres et inversement,
entre bases numériques, des listes aux symboles.

#### `transcode (seq table &optional test)`

Remplace chaque élément de `seq` trouvé dans `table`, une liste de paires
`(ancien nouveau)`. Les éléments absents de la table sont conservés. Le test
par défaut est `#'eq`.

```lisp
(transcode '(a b c a) '((a x) (c z)))                  ;=> (X B Z X)
(transcode '(c d e) *very-minimalist-midi-notes* #'string-equal)
;=> (72 62 64)
```

#### `num>base (num base)`

Convertit un nombre, ou une liste de nombres, en base `base` (0 si la base est
inférieure à 2). Si `base` vaut `nil`, les nombres sont écrits en toutes
lettres, en anglais. Si `base` est une liste, donne un résultat par base.

```lisp
(num>base 10 2)          ;=> 1010
(num>base 255 16)        ;=> FF
(num>base 5 '(2 3))      ;=> (101 12)
(num>base 10 nil)        ;=> TEN
```

#### `num>alpha (num)`

Convertit des entiers positifs ou nuls en lettres : 0 → A, 1 → B, …, 25 → Z,
26 → AA.

```lisp
(num>alpha '(0 1 27))    ;=> (A B AB)
```

#### `alpha>num (char &optional mode)`

Convertit des symboles ou des chaînes en codes de caractères (ASCII). Avec le
mode `:midi`, convertit un nom de note (A à G) en hauteur MIDI.

```lisp
(alpha>num 'abc)         ;=> (65 66 67)
(alpha>num "abc")        ;=> (97 98 99)
(alpha>num "C" :midi)    ;=> 72
```

#### `list>sym (list)`

Concatène une liste plate en un seul symbole, nombre ou chaîne, selon le type
de ses éléments.

```lisp
(list>sym '(a b c))      ;=> ABC
(list>sym '(1 2 3))      ;=> 123
```

#### `str>sym (strings)`

Lit une chaîne (ou une liste de chaînes) comme une liste (ou des listes) de
symboles.

```lisp
(str>sym "a b c")          ;=> (A B C)
(str>sym '("a b" "c"))     ;=> ((A B) (C))
```

### 1.2 Filtrer

**Les fenêtres.** Toutes les fonctions qui travaillent sur des fenêtres
(`filt-median`, `filt-extrema`, `filt-mean`, `filt-function`, `filt-quantize`,
et `entropy` en 3.3) les décrivent de la même façon :

- `window` : un entier, un nombre de positions ; ou une fraction ou un
  flottant entre 0 (exclu) et 1, une part de la longueur de la suite (`1/4` :
  un quart ; au moins une position) ;
- `step`, le pas entre deux fenêtres : un entier, un nombre de positions ; ou
  une fraction ou un flottant entre 0 (exclu) et 1, une part de la fenêtre
  (`1/2` : des fenêtres qui se chevauchent de moitié ; `1.0` : des fenêtres
  bout à bout).

Toute autre valeur est une erreur : `3.0` n'est ni un entier ni une part de la
longueur. Les filtres donnent une valeur par élément de la suite, la fenêtre
étant centrée sur chaque élément ou sur chaque bloc de `step` éléments ;
`filt-quantize` et `entropy` donnent un résultat par fenêtre, la dernière
fenêtre finissant à la dernière position.

#### `filt-median (seq window)`

Médiane glissante sur `window` valeurs centrées sur chaque valeur : supprime
les pics plus étroits que la moitié de la fenêtre, et conserve en place les
marches et les rampes. La fenêtre est impaire, pour que la médiane soit
toujours la valeur du milieu et que le résultat ne contienne que des valeurs
de `seq` : une fenêtre paire est portée à la taille impaire suivante (4 donne
5). Aux bords, la première et la dernière valeur sont répétées (un pic sur la
toute première ou la toute dernière valeur est donc conservé). Le résultat a
la même longueur que `seq`. `window` est un nombre de positions ou une part de
la longueur (voir les fenêtres, ci-dessus).

```lisp
(filt-median '(1 9 1 1 1 9 1) 3)          ;=> (1 1 1 1 1 1 1)
(filt-median '(1 9 1 1 1 9 1) 3/7)        ;=> (1 1 1 1 1 1 1)   ; 3/7 de 7 : 3
(filt-median '(0 0 9 9 0 0 0) 3)          ;=> (0 0 9 9 0 0 0)
(filt-median '(0 0 0 9 9 0 0 0 0) 5)      ;=> (0 0 0 0 0 0 0 0 0)
(filt-median '(9 0 0 0) 3)                ;=> (9 0 0 0)
```

#### `filt-extrema (seq window &optional mode)`

Le contraire du filtre médian : le maximum (`mode` `:max`, par défaut) ou le
minimum (`:min`) sur `window` valeurs centrées sur chaque valeur. Le maximum
élargit les pics et rétrécit les creux, le minimum fait l'inverse : ce sont
la *dilatation* et l'*érosion* de la morphologie mathématique. Leurs
compositions suppriment les détails plus étroits que la fenêtre en conservant
en place le reste du profil :

- `:open` (ouverture : minimum puis maximum) supprime les pics étroits ;
- `:close` (fermeture : maximum puis minimum) comble les creux étroits.

Comme pour `filt-median`, `window` est un nombre de positions ou une part de
la longueur, une fenêtre paire est portée à la taille impaire suivante, la
première et la dernière valeur sont répétées aux bords, et le résultat a la
même longueur que `seq`.

```lisp
(filt-extrema '(1 5 2 8 3 3 9 1 0 4) 3)        ;=> (5 5 8 8 8 9 9 9 4 4)
(filt-extrema '(1 5 2 8 3 3 9 1 0 4) 3 :min)   ;=> (1 1 2 2 3 3 1 0 0 0)
(filt-extrema '(0 0 9 0 0 5 5 5 0 0) 3 :open)  ;=> (0 0 0 0 0 5 5 5 0 0)
(filt-extrema '(5 5 0 5 5 1 1 1 5 5) 3 :close) ;=> (5 5 5 5 5 1 1 1 5 5)
```

#### `filt-mean (seq window &optional step)`

Moyenne glissante sur `window` valeurs : un nombre de positions ou une part de
la longueur de `seq` (voir les fenêtres, au début de la section).

- Avec `step` 1 (par défaut), la fenêtre est centrée sur chaque valeur : une
  fenêtre paire est portée à la taille impaire suivante et, aux bords, la
  fenêtre se réduit symétriquement ; la première et la dernière valeur sont
  donc conservées et les rampes restent inchangées.
- Avec un `step` plus grand, la moyenne d'une fenêtre de `window` valeurs
  centrée sur chaque bloc de `step` valeurs est répétée pour tout le bloc ;
  avec `step` = `window` (ou `1.0`), chaque bloc est remplacé par sa moyenne.
  Un `step` fractionnaire est une part de `window`.

Le résultat a la même longueur que `seq`.

```lisp
(filt-mean '(0 0 0 9 0 0 0) 3)           ;=> (0.0 0.0 3.0 3.0 3.0 0.0 0.0)
(filt-mean '(1 2 3 4 5 6) 3)             ;=> (1.0 2.0 3.0 4.0 5.0 6.0)
(filt-mean '(1 2 3 4 5 6 7 8 9) 3 3)     ;=> (2.0 2.0 2.0 5.0 5.0 5.0 8.0 8.0 8.0)
```

#### `filt-lowpass (seq alpha &optional gamma)`

Lissage exponentiel : chaque valeur se
déplace de la fraction `alpha` (entre 0 et 1) vers l'entrée :
s(t) = s(t−1) + α (x(t) − s(t−1)), à partir de s(0) = x(0).

Avec `gamma` (entre 0 et 1), lissage exponentiel double (Holt), qui suit
aussi la tendance b de la séquence :
s(t) = α x(t) + (1 − α) (s(t−1) + b(t−1)) et
b(t) = γ (s(t) − s(t−1)) + (1 − γ) b(t−1), à partir de s(0) = x(0) et
b(0) = x(1) − x(0). Une séquence constante ou linéaire reste alors inchangée.

Le résultat a la même longueur que `seq`.

```lisp
(filt-lowpass '(0 10 0 10 0) 0.5)        ;=> (0 5.0 2.5 6.25 3.125)
(filt-lowpass '(0 10 0 10 0) 0.5 0.5)    ;=> (0 10.0 10.0 12.5 8.125)
(filt-lowpass '(0 1 2 3 4 5) 0.5 0.5)    ;=> (0 1.0 2.0 3.0 4.0 5.0)
```

#### `filt-repeat (seq &optional mode test)`

Supprime les éléments identiques consécutifs (comportement par défaut, ou
mode `:delete`).

Pour les séquences numériques, le mode `:linear` (ou `:interp`) conserve la longueur de la séquence : chaque suite de valeurs
identiques est remplacée par une rampe allant de sa valeur à la valeur
différente suivante ; la dernière suite est conservée telle quelle. Pour les
séquences non numériques, `:linear` supprime les répétitions comme `:delete`.
`seq` elle-même n'est jamais modifiée ; un autre mode est une erreur.

`test` définit l'identité des éléments (`#'equalp` par défaut), par exemple
pour traiter des valeurs proches comme identiques.

```lisp
(filt-repeat '(a a b b b c a b b a a))      ;=> (A B C A B A)
(filt-repeat '(0 0 1 2 2 2 3 3 0 0))        ;=> (0 1 2 3 0)
(filt-repeat '(0 0 1 2 2 2 3 3 0 0) :linear)
;=> (0.0 0.5 1 2.0 2.3333333 2.6666667 3.0 1.5 0 0)
```

#### `filt-noise (seq &optional mode val)`

Bruite une séquence ou en perturbe l'ordre, selon
`mode`, avec la quantité `val` (0,1 par défaut) rapportée à l'étendue
(max − min) de `seq` :

- `:nozero` (par défaut) : remplace chaque zéro par une valeur aléatoire dans
  ]0, `val` × étendue[ (]0, `val`[ si toutes les valeurs sont égales) ; les
  autres valeurs sont conservées ;
- `:swap` : permute `val` × longueur paires d'éléments (un `val` entier donne
  le nombre de permutations) ;
- `:relative` : ajoute à chaque valeur une quantité aléatoire dans
  [−`val` × étendue, `val` × étendue].

`mode` peut aussi être une fonction de deux arguments `(x l)` (`#'nom` ou une
`lambda`, pas un symbole quoté) : chaque élément `x` de `seq` est remplacé par
son résultat, `l` étant toute la séquence `seq` (une copie, partagée par tous
les appels : la fonction ne doit pas la modifier), et `val` est ignoré. On
applique ainsi n'importe quel bruit, numérique ou non, élément par élément ;
déclarez `(declare (ignore x))` ou `(declare (ignore l))` pour un argument
inutilisé.

Une séquence non numérique est permutée (`:swap`). Un autre mode est une
erreur ; `seq` elle-même n'est pas modifiée.

```lisp
(filt-noise '(0 5 0 10))                  ;=> (0.10159576 5 0.14144969 10)
(filt-noise '(100 200 0 50) :relative 0.1) ;=> (81.438194 194.18185 -5.740862 65.08263)
(filt-noise '(60 62 64) (lambda (x l) (declare (ignore l)) (+ x (random 2))))
;=> (61 62 65)
;; chaque élément remplacé par un élément aléatoire de la liste
(filt-noise '(a b c d) (lambda (x l) (declare (ignore x)) (nth (random (length l)) l)))
;=> (C A C D)
```

#### `filt-function (seq func window &optional step)`

Applique la fonction `func` à une fenêtre glissante de `window` valeurs, par pas
de `step` (1 par défaut). `window` est un nombre de positions ou une part de la
longueur de `seq`, `step` un nombre de positions ou une part de `window` (voir
les fenêtres, au début de la section). Les fenêtres sont placées comme pour
`filt-mean` :

- avec `step` 1, la fenêtre est centrée sur chaque valeur (une fenêtre paire
  est portée à la taille impaire suivante) et se réduit symétriquement aux
  bords ;
- avec un `step` plus grand, la fenêtre est centrée sur chaque bloc de `step`
  valeurs.

Ce que renvoie `func` donne les valeurs de la position ou du bloc :

- une valeur (`nil` compris) est répétée pour tout le bloc ;
- une liste remplace le bloc quand la fenêtre est le bloc (`step` = `window`),
  quelle que soit sa longueur : `func` peut alors réordonner, ajouter ou
  supprimer des valeurs ;
- sinon, une liste doit avoir la longueur de la fenêtre, et ses valeurs aux
  positions du bloc sont conservées.

Le résultat a la même longueur que `seq`, sauf quand des listes d'une autre
longueur remplacent des blocs entiers.

```lisp
(filt-function '(0 0 0 9 0 0 0 0) (lambda (w) (apply #'max w)) 3)
;=> (0 0 9 9 9 0 0 0)
(filt-function '(1 2 3 4 5 6 7 8) #'reverse 3 3)
;=> (3 2 1 6 5 4 8 7)
```

#### `filt-quantize (seq levels &key mode thres window step segments out)`

Quantifie une suite de nombres : chaque valeur est remplacée par le centre de
sa classe. Les niveaux ne sont pas fixés a priori : ce sont les centres
d'attraction de la suite, trouvés par `class-num` (voir
[2.3](#23-différencier)). Sur la suite entière, `filt-quantize` revient à
`class-num` (avec `:sort t`), chaque valeur étant remplacée par son centre ;
elle y ajoute des fenêtres, des segments, et une quantification par les
points saillants. Un `nil` est une valeur absente : il reste `nil`.

- `levels` : le nombre de niveaux, ou la liste de leurs centres initiaux
  (voir `class-num`).
- `:mode` : ce qui compte dans la quantification :
  - `:1d-centroids` (par défaut) ou `:centroids` : les nuées dynamiques de
    `class-num` sur toutes les valeurs. Chaque valeur compte, donc le temps
    passé : les niveaux vont là où la suite s'attarde, et un passage bref,
    comme un pic, est absorbé par le niveau voisin ;
  - une méthode d'`exsample` (`:minmax`, `:minflexmax`, `:major-extrema`,
    `:landmarks`, `:angles`), avec son seuil `:thres` (0 par défaut) :
    `class-num` classe les seuls points saillants que donne cette méthode,
    puis chaque valeur est ramenée au centre le plus proche, les centres
    restant fixes. Avec `:minmax`, chaque retournement de la suite (un minimum
    ou un maximum) compte une fois, quelle que soit sa durée : un pic bref a
    son niveau.
- `:window` : `nil` (par défaut), la suite entière ; un entier, une fenêtre
  glissante de ce nombre de positions ; un flottant ou une fraction, une part
  de la longueur (`1/4` : un quart). `:step` : un entier, un nombre de
  positions ; un flottant ou une fraction, une part de la fenêtre (`1/2` par
  défaut) ; comme pour `filt-function`. La dernière fenêtre finit à la
  dernière position. Quand les fenêtres se chevauchent, chaque valeur est
  quantifiée dans la fenêtre dont elle est le plus près du centre. Les niveaux
  suivent ainsi le registre du moment.
- `:segments` : `t`, chaque suite de nombres entre deux `nil` est quantifiée à
  part, dans son propre registre (avec `:window`, la part de la longueur est
  celle du segment). Mettre des `nil` dans les pauses d'une mélodie, par
  exemple, la quantifie phrase par phrase.
- `:out` : `:values` (par défaut), la suite quantifiée ; `:classes`, le niveau
  de chaque valeur, numéroté par centre croissant dans sa fenêtre ou son
  segment ; `:all`, trois valeurs : la suite quantifiée, les niveaux, et la
  liste des `(début fin centres)` de chaque fenêtre ou segment.

Un autre mode, `:thres` avec les nuées dynamiques, une valeur qui n'est ni un
nombre ni `nil`, ou une fenêtre ou un pas qui ne suivent pas la description
des fenêtres (au début de la section) sont des erreurs.

```lisp
(filt-quantize '(0 1 2 10 11 12 20 21 22) 3)
;=> (1.0 1.0 1.0 11.0 11.0 11.0 21.0 21.0 21.0)
(filt-quantize '(0 1 10 11 nil 100 101 110 111) 2 :segments t)
;=> (0.5 0.5 10.5 10.5 NIL 100.5 100.5 110.5 110.5)
;; une montée et une descente répétées (de 0 à 50), avec un pic bref à 60 :
;; par le temps passé, le pic est absorbé ; par les retournements, il a son niveau
(filt-quantize s 3)                 ; niveaux 8.5 26.5 45.137615
(filt-quantize s 3 :mode :minmax)   ; niveaux 0.0 50.0 60.0
```

Voir l'exemple [Quantifier une F0 : *Hìndèhú*](exemples/hindehu.md).

### 1.3 Délinéer : graphes

*Délinéation : tracés, plans, projections, relevés.*

Les graphes sont un moyen commode et puissant de représenter et d'étudier de
grands ensembles de données, ainsi que les relations et la classification
d'objets arbitraires.

Dans refrains, une arête (segment) d'un graphe est une liste formée d'un
nœud, d'un autre nœud et de la distance qui les sépare, par exemple
`(A B 1.5)`. Un graphe est une liste d'arêtes :

```lisp
((A B 1.5) (B C 2.1) (B D 3.2) ...)
```

C'est la même forme que la *semi-matrice de distances* renvoyée par les
fonctions de distance (voir [3.2](#32-comparer--distances-et-dissimilarités)),
`(i j d(i,j))` : le résultat d'une fonction de distance peut donc servir de
graphe.

Ces fonctions portent souvent sur des arbres (arbre de recouvrement minimal,
dendrogramme), mais leurs noms commencent par `graph` : on a
préféré *graph* à *arbre*, parce que le mot est commun au français et à
l'anglais (*graphe*, *graph*), que la théorie des graphes s'applique aux
arbres, et qu'elle sert aussi au développement de refrains.

#### `graph-span (mat-dist &optional verbose)`

Arbre de recouvrement minimal d'un ensemble d'objets, déduit de la
semi-matrice de leurs distances : l'ensemble minimal d'arêtes
`(obj-A obj-B distance)` nécessaire pour tracer l'arbre, de longueur totale
minimale. Il est calculé avec l'algorithme de Kruskal : les arêtes sont prises
par distance croissante, et conservées lorsqu'elles relient deux parties pas
encore reliées. Le résultat est déterministe : les arêtes sont données par
distance croissante et, à distances égales, les premières arêtes de
`mat-dist` sont préférées. Les objets peuvent être de n'importe quel type
(comparés avec `equal`). Si les objets ne sont pas tous reliés, le résultat
est une forêt de recouvrement minimal, un arbre par partie connexe, et un
message le signale.

(Les versions antérieures utilisaient l'algorithme de Prim, d'après Diday et
al., *Éléments d'analyse de données*, Dunod, 1982, à partir d'un objet de
départ aléatoire : à distances égales, l'arbre pouvait changer d'un appel à
l'autre.)

```lisp
(graph-span '((0 1 1) (0 2 4) (1 2 2) (2 3 1)))
;=> ((0 1 1) (2 3 1) (1 2 2))     ; l'arête (0 2 4) n'est pas nécessaire
```

Par exemple, des profils mélodiques aléatoires peuvent être comparés entre eux
par la distance d'édition de leurs signatures : `graph-span` donne alors
l'arbre de leurs ressemblances.

#### `graph-dendrogram (mat-dist &key linkage)`

Dendrogramme de la classification hiérarchique ascendante des objets d'une
semi-matrice de distances ou des nœuds d'un graphe : à chaque étape, les deux
groupes les plus proches sont fusionnés. Renvoie deux valeurs :

- la liste des fusions successives `(distance groupe-a groupe-b)`, par
  distance croissante, où un groupe est la liste de ses nœuds ;
- le dendrogramme, un arbre imbriqué où chaque fusion est
  `(distance arbre-a arbre-b)` et dont les feuilles sont les objets.

`:linkage` définit la distance entre deux groupes :

- `:single` (par défaut) : lien simple, la plus petite distance entre leurs
  objets. Les fusions sont alors les arêtes de l'arbre de recouvrement minimal
  (`graph-span`), et couper la hiérarchie à une distance donne les parties de
  `graph-part`. Le lien simple tend à former des groupes allongés, « en
  chaîne ». Il accepte n'importe quel graphe ; si le graphe n'est pas connexe,
  le dendrogramme est la liste des dendrogrammes de ses parties.
- `:complete` : lien complet, la plus grande distance entre leurs objets ; les
  groupes sont plus compacts.
- `:average` : lien moyen (UPGMA), la moyenne des distances entre leurs
  objets ; c'est souvent le meilleur compromis pour comparer des motifs.
- `:ward` : lien de Ward, la fusion qui augmente le moins l'inertie des
  groupes (voir plus bas) ; les groupes sont compacts et de tailles voisines.

`:complete`, `:average` et `:ward` demandent une semi-matrice de distances complète,
comme celles que renvoient les fonctions de distance (voir
[3.2](#32-comparer--distances-et-dissimilarités)). À distances égales, les
premiers objets (dans l'ordre de `graph-nodes`) sont fusionnés d'abord. Les
distances moyennes de `:average` sont des rationnels exacts quand les
distances sont entières. Expérimental.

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

Le dendrogramme se trace avec
[`dendrogram>dot`](#dendrogramdot-dendrogram-key-out-width-step-invert) (voir
[4](#4-lecture-et-écriture-de-fichiers)), et le graphe avec
[`graph>dot`](#graphdot-graph-key-out-dis-scale-shape-legend-overlap-invert).

**Le lien de Ward.** À chaque étape, le lien de Ward (Ward, 1963) fusionne les
deux groupes dont la réunion augmente le moins l'*inertie intra-classe*, la
somme des carrés des distances des objets au centre de leur groupe. Pour deux
groupes A et B, d'effectifs n<sub>A</sub> et n<sub>B</sub> et de centres a et
b, cette augmentation vaut n<sub>A</sub> n<sub>B</sub> / (n<sub>A</sub> +
n<sub>B</sub>) × d(a, b)². La hauteur d'une fusion est la racine carrée du
double de cette augmentation : pour deux objets, c'est leur distance, et les
hauteurs restent comparables aux distances de départ. refrains la calcule avec
la formule de Lance et Williams (1967), sur les carrés des distances, sans
avoir besoin des coordonnées des objets.

La classification ascendante hiérarchique selon le critère de Ward est au
cœur de l'analyse des données « à la française », développée par Jean-Paul
Benzécri (*L'Analyse des données*, 1973), puis par Edwin Diday et ses
collègues (*Éléments d'analyse de données*, 1982). Dans refrains, elle
rejoint `class-num` : la méthode des nuées dynamiques de Diday (centres
mobiles), que suit `class-num`, cherche, pour un nombre de classes donné, la
partition d'inertie intra-classe minimale. Le lien de Ward en est la version
hiérarchique : il construit pas à pas toutes les partitions, de n classes à
une seule, en limitant à chaque fusion la croissance de cette même inertie.
C'est aussi à Diday et al. que refrains devait son premier calcul de l'arbre
de recouvrement minimal (voir `graph-span`).

Le lien de Ward suppose des distances euclidiennes, entre des points
(`dist-euclidean`) : les centres des groupes n'ont de sens que dans un
espace. Avec des distances d'édition ou de Jaccard, entre des motifs ou des
mots, il s'applique encore, mais à titre empirique.

```lisp
;; cinq points du plan, comparés par dist-euclidean
(graph-dendrogram (dist-euclidean '((0 0) (1 0) (0 3) (10 10) (11 10)) nil)
                  :linkage :ward)
;=> ((1.0 (0) (1)) (1.0 (3) (4)) (3.5118845 (0 1) (2)) (21.034891 (0 1 2) (3 4)))
;   (21.034891 (3.5118845 (1.0 0 1) 2) (1.0 3 4))
```

#### `graph>matrix (graph)`

La matrice d'adjacence symétrique d'un graphe, sous forme de liste de lignes :
lignes et colonnes sont dans l'ordre de
[`graph-nodes`](#graph-nodes-graph-graph-leaves-graph), chaque case est la
distance de l'arête entre les deux nœuds, 0 s'il n'y en a pas (une arête de
longueur 0 ne se distingue donc pas d'une absence d'arête).

```lisp
(graph>matrix '((a b 1) (b c 2)))   ;=> ((0 1 0) (1 0 2) (0 2 0))   ; nœuds (A B C)
```

### 1.4 Interpoler

#### `morph-seq (seq1 seq2 &key test random)`

Interpole la suite `seq1` vers la suite `seq2` en un minimum d'étapes, en
changeant un élément à la fois (substitution, suppression ou insertion) le
long d'un chemin d'édition de coût minimal (voir `dist-edit`). Renvoie la
liste des suites, de `seq1` à `seq2` : il y a autant d'étapes que la distance
d'édition entre les deux suites, et chaque suite est formée du début de
`seq2` suivi de la fin de `seq1`. `test` compare les éléments (`#'equalp` par
défaut). À coûts égaux, la substitution est préférée, puis la suppression,
puis l'insertion, et le résultat est toujours le même ; avec `:random t`, le
chemin est choisi au hasard parmi les chemins de coût minimal. Deux chaînes
donnent des chaînes.

```lisp
(morph-seq '(a m p h o r a) '(p o u l e t))
;=> ((A M P H O R A) (M P H O R A) (P P H O R A) (P O H O R A) (P O U O R A)
;    (P O U L R A) (P O U L E A) (P O U L E T))
(morph-seq "chat" "chien")   ;=> ("chat" "chiat" "chiet" "chien")
(morph-seq '(a b c) '(a b c)) ;=> ((A B C))
```

## 2. Classification

Les fonctions de ce groupe différencient les éléments ou les motifs d'une
séquence selon divers critères ou procédés :

- **segmentation**, selon
  - les variations d'intensité (`int-*`),
  - la répétition de marques (`mark-*`),
  - la répétition de motifs (`motif-*`) ;
- **classification** d'objets (musicaux) représentés dans un espace de
  dimension arbitraire, normé, euclidien ou symbolique (`class-*`) ;
- **concaténation** de segments prédéfinis, ou de segments obtenus par
  segmentation ou par classification.

### 2.1 Segmenter

#### `exsample (seq method thres &key diff duration out)`

*Exsample* : variante des racines étymologiques d'« exemple »,
d'« échantillon » et de l'anglais *sample* et *example*. Décrit une variation
plus ou moins continue d'intensité par ses valeurs les plus significatives.
Le taux de compression obtenu ne peut pas être prévu : il dépend à la fois de
la forme générale de la variation et de la méthode employée pour définir ce qu'est
une variation significative.

La littérature scientifique sur les séries temporelles emploie les termes de
« signature » (Hetland), de « landmarks » (Perng, Parker & Leung) ou
d'« important extrema » (Fink & Gandhi). Ils recouvrent le même sens mais
relèvent de méthodes différentes : une variation d'intensité n'a pas
nécessairement une seule signature.

La *signature* d'une variation d'intensité est l'ensemble de ses variations
les plus caractéristiques — minima, maxima et éventuellement inflexions —,
autrement dit un ensemble anomal et singulier de points saillants, ou plis.

Deleuze associe la signature à la *ritournelle* qui, « sélectionnant des
composantes de milieux qu'elle exprime, fait territoire, intensité
auto-posée, marque, signature » (*Mille plateaux*, p. 390). Elle peut aussi
être vue comme une trace, et résulter ainsi de processus d'effacement
(cf. Derrida).

Dans refrains, chaque point saillant (pli) est décrit par une liste
formée de :

- sa position dans la séquence d'origine ;
- son type : minimum (`-1`), maximum (`1`) ou inflexion — ou plateau — (`0`) ;
- la valeur de la séquence à cette position.

`thres` est une amplitude absolue, dans l'unité des valeurs de `seq` : les
variations inférieures à `thres` sont ignorées (`nil` ou 0 : pas de seuil ;
un `thres` négatif est une erreur).
Méthodes :

- `:minflexmax` (par défaut, ou `nil`) : les minima, maxima et inflexions (là
  où un plateau commence et là où il finit ; cf. `:duration` infra) ;
- `:minmax` : minima et maxima seulement, les extrema importants de
  `:major-extrema` (avec |a − b|) ;
- `:major-extrema` : les *important extrema* de Fink & Gandhi. Un minimum
  `a_m` est important si, sur un intervalle `a_i … a_j` qui l'entoure, il est
  la valeur la plus basse et la séquence remonte d'au moins `thres` de part et
  d'autre : diff(`a_m`, `a_i`) ≥ `thres` et diff(`a_m`, `a_j`) ≥ `thres` ;
  de même les maxima importants, inversement. Avec `thres` 0, tout
  extremum local strict est important. `:diff` donne la différence (cf. infra ;
  la différence entre deux valeurs égales doit être 0). L'algorithme linéaire 
  de Fink & Gandhi est utilisé ; il assouplit la définition aux extrémités de la
  séquence : un extremum situé entre une extrémité et une variation d'au moins
  `thres` n'a pas besoin d'une variation de `thres` du côté de cette extrémité
  (`(0 8 1 0 2)` avec `thres` 5 donne le maximum 8 et le minimum 0).
  D'extrema importants égaux, sans extremum de l'autre sorte entre eux, le premier
  est donné, et un extremum égal à la première valeur de la séquence est cette
  valeur (il n'est pas donné).
- `:landmarks` : les *landmarks* de Perng, Parker & Leung. Les landmarks du
  premier ordre sont les extrema locaux ; ils sont ensuite lissés par MDPP :
  une paire de landmarks consécutifs (x₁, y₁), (x₂, y₂) est supprimée tant que
  x₂ − x₁ < D et que leur différence, donnée par `:diff`, est inférieure à
  `thres`. D est `:duration`, un nombre de positions, non négatif (`nil` :
  aucune limite). La paire de plus petite différence est supprimée la
  première (la plus à gauche à différences égales) ; après une suppression,
  les landmarks d'avant et d'après la paire deviennent consécutifs et peuvent
  former une nouvelle paire. `(0 6 4 5 0)` avec `thres` 3 donne `((1 1 6))` :
  la paire 4, 5 (différence 1) est supprimée, et non 6, 4 (différence 2).
- `:angles` : les *points anguleux*, là où la pente à gauche (depuis la
  valeur précédente) et la pente à droite (vers la valeur suivante) diffèrent
  d'au moins `thres` (de plus de 0 quand `thres` vaut 0), quels que soient
  leurs signes. Le type est `-1` là où la pente augmente (la courbe s'infléchit
  vers le haut, comme en un minimum) et `1` là où elle diminue (vers le bas,
  comme en un maximum). `thres` est ici un écart de pentes, en unités de valeur
  par position. Avec des nombres flottants, un petit seuil (par exemple
  `1/1000`) écarte les écarts de pente dus aux arrondis.

`:diff`, avec `:major-extrema` et `:landmarks`, est la différence entre deux
valeurs a et b :

- `:absolute` (par défaut, ou `nil`) : |a − b| ;
- `:relative` : 2|a − b| / (|a| + |b|), le pourcentage de Perng et al. ;
- une fonction lambda sur `(a b)`.

Une clé dont la méthode ne se sert pas (`:diff` avec `:minmax`,
`:minflexmax` ou `:angles`, `:duration` avec `:minmax`, `:major-extrema` ou
`:angles`) est une erreur, de même qu'une autre méthode.

Avec toutes les méthodes, un extremum plat (un plateau qui est un minimum ou
un maximum) est donné une seule fois, à sa première position ; avec
`:minflexmax`, un plateau qui n'est pas un extremum donne une inflexion là où
il commence et là où il finit.

Avec `:minflexmax`, un *plateau* est une portion d'au moins `:duration`
positions (`nil`, 0, 1 et 2 valent 2) où la séquence varie de moins de
`thres` (où elle est constante quand `thres` vaut 0) ; les plateaux sont
cherchés de gauche à droite, chacun aussi long que possible. Un plateau qui
contient un minimum ou un maximum est un extremum plat, donné une seule fois ;
tout autre plateau donne deux inflexions (type 0), à sa première et à sa
dernière position, avec les valeurs de la séquence à ces positions. Un
plateau est défini par toute son étendue : ainsi une dérive lente dont la variation
atteint `thres` n'est pas un seul plateau. Une montée régulière de moins de
`thres` sur `:duration` positions est découpée en escalier de plateaux 
(discrétisation) ; une `:duration` plus longue l'évite.

**Points anguleux, plis et catastrophes.** En analyse, un *point anguleux*
est un point où une fonction continue a une dérivée à gauche et une dérivée à
droite différentes. Ce sont les points de rupture d'une ligne polygonale (les
*breakpoints* des BPF de PWGL ou d'OpenMusic), qu'il y ait ou non changement
de sens. Le terme ne suppose pas, comme « sommet » ou « col », un maximum ou un
minimum : `:minmax` et `:minflexmax` donnent les plis où la dérivée change de
signe ou s'annule ; `:angles` donne aussi ceux où elle change sans changer de
signe.

La morphologie mathématique (Matheron, Serra) décrit une fonction par ses
extrema régionaux, ses plateaux, ses crêtes et ses vallées, non par sa
dérivée : elle ne nomme pas ces points. René Thom (*Stabilité structurelle et
morphogénèse*, 1972) travaille sur des fonctions lisses : ce qu'il nomme, ce
sont les *points critiques*, où la dérivée s'annule, et les catastrophes
élémentaires (pli, fronce, queue d'aronde, papillon, ombilics) qui naissent des
points critiques dégénérés. Un point anguleux n'existe pas pour une fonction
lisse, et il n'est pas structurellement stable : un lissage l'efface. Les
points anguleux d'une suite de mesures relèvent donc souvent de sa
représentation (arrondi, interpolation linéaire, rééchantillonnage) plutôt que
de la forme du phénomène mesuré, ce qui les rend utiles pour l'étudier. Avec
`:out :resampled`, les droites entre les points anguleux redonnent la suite
elle-même quand `thres` vaut 0 ; avec un seuil, une approximation polygonale,
sa caricature par segments.

`:out` définit la forme du résultat :

- `:values` (par défaut, ou `nil`) : les valeurs des points, avec la première
  et la dernière valeur de `seq` ;
- `:positions` : leurs positions ;
- `:all` : les paires `(position valeur)` ;
- `:resampled` : les proportions temporelles entre les points sont
  conservées, avec une interpolation linéaire entre eux ; le résultat a le
  même nombre de valeurs que la séquence d'origine. Il s'agit d'un rééchantillonnage
  de la séquence fondé sur ses valeurs extrêmes et plateaux (ses caractéristiques) ou,
  autrement dit, sa caricature ;
- `:signature` : les points `(position type valeur)`, sans la première ni la
  dernière valeur.

Une autre valeur de `:out` donne une erreur.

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
(exsample '(0 2 4 5 5.2 5 5.2 5 7 9) :minflexmax 1 :out :signature)  ; un plateau de 3 à 7
;=> ((3 0 5) (7 0 5))
(exsample '(0 2 4 5 5.2 5 5.2 5 7 9) :minflexmax 1 :duration 6 :out :signature)
;=> nil                                                              ; moins de 6 positions
(exsample '(0 6 3 3.2 3 3.2 3 6 0) :minflexmax 1 :out :signature)    ; un minimum plat
;=> ((1 1 6) (2 -1 3) (7 1 6))
(exsample '(0 1 2 4 6 7 8 6 4) :angles 0 :out :signature)  ; pentes 1 1 2 2 1 1 -2 -2
;=> ((2 -1 2) (4 1 6) (6 1 8))
(exsample '(0 1 2 4 6 7 8 6 4) :angles 2 :out :signature)  ; la pente change de 3 au maximum
;=> ((6 1 8))
```

Références :

- Deleuze & Guattari, *Mille plateaux*, 1980 (p. 390, la *ritournelle*).
- Derrida, *La différance – de la philosophie*, 1972 ; *L'animal que donc je
  suis*, 2004.
- Fink & Gandhi, « Important extrema in time series », *Conference on
  Systems, Man and Cybernetics*, 2007.
- Matheron, *Random Sets and Integral Geometry*, New York, Wiley, 1975.
- Serra, *Image Analysis and Mathematical Morphology*, Londres, Academic
  Press, 1982.
- Thom, *Stabilité structurelle et morphogénèse*, Reading, W. A. Benjamin,
  1972.
- Hetland, « A survey of recent methods for efficient retrieval of similar
  time sequences », in *Data Mining in Time Series Databases*, Series in
  Machine Perception and Artificial Intelligence, vol. 57, 2004.
- Perng, Parker & Leung, « Representing time series by landmarks »,
  *Conference on Information and Knowledge Management*, 1999.

#### `separate (seq &key marks keep)`

Sépare une chaîne à chacun des caractères de `:marks` (et aux blancs), ou une 
liste à ses marques : en ce cas, les éléments de la liste `:marks` (comparés 
avec `equalp`, si bien que des chaînes ou des listes peuvent être des marques),
une marque unique, ou les éléments pour lesquels le prédicat `:marks` est vrai.
Avec `:keep` `nil` (par défaut), les marques sont supprimées ; avec `:keep` `t`,
chaque marque commence le segment qui la suit, comme dans `mark-structure` (les 
blancs d'une chaîne étant toujours supprimés). Les segments vides sont supprimés.
Le résultat est une liste de segments (`nil` pour une chaîne vide).

```lisp
(separate "hello big world")                     ;=> ("hello" "big" "world")
(separate "a,b;c" :marks ",;")                   ;=> ("a" "b" "c")
(separate "a,b;c" :marks ",;" :keep t)           ;=> ("a" ",b" ";c")
(separate '(a b x c d x e) :marks '(x))          ;=> ((A B) (C D) (E))
(separate '(a b x c d x e) :marks '(x) :keep t)  ;=> ((A B) (X C D) (X E))
(separate '(1 2 3 4 1 2) :marks (lambda (x) (< x 2)))  ;=> ((2 3 4) (2))
(separate "hello")                               ;=> ("hello")
```

### 2.2 Concaténer

#### `motif-group (seq test &optional key)`

Regroupe dans une même liste les éléments ou motifs consécutifs de `seq` pour
lesquels la comparaison `test` réussit. `test` prend deux arguments, l'élément
précédent et le suivant (par défaut : `#'equalp`). La fonction optionnelle
`key` est appliquée à chaque élément ou motif avant la comparaison.

Par défaut, quand les éléments sont des symboles, le critère est leur
identité. Quand ce sont des listes, le critère porte à la fois sur l'identité
et sur la disposition de leurs éléments. Les éléments isolés ne sont pas mis
dans une liste.

```lisp
;; nombres identiques
(motif-group '(1 1 2 2 2 3) #'=)
;=> ((1 1) (2 2 2) 3)
;; nombres proches
(motif-group '(1 2 10 11 12 30) (lambda (a b) (< (abs (- a b)) 3)))
;=> ((1 2) (10 11 12) 30)
```

Des listes consécutives qui ont au moins un élément en commun :

```lisp
(motif-group '((a b) (b c) (x) (c y) (y z)) (lambda (a b) (intersection a b)))
;=> ((A B B C) (X) (C Y Y Z))
```

Autres tests possibles : l'élément suivant est égal au
précédent + 1 ; motifs formés des mêmes symboles quel que soit leur ordre ;
motifs de même premier (ou dernier) élément ; motifs dont le dernier élément
de l'un est le premier du suivant.

#### `list>sym (list)`

Concatène une liste en un seul symbole, nombre ou chaîne (voir
[1.1](#11-transcoder)). Pour regrouper des listes consécutives qui ont un
élément en commun, voir `motif-group`.

### 2.3 Différencier

#### `mark-structure (seq out &key diss rem-loc-dup test)`

Analyse contrastive (voir l'[historique](#historique-et-cadre-théorique))
d'une suite de symboles arbitraires : chaque symbole (marque) ouvre des
segments, et les répétitions de ces segments donnent une structure. Les
structures sont triées par longueur. Trois présentations du résultat
(`out`) :

- `:struct` (ou `nil`) : les structures seulement ;
- `:pos` : chaque structure avec les positions de ses segments, suivies des
  segments : `(structure (positions segment-i ... segment-n))` ;
- `:raw` : chaque structure avec chaque segment différent, suivi de toutes ses
  positions : `(structure ((segment-a position ...) ... (segment-z position ...)))`.

Une autre valeur de `out` est une erreur.

Options :

- `:diss` : tolérance de dissimilarité entre segments, sous forme de distance
  d'édition normalisée. Deux segments de marques initiales différentes
  peuvent alors être considérés comme semblables.
- `:test` : identité des éléments (par défaut : `#'equalp`). Il définit
  l'identité des marques initiales, et donc le critère *contrastif* de
  segmentation ; il sert aussi à comparer les éléments des segments (distance
  d'édition) et pour `:rem-loc-dup`. Par exemple,
  `(lambda (x y) (< (- y x) 2))` ne segmente que là où les marques forment un
  petit mouvement ascendant.
- `:rem-loc-dup` : si vrai (par défaut), les éléments identiques consécutifs
  (selon `:test`) sont supprimés à l'intérieur de chaque segment ; les
  positions renvoient toujours à la séquence d'origine.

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

La structure de `seq` en termes de motifs répétés : une liste de deux
éléments, les positions où commencent des motifs (chacune suivie des numéros
des motifs qui y commencent), puis les motifs. Un motif est un segment répété
au moins une fois, plus loin dans `seq` et sans chevauchement. Parmi des
motifs contenus les uns dans les autres avec le même nombre de répétitions,
un seul est conservé.

- `:lengths` : les longueurs des motifs cherchés, `(min max)`, ou un maximum
  `k` pour les longueurs 2 à `k`. Par défaut, de 3 à la moitié de la longueur
  de `seq` : les répétitions de 1 ou 2 éléments ne sont donc trouvées que si
  on les demande.
- `:test` : l'identité des éléments (par défaut `#'equalp`), par exemple
  `(lambda (a b) (<= (abs (- a b)) 1))` pour des hauteurs à un demi-ton près.
- `:diss` : la tolérance, distance d'édition normalisée maximale (0 à 1) entre
  un motif et ses répétitions (par défaut 0 : répétitions exactes).
- `:l-var` : la variation de longueur des répétitions, en fraction de la
  longueur du motif (par défaut 0) ; s'utilise avec une tolérance.
- `:criteria` : `:length` (par défaut) ou `:freq`, pour garder le plus long ou
  le plus fréquent de motifs contenus les uns dans les autres.
- `:distance` : une fonction `(a b)` donnant la distance entre deux segments
  (listes), utilisée à la place de la distance d'édition ; `:diss` est alors
  un seuil dans l'unité de cette fonction.

Avec une tolérance (`:test`, `:diss` ou `:distance`), le premier segment d'une
famille de segments semblables est le motif, et les autres sont ses
répétitions ; ils ne sont pas listés comme motifs à part entière.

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

Classification de données numériques, c'est-à-dire représentées dans un
espace dont chaque dimension est ordonnée numériquement, comme un espace
euclidien. En une dimension, chaque donnée est un nombre ; en N dimensions,
chaque donnée est la liste de ses coordonnées.

Le nombre de classes et l'algorithme doivent être donnés ; il y a au moins 2
classes (1 ou 0 donnent 2), et jamais plus de classes que de points
distincts. Les points doivent être tous des nombres, ou tous des listes du
même nombre de coordonnées (sinon, c'est une erreur). Modes (`:centroids` ou
`'centroids` ; un autre mode est une erreur) :

- `:centroids` (ou `nil`) : méthode des nuées dynamiques de Diday (centres
  mobiles, k-moyennes), à partir de centres initiaux tirés au hasard. Avec `:iter nil` (par défaut), le résultat est une liste
  formée de : la classe de chaque point de `data`, le centre de gravité de
  chaque classe, et le nombre d'itérations nécessaires à la convergence de
  l'algorithme. Les centres partant au hasard, les résultats peuvent varier :
  avec un entier `:iter` *k*, l'algorithme est lancé *k* fois et renvoie deux
  valeurs, la partition la plus fréquente et sa fréquence ; avec `:iter (k)`
  (une liste d'un entier), il est lancé *k* fois et renvoie chaque partition
  différente avec sa fréquence, la plus fréquente d'abord (les fréquences ont
  pour somme 1) ; avec `:iter t`, il est lancé classes² fois et renvoie la
  partition la plus fréquente. `:dist` fixe la distance (euclidienne par
  défaut). Avec des nombres (une dimension), les centres sont des nombres.
- `:1d-centroids` : classification d'une liste de nombres en une dimension
  (par exemple une variation d'intensité). Les données triées sont coupées à
  leurs `classes − 1` plus grandes différences successives (N+1 − N), et la
  moyenne de chaque segment sert de centre initial aux nuées dynamiques, le
  même algorithme que `:centroids` (méthode originale et empirique, Fred
  Voisin 2010) ; le résultat ne
  dépend pas de départs aléatoires. Il n'y a jamais plus de classes que de
  valeurs distinctes. `:dist` est alors une fonction appliquée aux
  différences successives, qui change la métrique de la différenciation :
  pour des hauteurs, dont la différenciation décroît à peu près
  logarithmiquement vers l'aigu, une fonction comme
  `(lambda (x) (expt x 0.5))` compense l'échelle. Cette méthode est
  déterministe : `:iter` ne s'y applique pas.

`classes` peut aussi être la liste des centres initiaux des classes (des
nombres, ou des listes de coordonnées comme les points), même approximatifs :
les nuées dynamiques partent alors de ces centres, quel que soit le mode, et
le résultat est déterministe. Le nombre de centres distincts fixe le nombre de
classes : des centres égaux (comparés avec `equalp`, si bien que `55` et `55.0`
sont égaux) ne comptent qu'une fois. `:iter` ne s'applique pas, ni `:dist` avec
`:1d-centroids` (il n'y a plus de coupures à placer) : les donner est une
erreur, de même que des centres d'une autre sorte que les points. Les extrema
d'une courbe (`exsample`) sont par exemple un bon départ pour la quantifier.

```lisp
(class-num '(0 1 2 10 11 12 20 21 22) '(3 9 18) :centroids)
;=> ((0 0 0 1 1 1 2 2 2) (1.0 11.0 21.0) 3)
```

Les classes sont numérotées par ordre de première apparition dans `data` : la
classe 0 est celle du premier point. Avec des nombres, `:sort t` les numérote
par centre croissant (la classe 0 est la plus basse) et range les centres dans
cet ordre, ce qui est commode pour une quantification. `:sort t` avec des
points en plusieurs dimensions, ou avec `:iter`, est une erreur.

```lisp
(class-num '(10 11 0 1 20 21) 3 :1d-centroids)
;=> ((0 0 1 1 2 2) (10.5 0.5 20.5) 3)
(class-num '(10 11 0 1 20 21) 3 :1d-centroids :sort t)
;=> ((1 1 0 0 2 2) (0.5 10.5 20.5) 3)
```

La classification peut aussi être détournée pour *quantifier* un flux
continu : le flux est alors quantifié non pas sur des valeurs fixées a priori,
mais sur des centres d'attraction ou des zones de stabilité propres au flux,
qui ne sont pas nécessairement équidistants. Le temps de calcul croît avec la
longueur du flux et avec le nombre de classes.

```lisp
(class-num '((0 0) (0 1) (10 10) (10 11)) 2 :centroids)
;=> ((0 0 1 1) ((0.0 0.5) (10.0 10.5)) 3)
(class-num '((0 0) (0 1) (5 5) (5 6) (10 10) (10 11)) 3 :centroids :iter 20)
;=> (0 0 1 1 2 2)
```

#### `class-sym (data classes mode &key sub ins del uncom excluded mst medians)`

Classification de formes symboliques composées de symboles arbitraires. Elle
partitionne l'arbre de recouvrement minimal construit sur les dissimilarités
entre les formes, par défaut leurs distances d'édition, en coupant ses
`classes − 1` arêtes les plus longues (lien simple ; à longueurs égales, la
première arête de l'arbre est coupée). Méthode originale et empirique,
Frédéric Voisin. Renvoie le numéro de classe de chaque forme, à partir de 0,
numérotées par ordre de première apparition ; il n'y a jamais plus de classes
que de formes distinctes.

- `mode` (un symbole de n'importe quel paquet, un mot-clé ou une chaîne ; un
  autre mode est une erreur) : `:edit-nn` (ou `nil`), distance d'édition
  absolue ; `:edit-norm`, distance d'édition relative à la longueur de la
  plus longue forme, avec ou sans `:excluded`.
- `:sub`, `:ins`, `:del`, `:uncom` : coûts de la distance d'édition (voir
  `dist-edit`).
- `:excluded` : formes exclues de la classification. Chaque forme exclue est
  numérotée d'abord, à partir de 0, et les classes trouvées suivent. Utile par
  exemple pour exclure les silences de la classification tout en les gardant
  dans la transcription.
- `:mst` : l'arbre de recouvrement minimal des formes, déjà calculé, ce qui en
  épargne le calcul. Ce calcul fait presque tout le travail de `class-sym` :
  passer l'arbre devient utile à partir de quelques centaines de formes, par
  exemple pour essayer plusieurs nombres de classes sur les mêmes données
  (environ 3,5 s pour un millier de formes, contre moins d'un dixième de
  seconde avec l'arbre). Il se construit sur les formes distinctes, dans
  l'ordre de `remove-duplicates`, avec les mêmes coûts que `class-sym`, les
  formes exclues retirées d'abord :
  `(graph-span (dist-edit (remove-duplicates data :test #'equalp) nil :uncom 0.5))`.
  Un arbre qui ne correspond pas aux données est une erreur.
- `:medians` : avec `t`, une seconde valeur décrit chaque classe, dans l'ordre
  de leurs numéros, par `(médiane lsi)`. La **médiane** est la chaîne médiane
  de la classe (*set median*, Kohonen, 1985) : la forme de la classe dont la
  somme des distances aux formes de la classe, calculées comme pour la
  classification, est la plus petite ; c'est la forme typique de la classe.
  `lsi` est la moyenne de l'indice de similarité de Levenshtein (*Levenshtein
  Similarity Index*, Helweg et al., 1998) des formes de la classe à cette
  médiane : 1 − LD / max(longueurs), LD étant la distance de Levenshtein non
  pondérée, de 0 (aucune similarité) à 1 (formes identiques). C'est la
  cohésion de la classe. Garland et al. (2012) se servent de ces médianes pour
  tester si des groupes de séquences sont distincts. Le LSI est le complément
  de la distance d'édition normalisée : 1 − `(dist-edit a b :norm t)`.

```lisp
(class-sym '((a b c) (a b d) (x y z) (x y w) (a b c d)
             (k l m n o p) (k l m n o q))
           3 :edit-norm)
;=> (0 0 1 1 0 2 2)
(class-sym '((a b c) (a b d) (x y z) (x y w) (a b c d)
             (k l m n o p) (k l m n o q))
           3 :edit-norm :medians t)
;=> (0 0 1 1 0 2 2)
;   (((A B C D) 0.8333333) ((X Y Z) 0.8333333) ((K L M N O P) 0.9166666))
```

Références : Teuvo Kohonen, « Median strings », *Pattern Recognition
Letters*, 3, 1985, p. 309-313 ; David A. Helweg, Douglas H. Cato, Peter F.
Jenkins, Claire Garrigue et Robert D. McCauley, « Geographic variation in
South Pacific humpback whale songs », *Behaviour*, 135, 1998, p. 1-27 ; Ellen
C. Garland, Matthew S. Lilley, Anne W. Goldizen, Melinda L. Rekdahl, Claire
Garrigue et Michael J. Noad, « Improved versions of the Levenshtein distance
method for comparing sequence information in animals' vocalisations: tests
using humpback whale song », *Behaviour*, 149, 2012, p. 1413-1441.

#### `graph-part (graph &optional mode n)`

Partitionne un arbre en supprimant sa ou ses arêtes les plus longues. Le seul
mode est `:distance` (par défaut). Expérimental.

C'est une classification des nœuds par le lien simple : appliquée à l'arbre
de recouvrement minimal d'un ensemble d'objets (`graph-span`), elle les
répartit en groupes d'objets proches. `class-sym` fait de même pour des
suites de symboles, comparées par leur distance d'édition.

- Sans `n`, toutes les arêtes de longueur maximale sont coupées : le nombre de
  parties dépend donc du nombre d'arêtes qui partagent cette longueur.
- Avec un entier `n`, exactement les `n − 1` arêtes les plus longues sont
  coupées (à longueurs égales, la première de l'arbre), ce qui donne `n`
  parties — jamais plus que le nombre de nœuds.

Renvoie deux valeurs : les arêtes de chaque partie (`((nœud))` pour une partie
formée d'un seul nœud), et les nœuds de chaque partie.

```lisp
(graph-part '((0 1 1) (1 2 2) (2 3 2) (3 4 1)))
;=> (((0 1 1)) ((2)) ((3 4 1)))
;   ((0 1) (2) (3 4))
(graph-part '((0 1 1) (1 2 2) (2 3 2) (3 4 1)) :distance 2)
;=> (((0 1 1)) ((2 3 2) (3 4 1)))
;   ((0 1) (2 3 4))
```

## 3. Évaluation

Mesures de distance et de ressemblance, et mesures d'information propre
issues de la théorie de l'information et de la théorie des graphes.

### 3.1 Énumérer

#### `mark-position (seq mark &optional test cons)`

Positions de `mark` dans `seq`.

```lisp
(mark-position '(a b c a b) 'a)   ;=> (0 3)
```

#### `mark-list (seq mark &key mark-test seg-test)`

Les segments qui commencent par chaque marque, avec leurs positions :
`((segment positions) ...)`. Si `mark` vaut `nil`, chaque symbole distinct de
`seq` est une marque. En cas de répétitions locales, c'est la première
occurrence du symbole qui est retenue.

Les segments dépendent de classes d'équivalence qui peuvent être définies
librement :

- `:mark-test` : identité des marques, un prédicat binaire (par défaut
  `#'equalp`). Par exemple, une marque peut être définie comme un mouvement
  ascendant.
- `:seg-test` : identité des segments, un prédicat binaire (par défaut
  `#'equalp`). Des segments non identiques mais proches peuvent alors être
  regroupés en un seul.

```lisp
(mark-list '(a b c a b d) 'a)
;=> (((A B C) (0)) ((A B D) (3)))

;; les segments à moins de 2 en distance d'édition comptent comme identiques
(mark-list '(a b c d a x y a b e d a w z) 'a
           :seg-test (lambda (a b) (< (dist-edit a b) 2)))
;=> (((A B C D) (0 7)) ((A X Y) (4)) ((A W Z) (11)))
```

#### `motif-position (motif seq &key diss l-var sub ins del uncom test)`

Toutes les positions d'un motif dans une
suite de symboles, ou d'une chaîne dans une chaîne, sous forme de paires
`(début fin)`. Les occurrences peuvent se chevaucher : `(a a)` est trouvé en
0, 1 et 2 dans `(a a a a)`.

- `:diss` : dissimilarité maximale acceptée, mesurée par la distance d'édition
  divisée par la longueur du plus long du motif et du segment comparé (avec
  `:l-var` 0, la longueur du motif). 0 : motifs identiques seulement ; 0.5 :
  motifs différant au plus de la moitié de leurs éléments.
- `:l-var` : variation maximale de longueur des motifs trouvés, en fraction de
  la longueur du motif (0 par défaut : même longueur seulement).
- `:test` : identité des éléments (par défaut `#'equalp`). Par exemple, avec
  des motifs formés de paires, un test sur le premier élément de chaque
  paire.
- `:sub`, `:ins`, `:del`, `:uncom` : coûts de la distance d'édition (voir
  `dist-edit`).

Les nombres sont traités comme des symboles arbitraires : la distance entre
`(0 2 1 1)` et `(0 1 1 1)` est la même qu'entre `(0 2 1 1)` et `(0 0 1 1)`,
puisqu'un seul symbole change. Les motifs peuvent être formés d'éléments qui
sont eux-mêmes des listes, par exemple `((a 1) (b 1) (c 1))`.

```lisp
(motif-position '(a b) '(a b c a b d a b))
;=> ((0 1) (3 4) (6 7))
(motif-position '(a b) '(a b c a c d a b))
;=> ((0 1) (6 7))
(motif-position '(a b) '(a b c a c d a b) :diss 0.5)
;=> ((0 1) (3 4) (6 7))
(motif-position "ab" "xabyAB")                   ; chaînes : casse ignorée (equalp)
;=> ((1 2) (4 5))
(motif-position "ab" "xabyAB" :test #'char=)
;=> ((1 2))
```

#### `motif-list (seq out &key diss l-var n sub ins del uncom test)`

La liste des motifs répétés dans `seq`, avec leurs positions :
`((motif (début fin) ...) ...)`.

- `out` : `:length` (ou `nil`) trie par longueur décroissante des motifs,
  `:freq` par fréquence décroissante ; une autre valeur est une erreur.
- Quand un motif est une sous-séquence exacte d'un motif plus long et
  apparaît toujours à l'intérieur de celui-ci, seules les positions du motif
  le plus long sont données.
- `:diss` : dissimilarité maximale (0–1, distance d'édition relative). Seule
  la première occurrence de chaque motif est donnée, suivie des positions de
  ses répétitions plus ou moins différentes ; ces répétitions ne sont pas
  listées comme motifs à part entière.
- `:l-var` : tolérance sur la variation de longueur des motifs semblables, en
  fraction de leur longueur. Elle est implicitement liée à `:diss` : admettre
  une variation de longueur n'a guère de sens si le seuil de dissimilarité
  est 0.
- `:n` : les longueurs des motifs, un maximum `n` (longueurs 2 à `n`) ou une
  liste `(min max)`. Par défaut, de 3 à la moitié de la longueur de `seq` :
  les répétitions de 1 ou 2 éléments ne sont donc trouvées que si on les
  demande.
- `:sub`, `:ins`, `:del`, `:uncom` et `:test` règlent la distance
  d'édition (voir `dist-edit`) ; `:test` est aussi l'identité des éléments
  pour les répétitions exactes.

La recherche est exhaustive : son temps croît vite avec la longueur de la
séquence. Pour des répétitions exactes, elle prend quelques dixièmes de
seconde pour 120 éléments ; avec une tolérance (`:diss`), chaque motif
candidat est comparé à chaque fenêtre de la séquence (chaque distance
d'édition s'arrête dès qu'elle dépasse la tolérance), ce qui est plus long :
quelques secondes pour 120 éléments.

```lisp
(motif-list '(a b c a b c d a b c) nil)
;=> (((A B C) (0 2) (3 5) (7 9)))
```

#### `graph-nodes (graph)`, `graph-leaves (graph)`

Tous les nœuds d'un graphe (chacun une fois, comparés avec `equal` ; triés :
les nombres d'abord, puis par nom), et ses extrémités (feuilles, les nœuds de
degré 1), triées de la même façon.

```lisp
(graph-nodes '((a b 1) (b c 2) (b d 1)))    ;=> (A B C D)
(graph-leaves '((a b 1) (b c 2) (b d 1)))   ;=> (A C D)
```

#### `graph-degree (node graph)`

Le degré d'un nœud : le nombre d'arêtes en ce nœud (0 s'il n'est pas dans le
graphe ; une arête d'un nœud vers lui-même compte une fois). Une liste de
nœuds donne la liste de leurs degrés, et `nil` les degrés de tous les nœuds,
dans l'ordre de `graph-nodes`. Les feuilles (`graph-leaves`) sont les nœuds de
degré 1.

```lisp
(graph-degree 'b '((a b 1) (b c 2) (b d 1)))    ;=> 3
(graph-degree '(b d) '((a b 1) (b c 2) (b d 1))) ;=> (3 1)
(graph-degree nil '((a b 1) (b c 2) (b d 1)))   ;=> (1 3 1 1), pour (A B C D)
```

#### `graph-path (from to graph)`

Les nœuds du chemin entre deux nœuds d'un arbre (`nil` s'ils ne sont pas
reliés). Dans un graphe qui n'est pas un arbre, c'est le plus court chemin en
distance (algorithme de Dijkstra ; les distances doivent être positives ou
nulles). Seuls les deux nœuds de chaque arête `(nœud-a nœud-b distance)` sont
comparés, jamais la distance. Les nœuds sont comparés avec `equal` : les
chaînes sont sensibles à la casse, et les nœuds ne peuvent pas être des
listes (une liste représente plusieurs nœuds).

- `from` ou `to` à `nil` : les chemins de l'autre nœud vers chaque feuille de
  l'arbre.
- `from` et `to` à `nil` : les chemins entre toutes les paires de feuilles.
- `from` et/ou `to` liste de nœuds : les chemins pour chacun d'eux.

```lisp
(graph-path 'a 'c '((a b 1) (b c 2) (b d 1)))   ;=> (A B C)
(graph-path 'a 'b '((a b 1) (b c 2) (b d 1)))   ;=> (A B)
(graph-path 'a nil '((a b 1) (b c 2) (b d 1)))  ;=> ((A B C) (A B D))
(graph-path nil nil '((a b 1) (b c 2) (b d 1))) ;=> ((A B C) (A B D) (C B D))
```

### 3.2 Comparer : distances et dissimilarités

Pour toutes les fonctions de distance, quand le premier argument est une
liste d'éléments (points ou séquences) et le second `nil`, le résultat est la
**semi-matrice des distances** entre tous les éléments, sous forme de liste de
`(i j d(i,j))` :

```lisp
(dist-euclidean '((0 0) (3 4) (6 8)) nil)
;=> ((0 1 5.0) (0 2 10.0) (1 2 5.0))
```

#### `dist-euclidean (a b)`

Distance euclidienne. Tous les points doivent avoir la même dimension, qui
est la longueur de la liste de leurs coordonnées : chaque rang de la liste est
la coordonnée du point sur la dimension correspondante.

```lisp
(dist-euclidean '(0 0) '(3 4))   ;=> 5.0
```

#### `dist-cityblock (a b)`

Distance de Manhattan (*city-block*) : la somme des différences absolues sur
chaque dimension. Comme pour la distance euclidienne, tous les points doivent
avoir la même dimension.

```lisp
(dist-cityblock '(0 0) '(3 4))    ;=> 7
```

#### `dist-hamming (a b &optional norm test)`

Distance de Hamming, employée en théorie de l'information, entre des
séquences de même longueur : le nombre de positions où elles diffèrent,
divisé par la longueur des séquences. Elle vaut 0 pour des séquences
identiques et 1 pour des séquences entièrement différentes.

- `norm` : distance normalisée (`t`, par défaut) ou décompte brut (`nil`) ;
- `test` : identité des éléments (`#'eq` par défaut). Par exemple, un test qui
  considère deux lettres comme identiques quand leurs codes ASCII diffèrent
  au plus de 1.

```lisp
(dist-hamming '(a b c d) '(a x c y))       ;=> 0.5
(dist-hamming '(a b c d) '(a x c y) nil)   ;=> 2
```

#### `dist-edit (seq1 seq2 &key sub ins del uncom norm test)`

Distance d'édition (distance de Levenshtein) entre deux suites de symboles :
une mesure de dissimilarité égale au coût minimal des insertions, suppressions
et substitutions qui transforment une suite en l'autre.

- `:sub`, `:ins`, `:del` : coût de la substitution, de l'insertion et de la
  suppression d'un symbole (1 par défaut) ;
- `:uncom` : coût de la substitution d'un symbole qui n'est pas commun aux
  deux suites (0 par défaut) ;
- `:norm` : distance absolue (`nil`, par défaut) ou relative à la longueur de
  la plus longue suite (`t`) ;
- `:test` : identité des éléments (`#'equalp`).

La longueur de la plus longue suite moins la distance d'édition donne la
longueur de la plus longue sous-suite commune. Fonctionne sur des listes, des
chaînes et des symboles.

```lisp
(dist-edit '(a b c) '(a b c))            ;=> 0
(dist-edit "kitten" "sitting")           ;=> 3
(dist-edit '(a b c) '(a c))              ;=> 1
(dist-edit '(a b c) '(a c) :sub 0)       ;=> 1   ; une suppression reste nécessaire
(dist-edit '(a b c) '(a c) :del 0)       ;=> 0   ; supprimer b ne coûte rien
(dist-edit '(a b c) '(a c) :del 5)       ;=> 5   ; une suppression est inévitable
(dist-edit '(a b c) '(a c) :uncom 1)     ;=> 2   ; b n'est pas dans (a c)
(dist-edit '(a b c d) '(a b) :norm t)    ;=> 0.5
```

#### `dist-multi-edit (seq1 seq2 wgth &key sub ins del uncom test)`

Distance d'édition multidimensionnelle. Chaque élément d'une suite est décrit
par plusieurs descripteurs qualitatifs (symboles arbitraires), un par rang
d'une liste, par exemple `(hauteur durée)`. La distance d'édition est
appliquée à chaque dimension descriptive, puis pondérée. Tous les éléments
doivent avoir le même nombre de descripteurs.

`wgth` donne le poids de chaque dimension : un nombre donne le même poids à
toutes, une liste un poids par dimension (une liste trop courte est complétée
avec son dernier poids, une liste trop longue est tronquée, avec un message).
Les poids sont normalisés pour que leur somme vaille 1 ; un poids de 0 ignore
une dimension, et si tous valent 0 la distance est 0. Les autres options sont
celles de `dist-edit`.

```lisp
(dist-multi-edit '((a 1) (b 2)) '((a 1) (c 2)) 1)            ;=> 0.25
(dist-multi-edit '((a 1 x) (b 2 y)) '((a 1 x) (c 2 z)) '(2 1 1)) ;=> 0.375
```

#### `dist-structure (a b &key w-occ w-rep test)`

Distance (dissimilarité) entre des séquences du point de vue de leur
**structure**. Le calcul — original, empirique et expérimental — compare les
occurrences et les répétitions dans chaque séquence, au moyen de la distance
d'édition. Il est normalisé de 0 (ressemblance complète) à 1 (dissemblance
complète).

- `:w-occ` : poids donné aux occurrences des éléments ;
- `:w-rep` : poids donné aux répétitions ;
- `:test` : identité des éléments (`#'equalp` par défaut) ; les éléments
  peuvent être de n'importe quel type (symboles, nombres, chaînes, listes…).

```lisp
;; même structure : distance 0
(dist-structure '(a b a c a d a e a f g h) '(1 2 1 3 1 4 1 5 1 6 7 8))   ;=> 0.0
;; mêmes éléments et mêmes fréquences, disposition différente
(dist-structure '(a b a c a d a e a f g h) '(a a a a a b c d e f g h))   ;=> 0.33333334
;; répétitions contiguës : très différent
(dist-structure '(a b a c a d a e a f g h) '(x x x x y y y x x y y y))   ;=> 0.875
```

#### `dist-graph (v1 v2 graph)`

Distance entre deux nœuds d'un graphe : la longueur du plus court chemin
entre eux (algorithme de Dijkstra, voir `graph-path`), 0 d'un nœud à
lui-même, `nil` s'il n'y a pas de chemin. Une liste de nœuds `v2` donne la
liste de leurs distances à `v1`, et `nil` les distances de `v1` à tous les
nœuds, dans l'ordre de `graph-nodes`.

```lisp
(dist-graph 'a 'c '((a b 1) (b c 2) (b d 1)))       ;=> 3
(dist-graph 'a '(c d) '((a b 1) (b c 2) (b d 1)))   ;=> (3 2)
(dist-graph 'a nil '((a b 1) (b c 2) (b d 1)))      ;=> (0 1 3 2), pour (A B C D)
```

#### `dist-set (a b &key measure test key)`

Distance entre des **ensembles** : l'ordre et les répétitions des éléments
sont ignorés, seuls comptent les éléments présents (par exemple les hauteurs
d'un accord, ou le vocabulaire de deux mélodies). Elle vaut 0 pour les mêmes
éléments (deux ensembles vides aussi) et 1 pour des ensembles sans élément
commun. Pour comparer des suites en tenant compte de l'ordre, voir
`dist-edit` et `dist-structure`.

- `:measure` (un symbole de n'importe quel paquet, un mot-clé ou une chaîne) :
  - `jaccard` (ou `nil`, par défaut) : distance de Jaccard,
    1 − |a ∩ b| / |a ∪ b|, la proportion des éléments qui ne sont pas communs
    parmi tous les éléments des deux ensembles ;
  - `sorensen` : distance de Sørensen-Dice, 1 − 2 |a ∩ b| / (|a| + |b|). Elle
    compte deux fois les éléments communs, et reste donc inférieure ou égale
    à la distance de Jaccard ;
  - `mountford` : distance de Mountford, 1 / (1 + M), avec l'indice de
    Mountford M = 2j / (2|a||b| − (|a| + |b|) j), où j = |a ∩ b|. L'indice M
    est infini pour deux ensembles identiques, d'où cette normalisation de 0
    à 1 ;
- `:test` : identité des éléments (`#'equalp` par défaut) ;
- `:key` : la partie des éléments comparée (`#'identity` par défaut).

Comme pour les autres distances, `b` à `nil` donne la semi-matrice des
distances entre tous les ensembles de `a`.

```lisp
(dist-set '(do mi sol) '(mi sol si))                      ;=> 0.5
(dist-set '(do do mi sol do) '(sol mi do))                ;=> 0.0   ; ordre et répétitions ignorés
(dist-set '(do mi sol) '(mi sol si) :measure :sorensen)   ;=> 0.3333333
(dist-set '(do mi sol) '(mi sol si) :measure :mountford)  ;=> 0.6
(dist-set '((do mi sol) (mi sol si) (re fa la)) nil)
;=> ((0 1 0.5) (0 2 1.0) (1 2 1.0))
```

#### `dist-jaccard-bin (a b &key test key)`

Distance de Jaccard entre deux vecteurs binaires de même longueur, qui
indiquent la présence ou l'absence de quelque chose à chaque position (par
exemple les 12 classes de hauteurs d'un accord) : parmi les positions
présentes dans `a` ou dans `b`, la proportion de celles qui ne le sont que
dans l'un des deux. Les positions absentes des deux ne comptent pas.

`:test` est ici un prédicat qui dit si une valeur est présente ; par défaut,
toute valeur autre que `nil` et 0 (1 ou `t` : présent ; 0 ou `nil` : absent).

```lisp
;; do-mi-sol et mi-sol-si en classes de hauteurs (do = 0)
(dist-jaccard-bin '(1 0 0 0 1 0 0 1 0 0 0 0)
                  '(0 0 0 0 1 0 0 1 0 0 0 1))   ;=> 0.5
```

**Référence.** Paul Jaccard a proposé son coefficient pour comparer la flore
de différentes zones des Alpes : la proportion des espèces communes à deux
zones parmi toutes les espèces présentes dans l'une ou l'autre (Paul Jaccard,
« Étude comparative de la distribution florale dans une portion des Alpes et
du Jura », *Bulletin de la Société vaudoise des sciences naturelles*, 37,
1901, p. 547-579). La taxinomie numérique en a fait la mesure standard pour
les données binaires de présence et d'absence, à côté du *simple matching
coefficient*, qui compte aussi les positions absentes des deux (Peter H. A.
Sneath et Robert R. Sokal, *Numerical Taxonomy*, San Francisco, W. H. Freeman,
1973). Ne pas compter ces positions est justement le propos : deux accords ne
se ressemblent pas parce qu'aucun des deux ne contient fa♯.

### 3.3 Quantifier : information, diversité

#### `histogram (data &key test thes)`

Histogramme de données, sous forme de `(élément effectif)`. Avec des données
numériques, le résultat est trié par valeur croissante ; avec des symboles
arbitraires, par fréquence décroissante, les éléments de même fréquence dans
leur ordre de première apparition (dans `data`, ou dans `:thes`).

- `:test` : identité des éléments (`#'equalp` par défaut : les chaînes
  ignorent la casse, `1` et `1.0` sont identiques ; `#'equal` pour les
  distinguer) ;
- `:thes` : les éléments à compter, à l'exclusion des autres.

```lisp
(histogram '(a b a c a b))           ;=> ((A 3) (B 2) (C 1))
(histogram '(3 1 2 1 3 3))           ;=> ((1 2) (2 1) (3 3))
(histogram '(a b a) :thes '(a b c))  ;=> ((A 2) (B 1) (C 0))
(histogram '("The" "cat" "the"))     ;=> (("The" 2) ("cat" 1))
```

#### `entropy (data &key mode window step test)`

Estimation de l'entropie d'un ensemble de données ou d'une séquence.

`:mode` (un symbole de n'importe quel paquet, un mot-clé ou une chaîne, comme
`'shannon-2`, `:shannon-2` ou `"shannon-2"` ; un autre mode est une erreur) :

- `nil` ou `shannon-2` (par défaut) : entropie de Shannon en base 2 ;
- `shannon-n` : entropie de Shannon en base n, pour n symboles distincts ;
- `shannon-e` : logarithme népérien ;
- `conditional` : entropie conditionnelle H(xₜ₊₁ | xₜ), en base 2 ;
- `cond-sh` : entropie des paires de symboles successifs divisée par 2, en
  base n (expérimental) ;
- `pir` : taux d'information prédictive du modèle de Markov d'ordre 1, en
  base 2 (Abdallah & Plumbley 2009).

L'entropie de Shannon d'une suite aléatoire de deux symboles tend vers 1.0.
Elle vaut 1 quand les symboles sont exactement — et globalement —
équiprobables, et 0 quand un seul symbole est répété, aucune information
n'étant présente. En codage binaire, elle s'exprime en information par bit.
Avec plus de deux symboles distincts, l'information peut s'exprimer par bit
(`shannon-2`, maximum log₂ N) ou être normalisée en base N, le nombre de
symboles distincts (`shannon-n`, maximum 1). Tout ensemble ou toute suite de
symboles peut être mesuré, y compris des listes de symboles.

L'entropie de Shannon repose sur la probabilité globale de chaque symbole et
ne tient pas compte de leur disposition. Les deux autres modes regardent les
**successions** de symboles :

- `conditional` est l'entropie conditionnelle au sens de la théorie de
  l'information : l'incertitude sur un symbole quand on connaît le précédent,
  H(paires) − H(premiers éléments des paires). Elle vaut 0 quand chaque
  symbole détermine le suivant (une suite périodique, comme `abab…` ou
  `abcabc…`), et rejoint l'entropie de Shannon quand les successions sont
  aléatoires.
- `cond-sh` est l'entropie des paires de symboles successifs, divisée par 2
  (un logarithme en base n² au lieu de n) : une entropie par symbole calculée
  sur des blocs de deux. Elle voit aussi l'ordre, mais ne descend pas sous 0,5
  environ pour une suite périodique, et ses probabilités sont divisées par la
  longueur de la suite plutôt que par le nombre de paires, ce qui l'écarte un
  peu de l'entropie des paires sur des suites courtes.

Le mode `pir` mesure autre chose que l'incertitude : le **taux d'information
prédictive** (PIR) d'Abdallah & Plumbley (2009), H(P²) − H(P), P la matrice
des transitions estimée sur la suite. C'est l'information que le présent
apporte sur l'avenir quand on connaît le passé. Il est nul pour une suite
parfaitement prévisible (`abcabc…`) comme pour une suite aléatoire, et maximal
entre les deux : une mesure de l'« intérêt » d'une suite, entre la répétition
et le bruit. Les états sont pesés par la distribution stationnaire de P, comme
chez Abdallah & Plumbley, ce qui rend le PIR toujours positif ou nul ; la ligne
d'un symbole jamais suivi de rien (vu seulement à la fin) est remplacée par la
fréquence des symboles, comme si la suite repartait. Voir aussi
[`information-dynamics`](#information-dynamics-seq-key-measure-alpha-forget-test),
la même information, événement par événement.

`:window` et `:step` suivent l'évolution de l'entropie le long de la
séquence : l'entropie de chaque fenêtre est renvoyée, dans une liste. Ils se
décrivent comme pour les filtres (voir les fenêtres, en 1.2) ; par défaut,
`:step` vaut `1.0`, des fenêtres bout à bout, et un `:step` plus petit donne
des fenêtres glissantes qui se chevauchent. `:test` est l'identité des
éléments (`#'equalp` par défaut). Le résultat est toujours un flottant (ou
une liste de flottants).

```lisp
(entropy '(a a a a))                           ;=> 0.0
(entropy '(a b a b))                           ;=> 1.0
(entropy '(a b c d))                           ;=> 2.0
(entropy '(a b a c) :mode :shannon-n)          ;=> 0.9463947
(entropy '(a b a b a b) :mode :conditional)    ;=> 0.0
(entropy '(a a b b) :mode :conditional)        ;=> 0.66666675
(entropy '(a b a b a b) :mode :cond-sh)        ;=> 0.5141604
(entropy '(a b c a b c a b c) :mode :pir)      ;=> 0.0   ; prévisible
(entropy '(a b a c a d a e f g h a b a c a k a m n o) :mode :pir)
;=> 0.489035
(entropy '(a b a b a a a a) :window 1/4)       ;=> (1.0 1.0 0.0 0.0)
(entropy '(a b a b a a a a) :window 4 :step 1/2)
;=> (1.0 0.8112781 0.0)   ; abab, abaa, aaaa
```

#### `self-info (data elt &optional test)`

Information propre d'un élément : −log₂ de sa fréquence dans `data`, `nil` si
l'élément est absent (son information est infinie) ou si `data` est vide.
L'élément peut être de n'importe quel type ; `test` est l'identité des
éléments (`#'equalp` par défaut). Avec `elt` = `nil`, donne chaque élément, du
plus informatif au moins informatif (à quantité égale, dans leur ordre de
première apparition).

```lisp
(self-info '(a b a c) 'a)    ;=> 1.0
(self-info '(a b a c) nil)   ;=> ((B 2.0) (C 2.0) (A 1.0))
```

#### `inner-dynamic (seq &optional test)`

Dynamique de la distribution des symboles, dans
une séquence, calculée en intégrant l'analyse des contrastes et des marques, 
selon leur nouveauté (première apparition) et leurs échos (répétitions) dans la séquence.
Ecrit ici à partir du « profil d'énergie » décrit par Paolo Aralla (cf. aussi
Baboni-Schilingi, Giacomo Platini). Expérimental. `test` est l'identité des
éléments (`#'equalp` par défaut).

Elle calcule l'*Energy-profile* de Paolo Aralla (Aralla 2002, section 5) : la valeur
absolue de la dérivée de la valeur absolue de sa *New/Old-Analysis*
(section 3), qui pondère l'ordre d'entrée des événements donné par la matrice
des contrastes. Les résultats reproduisent les exemples chiffrés de
l'article ; par exemple, `(inner-dynamic '(a b c b a))` donne
`(20 13 11 10 29)`, comme son exemple 9. Les valeurs des silences qui encadrent
la séquence ne sont pas renvoyées.

```lisp
(inner-dynamic '(a b a c a d a e))   ;=> (34 24 25 125 17 145 10 154)
```

#### `information-dynamics (seq &key measure alpha forget test)`

La dynamique de l'information d'une séquence, événement par événement, pour un
auditeur qui l'apprend en l'écoutant (Abdallah & Plumbley 2009). L'auditeur
suit la séquence avec un modèle de Markov d'ordre 1 qu'il apprend au fur et à
mesure : à chaque élément x, venu après z, il mesure avec le modèle appris
jusque-là, puis apprend la transition de z à x. Une valeur par élément, en
bits, selon `:measure` (un symbole de n'importe quel paquet, un mot-clé ou une
chaîne) :

- `surprise` (par défaut) : −log₂ p(x|z), la surprise de x après z ;
- `uncertainty` : l'entropie de la prédiction faite après z, avant x ;
- `predictive-info` : KL(p(Y|x) ‖ p(Y|z)), ce que x apprend sur l'élément
  suivant Y ;
- `all` : la liste (surprise incertitude info-prédictive) de chaque élément.

Le premier élément n'a pas de valeur (`nil`) : rien ne le précède. L'auditeur
connaît dès le départ l'alphabet de la séquence : un élément nouveau a la
surprise log₂ n, n le nombre d'éléments distincts. `:alpha` (1 par défaut)
lisse ses probabilités : au début, tout est possible ; plus il est petit, plus
l'auditeur se fie à ce qu'il a entendu. `:forget` (1 par défaut, au plus 1)
multiplie ses comptes à chaque élément : en dessous de 1, il oublie peu à peu et
s'adapte aux changements. `:test` est l'identité des éléments (`#'equalp` par
défaut).

Elle complète `inner-dynamic`, le profil d'énergie d'Aralla, qui est aussi une
valeur par élément : `inner-dynamic` mesure la nouveauté par rapport à toute la
mémoire, la surprise l'écart à une prédiction. Sur la séquence de l'exemple
ci-dessous, `inner-dynamic` marque fortement le *retour* de `a b` (3218), alors
que la surprise *tombe* à 1 bit quand le motif `a b a c` est reconnu, puis
remonte à plus de 6 bits sur `k` et `m`, qui rompent le motif.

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

Référence : S. A. Abdallah & M. D. Plumbley, « Information Dynamics and the
Perception of Temporal Structure », dans Mayor, Ruh & Plunkett (éd.),
*Connectionist Models of Behaviour and Cognition II*, World Scientific, 2009,
p. 179-190. Les fonctions viennent de neuromuse (`src/maths.lisp`), qui donne
les mêmes valeurs, en nats.

#### `graph-length (graph)`

La longueur totale d'un graphe : la somme des longueurs de ses arêtes. Pour
l'arbre de recouvrement minimal d'un ensemble d'objets (`graph-span`), c'est
une mesure de leur diversité : plus les objets diffèrent entre eux, plus
l'arbre est long. Elle complète ainsi les mesures d'information de cette
section.

```lisp
(graph-length '((a b 1) (b c 2) (b d 1)))       ;=> 4
```

## 4. Lecture et écriture de fichiers

#### `read-text (file &key mode sep rem-test columns)`

Importe dans une liste les données d'un fichier texte. Modes :

- `t` (*lignes*, par défaut) : chaque ligne devient une liste de symboles ou de
  nombres, même une ligne d'un seul mot (`((1) (2) (3))` pour un nombre par
  ligne) ; les lignes vides sont ignorées ;
- `nil` (*à plat*) : une seule liste plate de chaînes ;
- `:charcode` : les segments du fichier sous forme de listes de codes de
  caractères (points de code Unicode), pour une analyse caractère par
  caractère.

Un autre mode est une erreur. Les fichiers UTF-8 sont lus directement.

`:sep` est une chaîne de caractères séparateurs, en plus des blancs (espaces,
tabulations, retours à la ligne), ou `t` pour les signes de ponctuation
usuels. Avec `:charcode`, ce peut aussi être une liste de caractères ou de
codes, ou `(:ignore c ...)` pour séparer à chaque caractère qui n'est ni une
lettre ni un chiffre (dans n'importe quel alphabet), sauf `c ...`.
`:rem-test` est un prédicat désignant les mots à supprimer (par exemple les
mots de moins de quatre lettres), dans tous les modes : il reçoit les mots
tels qu'ils sont renvoyés (symboles ou nombres en mode lignes, où une ligne
dont tous les mots sont supprimés donne `()` ; chaînes en mode à plat ; listes
de codes avec `:charcode`).

En mode lignes, les mots sont lus comme des symboles ou des nombres Lisp, avec
`*read-eval*` à faux : la macro de lecture `#.` d'un fichier texte n'est
jamais évaluée. Un mot qui ne peut pas être lu ainsi (`#.(...)`, ou des signes
comme `)` ou `#`) est conservé sous forme de chaîne.

```lisp
;; alist.txt contient des lignes comme "0, 1 2;"
(read-text "alist.txt" :sep ",;")   ;=> ((0 1 2) (1 3 4) (2 5 6))
;; un fichier contenant "été, ça" (deux lignes : "été," et "ça")
(read-text "words.txt" :mode :charcode :sep ",")   ;=> ((233 116 233) (231 97))
```

`:columns` (avec les modes `t` et `:charcode`) renvoie les colonnes du fichier
au lieu de ses lignes : les premiers éléments de toutes les lignes, puis les
deuxièmes… ; toutes les lignes doivent avoir la même longueur, sinon c'est une
erreur.

```lisp
;; image.txt contient "x.x" et "..x"
(read-text "image.txt" :mode :charcode :columns t)   ;=> ((120 46) (46 46) (120 120))
```

**Importer un sonagramme.** Un sonagramme se lit comme une suite de spectres
instantanés, chacun devenant un « mot » à classer (`class-sym`, `class-num`) :

- **Sonic Visualiser** (version 4.1 ou plus) exporte les données d'un
  sonagramme en CSV (*File > Export Annotation Layer*, sur le calque du
  sonagramme) : une ligne d'en-tête facultative (`TIME`, `BIN 1`, `BIN 2`…),
  puis une ligne par instant, le temps puis l'amplitude de chaque bande de
  fréquence (des amplitudes, non des décibels). Chaque ligne est déjà un
  spectre :

  ```lisp
  (let* ((lines (read-text "sonagramme.csv" :sep ","))
         (spectres (mapcar #'cdr (cdr lines))))   ; sans l'en-tête ni le temps
    ;; chaque spectre en un mot de 0 et de 1, selon un seuil d'amplitude
    (mapcar (lambda (s) (mapcar (lambda (a) (if (> a 0.1) 1 0)) s)) spectres))
  ```

- **Une image** (un sonagramme exporté en image par Sonic Visualiser, une
  capture d'Audacity, un sonagramme publié) se convertit en texte avec
  [jp2a](https://github.com/Talinx/jp2a) (`brew install jp2a` ou
  `sudo port install jp2a` sur macOS, `sudo apt install jp2a` sur Debian et
  Ubuntu), avec une palette sans espace, qui va du sombre au
  clair : avec `jp2a --width=300 --height=45 --chars=.x sonagramme.png >
  sonagramme.txt`, le noir de l'image devient `.` et le blanc `x`. Chaque
  ligne du texte est alors une fréquence, et chaque colonne un instant :
  `:columns t` donne les spectres. C'est la méthode de l'exemple du
  [rougequeue noir](exemples/rougequeue-noir.md) : cette commande, sur son
  image, redonne exactement son texte de 2011.

  ```lisp
  (read-text "sonagramme.txt" :mode :charcode :columns t)
  ```

- **Audacity** n'exporte pas les données de son sonagramme : il exporte le
  spectre d'une sélection (*Analyze > Plot Spectrum > Export*, deux colonnes
  séparées par des tabulations, la fréquence et le niveau en dB) et les
  étiquettes d'une piste d'étiquettes (*File > Export > Export Labels*, une
  ligne par étiquette : début, fin, texte), qui se lisent avec `read-text`.
  Pour un sonagramme entier, passer par une image et jp2a.

#### `write-list (list file &optional mode)`

Écrit une liste dans un fichier, un élément par ligne. Les sous-listes sont
écrites sans parenthèses, si bien que `read-text` les relit. Modes : `:lisp`
écrit toute la liste entre parenthèses ; `:coll` écrit un fichier `coll` de
Max, une ligne `index, données;` par élément, à partir de l'index 0 (les
sous-listes sont aplaties, les nombres non entiers sont écrits en décimal, les
symboles en minuscules pour Max (sauf si leur nom contient des minuscules,
comme `|Ab|`), et les chaînes, ou les symboles contenant des espaces, des
virgules ou des points-virgules, sont mis entre guillemets).

```lisp
(write-list '((a b c) (1 2 3)) "out.txt")   ; out.txt : "A B C" / "1 2 3"
(read-text "out.txt")                       ;=> ((A B C) (1 2 3))
(write-list '((60 62 64) 72 (a b)) "notes.txt" :coll)
;; notes.txt : "0, 60 62 64;" / "1, 72;" / "2, a b;"
```

#### `display-list (list &optional recursive)`

Affiche chaque élément d'une liste sur sa propre ligne, indenté selon sa
profondeur.

#### `seq>plot (seq &key out dimension start duration low high width height mode labels)`

Dessine une suite, avec des caractères pour en voir l'allure dans le listener
(Emacs/SLIME) ou dans un terminal, par exemple en ssh, ou dans une image SVG,
sans autre dépendance. `seq` est une liste d'évènements classés
chronologiquement, chacun une liste `(temps valeur₀ valeur₁ …)`. Le temps est
tracé en x, proportionnellement (les colonnes restent vides là où il n'y a pas
d'évènement), et la valeur de la dimension `:dimension` (0 par défaut,
`(nth dimension (cdr évènement))`, un nombre) en y, entre son maximum (écrit en
haut) et son minimum (écrit en bas) ; sous le tracé sont écrits le temps du
début et celui de la fin de la fenêtre. Avec des caractères, chaque colonne
marque tous les évènements de son intervalle de temps : quand il y a plus
d'évènements que de colonnes, elle en montre toute l'étendue, et aucun
extremum ne se perd.

- `:out` : `nil` (par défaut) ou `t` dessine avec des caractères dans le
  listener ; un flux (stream), dans ce flux ; un chemin (chaîne ou pathname)
  écrit une image SVG dans ce fichier (de type `svg` s'il n'a pas de type) et
  renvoie son nom ;
- `:start` et `:duration` : la fenêtre à tracer, à partir du temps `:start`
  (le premier évènement par défaut), pendant `:duration` (jusqu'au dernier
  évènement par défaut) ;
- `:low` et `:high` : le bas et le haut du tracé, pour zoomer en y (le minimum
  et le maximum des valeurs par défaut) ; les valeurs en dehors ne sont pas
  tracées ;
- `:width` et `:height` : la taille du tracé, en caractères (72 et 16 par
  défaut), ou en pixels pour le SVG (720 et 240 par défaut) ;
- `:mode` : pour le SVG, `:line` (par défaut) relie les évènements, `:points`
  trace un point par évènement ;
- `:labels` : `t` (par défaut) écrit le haut, le bas, et les temps du
  début et de la fin de la fenêtre ; `nil` ne laisse que le tracé.

Un évènement qui n'est pas une liste, un temps ou une valeur qui n'est pas un
nombre, une fenêtre sans évènement, une borne `:low` ou `:high` qui n'est pas
un nombre, un bas au-dessus du haut, ou un autre `:mode` sont des erreurs.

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

![La suite, en SVG](pictures/seq-plot.svg)

`seq` peut aussi être une liste de nombres, un flux décrit par une seule
valeur (comme pour `class-num :1d-centroids`) : chaque nombre est tracé à son
rang, pris comme temps, et un `nil` est une valeur absente, laissée vide (la
ligne du SVG y est coupée).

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

Écrit une suite de notes en [notation ABC](https://abcnotation.com/), un
format texte que lisent de nombreux logiciels (abcm2ps, EasyABC, MuseScore
avec un greffon…), pour la voir en partition ou l'écouter. `seq` est une
liste de notes MIDI (60 est le do central) ; une note non entière est arrondie
au demi-ton, une liste de notes est un accord, et un `nil` est un silence. Les
notes ou les accords égaux consécutifs n'en forment qu'un. Les altérations sont
des dièses, avec des bécarres là où il le faut (en ABC, une altération vaut
jusqu'à la fin de la mesure, ici du morceau).
Il n'y a pas de métrique (`M:none`), donc pas de barre de mesure.

- `:out` : `nil` (par défaut) renvoie le texte ABC ; `t` l'affiche dans le
  listener ; un flux (stream) le reçoit ; un chemin (chaîne ou pathname)
  l'écrit dans ce fichier et renvoie son nom ;
- `:title` : le titre du morceau (`T:`, « refrains » par défaut) ;
- `:rhythm` : `nil` (par défaut), sans rythme : chaque note sans durée ; `t`,
  chaque note dure son nombre de positions divisé par `:unit` (1 par défaut),
  en doubles croches (`L:1/16`).

Une valeur qui n'est ni un nombre, ni une liste de nombres, ni `nil` est une
erreur.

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

Une suite quantifiée (par `class-num` ou `filt-quantize`) devient ainsi une
mélodie : voir l'exemple [Quantifier une F0 : *Hìndèhú*](exemples/hindehu.md).

#### `seq>ly (seq &key out title rhythm unit)`

Écrit une suite de notes pour [LilyPond](https://lilypond.org/), au quart de
ton, et peut en faire une partition (SVG, PDF ou PNG). Comme `seq>abc`, `seq`
est une liste de notes MIDI (60 est le do central, `c'`), une liste de notes
étant un accord et un `nil` un silence ; mais chaque note est arrondie au
quart de ton, non au demi-ton : un quart de ton plus haut s'écrit `ih` (74,5
est `dih''`, un ré un quart de ton plus haut). C'est utile pour une échelle qui
n'est pas tempérée. Les notes ou les accords égaux consécutifs n'en forment
qu'un. Il n'y a pas de métrique (`\cadenzaOn`), donc pas de barre de mesure.

- `:out` : `nil` (par défaut) renvoie le texte LilyPond ; `t` l'affiche dans
  le listener ; un flux (stream) le reçoit ; un chemin (chaîne ou pathname)
  écrit le texte dans un fichier de type `ly` et, sauf si le type est `ly`,
  lance `lilypond` pour produire la partition au format du type (`svg`, `pdf`
  ou `png`), rognée à la musique (un SVG sur fond blanc), et renvoie son nom.
  Si `lilypond` ne peut pas être lancé, le
  fichier `.ly` est tout de même écrit, et une erreur le signale ; un autre
  type est une erreur ;
- `:title` : le titre de la partition (« refrains » par défaut) ;
- `:rhythm` : `nil` (par défaut), sans rythme : chaque note est une noire,
  sans hampe ; `t`, chaque note dure son nombre de positions divisé par
  `:unit` (1 par défaut), en doubles croches, en valeurs liées s'il le faut
  (9 doubles croches : `2~ 16`).

```lisp
(seq>ly '(60 62 64 nil 74.5))
;=> "... c'4 d'4 e'4 r4 dih''4 ..."
(seq>ly '(60 60 60 60 60 60 60 60 60 62) :rhythm t)   ; ... c'2~ c'16 d'16
(seq>ly melodie :out "partition.svg")                  ; partition.ly et partition.svg
```

`lilypond` n'est nécessaire que pour la partition ; refrains n'en dépend pas.
Voir l'exemple [Quantifier une F0 : *Hìndèhú*](exemples/hindehu.md).

#### `graph>dot (graph &key out dis scale shape legend overlap invert)`

Trace un graphe non orienté au format **dot**.

Tracer automatiquement de grands graphes, de manière lisible et agréable, est
un problème complexe et encore un sujet de recherche. Le langage dot décrit
des graphes (orientés ou non) dans des fichiers texte (`.dot`) ; il est
utilisé par plusieurs logiciels libres, sur toutes les plateformes.

`neato` (Stephen C. North, laboratoires AT&T) trace des graphes non orientés.
Il repose sur un modèle physique qui cherche itérativement des équilibres
stables ou métastables entre des forces attachées aux nœuds (cf. Kamada &
Kawai, *Information Processing Letters* 31:1, 1989). Le calcul peut être long
et, son état initial étant aléatoire, le tracé peut différer d'une exécution à
l'autre. neato peut écrire des fichiers png, gif ou svg ; le svg est
préférable pour les grands graphes. neato fait partie de
[Graphviz](https://graphviz.org/)
([guide de neato](https://graphviz.org/pdf/neatoguide.pdf)).

Arguments :

- `:out` : `nil` (par défaut) ou `t` affiche le texte dot dans le listener ; un
  flux (stream) y écrit ; un chemin écrit un fichier `.dot` et, sauf si son
  type est `dot`, lance aussi `neato` pour produire l'image au format de son
  type (`svg`, `pdf`, `png`, `gif`…, `png` sans type). Si `neato` ne peut pas
  être lancé, le fichier `.dot` est tout de même écrit, et une erreur le
  signale.
- `:dis` : de combien le tracé peut déformer les longueurs (0.0–1.0), transmis
  à `neato` comme attribut `w` des arêtes.
- `:scale` : échelle de l'arête la plus courte, pour tracer les arêtes de
  longueur 0 (un nombre ; `t` vaut 1, `nil` 0.2).
- `:shape` : forme des nœuds (un nom de forme Graphviz comme `"ellipse"`,
  `"plaintext"`, `"point"`), ou une liste de deux formes : nœuds ordinaires,
  et nœuds reliés par des arêtes de longueur nulle.
- `:legend` : étiqueter les arêtes avec leur longueur (`t` par défaut).
- `:overlap` : `t` (par défaut) laisse les nœuds se chevaucher ; `nil` demande
  à `neato` de les écarter (attribut `overlap=false` du graphe), ce qui est
  utile quand les longueurs sont courtes par rapport aux noms des nœuds, par
  exemple des distances de 0 à 1 ; une chaîne donne la valeur de l'attribut
  `overlap` de Graphviz (`"scale"`, `"prism"`…).
- `:invert` : `t` trace en blanc sur fond noir au lieu de noir sur fond blanc
  (`nil` par défaut) ; les arêtes de longueur 0 sont alors bleu clair.

Les arêtes de longueur 0 sont tracées en bleu, avec la longueur de la plus
courte autre arête multipliée par `:scale` (ou `:scale` si toutes les arêtes
sont de longueur 0).

```lisp
(graph>dot '((a b 1) (a c 2) (b d 0)) :out "/tmp/graph.png")
;=> "/tmp/graph.png"     ; écrit /tmp/graph.dot et /tmp/graph.png
```

Le fichier dot peut aussi être tracé à la main :
`neato -Tpng graph.dot -o graph.png`.

#### `dendrogram>dot (dendrogram &key out width step invert)`

Trace un dendrogramme, tel que le renvoie `graph-dendrogram`
(`(distance arbre-a arbre-b)`), ou une liste de dendrogrammes (pour un graphe
non connexe). Les feuilles sont à gauche, une par ligne, dans l'ordre du
dendrogramme ; chaque fusion est placée à l'abscisse de sa distance, et une
échelle des distances, graduée de 1, 2 ou 5 fois une puissance de 10, est
tracée sous les feuilles. Le fichier dot donne la position de chaque point :
il se trace avec `neato -n2`.

- `:out` : comme pour `graph>dot`, `nil` (par défaut) ou `t` affiche le texte
  dot, un flux y écrit, et un chemin écrit un fichier `.dot` puis, sauf si son
  type est `dot`, lance `neato -n2` pour produire l'image au format de son type
  (`png` sans type).
- `:width` : largeur de l'échelle, en points (700 par défaut).
- `:step` : espace entre deux feuilles, en points (16 par défaut).
- `:invert` : `t` trace en blanc sur fond noir (`nil` par défaut).

```lisp
(dendrogram>dot (nth-value 1 (graph-dendrogram *m*)) :out "/tmp/dendrogramme.png")
;=> "/tmp/dendrogramme.png"   ; écrit /tmp/dendrogramme.dot et .png
```

Le fichier dot peut aussi être tracé à la main :
`neato -n2 -Tpng dendrogramme.dot -o dendrogramme.png`.

## 5. Exemples

Des exemples d'utilisation de refrains sont réunis dans
[exemples.md](exemples.md) : les arbres des fonctions de refrains, calculés
avec refrains, et les analyses de Frédéric Voisin (analyse contrastive,
*Zoboko*, délinéations d'un texte, fréquence fondamentale, sonagramme du
rougequeue noir).

## Références

### Analyse contrastive, Morphologie et refrains

- Aralla, Paolo, « Analisi morfologica. Un modello matematico per descrivere
  la relazione fra struttura morfologica del messaggio, attività
  mnemonico-percettiva e risposta psichica », *Prisma 01*, Euresis Edizioni,
  2002 ([« Analysi morfologica, de Paolo Aralla »](https://fredvoisin.com/articles/264-analysi-morfologica-de-paolo-aralla.html)).
- Baboni-Schilingi, Jacopo & Voisin, Frédéric, *Morphologie*, documentation
  Ircam Forum, Paris, Ircam, 1997 ; 3e édition, 1999
  ([Morphologie-2-Doc.pdf](http://support.ircam.fr/docs/om-libraries/old/Morphologie-2-Doc.pdf)).
- Voisin, Frédéric, « Morphologie et l'analyse musicale », in *Morphologie :
  an OpenMusic Library*, documentation Ircam Forum, Paris, 1997.
- Voisin, Frédéric & Meier, Robin, « On Analytical vs. Schizophrenic
  Procedures for Computing Music », *Contemporary Music Review* 28(2), 2009,
  p. 205–219, doi:[10.1080/07494460903322489](https://doi.org/10.1080/07494460903322489).
- Voisin, Frédéric, « Dissemblance et espaces compositionnels », *Actes des
  Journées d'Informatique Musicale (JIM 2011)*, Saint-Étienne, 2011,
  p. 191–197 (HAL [hal-01612263](https://hal.science/hal-01612263v1)).
- Voisin, Frédéric, « De la brousse dans les synthés », in P. Criton &
  J.-M. Chouvel (éd.), *Gilles Deleuze : la pensée-musique*, Paris, CDMC,
  2015, p. 231–240 (HAL [hal-01611947](https://hal.science/hal-01611947v1)).

### Musicologie, sémiologie et ethnomusicologie

- Arom, Simha, *Polyphonies et polyrythmies instrumentales d'Afrique
  centrale*, Paris, Selaf, 1985 (exemple du *Zoboko*).
- Arom, Simha, *African Polyphony and Polyrhythm: Musical Structure and
  Methodology*, trad. M. Thom, B. Tuckett et R. Boyd, Cambridge, Cambridge
  University Press, 1991.
- Dehoux, V., Fürniss, S., Le Bomin, S., Olivier, E., Rivière, H. et al.
  (éd.), *Ndroje Balendro. Musiques, terrains et disciplines. Textes offerts
  à Simha Arom*, Paris, Peeters-SELAF, 1995.
- Molino, Jean, *Le singe musicien : sémiologie et anthropologie de la
  musique*, précédé de *Introduction à l'œuvre musicologique de Jean Molino*,
  éd. Jean-Jacques Nattiez avec la collaboration de Jonathan Goldman, Arles,
  Actes Sud / INA, 2009.
- Nattiez, Jean-Jacques, *Musicologie générale et sémiologie*, Paris,
  Christian Bourgois, coll. « Musique/Passé/Présent », 1987.
- Olivier, Emmanuelle & Rivière, Hervé, « Reflections on Musical
  Categorization », *Ethnomusicology* 45(3), 2001, p. 480–488.
- Olivier, Emmanuelle, « Musical Categorization: From Cognition to Action »,
  in M. Mans, *Living in Worlds of Music*, Springer, 2009, p. 63 sq.,
  doi:[10.1007/978-90-481-2706-1_3](https://doi.org/10.1007/978-90-481-2706-1_3).
- Ruwet, Nicolas, *Langage, musique, poésie*, Paris, Seuil, 1972.
- Voisin, Frédéric & Arom, Simha, « Theory and Technology in African Music »,
  in R. M. Stone (éd.), *The Garland Encyclopedia of World Music*, vol. 1,
  *Africa*, New York, Garland, 1998, p. 254–270.

### Philosophie et théorie

- Deleuze, Gilles, *Différence et répétition*, Paris, PUF, 1968.
- Deleuze, Gilles & Guattari, Félix, *Mille plateaux*, Paris, Minuit, 1980.
- Deleuze, Gilles & Guattari, Félix, *A Thousand Plateaus*, trad. Brian
  Massumi, Minneapolis, University of Minnesota Press, 1987 (« 1837: Of the
  Refrain »).
- Derrida, Jacques, *La différance – de la philosophie*, 1972 ; *L'animal que
  donc je suis*, 2004.
- Snead, James A., « On Repetition in Black Culture », *Black American
  Literature Forum* 15(4), 1981, p. 146–154.
- Leroi-Gourhan, André, *Le geste et la parole*, Paris, Albin Michel, t. 1,
  1964 ; t. 2, 1965.
- Thom, René, *Stabilité structurelle et morphogénèse : essai d'une théorie
  générale des modèles*, 2e éd., Paris, InterÉditions, 1977 (points
  critiques et catastrophes, `exsample :angles`).

### Algorithmes

- Benzécri, Jean-Paul et al., *L'Analyse des données*, t. 1 : *La
  Taxinomie*, Paris, Dunod, 1973 (classification ascendante hiérarchique,
  `graph-dendrogram`).
- Diday, E. et al., *Éléments d'analyse de données*, Paris, Dunod, 1982
  (nuées dynamiques, `class-num` ; critère de Ward ; ancien arbre de
  recouvrement).
- Fink & Gandhi, « Important extrema in time series », *Conference on
  Systems, Man and Cybernetics*, 2007 (`exsample :major-extrema`).
- Hetland, « A survey of recent methods for efficient retrieval of similar
  time sequences », in *Data Mining in Time Series Databases*, vol. 57, 2004.
- Kamada & Kawai, *Information Processing Letters* 31(1), 1989 (neato,
  `graph>dot`).
- Lance, G. N. & Williams, W. T., « A general theory of classificatory
  sorting strategies. 1. Hierarchical systems », *The Computer Journal*
  9(4), 1967, p. 373–380 (`graph-dendrogram`).
- Matheron, Georges, *Random Sets and Integral Geometry*, New York, Wiley,
  1975 (morphologie mathématique).
- Perng, Parker & Leung, « Representing time series by landmarks »,
  *Conference on Information and Knowledge Management*, 1999
  (`exsample :landmarks`).
- Serra, Jean, *Image Analysis and Mathematical Morphology*, Londres,
  Academic Press, 1982 (morphologie mathématique).
- Ward, Joe H., « Hierarchical grouping to optimize an objective
  function », *Journal of the American Statistical Association* 58(301),
  1963, p. 236–244 (`graph-dendrogram :linkage :ward`).

## Liste des fonctions

La liste des 59 fonctions exportées, avec leurs arguments et leur docstring, est
dans
[refrains-fonctions.fr.md](refrains-fonctions.fr.md).

Deux arbres de recouvrement minimal relient ces fonctions d'après leurs noms
et d'après leur documentation, avec leurs dendrogrammes, calculés avec refrains par
[refrains-trees.lisp](lisp/refrains-trees.lisp) : voir
[Arbres des fonctions](refrains-fonctions.fr.md#arbres-des-fonctions).

## Notes pour la mise à jour

- **Langue** : cette version française est la référence ; la version anglaise
  ([refrains.md](refrains.md)) est à mettre à jour à partir
  d'elle.
- **Comportement** : plusieurs résultats diffèrent des versions de
  fv-morphologie antérieures à la 0.2.0
  (`read-text`, filtres, `graph-span` par Kruskal, `graph-path` par Dijkstra,
  nœuds comparés avec `equal`, `class-num`, `class-sym`, `histogram`…) : voir
  [CHANGELOG.md](../CHANGELOG.md).
- **Fenêtres d'entropie** : l'ancienne documentation décrit des fenêtres
  glissantes avec 50 % de recouvrement (taille 2L/n), que le code n'offrait
  pas ; `:window` et `:step` les donnent maintenant, par exemple
  `(entropy d :window 1/4 :step 1/2)`.
- **Les exemples** ([exemples.md](exemples.md)) restent à convertir en
  exemples Common Lisp, sauf les arbres des fonctions.
- **Analyse contrastive** : l'article de Frédéric Voisin, *L'analyse musicale
  contrastive*, cité par Aralla (2002) comme paru dans *Prisma 01*, reste à
  retrouver et à ajouter aux références.
- **Figures** : `1-Transcription/span-tree.bmp` (un arbre de recouvrement
  tracé avec neato) n'est pas encore utilisé.

---

Cette documentation est placée sous licence
[Creative Commons Attribution 4.0 International (CC BY 4.0)](LICENSE).
Le code de refrains est placé sous licence GPL-3.0-only ; les fichiers Lisp de
[doc/lisp/](lisp/README.md), exemples de cette documentation, sont placés sous
licence CC BY 4.0.
