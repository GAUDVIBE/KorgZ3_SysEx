#!/usr/bin/env python3
"""Sérigraphie de façade façon Yamaha DX (fond sombre, une couleur par page).

Sous chaque potentiomètre : cinq lignes, une par page (I à V), dans la couleur
de sa page. Les noms des paramètres sont lus dans le firmware v1.5 et les
positions dans boitier.scad : un changement d'un côté ou de l'autre se
répercute ici, et un paramètre sans libellé fait échouer le script.

Sortie, à l'échelle 1:1 (repère de la façade, vue de dessus) :
  facade_serigraphie.svg / .pdf  — à imprimer (vinyle adhésif ou papier photo
                                   plastifié), traits de coupe en magenta
  facade_apercu.png             — aperçu

Usage : python3 hardware/boitier/serigraphie/gen_serigraphie.py [--bouton 12]
"""
import argparse, pathlib, re, subprocess

ICI = pathlib.Path(__file__).resolve().parent
SCAD = ICI.parent / "boitier.scad"
INO = ICI.parents[2] / "KorgZ3_SysEx_v15" / "KorgZ3_SysEx_v15.ino"

# --- Couleurs de page, lisibles sur fond sombre -------------------------------
FOND = "#1d1916"
PAGES = [  # (couleur, titre court affiché près du bouton de page)
    ("#ECE4D2", "GLOBAL"),
    ("#3FB8AF", "ENV  A·D"),
    ("#F2A33A", "REL · DETUNE"),
    ("#E8607A", "MULT · SCALE"),
    ("#A8C545", "VELO · TRACK"),
]
ROMAINS = ["I", "II", "III", "IV", "V"]
GRIS = "#8f877c"
COUPE = "#ff00ff"

# --- Libellés de façade, d'après la table SysEx du manuel du Z3 ---------------
# clé = nom du firmware sans le préfixe d'opérateur (M1, C1, M2, C2)
LIBELLES = {
    "Algo": "ALGORITHM", "FeedB.": "FEEDBACK", "LFOWave": "LFO WAVE",
    "Rate@0": "LFO RATE", "PMD": "PMD", "PMS": "PMS", "AMD": "AMD", "AMS": "AMS",
    "Wave": "WAVE", "Lvl": "LEVEL",
    "Att.": "ATTACK", "Decy": "DECAY 1", "Sust": "SUSTAIN", "Dec2": "DECAY 2",
    "Rel.": "RELEASE", "_EG": "EG SHIFT", "Det1": "DETUNE 1", "Det2": "DETUNE 2",
    "Mul1": "MULT 1", "Mul2": "MULT 2", "_AMS": "AMS ON", "Scal": "KEY SCALE",
    "Velo": "VELOCITY", "Trck": "KEY TRACK", "Revb": "REVERB", "Rate": "RATE SCALE",
}

# Entrée analogique -> numéro de potentiomètre (RV1 en haut à gauche, RV16 en
# bas à droite), relevé sur le PCB v1.5 le 02/12/2026.
PIN_RV = {"A0": 1, "A5": 2, "A8": 3, "A12": 4, "A1": 5, "A4": 6, "A9": 7, "A13": 8,
          "A2": 9, "A6": 10, "A10": 11, "A14": 12, "A3": 13, "A7": 14, "A11": 15, "A15": 16}


def lire_scad():
    s = SCAD.read_text()
    def vec(nom):
        return [float(v) for v in re.search(nom + r"\s*=\s*\[([^\]]*)\]", s).group(1).split(",")]
    def num(nom):
        return float(re.search(r"\b" + nom + r"\s*=\s*([-\d.]+)", s).group(1))
    def paires(nom):
        bloc = re.search(nom + r"\s*=\s*\[(.*?)\];", s, re.S).group(1)
        return [tuple(map(float, p)) for p in re.findall(r"\[\s*([-\d.]+),\s*([-\d.]+)\]", bloc)]
    g = dict(POT_X=vec("POT_X"), POT_Y=vec("POT_Y"), BOUTONS=paires("BOUTONS"),
             LEDS=paires("LEDS"), VIS=paires("VIS"), OLED=vec("OLED"),
             CARTE=num("CARTE"), jeu=num("jeu"), paroi=num("paroi"),
             debord=num("debord_mega"), Y_MARCHE=num("Y_MARCHE"),
             pot_d=num("pot_canon_d") + 0.5,
             oled_l=num("oled_actif_l") + 2 * num("oled_marge"),
             oled_h=num("oled_actif_h") + 2 * num("oled_marge"))
    g["X0"] = -g["debord"] - g["paroi"]
    g["X1"] = g["CARTE"] + g["jeu"] + g["paroi"]
    g["Y0"] = -g["jeu"] - g["paroi"]
    return g


def lire_pages():
    s = INO.read_text()
    pages = []
    for p in range(5):
        bloc = re.search(r"PotConfig page%d\[NUM_POTS\] = \{(.*?)\};" % p, s, re.S).group(1)
        rv = {}
        for pin, nom in re.findall(r"\{(A\d+),[^\"]*\"([^\"]*)\"", bloc):
            cle = nom[2:] if re.match(r"[MC][12]", nom) else nom
            if p == 0 and nom == "Rate":
                cle = "Rate@0"
            if cle not in LIBELLES:
                raise SystemExit(f"Pas de libellé pour « {nom} » (page {ROMAINS[p]}) : compléter LIBELLES")
            rv[PIN_RV[pin]] = LIBELLES[cle]
        assert sorted(rv) == list(range(1, 17)), f"page {p} : {sorted(rv)}"
        pages.append(rv)
    return pages


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bouton", type=float, default=12.0, help="Ø des boutons de pot, mm")
    a = ap.parse_args()
    g, pages = lire_scad(), lire_pages()

    W, H = g["X1"] - g["X0"], g["Y_MARCHE"] - g["Y0"]
    X = lambda x: x - g["X0"]            # repère façade -> SVG (y vers le bas)
    Y = lambda y: g["Y_MARCHE"] - y
    out = []
    t = lambda x, y, txt, taille, coul, ancre="middle", graisse=700, esp=0.12: out.append(
        f'<text x="{X(x):.2f}" y="{Y(y):.2f}" font-size="{taille}" fill="{coul}" '
        f'text-anchor="{ancre}" font-weight="{graisse}" letter-spacing="{esp}">{txt}</text>')

    out.append(f'<rect x="0" y="0" width="{W:.2f}" height="{H:.2f}" fill="{FOND}"/>')

    # Pots : 5 lignes sous chaque bouton
    pas_y = g["POT_Y"][1] - g["POT_Y"][0]
    r = a.bouton / 2
    dispo = pas_y - a.bouton - 1.6     # 0,8 mm de garde sous chaque bouton et au-dessus du suivant
    interligne = dispo / 5
    taille = round(interligne * 0.86, 2)
    for i, y in enumerate(reversed(g["POT_Y"])):        # rangée du fond = RV1..4
        for j, x in enumerate(g["POT_X"]):
            rv = i * 4 + j + 1
            for p in range(5):
                yl = y - r - 0.8 - interligne * (p + 0.80)
                t(x, yl, pages[p][rv], taille, PAGES[p][0])

    # En-têtes d'opérateurs au-dessus de la rangée du fond
    y_ent = g["POT_Y"][-1] + r + 2.2
    for j, x in enumerate(g["POT_X"]):
        t(x, y_ent, ["M1", "C1", "M2", "C2"][j], 2.6, GRIS, esp=0.4)
    t(g["POT_X"][0] - 16.5, y_ent, "OP", 2.0, GRIS, esp=0.4)

    # Boutons de page (colonne de droite, du fond vers l'avant = I..V)
    droite = sorted([b for b in g["BOUTONS"] if b[0] > 100], key=lambda b: -b[1])
    for p, (bx, by) in enumerate(droite):
        coul, titre = PAGES[p]
        lx_, ly_ = min(g["LEDS"], key=lambda l: (l[0] - bx) ** 2 + (l[1] - by) ** 2)
        t(lx_ + 2.6, by - 1.1, ROMAINS[p], 3.4, coul, ancre="start")
        t(bx - 4.6, by - 0.55, titre, 1.6, coul, ancre="end", graisse=700)
    t(droite[0][0] + 4, droite[0][1] + 7.5, "PAGE", 2.2, GRIS, esp=0.4)

    # Colonne de gauche : Dump Request et presets
    gauche = sorted([b for b in g["BOUTONS"] if b[0] < 100], key=lambda b: -b[1])
    for (bx, by), (l1, l2) in zip(gauche, [("DUMP", "HOLD: DELETE"),
                                            ("PRESET", "HOLD: SAVE")]):
        t(bx + 3.5, by - 6.6, l1, 2.4, "#ECE4D2", esp=0.3)
        t(bx + 3.5, by - 9.0, l2, 1.4, GRIS, graisse=600)

    # Titre et légende des pages, au-dessus de la grille
    ox, oy = g["OLED"]
    x_titre = g["POT_X"][0] - 6
    t(x_titre, oy + 1.4, "Z3 SYSEX PATCHER", 3.6, "#ECE4D2", ancre="start", esp=0.35)
    t(x_titre, oy - 3.4, "FM SOUND EDITOR", 1.7, GRIS, ancre="start", graisse=600, esp=0.5)
    # rappel des couleurs, à droite de l'écran
    lx = ox + g["oled_l"] / 2 + 6
    for p in range(5):
        out.append(f'<rect x="{X(lx + p * 6.4):.2f}" y="{Y(oy + 2.6):.2f}" width="4.6" height="1.2" fill="{PAGES[p][0]}"/>')
        t(lx + p * 6.4 + 2.3, oy - 1.6, ROMAINS[p], 2.2, PAGES[p][0])
    out.append(f'<rect x="{X(ox - g["oled_l"]/2 - 1.2):.2f}" y="{Y(oy + g["oled_h"]/2 + 1.2):.2f}" '
               f'width="{g["oled_l"] + 2.4:.2f}" height="{g["oled_h"] + 2.4:.2f}" rx="1" fill="none" '
               f'stroke="{GRIS}" stroke-width="0.3"/>')

    # Traits de coupe (magenta, 0,1 mm) : contour et perçages
    coupe = [f'<rect x="0" y="0" width="{W:.2f}" height="{H:.2f}"/>']
    for x in g["POT_X"]:
        for y in g["POT_Y"]:
            coupe.append(f'<circle cx="{X(x):.2f}" cy="{Y(y):.2f}" r="{g["pot_d"]/2:.2f}"/>')
    coupe += [f'<circle cx="{X(bx):.2f}" cy="{Y(by):.2f}" r="3.3"/>' for bx, by in g["BOUTONS"]]
    coupe += [f'<circle cx="{X(lx_):.2f}" cy="{Y(ly):.2f}" r="1.6"/>' for lx_, ly in g["LEDS"]]
    coupe += [f'<circle cx="{X(vx):.2f}" cy="{Y(vy):.2f}" r="3.3"/>' for vx, vy in g["VIS"] if vy < g["Y_MARCHE"]]
    coupe.append(f'<rect x="{X(ox - g["oled_l"]/2):.2f}" y="{Y(oy + g["oled_h"]/2):.2f}" '
                 f'width="{g["oled_l"]:.2f}" height="{g["oled_h"]:.2f}"/>')
    out.append(f'<g id="coupe" fill="none" stroke="{COUPE}" stroke-width="0.1">' + "".join(coupe) + "</g>")

    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W:.2f}mm" height="{H:.2f}mm" '
           f'viewBox="0 0 {W:.2f} {H:.2f}" font-family="Helvetica Neue, Helvetica, Arial, sans-serif">'
           + "\n".join(out) + "</svg>\n")
    f = ICI / "facade_serigraphie.svg"
    f.write_text(svg)
    subprocess.run(["rsvg-convert", "-f", "pdf", "-o", str(ICI / "facade_serigraphie.pdf"), str(f)], check=True)
    # aperçu : boutons de pot et capuchons dessinés par-dessus, pour juger des collisions
    boutons = "".join(f'<circle cx="{X(x):.2f}" cy="{Y(y):.2f}" r="{r:.2f}" fill="#4a4440"/>'
                      f'<line x1="{X(x):.2f}" y1="{Y(y):.2f}" x2="{X(x):.2f}" y2="{Y(y) - r + 1:.2f}" '
                      f'stroke="#ECE4D2" stroke-width="0.5"/>' for x in g["POT_X"] for y in g["POT_Y"])
    boutons += "".join(f'<rect x="{X(bx) - 4.2:.2f}" y="{Y(by) - 4.2:.2f}" width="8.4" height="8.4" rx="1" '
                       f'fill="#4a4440"/>' for bx, by in g["BOUTONS"])
    tmp = ICI / ".apercu.svg"
    tmp.write_text(svg.replace("</svg>", f'<g opacity="0.95">{boutons}</g></svg>'))
    subprocess.run(["rsvg-convert", "-d", "300", "-p", "300", "-o", str(ICI / "facade_apercu.png"), str(tmp)], check=True)
    tmp.unlink()
    print(f"Façade {W:.1f} × {H:.1f} mm, bouton Ø {a.bouton} mm : "
          f"5 lignes de {taille} mm (interligne {interligne:.2f} mm)")


if __name__ == "__main__":
    main()
