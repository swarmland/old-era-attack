from pathlib import Path
s=Path('through186.md').read_text().replace('[Damage and orders]', '[Fire comparison](plume.html) · [Damage and orders]')
i=s.index('## Selection and damage tests')
note=Path('notes187.md').read_text()
Path('results.md').write_text(s[:i]+note+'\n'+s[i:])
g=Path('through186.html').read_text().replace('href="clashes.html">Damage and orders','href="plume.html">Fire comparison</a> · <a href="clashes.html">Damage and orders')
Path('index.html').write_text(g)
g=Path('plume.html').read_text().replace("='Earlier · '","='Retained · '").replace("='Trial · '","='Rejected trial · '")
Path('plume.html').write_text(g)
