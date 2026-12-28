from pathlib import Path
s=Path('through128.md').read_text().replace('## Verification for this build','## Earlier summit verification').replace('contacts128.','contacts135.')
s=s.replace('## All ten objectives',Path('notes135.md').read_text()+'## All ten objectives')
Path("results.md").write_text(s)
