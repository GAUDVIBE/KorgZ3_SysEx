// =====================================================================
//  Boîtier pupitre — shield Korg Z3 SysEx v1.5
//
//  La v1.5 a les mêmes 210 perçages de composants que la v1.2 (comparé sur
//  les fichiers .drl le 19/12/2026) : ce boîtier convient aux deux cartes.
//
//  Toutes les positions sont RELEVÉES sur SysEx_Patcher.kicad_pcb.
//  `check_boitier.py` les revérifie contre le fichier KiCad : ne pas
//  modifier le bloc « relevé sur le PCB » à la main.
//
//  Repère du modèle :
//     X = x_kicad − 20      (0 = bord gauche de la carte)
//     Y = 192 − y_kicad     (0 = bord joueur, 172 = bord des connecteurs)
//     Z = 0                 (dessous du boîtier, posé sur la table)
//
//  La carte est INCLINÉE. La façade et les parois lui sont perpendiculaires ;
//  seul le dessous est aplani pour poser à plat.
//
//  DEUX NIVEAUX. Les potentiomètres à axe court imposent une façade à
//  8,5 mm de la carte, alors que le mini-XLR mesure 13,7 mm de haut et les
//  embases MIDI davantage. Les connecteurs sont donc logés sous un
//  DOSSERET surélevé à l'arrière, comme sur un synthétiseur de bureau.
// =====================================================================

/* [Pièce à générer] */
piece = "assemblage"; // [assemblage, fond, facade, plaque_arriere, capot_arriere, capuchon]

/* [À MESURER sur tes composants — les seules cotes non déduites du PCB] */

// Hauteur du corps au-dessus de la carte, jusqu'à la face d'appui du canon.
// Relevé sur le plan Alpha SLH-211-414 (RD901F-40) : segment « 10 ±0.5 ».
// C'est elle qui fixe la hauteur de la façade.
pot_corps_h = 10.0;
// Longueur de l'axe depuis la face d'appui. Le canon en occupe les 5
// premiers millimètres. Plan Alpha : « L = 15 », axe Ø 6,35.
pot_axe_h = 15.0;
// Longueur du canon fileté
pot_filetage_h = 5.0;
// Canon M7 x 0.75 : Ø extérieur 7 mm, écrou 10 mm sur plats et 2 mm
// d'épaisseur, rondelle Ø 12. Plan Alpha SLH-211-414.
pot_canon_d = 7.0;
pot_ecrou_h = 2.0;
// Hauteur du bouton poussoir au-dessus de la carte
bouton_h = 7.3;
// Embases MIDI : Kycon KCDX-5S, fiche « KCDX Series ».
// Corps 20,5 large x 19,5 haut x 15,0 profond, axe a 10,0 mm de la carte,
// fut avant O 14,0 et alesage O 11,7. Percage a 16 : le fut passe avec 1 mm
// de jeu au rayon, et la broche de la fiche DIN atteint l'alesage.
midi_z = 10.0;    // plan Kycon KCDX-5S-N (relu le 19/12/2026)
midi_d = 16.0;
// Mini-XLR : embase de PANNEAU Switchcraft TB5M, câblée jusqu'aux
// pastilles de J10. Elle n'est plus tenue par la carte, donc libre en X
// comme en Z. L'axe est volontairement haut : le corps de l'embase
// s'enfonce vers l'intérieur et doit passer AU-DESSUS de la carte.
// Perçage « D » recommandé, relevé sur la fiche TB_M SERIES rév. S :
// Ø 0.444" avec un méplat à 0.422". Le méplat empêche l'embase de tourner.
// Fixation par écrou sur filetage 7/16-32 UNS-2A ; épaisseur de paroi
// admissible 0.250" = 6,35 mm, la plaque en fait 3.
xlr_z = 12;
// Mesuré par Antoine le 19/12/2026 sur SON embase : fût Ø 11,0, et 10,84
// relevé auparavant (probablement sur le méplat). Fiche TB5M : 11,28 / 10,72,
// mais un méplat de 10,84 n'entrerait pas dans 10,72. On perce au mesuré
// + 0,4 de jeu d'impression.
xlr_percage = 11.4;
xlr_meplat  = 11.15;   // du méplat au bord opposé
// Jack d'alimentation : CUI PJ-202A (= SparkFun PRT-00119), broche Ø 2,0.
// Relevé sur le plan CUI PJ-202A.DWG (19/12/2026) : corps 9 large x 11 haut
// x 14,5 long, AXE À 6,5 mm de la carte, ouverture Ø 6,5. La borne 1 (broche
// centrale) est à 13,7 mm de la face avant : la face avant DÉPASSE donc le
// bord de carte de 5,2 mm (y_kicad 14,8 pour un bord à 20). L'ancienne note
// « 7,4 mm en retrait » et l'axe à 4,5 étaient faux.
alim_z = 6.5;
alim_l = 9.0;          // largeur du corps
alim_h = 11.0;         // hauteur du corps
// Condensateur C19, 100 µF radial Ø 6,3 : SOUS la façade. La référence du
// panier (Panasonic ECE-A1AN101X) mesure 11,2 mm de haut, plus que les 10 mm
// d'écart carte-façade. Monté couché, mettre 6,5 : le lamage disparaît.
c19_h = 11.2;
// Écran — module Velleman VMA438, dalle Univision UG-2864HSWEG01.
// Zone active et épaisseur de dalle relevées sur la fiche SAS1-9046-B.
oled_actif_l  = 21.744;
oled_actif_h  = 10.864;
oled_verre_ep = 1.45;
// Débord de la fenêtre autour de la zone active
oled_marge = 0.8;
// Module Whadda WPI438 (= Velleman VMA438), carré : 27,10 mm mesuré au pied
// à coulisse le 19/12/2026. Le berceau étant deux rails ouverts, seule la
// LARGEUR est critique — la position de la dalle sur la carte se rattrape en
// faisant coulisser le module.
oled_pcb_l  = 27.10;
// Sous le module il ne reste que ~7 mm jusqu'à la carte : une barrette droite
// + Dupont (~11 mm) ne passe pas. Barrette COUDÉE vers l'arrière, ou fils
// soudés. La nappe passe sous le capot par une encoche du tablier.
oled_cable_l = 16;   // dépassement barrette coudée + Dupont derrière le module
oled_pcb_ep = 1.6;

/* [Fond déjà imprimé] */
// true : le fond a été imprimé depuis la version du 29/07/2026 (commit
// 6c04fd5) — paroi arrière de 3 mm, feuillure de 1 mm seulement. Les DIN
// (+1,0 mm) et le jack (+5,2 mm) dépassent dans son ouverture : la plaque ne
// peut plus s'y glisser par le haut. On la pose alors PAR L'EXTÉRIEUR : un
// tenon remplit l'ouverture, une collerette s'appuie sur la paroi, deux vis
// M3 la tiennent. false : boîtier complet à réimprimer (paroi de 5 mm).
fond_imprime = true;
// Collerette de la plaque extérieure
collerette_ep = 2.0;

/* [Réglages du boîtier] */

// Inclinaison du pupitre, en degrés
pente = 15;
// Épaisseur des parois et du fond
paroi = 3.0;
// Paroi arrière, plus épaisse : la plaque des connecteurs s'y loge dans une
// feuillure ouverte côté intérieur, et une lèvre extérieure la retient.
paroi_arriere = 5.0;
// Épaisseur de la plaque arrière (TB5M : 6,35 mm au plus)
plaque_ep = 3.0;
// Embases DIN : leur face avant est une PLATINE CARRÉE 20,5 x 19,5 (le Ø 14
// est un creux dans cette platine, il ne dépasse pas). Plan KCDX, vue de côté :
// face avant à 12,5 mm de la rangée de broches 1-2-3, soit 1,0 mm AU-DELÀ du
// bord de carte. La plaque arrière les reçoit dans une poche carrée creusée
// sur sa face intérieure ; il reste devant elles une paroi de midi_paroi.
midi_platine_l = 20.5;
midi_platine_h = 19.5;
midi_paroi = 1.65;
// Épaisseur de la façade. NE PAS DÉPASSER pot_filetage_h − pot_ecrou_h :
// au-delà, le canon ne ressort plus assez pour recevoir son écrou.
// 2,5 mm laisse juste de quoi loger l'écrou de 2 mm sur les 5 mm de canon.
facade_ep = 2.5;
// Hauteur du dessus du dosseret au-dessus de la carte
dosseret_h = 24.0;
// Hauteur du dessus de la carte au bord avant
z_avant = 10.0;
// Débord du Mega au-delà du bord gauche de la carte, jeu compris
debord_mega = 4.0;
// Jeu entre la carte et les parois
jeu = 0.5;

/* [Hidden] */
$fn = 48;
PROF = 400;   // profondeur de travail des solides tronqués

// --- Hauteur de la façade : elle vient s'appuyer sur l'épaulement des
// potentiomètres, dont les écrous la tiennent. Ce sont eux, et non les quatre
// vis, qui font la rigidité de l'ensemble.
ecart_facade = pot_corps_h;
pot_percage  = pot_canon_d + 0.5;

// Les boutons poussoirs sont plus hauts que l'épaulement des potentiomètres :
// on lamé la façade par-dessous en regard de chacun pour leur faire place.
LAMAGE_H = max(0, bouton_h + 0.7 - ecart_facade);
LAMAGE_D = 9.0;

// Contrôles, affichés à chaque compilation
axe_emergent  = pot_axe_h - facade_ep;
filet_restant = pot_filetage_h - facade_ep;
echo(str("Axe emergent au-dessus de la facade : ", axe_emergent, " mm"));
echo(str("Filetage restant pour l'ecrou       : ", filet_restant, " mm"));
echo(str("Lamage sous la facade pour boutons  : ", LAMAGE_H, " mm"));
assert(filet_restant >= pot_ecrou_h,
       "Facade trop epaisse : le canon ne ressort pas assez pour son ecrou.");

// ---------------------------------------------------------------------
//  Relevé sur le PCB — NE PAS ÉDITER À LA MAIN
// ---------------------------------------------------------------------
CARTE   = 172;
CARTE_E = 1.6;

// Axes des 16 potentiomètres : grille régulière
POT_X = [ 27.5,  59.5,  91.5, 123.5];
POT_Y = [ 32.5,  56.5,  80.5, 104.5];

// Centres des 7 boutons — 5 à droite, 2 à gauche
BOUTONS = [[151.25, 129.75], [151.25, 105.75], [151.25,  81.75],
           [151.25,  57.75], [151.25,  33.75],
           [  9.25,  89.75], [  9.25,  29.75]];

// Centres des 7 LEDs, en regard de chaque bouton
LEDS = [[159.27, 132], [159.27, 108], [159.27, 84],
        [159.27,  60], [159.27,  36],
        [ 16.27,  92], [ 16.27,  32]];

// Trous M3 de la carte
VIS = [[8, 8], [164, 8], [8, 164], [164, 164]];

// Emprise du Mega sous la carte ; il déborde à gauche de 2,8 mm
MEGA_Y0 = 55.2;
MEGA_Y1 = 108.5;

// Connecteurs du bord arrière : X du centre
MIDI_IN_X  = 30;
MIDI_OUT_X = 67;
XLR_X      = 90.8;
ALIM_X     = 118;
// Face avant des embases, en Y (bord de carte = 172)
MIDI_AV_Y  = 173.0;   // la platine dépasse la carte de 1,0 mm
ALIM_AV_Y  = 177.2;   // le jack dépasse de la carte de 5,2 mm

// Condensateur C19, sous la façade
C19 = [143.25, 128];

// Le corps des connecteurs commence à Y = 149.7 : la marche est en deçà
Y_MARCHE = 146;

// Fenêtre de l'écran, centrée au-dessus de la grille de potentiomètres.
// Dégagée des corps de pots (Y ≤ 111,1), des boutons de droite (X ≥ 147)
// et de la marche du dosseret (Y = 146).
OLED   = [75.5, 128.5];
RAIL_L = 26;   // longueur des rails, bornée par les pots (Y ≤ 111,1) et la marche
OLED_L = oled_actif_l + 2 * oled_marge;
OLED_H = oled_actif_h + 2 * oled_marge;

// ---------------------------------------------------------------------
//  Géométrie dérivée
// ---------------------------------------------------------------------
IX0 = -debord_mega;         IX1 = CARTE + jeu;
IY0 = -jeu;                 IY1 = CARTE + jeu;
OX0 = IX0 - paroi;          OX1 = IX1 + paroi;
PAROI_AR = fond_imprime ? paroi : paroi_arriere;
OY0 = IY0 - paroi;          OY1 = IY1 + PAROI_AR;

// Fenêtre de la plaque arrière, en repère carte
FEN_X0 = 12;   FEN_X1 = 140;
FEN_Z0 = -3;   FEN_Z1 = dosseret_h - 1;
FEUIL_M = 4;    // débord de la feuillure autour de la fenêtre
FEUIL_E = plaque_ep + 0.3;  // profondeur : épaisseur de la plaque + jeu
PLAQUE_Y = IY1 + 0.15;     // face intérieure de la plaque en place

// Ouverture du flanc gauche : USB et jack du Mega
FLANC_Y0 = MEGA_Y0 - 4;
FLANC_Y1 = MEGA_Y1 + 4;

ENTRETOISE_D = 8;
TARAUD_D     = 2.9;
TARAUD_P     = 8;

// ---------------------------------------------------------------------
//  Outils de repère
// ---------------------------------------------------------------------

// Place ses enfants dans le plan de la carte : z local = hauteur au-dessus
// de la surface de la carte.
module repere_carte() { translate([0, 0, z_avant]) rotate([pente, 0, 0]) children(); }

module demi_espace(z) { translate([-600, -600, z]) cube([1200, 1200, 1200]); }

// ---------------------------------------------------------------------
//  Fond
// ---------------------------------------------------------------------

module corps_exterieur() {
    intersection() {
        repere_carte() union() {
            // partie avant, au niveau de la façade
            translate([OX0, OY0, -PROF])
                cube([OX1-OX0, Y_MARCHE-OY0, PROF + ecart_facade]);
            // dosseret arrière, plus haut
            translate([OX0, Y_MARCHE, -PROF])
                cube([OX1-OX0, OY1-Y_MARCHE, PROF + dosseret_h]);
        }
        demi_espace(0);
    }
}

module cavite() {
    intersection() {
        repere_carte() union() {
            translate([IX0, IY0, -PROF])
                cube([IX1-IX0, Y_MARCHE-IY0, PROF + ecart_facade + 1]);
            translate([IX0, Y_MARCHE - 1, -PROF])
                cube([IX1-IX0, IY1-Y_MARCHE + 1, PROF + dosseret_h]);
        }
        demi_espace(paroi);
    }
}

module entretoises() {
    intersection() {
        repere_carte()
            for (p = VIS)
                translate([p[0], p[1], -PROF - CARTE_E]) cylinder(h = PROF, d = ENTRETOISE_D);
        demi_espace(paroi);
    }
}

module taraudages() {
    repere_carte()
        for (p = VIS)
            translate([p[0], p[1], -CARTE_E - TARAUD_P]) cylinder(h = TARAUD_P + 2, d = TARAUD_D);
}

// Fenêtre arrière et sa feuillure, ouverte vers le haut : la plaque s'y glisse
module ouverture_arriere() {
    repere_carte() {
        // fenêtre traversante, bordée par la lèvre extérieure
        translate([FEN_X0, IY1 - 1, FEN_Z0])
            cube([FEN_X1-FEN_X0, PAROI_AR + 2, FEN_Z1-FEN_Z0]);
        if (fond_imprime)
            // feuillure telle qu'imprimée en juillet (1 mm dans la paroi)
            translate([FEN_X0 - FEUIL_M, IY1 - 3.4, FEN_Z0 - FEUIL_M])
                cube([FEN_X1-FEN_X0 + 2*FEUIL_M, 3.4 + 1, dosseret_h - FEN_Z0 + FEUIL_M]);
        else
            // feuillure DANS la paroi, derrière le bord de carte : la plaque ne
            // recouvre ni la carte ni les embases
            translate([FEN_X0 - FEUIL_M, IY1 - 1, FEN_Z0 - FEUIL_M])
                cube([FEN_X1-FEN_X0 + 2*FEUIL_M, FEUIL_E + 1, dosseret_h - FEN_Z0 + FEUIL_M + 1]);
    }
}

// Le Mega déborde de 2,8 mm : le flanc gauche s'ouvre sur son USB et son jack
module ouverture_flanc() {
    repere_carte()
        translate([IX0 - paroi - 1, FLANC_Y0, -PROF])
            cube([paroi + 2, FLANC_Y1-FLANC_Y0, PROF - 2]);
}

// Appuis du capot arrière, dans l'épaisseur des parois latérales
module appuis_capot() {
    repere_carte()
        for (x = [IX0 + paroi/2, IX1 - paroi/2])
            translate([x, (Y_MARCHE + IY1)/2, dosseret_h - 8]) cylinder(h = 10, d = TARAUD_D);
}

module fond() {
    difference() {
        union() { difference() { corps_exterieur(); cavite(); } entretoises(); }
        taraudages();
        ouverture_arriere();
        ouverture_flanc();
        appuis_capot();
    }
}

// ---------------------------------------------------------------------
//  Façade — commandes seulement, jusqu'à la marche
// ---------------------------------------------------------------------

// Repère local de la façade : z = 0 au dessous de la plaque, facade_ep au-dessus.
// Les traversées ordinaires percent la plaque ; celles des vis descendent en
// plus dans les bossages, qui plongent jusqu'à la carte.
module percages_facade() {
    h  = facade_ep + 2;
    hv = facade_ep + ecart_facade + 2;
    for (x = POT_X) for (y = POT_Y)
        translate([x, y, -1]) cylinder(h = h, d = pot_percage);
    for (b = BOUTONS) {
        translate([b[0], b[1], -1]) cylinder(h = h, d = 6.4);
        // lamage par-dessous : le bouton dépasse l'épaulement des pots
        if (LAMAGE_H > 0)
            translate([b[0], b[1], -0.01]) cylinder(h = LAMAGE_H, d = LAMAGE_D);
    }
    for (l = LEDS)
        translate([l[0], l[1], -1]) cylinder(h = h, d = 3.2);
    // lamage borgne au-dessus de C19 s'il dépasse l'écart carte-façade
    if (c19_h + 0.5 > ecart_facade)
        translate([C19[0], C19[1], -0.01]) cylinder(h = c19_h + 0.5 - ecart_facade, d = 8);
    translate([OLED[0] - OLED_L/2, OLED[1] - OLED_H/2, -1]) cube([OLED_L, OLED_H, h]);
    for (p = VIS) if (p[1] < Y_MARCHE)
        translate([p[0], p[1], -ecart_facade - 1]) cylinder(h = hv, d = 3.4);
}

// Deux rails sous la façade. Le module s'y glisse et coulisse jusqu'à ce que
// la dalle soit en face de la fenêtre : le décalage dalle/carte, inconnu,
// n'a donc pas à être connu.
module berceau_oled() {
    e = oled_verre_ep + oled_pcb_ep + 0.3;
    l = oled_pcb_l + 0.5;
    for (c = [-1, 1])
        translate([OLED[0] + c * (l/2 + 1), OLED[1], -e/2])
            cube([2, RAIL_L, e], center = true);
}

module facade_locale() {
    difference() {
        union() {
            berceau_oled();
            translate([OX0, OY0, 0]) cube([OX1-OX0, Y_MARCHE-OY0, facade_ep]);
            // lèvre de centrage sur trois côtés
            difference() {
                translate([IX0 + 0.3, IY0 + 0.3, -4])
                    cube([IX1-IX0 - 0.6, Y_MARCHE-IY0 - 0.6, 4]);
                translate([IX0 + 2.3, IY0 + 2.3, -5])
                    cube([IX1-IX0 - 4.6, Y_MARCHE-IY0, 6]);
            }
            // bossages qui font entretoise jusqu'à la carte
            for (p = VIS) if (p[1] < Y_MARCHE)
                translate([p[0], p[1], -ecart_facade]) cylinder(h = ecart_facade, d = 7);
        }
        percages_facade();
        for (p = VIS) if (p[1] < Y_MARCHE)
            translate([p[0], p[1], facade_ep - 1.8]) cylinder(h = 3, d1 = 3.4, d2 = 6.4);
    }
}

module facade() { repere_carte() translate([0, 0, ecart_facade]) facade_locale(); }

// à plat sur le plateau, face visible contre le verre
module facade_a_plat() { translate([0, 0, facade_ep]) rotate([180, 0, 0]) facade_locale(); }

// ---------------------------------------------------------------------
//  Plaque arrière — porte les découpes des connecteurs. Pièce sacrificielle :
//  si une hauteur est fausse, on ne réimprime qu'elle.
// ---------------------------------------------------------------------

// Perçage « D » : cylindre tronqué par un méplat. `meplat` est la cote de la
// fiche, mesurée du méplat au bord opposé de l'arc.
module trou_d(diam, meplat, h) {
    r = diam / 2;
    intersection() {
        cylinder(h = h, d = diam);
        translate([-r - 1, -r - 1, -1]) cube([diam + 2, meplat + 1, h + 2]);
    }
}

module plaque_arriere() {
    l = FEN_X1-FEN_X0 + 2*FEUIL_M - 0.4;
    h = dosseret_h - FEN_Z0 + FEUIL_M - 0.4;
    difference() {
        cube([l, h, plaque_ep]);
        // origine ramenée au repère carte
        translate([-(FEN_X0 - FEUIL_M + 0.2), -(FEN_Z0 - FEUIL_M + 0.2), 0]) {
            for (x = [MIDI_IN_X, MIDI_OUT_X]) {
                translate([x, midi_z, -1]) cylinder(h = plaque_ep + 2, d = midi_d);
                // z = 0 est la face extérieure ; poche carrée côté intérieur
                translate([x - midi_platine_l/2 - 0.4, -0.4, midi_paroi])
                    cube([midi_platine_l + 0.8, midi_platine_h + 1.2, plaque_ep]);
            }
            translate([XLR_X,      xlr_z,  -1]) trou_d(xlr_percage, xlr_meplat, plaque_ep + 2);
            // le nez du jack traverse la plaque : encoche ouverte vers le bas,
            // la plaque descend par-dessus
            translate([ALIM_X - alim_l/2 - 0.4, -20, -1])
                cube([alim_l + 0.8, 20 + alim_h + 0.4, plaque_ep + 2]);
        }
    }
}

// Plaque EXTÉRIEURE, pour le fond déjà imprimé. Repère local : x = X carte,
// y = hauteur au-dessus de la carte, z = 0 sur la face extérieure (contre le
// plateau à l'impression), z croissant vers l'intérieur du boîtier.
EXT_X0 = 0;  EXT_X1 = 152;                 // collerette
EXT_Z0 = FEN_Z0 - 4;  EXT_Z1 = dosseret_h;
TENON_Y0 = IY1 + 0.1;                      // face intérieure du tenon (Y carte)
EXT_EP = OY1 + collerette_ep - TENON_Y0;   // épaisseur totale
VIS_EXT = [[4, 10], [148, 10]];            // vis M3 dans la paroi, hors ouverture

module plaque_exterieure() {
    yo = OY1 + collerette_ep;              // Y carte de la face extérieure
    dy = function(Y) yo - Y;               // Y carte -> z local
    difference() {
        union() {
            translate([EXT_X0, EXT_Z0, 0]) cube([EXT_X1 - EXT_X0, EXT_Z1 - EXT_Z0, collerette_ep]);
            translate([FEN_X0 + 0.25, FEN_Z0 + 0.25, 0])
                cube([FEN_X1 - FEN_X0 - 0.5, FEN_Z1 - FEN_Z0 - 0.5, EXT_EP]);
        }
        for (x = [MIDI_IN_X, MIDI_OUT_X]) {
            translate([x, midi_z, -1]) cylinder(h = EXT_EP + 2, d = midi_d);
            // poche de la platine carrée, côté intérieur, 0,6 mm de jeu devant
            translate([x - midi_platine_l/2 - 0.4, -0.4, dy(MIDI_AV_Y + 0.6)])
                cube([midi_platine_l + 0.8, midi_platine_h + 1.2, EXT_EP]);
            // lamage extérieur : la paroi devant la DIN ne garde que midi_paroi
            translate([x, midi_z, -1])
                cylinder(h = 1 + dy(MIDI_AV_Y + 0.6) - midi_paroi, d = 22);
        }
        translate([XLR_X, xlr_z, -1]) trou_d(xlr_percage, xlr_meplat, EXT_EP + 2);
        // le nez du jack traverse : la plaque se pose horizontalement par-dessus
        translate([ALIM_X - alim_l/2 - 0.4, -0.4, -1]) cube([alim_l + 0.8, alim_h + 0.8, EXT_EP + 2]);
        for (v = VIS_EXT) {
            translate([v[0], v[1], -1]) cylinder(h = EXT_EP + 2, d = 3.4);
            translate([v[0], v[1], -0.01]) cylinder(h = 1.6, d1 = 6.4, d2 = 3.2);   // fraisure
        }
    }
}

// La plaque à sa place dans le boîtier (aperçu et test de collision).
// Repère local de la plaque : x = X carte, y = hauteur au-dessus de la carte,
// z = 0 sur la face extérieure.
module plaque_en_place() {
    if (fond_imprime)
        repere_carte() translate([0, OY1 + collerette_ep, 0]) rotate([90, 0, 0]) plaque_exterieure();
    else
        repere_carte()
            translate([FEN_X0 - FEUIL_M + 0.2, PLAQUE_Y + plaque_ep, FEN_Z0 - FEUIL_M + 0.2])
                rotate([90, 0, 0]) plaque_arriere();
}

// ---------------------------------------------------------------------
//  Capot du dosseret — en L, imprimé couché sur son tablier
// ---------------------------------------------------------------------

module capot_arriere_local() {
    lg = IX1-IX0 - 0.4;
    pf = IY1 - Y_MARCHE + PAROI_AR;
    union() {
        // dessus
        translate([IX0 + 0.2, Y_MARCHE, dosseret_h]) cube([lg, pf, facade_ep]);
        // tablier avant, qui ferme la marche
        translate([IX0 + 0.2, Y_MARCHE, 2]) cube([lg, facade_ep, dosseret_h - 2]);
    }
}

module capot_arriere() {
    difference() {
        capot_arriere_local();
        // passage de la nappe de l'écran vers J5, sous le niveau de la façade
        // (invisible : caché derrière le bord de la façade)
        translate([OLED[0] - 8, Y_MARCHE - 1, 0]) cube([16, facade_ep + 2, ecart_facade - 0.5]);
        for (x = [IX0 + paroi/2, IX1 - paroi/2])
            translate([x, (Y_MARCHE + IY1)/2, dosseret_h - 1])
                cylinder(h = facade_ep + 3, d = 3.4);
    }
}

// couché sur son tablier, le dessus dressé : aucun support nécessaire
module capot_a_plat() { translate([0, 0, -Y_MARCHE]) rotate([90, 0, 0]) capot_arriere(); }

// ---------------------------------------------------------------------
//  Capuchon de bouton
// ---------------------------------------------------------------------

// Repose sur le poussoir. La collerette est captive dans le lamage de la
// façade : le capuchon ne peut ni tomber ni ressortir.
module capuchon() {
    collerette = ecart_facade + LAMAGE_H - bouton_h;
    total      = ecart_facade + facade_ep - bouton_h + 2;   // 2 mm de dépassement
    union() {
        cylinder(h = collerette, d = LAMAGE_D - 0.6);
        cylinder(h = total, d = 6.0);
    }
}

// ---------------------------------------------------------------------
//  Aperçu
// ---------------------------------------------------------------------

module carte_temoin() {
    color("darkgreen", 0.6)
        repere_carte() translate([0, 0, -CARTE_E]) cube([CARTE, CARTE, CARTE_E]);
    color("silver", 0.8)
        repere_carte() for (x = POT_X) for (y = POT_Y) {
            translate([x, y, 0]) cylinder(h = pot_corps_h, d = 10);
            translate([x, y, 0]) cylinder(h = pot_axe_h,  d = 6);
        }
    color("black", 0.9)
        repere_carte() {
            for (x = [MIDI_IN_X, MIDI_OUT_X])
                translate([x, IY1 - 15, midi_z]) rotate([-90, 0, 0]) cylinder(h = 15, d = 20);
            translate([XLR_X, IY1 - 20, xlr_z]) rotate([-90, 0, 0]) cylinder(h = 22, d = 13);
        }
    color("dimgray", 0.85)
        repere_carte() translate([IX0 + 1.2, MEGA_Y0, -13]) cube([101.6, MEGA_Y1-MEGA_Y0, 1.6]);
}

// ---------------------------------------------------------------------
if      (piece == "assemblage")     { fond(); color("steelblue", 0.55) { facade(); repere_carte() capot_arriere(); plaque_en_place(); } carte_temoin(); }
else if (piece == "fond")           fond();
else if (piece == "facade")         facade_a_plat();
else if (piece == "plaque_arriere") { if (fond_imprime) plaque_exterieure(); else plaque_arriere(); }
else if (piece == "capot_arriere")  capot_a_plat();
else if (piece == "capuchon")       capuchon();
