#!/usr/bin/env python3
"""Volume (mm³) d'un STL ASCII ou binaire, par la somme des tétraèdres signés."""
import struct, sys

def tris(path):
    d = open(path, "rb").read()
    if d[:5] == b"solid" and b"facet" in d[:400]:
        v = []
        for l in d.decode(errors="ignore").splitlines():
            l = l.strip()
            if l.startswith("vertex"):
                v.append(tuple(map(float, l.split()[1:4])))
                if len(v) == 3:
                    yield v; v = []
    else:
        n = struct.unpack("<I", d[80:84])[0]
        for i in range(n):
            f = struct.unpack("<12f", d[84 + 50*i: 84 + 50*i + 48])
            yield [f[3:6], f[6:9], f[9:12]]

vol = 0.0
for a, b, c in tris(sys.argv[1]):
    vol += (a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])) / 6
print("%.2f" % abs(vol))
