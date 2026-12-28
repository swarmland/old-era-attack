from pathlib import Path
d=Path('.tmp/tuning')
for name,hp,gear in [('H',3000,150),('I',3100,150),('J',3150,125),('K',2950,100)]:
 s=(d/'Cmatch.gd').read_text().replace('if i==Cmd.STRENGTH: a.power+=.07','if i==Cmd.STRENGTH: a.power+=.05 if a.role==0 else .07').replace('[3200,5.6','['+str(hp)+',5.6').replace('a.hp+=200','a.hp+='+str(gear*4/3)).replace('a.cap+=200','a.cap+='+str(gear*4/3))
 (d/(name+'match.gd')).write_text(s)
 (d/(name+'arena.gd')).write_text((d/'Carena.gd').read_text().replace('Cmatch',name+'match'))
