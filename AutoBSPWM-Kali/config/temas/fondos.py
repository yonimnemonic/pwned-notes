#!/usr/bin/env python3
"""Genera los fondos de los temas en SVG (se pasan a PNG con rsvg-convert)."""
import random, sys, pathlib
W,H=2560,1600; out=pathlib.Path(sys.argv[1])
def svg(n,b): (out/f'{n}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{b}</svg>')
b='<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1d1f22"/><stop offset="1" stop-color="#0f1011"/></linearGradient></defs><rect width="100%" height="100%" fill="url(#g)"/>'
for i in range(9): b+=f'<circle cx="1980" cy="1180" r="{140+i*95}" fill="none" stroke="#cfd2d6" stroke-opacity="{.085-i*.008:.3f}" stroke-width="1.5"/>'
svg('grafito',b+'<circle cx="1980" cy="1180" r="9" fill="#e6b673"/>')
h=1040
b=f'''<defs><linearGradient id="c" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#07061a"/><stop offset=".7" stop-color="#1c1048"/><stop offset="1" stop-color="#5a1467"/></linearGradient>
<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd319"/><stop offset=".55" stop-color="#ff5a7a"/><stop offset="1" stop-color="#ff2e97"/></linearGradient>
<linearGradient id="p" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2a0f4d"/><stop offset="1" stop-color="#07061a"/></linearGradient><clipPath id="k"><rect y="{h}" width="{W}" height="{H-h}"/></clipPath></defs>
<rect width="{W}" height="{h}" fill="url(#c)"/>'''
r=random.Random(7)
for _ in range(170): b+=f'<circle cx="{r.randrange(W)}" cy="{r.randrange(h-260)}" r="{r.choice([1,1.3,2])}" fill="#e9ecff" fill-opacity="{r.uniform(.2,.8):.2f}"/>'
b+=f'<clipPath id="q"><rect width="{W}" height="{h}"/></clipPath><circle clip-path="url(#q)" cx="1280" cy="900" r="330" fill="url(#s)"/>'
for i in range(7): b+=f'<rect x="900" y="{800+i*36}" width="760" height="{5+i*3}" fill="#351256"/>'
b+=f'<rect y="{h}" width="{W}" height="{H-h}" fill="url(#p)"/><g clip-path="url(#k)" stroke="#00e5ff" stroke-width="2" stroke-opacity=".5">'
for i in range(-40,41): b+=f'<line x1="{1280+i*36}" y1="{h}" x2="{1280+i*330}" y2="{H}"/>'
for i in range(15): y=h+(H-h)*(i/14)**2.1; b+=f'<line x1="0" x2="{W}" y1="{y:.1f}" y2="{y:.1f}"/>'
svg('neon',b+f'</g><rect y="{h-2}" width="{W}" height="4" fill="#ff2e97"/>')
b='<defs><radialGradient id="v" cx=".5" cy=".45" r=".8"><stop offset="0" stop-color="#0b1d10"/><stop offset="1" stop-color="#020402"/></radialGradient></defs><rect width="100%" height="100%" fill="url(#v)"/><g font-family="JetBrains Mono,Menlo,monospace" font-size="19" fill="#2ee66b" xml:space="preserve">'
for i in range(50):
    by=[r.randrange(256) for _ in range(48)]
    asc=''.join(chr(x) if 48<=x<58 or 65<=x<91 or 97<=x<123 else '.' for x in by)
    b+=f'<text x="40" y="{46+i*32}" fill-opacity="{r.choice([.07,.09,.11,.16])}">{i*48:08x}  {" ".join(f"{x:02x}" for x in by)}  |{asc}|</text>'
svg('matriz',b+'</g>')
