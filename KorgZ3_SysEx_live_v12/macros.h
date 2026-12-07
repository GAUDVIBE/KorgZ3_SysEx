// Moteur des macros du mode LIVE — voir docs/MACROS_LIVE.md.
//
// Aucune dependance Arduino : ce fichier se compile aussi sur le Mac pour les
// tests (tools/test_macros). Il travaille sur le dump de 95 octets du Z3.
//
// Principe : calculer() repart TOUJOURS du son de reference (le preset tel
// qu'il a ete charge) et y applique toutes les macros actives. Ramener toutes
// les macros au neutre redonne donc exactement le preset, octet pour octet.
#pragma once
#include <stdint.h>
#include <string.h>
#include <math.h>

namespace mac {

// ---------------------------------------------------------------- dump Z3
// Decalages dans le dump de 95 octets (en-tete F0 42 3n 1D 40 compris).
// Un bloc par operateur : base + 0..3 = M1, C1, M2, C2.
enum : uint8_t {
  ALGO = 13, FEEDBACK = 14, LFO_WAVE_B = 15, LFO_RATE_HI = 16, LFO_RATE_LO = 17,
  PMD = 18, PMS = 19, AMD = 20, AMS_G = 21,
  WAVE = 22, MUL1 = 26, MUL2 = 30, DET1 = 34, DET2 = 38, LEVEL = 42,
  ATT = 46, DEC1 = 50, SUST = 54, DEC2 = 58, REL = 62, SCAL = 66,
  AMS_EN = 70, EG_SHIFT = 74, REVB = 78, RATE_SC = 82, VELO = 86, TRACK = 90,
  BLOCS_FIN = 94,          // premier octet apres le dernier bloc (F7)
  TAILLE = 95
};
enum : uint8_t { M1 = 0, C1 = 1, M2 = 2, C2 = 3 };

// ------------------------------------------------- hypotheses a verifier
// Voir docs/MACROS_LIVE.md, § « A verifier sur le Z3 ». Chaque constante se
// change ici, en un seul endroit, quand la mesure sur l'instrument tombe.
constexpr bool    NIVEAU_EN_ATTENUATION  = true;  // MESURE 08/12 : Total Level 0 = le plus fort, 127 = muet
constexpr bool    SUSTAIN_EN_ATTENUATION = true;  // MESURE 08/12 : Sustain Level 0 = la note tient
// Detune 1, codage de la puce (releve dans les sons d'usine le 08/12/2026,
// ex. HiString = 3 3 7 7) : 0 et 4 = aucun, 1..3 = vers le haut, 5..7 = vers le bas.
inline int dt1Lire(uint8_t v)  { v &= 7; return v < 4 ? v : (v == 4 ? 0 : -(v - 4)); }
inline uint8_t dt1Ecrire(int d) { return d >= 0 ? (uint8_t)d : (uint8_t)(4 - d); }
constexpr uint8_t ALGO_DEUX_PAIRES = 4;           // « 5:(4->3)+(2->1) » affiche 1..8, code 0..7

// Rapport de frequence suppose pour HARMONY : Mul1 = 0,5 / 1 / 2 ... 15, et
// Mul2 = fin, +1/16 par cran. HYPOTHESE : c'est precisement ce que le test
// a l'oreille doit confirmer ou infirmer.
inline float rapport(uint8_t mul1, uint8_t mul2) {
  return (mul1 == 0 ? 0.5f : (float)mul1) * (1.0f + mul2 / 16.0f);
}

// ------------------------------------------------------------- les macros
enum Macro : uint8_t {
  BRIGHTNESS, DRIVE, METAL, CHORUS,
  ATTACK, PLUCK, SUSTAIN, RELEASE,
  LFO_RATE, LFO_WAVE, VIBRATO, TREMOLO,
  VOLUME, DYNAMICS, HARMONY_MIX, HARMONY,
  NB_MACROS
};

// Nom court pour l'ecran (5 caracteres) — ordre de la grille, RV1..RV16.
static const char* const NOM[NB_MACROS] = {
  "BRITE", "DRIVE", "METAL", "CHORS",
  "ATTAK", "PLUCK", "SUSTN", "RELSE",
  "LFORT", "LFOWV", "VIBRA", "TREMO",
  "VOLUM", "DYNAM", "H.MIX", "HARMO"
};

// Reglages directs : la position du pot EST la valeur (pas de neutre central).
inline bool estDirect(uint8_t m) { return m == LFO_RATE || m == LFO_WAVE || m == HARMONY; }

// Formes d'onde du LFO, dans l'ordre du Z3 (jeu TX81Z).
static const char* const ONDE_LFO[4] = { "SAW", "SQR", "TRI", "S&H" };

// Courbe concave pour les parametres dont l'effet s'accelere en fin de course
// (vitesses, temps d'attaque, profondeurs) : plus de changement au debut,
// plus de finesse vers la butee. |m| <= 1000, signe conserve, 0 -> 0.
inline int courbe(int m) {
  long a = m < 0 ? -m : m;
  int c = (int)(1000 - (1000 - a) * (1000 - a) / 1000);
  return m < 0 ? -c : c;
}

static const char* const INTERVALLE[12] = {
  "OFF", "b2", "2", "b3", "3", "4", "#4", "5", "#5", "6", "b7", "7"
};

struct Etat {
  // Macros relatives : -1000 (a fond a gauche) .. 0 (neutre) .. +1000.
  // LFO_RATE : 0..255, LFO_WAVE : 0..3, HARMONY : 0 (OFF) .. 11.
  int16_t pos[NB_MACROS];
  bool    actif[NB_MACROS];   // false = pot pas encore rattrape : macro ignoree
  uint8_t ams;                // bit i = AMS de l'operateur i (M1 C1 M2 C2)
};

// Porteurs par algorithme (bit i = operateur i), famille Yamaha OPZ.
static const uint8_t PORTEURS[8] = {
  0b1000, 0b1000, 0b1000, 0b1000,   // 1-4 : C2 seul
  0b1010,                           // 5   : C1 et C2
  0b1110, 0b1110,                   // 6-7 : C1, M2, C2
  0b1111                            // 8   : tous
};
inline uint8_t porteurs(const uint8_t* b)    { return PORTEURS[b[ALGO] & 7]; }
inline uint8_t modulateurs(const uint8_t* b) { return (uint8_t)(~porteurs(b) & 0x0F); }

// Deplace v vers une butee, au prorata du chemin qui lui reste.
// m > 0 vers haut, m < 0 vers bas, |m| <= 1000.
// Arrondi au plus proche, pas tronque : tronquer faisait ignorer tout geste
// plus petit qu'un cran entier (1/6 de demi-course pour 6 crans de marge).
inline uint8_t prorata(int v, int bas, int haut, int m) {
  long r = (m >= 0) ? v + ((long)m * (haut - v) + 500) / 1000
                    : v - ((long)-m * (v - bas) + 500) / 1000;
  if (r < bas) r = bas;
  if (r > haut) r = haut;
  return (uint8_t)r;
}
inline void prorataOps(uint8_t* b, uint8_t base, uint8_t masque, int bas, int haut, int m) {
  for (uint8_t op = 0; op < 4; op++)
    if (masque & (1 << op)) b[base + op] = prorata(b[base + op], bas, haut, m);
}
// « Plus fort » quel que soit le codage du niveau.
inline void plusFort(uint8_t* b, uint8_t masque, int m) {
  prorataOps(b, LEVEL, masque, 0, 127, NIVEAU_EN_ATTENUATION ? -m : m);
}
inline void plusDeSustain(uint8_t* b, uint8_t masque, int m) {
  prorataOps(b, SUST, masque, 0, 15, SUSTAIN_EN_ATTENUATION ? -m : m);
}

// Formes d'onde rangees du plus doux au plus riche (centroide spectral).
static const uint8_t ORDRE_ONDES[8] = {0, 2, 1, 3, 4, 6, 5, 7};
inline uint8_t rangOnde(uint8_t w) {
  for (uint8_t r = 0; r < 8; r++) if (ORDRE_ONDES[r] == (w & 7)) return r;
  return 0;
}

// Meilleur (Mul1, Mul2) pour un rapport cible. Renvoie l'ecart en cents.
inline float meilleurRapport(float cible, uint8_t& mul1, uint8_t& mul2) {
  float meilleur = 1e9f;
  for (uint8_t a = 0; a < 16; a++)
    for (uint8_t f = 0; f < 16; f++) {
      float c = 1731.234f * logf(rapport(a, f) / cible);   // 1200 / ln 2 : avr-libc n'a pas log2f
      if (fabsf(c) < fabsf(meilleur)) { meilleur = c; mul1 = a; mul2 = f; }
    }
  return meilleur;
}

// HARMONY : la paire M2 -> C2 devient une copie de M1 -> C1, transposee.
// Renvoie l'ecart de justesse de la voix d'harmonie (porteur C2), en cents.
inline float appliquerHarmonie(uint8_t* b, uint8_t zone) {
  if (zone == 0 || zone > 11) return 0;
  b[ALGO] = ALGO_DEUX_PAIRES;
  for (uint8_t base = WAVE; base < BLOCS_FIN; base += 4) {
    b[base + M2] = b[base + M1];
    b[base + C2] = b[base + C1];
  }
  const float intervalle = powf(2.0f, zone / 12.0f);
  float ecartC2 = 0;
  for (uint8_t op = M2; op <= C2; op++) {
    uint8_t a = b[MUL1 + op], f = b[MUL2 + op];
    float e = meilleurRapport(rapport(a, f) * intervalle, a, f);
    b[MUL1 + op] = a;
    b[MUL2 + op] = f;
    if (op == C2) ecartC2 = e;
  }
  return ecartC2;
}

// Calcule le son a envoyer. ref et out : TAILLE octets. Renvoie l'ecart de
// justesse de HARMONY en cents (0 si OFF).
inline float calculer(const uint8_t* ref, uint8_t* out, const Etat& e) {
  memcpy(out, ref, TAILLE);
  auto actif = [&](uint8_t m) { return e.actif[m]; };
  auto pos   = [&](uint8_t m) { return (int)e.pos[m]; };

  // 1. HARMONY d'abord : il change l'algorithme, donc le role des operateurs.
  float ecart = 0;
  const bool harmonie = actif(HARMONY) && pos(HARMONY) > 0;
  if (harmonie) ecart = appliquerHarmonie(out, (uint8_t)pos(HARMONY));

  const uint8_t mods = modulateurs(out), ports = porteurs(out);

  // 2. TONE
  if (actif(BRIGHTNESS)) plusFort(out, mods, pos(BRIGHTNESS));
  if (actif(DRIVE)) {
    int m = pos(DRIVE);
    out[FEEDBACK] = prorata(out[FEEDBACK], 0, 7, m);
    for (uint8_t op = 0; op < 4; op++)
      out[WAVE + op] = ORDRE_ONDES[prorata(rangOnde(out[WAVE + op]), 0, 7, m)];
  }
  if (actif(METAL)) prorataOps(out, MUL2, mods, 0, 15, pos(METAL));
  if (actif(CHORUS)) {
    // Ecart signe -3..+3 ; a gauche il se resorbe vers 0 (unisson), a droite
    // la paire 1 (M1 C1) monte vers +3 et la paire 2 (M2 C2) descend vers -3.
    int m = pos(CHORUS);
    for (uint8_t op = 0; op < 4; op++) {
      int d = dt1Lire(out[DET1 + op]);
      if (m <= 0) {
        long r = (long)d * (1000 + m);
        d = (int)((r + (r >= 0 ? 500 : -500)) / 1000);
      } else {
        bool paire1 = (op == M1 || op == C1);
        d = (int)prorata(d + 3, 0, 6, paire1 ? m : -m) - 3;
      }
      out[DET1 + op] = dt1Ecrire(d);
    }
  }

  // 3. ENVELOPE — « a droite, plus » : ATTACK et RELEASE a droite = plus
  //    long, donc rate plus faible.
  if (actif(ATTACK))  prorataOps(out, ATT, 0x0F, 0, 31, -courbe(pos(ATTACK)));
  if (actif(PLUCK)) {
    int m = pos(PLUCK);
    prorataOps(out, DEC1, mods, 0, 31, m);
    plusDeSustain(out, mods, -m);
  }
  if (actif(SUSTAIN)) {
    int m = pos(SUSTAIN);
    plusDeSustain(out, ports, m);
    prorataOps(out, DEC1, ports, 0, 31, -m);
    prorataOps(out, DEC2, ports, 0, 31, -m);
  }
  if (actif(RELEASE)) prorataOps(out, REL, 0x0F, 1, 15, -pos(RELEASE));

  // 4. MOTION
  if (actif(LFO_RATE)) {
    int v = pos(LFO_RATE);
    out[LFO_RATE_HI] = (uint8_t)(v / 128);
    out[LFO_RATE_LO] = (uint8_t)(v % 128);
  }
  if (actif(LFO_WAVE)) out[LFO_WAVE_B] = (uint8_t)pos(LFO_WAVE);
  if (actif(VIBRATO)) {
    int m = courbe(pos(VIBRATO));
    out[PMD] = prorata(out[PMD], 0, 127, m);
    out[PMS] = prorata(out[PMS], 0, 7,   m);
  }
  if (actif(TREMOLO)) {
    out[AMD]   = prorata(out[AMD],   0, 127, pos(TREMOLO));
    out[AMS_G] = prorata(out[AMS_G], 0, 3,   pos(TREMOLO));
  }

  // 5. PLAY
  if (actif(VOLUME))   plusFort(out, ports, courbe(pos(VOLUME)));   // concave : changement reparti sur la course
  // DYNAMICS : a droite, seuls les MODULATEURS gagnent de la velocite (le
  // timbre s'ouvre quand on joue fort, le volume ne monte pas) ; a gauche,
  // les 4 operateurs perdent la leur (jeu plat).
  if (actif(DYNAMICS)) {
    int m = pos(DYNAMICS);
    prorataOps(out, VELO, m > 0 ? mods : 0x0F, 0, 15, m);
  }
  if (harmonie && actif(HARMONY_MIX)) {
    int m = pos(HARMONY_MIX);
    if (m < 0) plusFort(out, 1 << C2, m);      // harmonie qui s'eteint
    else       plusFort(out, 1 << C1, -m);     // note jouee qui s'eteint
  }

  // 6. Boutons AMS : etat choisi en LIVE. Sous HARMONY, la paire 2 suit la paire 1.
  for (uint8_t op = 0; op < 4; op++) {
    uint8_t src = (harmonie && op >= M2) ? (uint8_t)(op - 2) : op;
    out[AMS_EN + op] = (e.ams >> src) & 1;
  }
  return ecart;
}

// AMS du son de reference, sous forme de masque.
inline uint8_t amsDe(const uint8_t* ref) {
  uint8_t m = 0;
  for (uint8_t op = 0; op < 4; op++) if (ref[AMS_EN + op] & 1) m |= 1 << op;
  return m;
}

}  // namespace mac
