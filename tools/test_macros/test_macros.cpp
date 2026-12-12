// Tests du moteur de macros, sur le Mac :
//   c++ -std=c++17 -I KorgZ3_SysEx_live_v12 tools/test_macros/test_macros.cpp -o /tmp/tm && /tmp/tm
#include "macros.h"
#include <cstdio>
#include <cstdlib>

static int echecs = 0;
#define VERIFIE(cond) do { if (!(cond)) { std::printf("ECHEC l.%d : %s\n", __LINE__, #cond); echecs++; } } while (0)

using namespace mac;
// Niveau code en attenuation sur le Z3 (mesure du 08/12/2026).
const uint8_t FORT = NIVEAU_EN_ATTENUATION ? 0 : 127, MUET = NIVEAU_EN_ATTENUATION ? 127 : 0;

// Son de reference fabrique : algorithme 1 (C2 seul porteur), valeurs variees.
static void sonTest(uint8_t* b, uint8_t algo = 0) {
  memset(b, 0, TAILLE);
  const uint8_t entete[5] = {0xF0, 0x42, 0x30, 0x1D, 0x40};
  memcpy(b, entete, 5);
  b[ALGO] = algo; b[FEEDBACK] = 3; b[LFO_WAVE_B] = 1; b[LFO_RATE_HI] = 1; b[LFO_RATE_LO] = 10;
  b[PMD] = 20; b[PMS] = 2; b[AMD] = 30; b[AMS_G] = 1;
  for (int op = 0; op < 4; op++) {
    b[WAVE + op] = op;  b[MUL1 + op] = op + 1; b[MUL2 + op] = 0; b[DET1 + op] = 3;
    b[LEVEL + op] = 40 + 20 * op; b[ATT + op] = 10 + 5 * op; b[DEC1 + op] = 12;
    b[SUST + op] = 8; b[DEC2 + op] = 6; b[REL + op] = 7; b[VELO + op] = 5;
    b[AMS_EN + op] = (op == 0);
  }
  b[TAILLE - 1] = 0xF7;
}

static Etat neutre(const uint8_t* ref) {
  Etat e{};
  for (int i = 0; i < NB_MACROS; i++) { e.pos[i] = 0; e.actif[i] = true; }
  e.pos[LFO_RATE] = ref[LFO_RATE_HI] * 128 + ref[LFO_RATE_LO];
  e.pos[LFO_WAVE] = ref[LFO_WAVE_B];
  e.ams = amsDe(ref);
  return e;
}

int main() {
  uint8_t ref[TAILLE], out[TAILLE];

  // Tout au neutre : le preset, octet pour octet, pour les 8 algorithmes.
  for (uint8_t a = 0; a < 8; a++) {
    sonTest(ref, a);
    Etat e = neutre(ref);
    calculer(ref, out, e);
    VERIFIE(memcmp(ref, out, TAILLE) == 0);
  }
  // Macros inactives (pas rattrapees) : rien ne bouge, meme pots tournes.
  {
    sonTest(ref); Etat e = neutre(ref);
    for (int i = 0; i < NB_MACROS; i++) { e.actif[i] = false; e.pos[i] = 900; }
    e.ams = amsDe(ref);
    calculer(ref, out, e);
    VERIFIE(memcmp(ref, out, TAILLE) == 0);
  }
  // prorata : butees atteintes aux extremes, ecarts conserves a mi-course.
  VERIFIE(prorata(10, 0, 31, 1000) == 31);
  VERIFIE(prorata(10, 0, 31, -1000) == 0);
  VERIFIE(prorata(10, 0, 31, 500) == 21);   // 20,5 arrondi
  VERIFIE(prorata(25, 0, 31, 84) == 26);    // un cran des 1/12 de demi-course
  VERIFIE(prorata(25, 0, 31, 0) == 25);
  VERIFIE(prorata(25, 0, 31, 500) == 28);

  // ATTACK a droite = attaque plus longue = rate plus faible, pour tous.
  {
    sonTest(ref); Etat e = neutre(ref); e.pos[ATTACK] = 1000;
    calculer(ref, out, e);
    for (int op = 0; op < 4; op++) VERIFIE(out[ATT + op] == 0);
    e.pos[ATTACK] = -500; calculer(ref, out, e);
    for (int op = 0; op < 4; op++) VERIFIE(out[ATT + op] > ref[ATT + op]);
  }
  // RELEASE ne descend jamais a 0 (note qui ne s'eteindrait plus).
  {
    sonTest(ref); Etat e = neutre(ref); e.pos[RELEASE] = 1000;
    calculer(ref, out, e);
    for (int op = 0; op < 4; op++) VERIFIE(out[REL + op] == 1);
  }
  // BRIGHTNESS ne touche que les modulateurs ; VOLUME que les porteurs.
  {
    sonTest(ref, 4);           // algorithme 5 : porteurs C1, C2
    Etat e = neutre(ref); e.pos[BRIGHTNESS] = 1000;
    calculer(ref, out, e);
    VERIFIE(out[LEVEL + M1] == FORT && out[LEVEL + M2] == FORT);
    VERIFIE(out[LEVEL + C1] == ref[LEVEL + C1] && out[LEVEL + C2] == ref[LEVEL + C2]);
    e = neutre(ref); e.pos[VOLUME] = -1000;
    calculer(ref, out, e);
    VERIFIE(out[LEVEL + C1] == MUET && out[LEVEL + C2] == MUET);
    VERIFIE(out[LEVEL + M1] == ref[LEVEL + M1]);
  }
  // DRIVE : a fond a droite, feedback 7 et forme la plus riche (W8 = 7).
  {
    sonTest(ref); Etat e = neutre(ref); e.pos[DRIVE] = 1000;
    calculer(ref, out, e);
    VERIFIE(out[FEEDBACK] == 7);
    for (int op = 0; op < 4; op++) VERIFIE(out[WAVE + op] == 7);
    e.pos[DRIVE] = -1000; calculer(ref, out, e);
    VERIFIE(out[FEEDBACK] == 0);
    for (int op = 0; op < 4; op++) VERIFIE(out[WAVE + op] == 0);
  }
  // CHORUS : Detune 2 des modulateurs seulement ; porteurs intacts.
  {
    VERIFIE(dt1Lire(0) == 0 && dt1Lire(4) == 0 && dt1Lire(3) == 3 && dt1Lire(7) == -3);
    sonTest(ref); for (int op = 0; op < 4; op++) ref[DET2 + op] = 1;
    uint8_t mods = modulateurs(ref);
    Etat e = neutre(ref); e.pos[CHORUS] = 1000; calculer(ref, out, e);
    for (int op = 0; op < 4; op++) VERIFIE(out[DET2 + op] == ((mods >> op) & 1 ? 3 : 1));
    for (int op = 0; op < 4; op++) VERIFIE(out[DET1 + op] == ref[DET1 + op]);
    e.pos[CHORUS] = -1000; calculer(ref, out, e);
    for (int op = 0; op < 4; op++) VERIFIE(out[DET2 + op] == ((mods >> op) & 1 ? 0 : 1));
  }
  // TREMOLO : AMD et sensibilite AMS globale ; AMS des operateurs intacts.
  {
    sonTest(ref); Etat e = neutre(ref); e.pos[TREMOLO] = 1000; calculer(ref, out, e);
    VERIFIE(out[AMD] == 127 && out[AMS_G] == 3);
    for (int op = 0; op < 4; op++) VERIFIE(out[AMS_EN + op] == ref[AMS_EN + op]);
    e.pos[TREMOLO] = -1000; calculer(ref, out, e);
    VERIFIE(out[AMD] == 0 && out[AMS_G] == 0);
  }
  // HARMONY : algorithme a deux paires, paire 2 = copie transposee de la paire 1.
  {
    sonTest(ref, 0); Etat e = neutre(ref); e.pos[HARMONY] = 7;   // quinte
    float ecart = calculer(ref, out, e);
    VERIFIE(out[ALGO] == ALGO_DEUX_PAIRES);
    VERIFIE(out[ATT + M2] == out[ATT + M1] && out[LEVEL + C2] == out[LEVEL + C1]);
    float r1 = rapport(out[MUL1 + C1], out[MUL2 + C1]);
    float r2 = rapport(out[MUL1 + C2], out[MUL2 + C2]);
    VERIFIE(fabsf(1200.0f * log2f(r2 / r1) - 700.0f) < 40.0f);
    VERIFIE(fabsf(ecart) < 40.0f);
    std::printf("Ecart de justesse estime par intervalle (C1 = rapport 2) :");
    for (int z = 1; z < 12; z++) {
      e.pos[HARMONY] = z;
      std::printf(" %s:%+.0f", INTERVALLE[z], calculer(ref, out, e));
    }
    std::printf(" cents\n");
    // Retour sur OFF : le preset revient tel quel.
    e.pos[HARMONY] = 0; calculer(ref, out, e);
    VERIFIE(memcmp(ref, out, TAILLE) == 0);
  }
  // HARMONY MIX : a droite la note jouee s'eteint, a gauche l'harmonie.
  {
    sonTest(ref, 0); Etat e = neutre(ref); e.pos[HARMONY] = 5; e.pos[HARMONY_MIX] = 1000;
    calculer(ref, out, e);
    VERIFIE(out[LEVEL + C1] == MUET && out[LEVEL + C2] == ref[LEVEL + C1]);
    e.pos[HARMONY_MIX] = -1000; calculer(ref, out, e);
    VERIFIE(out[LEVEL + C2] == MUET && out[LEVEL + C1] == ref[LEVEL + C1]);
  }
  // DYNAMICS : a droite, seuls les modulateurs ; a gauche, les 4 a zero.
  {
    sonTest(ref, 4); Etat e = neutre(ref); e.pos[DYNAMICS] = 1000;
    calculer(ref, out, e);
    VERIFIE(out[VELO + M1] == 15 && out[VELO + M2] == 15);
    VERIFIE(out[VELO + C1] == ref[VELO + C1] && out[VELO + C2] == ref[VELO + C2]);
    e.pos[DYNAMICS] = -1000; calculer(ref, out, e);
    VERIFIE(out[VELO + M1] == 0 && out[VELO + C1] == 0 && out[VELO + M2] == 0 && out[VELO + C2] == 0);
  }
  // Boutons AMS : l'etat du bouton remplace celui du preset.
  {
    sonTest(ref); Etat e = neutre(ref); e.ams = 0b1010;
    calculer(ref, out, e);
    VERIFIE(out[AMS_EN + M1] == 0 && out[AMS_EN + C1] == 1 && out[AMS_EN + C2] == 1);
  }
  // Rien n'ecrit en dehors des blocs de parametres : en-tete, nom et F7 intacts.
  {
    sonTest(ref); Etat e = neutre(ref);
    for (int i = 0; i < NB_MACROS; i++) e.pos[i] = estDirect(i) ? 3 : 1000;
    e.pos[HARMONY] = 11;
    calculer(ref, out, e);
    VERIFIE(memcmp(ref, out, ALGO) == 0);
    VERIFIE(out[TAILLE - 1] == 0xF7);
    for (int i = ALGO; i < TAILLE - 1; i++) VERIFIE(out[i] < 0x80);   // octets de donnees MIDI
  }

  std::printf(echecs ? "%d ECHEC(S)\n" : "Tous les tests passent\n", echecs);
  return echecs ? 1 : 0;
}
