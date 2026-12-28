from pathlib import Path
s=Path('gallery67.py').read_text().replace('p67a.md','p68a.md').replace('p67b.md','p68b.md').replace("'pass67/'","'pass68/'").replace('<option value="pass66">','<option value="pass67">Before the heel dust change</option><option value="pass66">').replace('Round 67 keeps damage bars above the order path.', 'Round 68 adds directional dust to the health and order changes.')
Path('gallery68.py').write_text(s)
s=Path('verify67.py').read_text().replace("('pass67','p67',8)]","('pass67','p67',8),('commandfight68','fieldcheck68',9),('pass68','p68',8)]")
Path('verify68.py').write_text(s)
s=Path('check67.cjs').read_text().replace('["pass66",','["pass67","pass66",').replace('n!==544','n!==560').replace('trial of [66,67]','trial of [66,67,68]').replace('if(frames.size!==9)','if(![...frames].every(s=>s.includes("commandfight"+new URLSearchParams(location.search).get("trial")+"/"))||frames.size!==9)')
Path('check68.cjs').write_text(s)
