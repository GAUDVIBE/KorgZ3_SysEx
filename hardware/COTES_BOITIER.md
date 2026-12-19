# Cotes pour le boîtier — shield v1.5 (et v1.2)

**La v1.5 et la v1.2 sont mécaniquement identiques** : leurs 210 perçages de
composants coïncident (fichiers `.drl` comparés le 19/12/2026). Seul le routage
a changé. Toutes les cotes ci-dessous valent pour les deux cartes.

Les valeurs sont **recalculées depuis le PCB** par `boitier/check_boitier.py`.
Les collisions entre composants et pièces sont testées en 3D par
`boitier/check_collisions.sh`.

## Repère

Deux repères, en millimètres, vus **de dessus**, le joueur en bas :

- **Carte** : origine = coin avant gauche du PCB. `X = x_kicad − 20`,
  `Y = 192 − y_kicad`. La carte va de 0 à 172 sur les deux axes.
- **Façade** : origine = coin avant gauche **extérieur** de la façade imprimée
  (182,5 × 149,5). `X façade = X carte + 7`, `Y façade = Y carte + 3,5`.

## Potentiomètres — Alpha 9 mm, 10 kΩ linéaire (B10K)

Grille 4 × 4, colonnes à 32 mm, rangées à 24 mm. Centre de **l'axe**, pas de
l'ancre de l'empreinte (décalée de 7,5 × 2,5 mm).

| Pot | X carte | Y carte | X façade | Y façade |
|---|---|---|---|---|
| RV1 | 27.5 | 104.5 | 34.5 | 108.0 |
| RV2 | 59.5 | 104.5 | 66.5 | 108.0 |
| RV3 | 91.5 | 104.5 | 98.5 | 108.0 |
| RV4 | 123.5 | 104.5 | 130.5 | 108.0 |
| RV5 | 27.5 | 80.5 | 34.5 | 84.0 |
| RV6 | 59.5 | 80.5 | 66.5 | 84.0 |
| RV7 | 91.5 | 80.5 | 98.5 | 84.0 |
| RV8 | 123.5 | 80.5 | 130.5 | 84.0 |
| RV9 | 27.5 | 56.5 | 34.5 | 60.0 |
| RV10 | 59.5 | 56.5 | 66.5 | 60.0 |
| RV11 | 91.5 | 56.5 | 98.5 | 60.0 |
| RV12 | 123.5 | 56.5 | 130.5 | 60.0 |
| RV13 | 27.5 | 32.5 | 34.5 | 36.0 |
| RV14 | 59.5 | 32.5 | 66.5 | 36.0 |
| RV15 | 91.5 | 32.5 | 98.5 | 36.0 |
| RV16 | 123.5 | 32.5 | 130.5 | 36.0 |

Mécanique (plan Alpha `SLH-211-414`) : corps 10 mm sous la face d'appui, canon
M7 × 0,75 de 5 mm, axe Ø 6,35 de 15 mm, écrou 10 mm sur plats × 2 mm.
Perçage façade **Ø 7,5**.

## Boutons et LEDs

Poussoirs 6 × 6 (GCT `SWT0325-073016TSK`, 7,3 mm de haut), centre du poussoir.
Perçage façade **Ø 6,4** ; LEDs 3 mm, perçage **Ø 3,2**.

| Bouton | X carte | Y carte | X façade | Y façade | LED X carte | LED Y carte |
|---|---|---|---|---|---|---|
| SW6 (droite, 1er en haut) | 151.25 | 129.75 | 158.25 | 133.25 | 159.27 | 132 |
| SW2 | 151.25 | 105.75 | 158.25 | 109.25 | 159.27 | 108 |
| SW3 | 151.25 | 81.75 | 158.25 | 85.25 | 159.27 | 84 |
| SW4 | 151.25 | 57.75 | 158.25 | 61.25 | 159.27 | 60 |
| SW5 (droite, en bas) | 151.25 | 33.75 | 158.25 | 37.25 | 159.27 | 36 |
| SW7 (gauche, haut) | 9.25 | 89.75 | 16.25 | 93.25 | 16.27 | 92 |
| SW8 (gauche, bas) | 9.25 | 29.75 | 16.25 | 33.25 | 16.27 | 32 |

## Écran

Fenêtre 23,34 × 12,46 centrée en **X 75,5 / Y 128,5** (carte), soit
X 82,5 / Y 132 en façade. Module **Whadda WPI438, carré de 27,10 mm**
(mesuré). Brancher par une **barrette coudée vers l'arrière** ou des fils
soudés : une barrette droite + Dupont touche la carte. Le module coulisse entre deux rails sous la
façade ; il se branche sur `J5` (X 146 à 153,6, Y 160, sous le dosseret) par
une nappe qui passe sous le capot par une encoche de 16 mm du tablier.

## Trous de fixation M3

X/Y carte : (8 ; 8), (164 ; 8), (8 ; 164), (164 ; 164). Perçage Ø 3,2.

## Connecteurs du bord arrière (Y = 172)

| Réf | Connecteur | Axe X carte | Axe au-dessus de la carte | Face avant, Y carte |
|---|---|---|---|---|
| `J1` | MIDI IN, DIN 5 Kycon KCDX-5S-N | **30,0** | 10,0 (plan KCDX) | **173,0 : la platine dépasse de 1,0 mm** |
| `J2` | MIDI OUT, DIN 5 Kycon KCDX-5S-N | **67,0** | 10,0 | 173,0 |
| `J10` | mini-XLR `TB5M` **sur panneau**, câblé aux pastilles J10 | **90,8** (libre) | 12,0 (libre) | — |
| `J3` | Jack d'alimentation PJ-202A (SparkFun PRT-00119) | **118,0** | **6,5** | **177,2 : dépasse de 5,2 mm** |

> ⚠️ **Correction du 19/12/2026 sur `J3`.** La version précédente de ce
> document le disait « 7,4 mm en retrait », axe à 4,5 mm : les deux étaient
> faux. D'après le plan CUI `PJ-202A.DWG`, la borne 1 (broche centrale) est à
> 13,7 mm de la face avant, et l'axe à 6,5 mm de la carte. La borne 1 étant à
> y_kicad 28,5, la face avant tombe à 14,8, soit **5,2 mm au-delà du bord**.
> Le boîtier en tient compte : le nez du jack traverse la plaque arrière par
> une encoche ouverte vers le bas.

Corps : DIN 20,5 l × 19,5 h × 15 p ; jack 9 l × 11 h × 14,5 p.

> ⚠️ **Correction du 19/12/2026 sur les DIN.** La face avant d'une KCDX est
> une **platine carrée** de 20,5 × 19,5 ; le Ø 14 est un creux dedans, il ne
> dépasse pas. Le plan (vue de côté) la place à **12,5 mm de la rangée de
> broches 1-2-3** (et 3,0 mm des ergots). L'empreinte KiCad la dessine à 11,1 :
> la platine dépasse en réalité le bord de carte de **1,0 mm**, au lieu d'être
> 0,4 mm en retrait. La plaque arrière la reçoit dans une poche carrée creusée
> côté intérieur ; il reste 1,65 mm de paroi devant chaque DIN.

Mini-XLR de la molette : embase de panneau reliée par fils, fût mesuré
**Ø 11,0** (perçage 11,4).

## Composants hauts sous la façade (écart carte-façade : 10 mm)

| Réf | Où (carte) | Hauteur | Remarque |
|---|---|---|---|
| `C19` 100 µF Ø 6,3 | X 143,25 / Y 128 | **11,2** (ECE-A1AN101X) | dépasse : lamage borgne Ø 8 × 1,7 sous la façade. **Mieux : le souder couché** et mettre `c19_h = 6.5` |
| `U1`, `U2` sur support | — | ≈ 9 | passent |
| `J4` si peuplé | X 116 / Y 132 | 8,5 | passe |

## Hauteur sous la carte

Carte 100 % traversante, le Mega 2560 s'enfiche dessous (≈ 13 mm sous la
carte). Il déborde de 2,8 mm à gauche : son USB et son jack sortent par le
flanc gauche ouvert.
