// Test de collision : enveloppes des composants contre les pièces du boîtier.
// Lancé par check_collisions.sh, une paire à la fois (-D paire=...).
// Toutes les enveloppes sont en repère carte : z = hauteur au-dessus de la carte.
include <boitier.scad>

paire = "";

// --- enveloppes, volontairement un peu généreuses (+0,2 mm)
module env(nom) repere_carte() {
    if (nom == "carte")   translate([0, 0, -CARTE_E]) cube([CARTE, CARTE, CARTE_E]);
    if (nom == "din")     for (x = [MIDI_IN_X, MIDI_OUT_X])
                              translate([x - 10.45, MIDI_AV_Y - 15, 0]) cube([20.9, 15, midi_z + 9.95]);
    if (nom == "jack")    translate([ALIM_X - alim_l/2 - 0.2, ALIM_AV_Y - 14.5, 0]) cube([alim_l + 0.4, 14.5, alim_h + 0.2]);
    if (nom == "pots")    for (x = POT_X) for (y = POT_Y) {
                              translate([x - 5, y - 6.5, 0]) cube([10, 12.5, pot_corps_h]);   // corps RK09
                              translate([x, y, pot_corps_h]) cylinder(h = pot_filetage_h, d = pot_canon_d);
                              translate([x, y, pot_corps_h]) cylinder(h = pot_axe_h, d = 6.0);
                          }
    if (nom == "boutons") for (b = BOUTONS) translate([b[0] - 3.2, b[1] - 3.2, 0]) cube([6.4, 6.4, bouton_h]);
    if (nom == "c19")     translate([C19[0], C19[1], 0]) cylinder(h = c19_h, d = 6.6);
    if (nom == "dip")     { translate([28 - 2, 130.4 - 2, 0]) cube([7.62 + 4, 7.62 + 4, 9]);      // U1 sur support
                            translate([30 - 2, 12 - 2, 0])   cube([27.94 + 4, 15.24 + 4, 9]); }  // U2 sur support
    if (nom == "j5")      translate([146 - 1.5, 160 - 1.5, 0]) cube([7.62 + 3, 3, 8.5 + 14]);   // barrette + Dupont
    if (nom == "j4")      translate([116 - 1.5, 132 - 1.5, 0]) cube([7.62 + 3, 3, 8.5]);
    if (nom == "xlr")     translate([XLR_X, fond_imprime ? TENON_Y0 : PLAQUE_Y, xlr_z]) rotate([90, 0, 0]) cylinder(h = 22, d = 13);
    if (nom == "oled")    { e = oled_verre_ep + oled_pcb_ep;
                            translate([OLED[0] - oled_pcb_l/2, OLED[1] - oled_pcb_l/2, ecart_facade - e])
                                cube([oled_pcb_l, oled_pcb_l, e]);
                            // barrette coudée + Dupont, vers l'arrière, sous le module
                            translate([OLED[0] - 6, OLED[1] + oled_pcb_l/2 - 3, ecart_facade - e - 3])
                                cube([12, oled_cable_l + 3, 3]); }
    if (nom == "oled_droit") { e = oled_verre_ep + oled_pcb_ep;   // variante : barrette droite + Dupont
                            translate([OLED[0] - 6, OLED[1] + oled_pcb_l/2 - 3, ecart_facade - e - 11])
                                cube([12, 3, 11]); }
    if (nom == "mega")    translate([IX0 + 1.2, MEGA_Y0, -CARTE_E - 15]) cube([101.6, MEGA_Y1 - MEGA_Y0, 15]);
}

module piece_(nom) {
    if (nom == "fond")   fond();
    if (nom == "facade") facade();
    if (nom == "capot")  repere_carte() capot_arriere();
    if (nom == "plaque") plaque_en_place();
}

if (paire != "") {
    i = search("/", paire)[0];
    intersection() { obj(substr(paire, 0, i)); obj(substr(paire, i + 1)); }
}
function substr(s, a, b) = b == undef ? substr(s, a, len(s)) :
    a >= b ? "" : str(s[a], substr(s, a + 1, b));
module obj(nom) { env(nom); piece_(nom); }
