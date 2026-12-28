from pathlib import Path
s=Path('gallery66.py').read_text().replace('p66a.md','p67a.md').replace('p66b.md','p67b.md').replace("'pass66/'","'pass67/'").replace('<option value="pass62">','<option value="pass66">Before HUD layering</option><option value="pass62">').replace('Round 66 shows damage in the health bar and directional scuffs.', 'Round 67 keeps damage bars above the order path.').replace('Path(\'command.html\').write_text(s)','')
Path('gallery67.py').write_text(s)
s=Path('verify66.py').read_text().replace("('commandfight66','fieldcheck66',9)]","('commandfight66','fieldcheck66',9),('commandfight67','fieldcheck67',9),('pass67','p67',8)]")
Path('verify67.py').write_text(s)
s=Path('check66.cjs').read_text().replace('["pass65",','["pass66","pass65",').replace('n!==528','n!==544').replace("await p.goto('file://'+__dirname+'/command.html')","for (let trial of [66,67]){await p.goto('file://'+__dirname+'/command.html?trial='+trial)").replace('return frames.size}))','return frames.size}))}')
Path('check67.cjs').write_text(s)
