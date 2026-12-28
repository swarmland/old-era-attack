from pathlib import Path
s=Path('testsoil228.cjs').read_text().replace('!==114','!==133')
Path('testsoil.cjs').write_text(s)
