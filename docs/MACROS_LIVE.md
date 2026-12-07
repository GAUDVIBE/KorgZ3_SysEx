tr# Mode LIVE — les macros du contrôleur v1.6

Document de conception, branche `v16-live`. Rien n'est encore codé.
Toute la nomenclature affichée (macros, modes, boutons) est en anglais.

Le contrôleur garde son **mode EDIT** actuel : 5 pages × 16 pots, 80 paramètres,
accès complet au son. Il gagne un **mode LIVE** : les 16 pots deviennent
14 macros et 2 réglages directs du LFO, pensés pour être tournés en jouant.

---

## 1. Les règles communes à toutes les macros

### Une macro part toujours du son chargé

Au **centre** de sa course, une macro ne change rien : chaque paramètre garde la
valeur du preset. En tournant, chaque paramètre part de **sa propre valeur** et
va vers sa butée, **au prorata du chemin qui lui reste**.

```
valeur = preset + m × (butée_haute − preset)   si m > 0
valeur = preset + m × (preset − butée_basse)   si m < 0
         m = position de la macro, de −1 (à fond à gauche) à +1 (à fond à droite)
```

Exemple, macro ATTACK, M1 = 10 et C1 = 25 dans le preset (plage 0–31) :

| Position | M1 | C1 |
|---|---|---|
| à fond à gauche | 0 | 0 |
| centre | 10 | 25 |
| mi-course à droite | 21 | 28 |
| à fond à droite | 31 | 31 |

Les écarts du preset sont conservés sur toute la course, aucun opérateur ne bute
avant les autres, et les deux extrêmes sont les mêmes pour tous les sons.

### Sens de rotation : à droite, plus

Pour **toutes** les macros et **tous** les paramètres, en LIVE comme en EDIT :
tourner à droite ouvre ou augmente ce que le libellé nomme, tourner à gauche le
ferme ou le diminue. ATTACK à droite = attaque plus longue, RELEASE à droite =
relâchement plus long, VOLUME à droite = plus fort. Quand le Z3 code un
paramètre à l'envers (un *rate* où 31 est le plus rapide, un niveau codé en
atténuation), c'est le firmware qui inverse, jamais le musicien.

### Le preset de référence

La valeur « preset » est photographiée **au chargement du son** (Dump du Z3 ou
slot interne). Les macros calculent toujours à partir de cette photographie,
jamais à partir de la valeur courante : tourner une macro puis la ramener au
centre rend **exactement** le son d'origine. Les macros se cumulent quand elles
touchent le même paramètre (ex. ATTACK et PLUCK sur les modulateurs) : les
écarts s'additionnent, puis la valeur est bornée.

### Le rôle des opérateurs dépend de l'algorithme

Un **porteur** est un opérateur qu'on entend ; un **modulateur** colore un
porteur. Plusieurs macros visent l'un ou l'autre rôle, et ce rôle change avec
l'algorithme. Le firmware le lit dans cette table (à confirmer sur le manuel,
voir § 6) :

| Algo | Schéma | Porteurs | Modulateurs |
|---|---|---|---|
| 1 | M1 → C1 → M2 → C2 | C2 | M1 C1 M2 |
| 2 | (M1 + C1) → M2 → C2 | C2 | M1 C1 M2 |
| 3 | (M1 + (C1 → M2)) → C2 | C2 | M1 C1 M2 |
| 4 | ((M1 → C1) + M2) → C2 | C2 | M1 C1 M2 |
| 5 | (M1 → C1) + (M2 → C2) | C1 C2 | M1 M2 |
| 6 | M1 → (C1, M2, C2) | C1 M2 C2 | M1 |
| 7 | (M1 → C1) + M2 + C2 | C1 M2 C2 | M1 |
| 8 | M1 + C1 + M2 + C2 | les 4 | aucun |

(Le feedback agit toujours sur M1.)

### Envoi au Z3

Les macros n'envoient que les paramètres qui changent, par le message **Sound
Parameter Change** du Z3 (`F0 42 3n 1D 41 pp hh ll F7`, 9 octets), et non le dump
complet de 95 octets qu'envoie le mode EDIT. Une macro qui bouge 4 paramètres
coûte 36 octets, soit ~12 ms à 31 250 bauds.

---

## 2. La grille LIVE

Les rangées de la façade, du fond vers l'avant :

| | M1 · col. 1 | C1 · col. 2 | M2 · col. 3 | C2 · col. 4 |
|---|---|---|---|---|
| **TONE** | BRIGHTNESS | DRIVE | METAL | CHORUS |
| **ENVELOPE** | ATTACK | PLUCK | SUSTAIN | RELEASE |
| **MOTION** | LFO RATE | LFO WAVE | VIBRATO | TREMOLO |
| **PLAY** | VOLUME | DYNAMICS | HARMONY MIX | HARMONY |

---

## 3. Les 16 réglages, un par un

### TONE

**BRIGHTNESS** — du son rond au son mordant.
Niveaux de tous les **modulateurs** de l'algorithme. À gauche, les modulateurs
s'éteignent et il ne reste que des sinus purs ; à droite, ils montent au maximum
et le spectre s'enrichit. Sans effet sur l'algorithme 8 (aucun modulateur).

**DRIVE** — du lisse au râpeux.
Feedback de M1 (0–7) **et** forme d'onde des 4 opérateurs. Vers la droite, le
feedback monte et chaque opérateur avance vers des formes plus riches ; vers la
gauche, le feedback descend et les formes reviennent vers le sinus. Chaque
opérateur part de **sa** forme d'onde du preset et avance dans cet ordre, du plus
doux au plus riche :

| Rang | Forme | Allure (puce YM2414) | Centroïde spectral |
|---|---|---|---|
| 1 | W1 | sinus | 1,00 |
| 2 | W3 | demi-sinus, puis silence | 1,18 |
| 3 | W2 | sinus à crêtes pointues | 1,24 |
| 4 | W4 | demi-alternance pointue, puis silence | 1,50 |
| 5 | W5 | sinus à fréquence double, puis silence | 1,81 |
| 6 | W7 | deux bosses, puis silence | 2,04 |
| 7 | W6 | sinus pointu à fréquence double, puis silence | 2,38 |
| 8 | W8 | deux pointes, puis silence | 2,87 |

Centroïde = harmonique moyen pondéré par l'énergie (1,00 = fondamentale pure),
calculé sur les formes dessinées dans la documentation de la puce. Les formes 5 à
8 donnent un son nasal, à formant, qui monte d'une octave dans le spectre.
L'ordre est à confirmer à l'oreille sur le Z3 (§ 6).

Les formes d'onde sont des crans : DRIVE avance par sauts, nets mais musicaux,
comme le changement de registre d'un orgue.

**METAL** — du son harmonique à la cloche.
Rapport fin (Mul2) des **modulateurs**. À droite, les modulateurs s'écartent des
rapports entiers et le spectre devient inharmonique : cloches, métal, gongs. À
gauche, le rapport fin revient vers 0 (rapports entiers, son harmonique).
Macro par crans : Mul2 n'a que 16 valeurs.

**CHORUS** — effet chorus.
Detune 1 et Detune 2 des 4 opérateurs, écartés en sens opposés d'une paire à
l'autre. Au centre, l'accord du preset ; à droite, un chorus de plus en plus
large ; à gauche, tout revient à l'unisson parfait.
Codage du Detune 1 relevé le 08/12/2026 dans les sons d'usine (HiString = 3 3 7 7) :
0 et 4 = aucun écart, 1–3 = vers le haut, 5–7 = vers le bas ; à fond à droite, paire 1
à +3 et paire 2 à −3, comme le chorus d'usine de HiString. L'effet est fin (quelques
cents) : il ne s'entend franchement que sur les algorithmes à deux porteurs (5 à 8).

### ENVELOPE

**ATTACK** — de la corde pincée à l'archet.
Durée d'attaque des **4 opérateurs**. À droite, l'attaque s'allonge : le son
monte lentement. À gauche, elle raccourcit jusqu'au démarrage instantané.
(Dans le Z3, c'est l'Attack Rate, 0–31, où 31 est le plus rapide : la macro
l'inverse.)

**PLUCK** — l'éclat de l'attaque.
Decay 1 et Sustain des **modulateurs** seulement. À droite, les modulateurs
retombent vite après l'attaque : le son part brillant et s'arrondit aussitôt
(effet de corde pincée, de piano électrique). À gauche, le timbre reste
constant pendant toute la note.

**SUSTAIN** — de la note qui s'éteint à la note qui tient.
Sustain, Decay 1 et Decay 2 des **porteurs**. À droite, la note se maintient tant
que la corde vibre ; à gauche, elle s'éteint d'elle-même, même tenue.

**RELEASE** — du son sec au son qui traîne.
Durée de relâchement des **4 opérateurs**. À droite, la note traîne après qu'on
a lâché la corde ; à gauche, elle se coupe net. (Release Rate 0–15 inversé, comme
ATTACK.)

### MOTION

**LFO RATE** — réglage direct, pas une macro.
Vitesse du LFO (0–255), en valeur absolue : la position du pot est la vitesse.

**LFO WAVE** — réglage direct, pas une macro.
Forme d'onde du LFO (4 formes). Pot à 4 crans conseillé.

**VIBRATO** — profondeur de modulation de hauteur.
PMD (profondeur) et PMS (sensibilité). Au centre, le vibrato du preset ; à
gauche, plus aucun ; à droite, vibrato profond. Sa vitesse est LFO RATE.

**TREMOLO** — profondeur de modulation d'amplitude.
AMD (profondeur) et AMS (sensibilité). Agit **seulement sur les opérateurs dont
l'AMS est activé** par les 4 boutons (§ 5) : sur les porteurs c'est un trémolo,
sur les modulateurs un effet de wah. Les boutons choisissent donc l'effet, la
macro sa profondeur.

### PLAY

**VOLUME** — volume du son.
Niveaux de tous les **porteurs**, en conservant leur équilibre. Utile pour
égaliser des sons entre eux sur scène.

**DYNAMICS** — du jeu plat au jeu expressif.
Sensibilité à la vélocité (Velocity Int) des 4 opérateurs. À gauche, le son ne
réagit plus à l'attaque du médiator ; à droite, il y réagit fortement.

**HARMONY MIX** — volume de la voix d'harmonie face à la note jouée.
Niveau de C2 (la voix d'harmonie) et de C1 (la note jouée).

| Position | Note jouée | Voix d'harmonie |
|---|---|---|
| à fond à gauche | pleine | muette |
| centre | pleine | même niveau que la note |
| à fond à droite | muette | pleine |

À fond à droite, il ne reste que la voix d'harmonie : le son entier est
transposé de l'intervalle choisi. Inactif tant que HARMONY est sur `OFF`.
Seule macro qui ne part pas du preset : la voix d'harmonie n'existe pas dans le
son d'origine.

**HARMONY** — ajoute une seconde voix à un intervalle fixe.
Pot à **12 crans** : `OFF · b2 · 2 · b3 · 3 · 4 · #4 · 5 · #5 · 6 · b7 · 7`.

- Hors de `OFF`, la paire M2 → C2 devient une copie de M1 → C1, accordée à
  l'intervalle choisi. Les deux voix ont le même timbre.
- Si l'algorithme n'a pas deux paires indépendantes, le contrôleur bascule sur
  l'**algorithme 5** le temps de l'harmonie.
- Retour sur `OFF` : la paire M2 → C2 et l'algorithme d'origine reviennent
  exactement comme dans le preset.
- Le feedback n'existe que sur M1 : la voix d'harmonie n'en a pas.

La justesse dépend des rapports de fréquence du Z3 (Mul1, Mul2), dont la table
n'est pas dans le manuel. Elle sera **mesurée sur l'instrument**, intervalle par
intervalle ; le firmware retiendra le meilleur réglage de chacun et l'écran
signalera ceux qui sonnent faux de plus de 10 cents.

---

## 4. Le joystick de la guitare

La molette devient un joystick à deux axes :

- **Axe X, avec ressort de rappel** : pitch bend, comme aujourd'hui.
- **Axe Y, sans ressort** : il reste où on le laisse, comme une pédale.

Le câble a la place : la broche 5 du mini-XLR est libre. La v1.6 la relie à un
canal libre du multiplexeur (13 canaux disponibles).

Ce que l'axe Y peut piloter, au choix dans les réglages :

| Cible | Message | Effet |
|---|---|---|
| **VOLUME swell** (défaut proposé) | CC 7 Main Volume | pédale de volume : attaques adoucies, nappes qui gonflent |
| **Une des macros** | Sound Parameter Change | n'importe laquelle des 14, en bas = preset, en haut = à fond |
| Modulation 1 / 2 | CC 1 / CC 2 | reçus par le Z3 ; effet exact à mesurer |
| After Touch | Dn | reçu par le Z3 ; effet exact à mesurer |

D'après la table d'implémentation MIDI du manuel, le Z3 reçoit aussi le
Damper (CC 64) et le Sostenuto (CC 66), mais ce sont des tout-ou-rien, inutiles
sur un axe continu.

## 5. Les boutons en mode LIVE

| Bouton | En EDIT | En LIVE |
|---|---|---|
| page I | page I | **AMS M1** on/off, LED = état |
| | appui long : passe en LIVE | appui long : revient en EDIT |
| page II | page II | **AMS C1** on/off |
| page III | page III | **AMS M2** on/off |
| page IV | page IV | **AMS C2** on/off |
| page V | page V | **BYPASS** : remet le preset d'origine |
| DUMP | Dump Request | Dump Request |
| PRESET | slot suivant / sauvegarde | slot suivant / sauvegarde |

**BYPASS (proposition)** : bascule. Un appui renvoie au Z3 le preset de référence
intact, LED allumée, et les pots de macros sont ignorés. Un second appui
réapplique les macros à la position actuelle des pots, LED éteinte. On compare
ainsi le son travaillé et le son d'origine en un geste. Les boutons AMS restent
actifs pendant le BYPASS ; le preset de référence inclut leurs états d'origine.

Les AMS sont des paramètres du son : ils sont lus au chargement et les LEDs les
affichent dès l'entrée en LIVE.

---

## 6. À vérifier sur le Z3 avant de coder

1. **Sens des niveaux** : Total Level 0–127 vaut-il 127 au plus fort, ou est-ce
   une atténuation (0 au plus fort, comme dans la puce Yamaha) ? Même question
   pour Sustain Level 0–15. BRIGHTNESS, VOLUME, PLUCK et SUSTAIN en dépendent.
2. **Ordre des opérateurs** : M1, C1, M2, C2 = op 4, 3, 2, 1 ? La fiche Unisyn
   montre l'algorithme 5 « (4→3)+(2→1) » et le feedback sur op 4, ce qui
   colle, mais l'ordre des octets dans le dump reste à confirmer.
3. **Table des algorithmes** du § 1 : reprise de la famille Yamaha OPZ
   (YM2414), à confronter aux schémas du manuel.
4. **Codage de Detune 1** (0–7) : quelle valeur est le centre ?
5. **Table des rapports Mul1 × Mul2** : mesure des fréquences pour HARMONY et
   METAL.
6. **Ordre des formes d'onde** de DRIVE : écouter W1 à W8 sur un sinus porteur
   et confirmer le classement du plus doux au plus riche. Vérifier aussi que la
   valeur 0–7 du dump correspond à W1–W8.
7. **Sound Parameter Change** : vérifier que le Z3 l'applique sans couper la
   note en cours.

---

## 7. Questions ouvertes

1. ✅ **Entrer et sortir du mode LIVE** : appui long sur le bouton de page I
   (AMS M1 en LIVE). Décidé le 04/12/2026.
2. **Position des pots à l'entrée en LIVE** : les macros sont relatives au
   centre, mais un pot peut être n'importe où quand on change de mode. Pistes :
   pots à **cran central** (on remet les macros au cran avant de jouer), ou
   rattrapage au passage par le centre.
3. **Deux réglages directs** (LFO RATE, LFO WAVE) + 14 macros = les 16 pots.
   Si tu voulais 16 macros *en plus* des deux réglages LFO, il faut 2 pots
   supplémentaires sur la carte.
4. **Pots à crans** à prévoir sur la nouvelle carte : HARMONY (12 positions),
   LFO WAVE (4), METAL (16 ?), et cran central pour les autres macros (selon 2).
