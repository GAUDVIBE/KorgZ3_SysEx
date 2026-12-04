# Firmware de test du mode LIVE — carte v1.2

Copie du firmware de production `KorgZ3_SysEx_26-07-2026` + le mode LIVE décrit
dans `docs/MACROS_LIVE.md`. Les presets en EEPROM sont conservés (même format).
Pour revenir en arrière : téléverser `KorgZ3_SysEx_26-07-2026`.

## Téléverser

```bash
cd ~/Documents/GitHub/KorgZ3_SysEx
arduino-cli board list                      # trouver le port /dev/cu.usbmodem…
arduino-cli compile --fqbn arduino:avr:mega \
  --build-property "compiler.cpp.extra_flags=-D_SS_MAX_RX_BUFF=192" \
  KorgZ3_SysEx_live_v12
arduino-cli upload -p /dev/cu.usbmodemXXXX --fqbn arduino:avr:mega KorgZ3_SysEx_live_v12
```

Contrôle après compilation : RAM annoncée **6298 octets** (le firmware de
production en annonce 5560 ; l'écart est l'état du mode LIVE).

## Commandes sur la carte v1.2

| Geste | EDIT | LIVE |
|---|---|---|
| Bouton page I, appui long (0,8 s) | passe en LIVE | revient en EDIT (le son est gardé) |
| Bouton page I, appui court | page I | AMS de **M1** on/off |
| Bouton PAGE, appui court | page suivante | AMS des porteurs **C1 + C2** on/off |
| Bouton PAGE, maintenu | Dump Request | Dump Request |
| Bouton page V | page V | **BYPASS** |
| Bouton PRESET | slot suivant / sauvegarde | idem : charger un slot remet les macros au neutre |

Les boutons des pages II à IV sont inertes sur la v1.2 : l'AMS de M2 seul n'est
pas testable avec cette carte.

LEDs de page en LIVE : 1re = AMS M1, 2e = AMS des porteurs, 3e = BYPASS.

**Rattrapage** : en entrant en LIVE ou en chargeant un son, chaque macro affiche
`--` et reste inactive tant que son pot n'est pas passé par le **centre**.
LFO RATE, LFO WAVE et HARMONY s'activent dès qu'on les bouge.

## Écran

Ligne 1 : `LIVE~<son>`, `BYP` à droite si BYPASS. Lignes 2-3 : les 4 macros de
la rangée du dernier pot touché, en % de course (`+45`, `-12`) ou en valeur pour
les réglages directs. En tournant HARMONY, la ligne 1 affiche l'intervalle et
l'**écart de justesse estimé** en cents.

## Ce que le test doit trancher (voir § 6 de MACROS_LIVE.md)

Pour chaque point, la constante à changer est dans `macros.h`, en tête.

1. **Niveaux** : BRIGHTNESS à droite rend-il le son plus brillant, VOLUME à droite
   plus fort ? Si c'est l'inverse → `NIVEAU_EN_ATTENUATION = true`.
2. **Sustain** : SUSTAIN à droite fait-il tenir la note ? Sinon →
   `SUSTAIN_EN_ATTENUATION = true`.
3. **Ordre des opérateurs** : BRIGHTNESS sur l'algorithme 5 ne doit toucher que
   les modulateurs. Si le son disparaît au lieu de s'éclaircir, l'ordre M1 C1 M2 C2
   du dump est faux.
4. **CHORUS** : à gauche, les sons désaccordés doivent revenir à l'unisson. Sinon
   le centre du Detune 1 n'est pas 3 → `DET1_CENTRE`, `DET1_MAX`. (Le firmware de
   test ne touche que Detune 1 ; Detune 2 est un écart grossier, trop brutal.)
5. **HARMONY** : jouer une note, tourner le pot. Les intervalles doivent être
   justes, à l'écart affiché près. S'ils sont faux, la table des rapports supposée
   (`rapport()` : Mul1 = 0,5/1/2…15, Mul2 = +1/16 par cran) est fausse : noter
   pour 2 ou 3 intervalles la note entendue, ça suffira à la retrouver.
6. **DRIVE** : le son doit devenir plus riche à chaque cran. Si un cran adoucit
   le son, l'ordre des formes d'onde est à corriger (`ORDRE_ONDES`).
7. **Réactivité** : chaque changement renvoie le dump complet (~220 ms), puis
   300 ms d'attente. C'est lent, mais sûr ; le passage au Sound Parameter Change
   (9 octets par paramètre) viendra une fois le principe validé.

## Tests du moteur, sur le Mac

```bash
c++ -std=c++17 -I KorgZ3_SysEx_live_v12 tools/test_macros/test_macros.cpp -o /tmp/tm && /tmp/tm
```
