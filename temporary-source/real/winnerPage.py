from pathlib import Path as P
import sys
n=sys.argv[1]
names=[s.split()[-1] for s in P(f'inclineWinners{n}.log').read_text().splitlines() if s.startswith("MODEL ")]
assert len(set(names))==14,names
s="""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Match leader portraits</title>
<style>body{background:#0b141c;color:#f7d389;font:16px system-ui;margin:14px}h1{font:30px Georgia;margin:8px 0}a{color:#9edfe1}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(244px,100%),1fr));gap:10px}img{width:100%;aspect-ratio:0.89;object-fit:cover;object-position:left;display:block}a span{display:block;text-align:center;padding:.26em}</style>
<h1>Match leader portraits</h1><p>All 14 player choices in the Tide lineup. Select a portrait to open its full result screen. <a href="honors.html">Compare endings</a></p><main>"""
for name in names:
 src=f'inclineWinners{n}/{name}.png'
 label=name[:-1].replace('_',' ').title()+({'0':'','2':' · Elf','4':' · Dwarf'}.get(name[-1],''))
 s+=f'<a href="{src}"><img src="{src}" alt="{label}"><span>{label}</span></a>'
P('honorees.html').write_text(s+'</main></html>')
