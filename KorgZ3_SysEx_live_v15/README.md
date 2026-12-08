# Firmware avec mode LIVE — carte v1.5

Fusion de `KorgZ3_SysEx_live_v12` (mode LIVE, réglé à l'oreille sur la v1.2
jusqu'au 08/12/2026) et des adaptations matérielles de `KorgZ3_SysEx_v15`.
**Non testé sur matériel** : la carte v1.5 n'est pas encore fabriquée.

⚠️ Ne pas téléverser sur la v1.2 (broches inversées). Pour la v1.2 :
`KorgZ3_SysEx_live_v12`.

## Ce qui change par rapport à la v1.2

- Écran sur l'I2C matériel (D20/D21), MIDI sur l'UART matériel (Serial0) :
  `board_map.h`, `oled.h`, `midi_port.h` viennent de `KorgZ3_SysEx_v15`.
- Cinq boutons de page avec leur LED. En LIVE : pages I à IV = AMS de M1, C1,
  M2, C2 (LED = état), page V = BYPASS. Appui long sur la page I = EDIT ↔ LIVE.
- Bouton 16 = Dump Request (MIDI IN opérant), bouton 18 = slots.
- **Plus de relais USB** (`z3_live.py`) : Serial0 porte le MIDI.
- `pitch.cpp` est celui de la v1.2 (recentrage borné du 17/09), pas celui de
  `KorgZ3_SysEx_v15`, plus ancien et qui écrivait des traces de debug sur
  Serial0, donc dans le MIDI.

## Compiler et téléverser

```bash
cd ~/Documents/GitHub/KorgZ3_SysEx
arduino-cli compile --fqbn arduino:avr:mega \
  --build-property "compiler.cpp.extra_flags=-DSERIAL_RX_BUFFER_SIZE=128" \
  KorgZ3_SysEx_live_v15
arduino-cli upload -p /dev/cu.usbmodemXXXX --fqbn arduino:avr:mega KorgZ3_SysEx_live_v15
```

Le tampon de réception passe de 64 à 128 octets (un dump du Z3 en fait 95).
Contrôle : RAM annoncée **5966 octets**.

## `macros.h` existe en deux exemplaires

Il est identique dans `KorgZ3_SysEx_live_v12` et ici (l'IDE Arduino n'inclut
pas hors du dossier du croquis). Toute modification se fait dans les deux ;
contrôle : `cmp KorgZ3_SysEx_live_v12/macros.h KorgZ3_SysEx_live_v15/macros.h`.
