from pathlib import Path
d=Path('.tmp/tuning')
s=(d/'Bmatch.gd').read_text().replace('+=.03 if a.role==0','+=.02 if a.role==0').replace('+=.04 if a.role==0 else .07','+=.07').replace('a.hp+=125','a.hp+=200').replace('a.cap+=125','a.cap+=200').replace('Bwarrior','Cwarrior')
(d/'Cmatch.gd').write_text(s)
(d/'Cwarrior.gd').write_text((d/'Bwarrior.gd').read_text())
(d/'Carena.gd').write_text((d/'Barena.gd').read_text().replace('Bmatch','Cmatch'))
