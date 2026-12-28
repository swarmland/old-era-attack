from pathlib import Path
d=Path('.tmp/tuning')
for name,hp,level,heal in [('D',3050,'.02','2'),('E',3150,'.02','1.5'),('F',3200,'.025','1.5'),('G',3100,'.02','1.75')]:
 s=(d/'Cmatch.gd').read_text().replace('+=.02 if a.role==0','+='+level+' if a.role==0').replace('[3200,5.6','['+str(hp)+',5.6').replace('res://wizard.gd','res://.tmp/tuning/'+name+'wizard.gd')
 (d/(name+'wizard.gd')).write_text((d/'wizard0.gd').read_text().replace('(2 if assist','('+heal+' if assist'))
 (d/(name+'match.gd')).write_text(s)
 (d/(name+'arena.gd')).write_text((d/'Carena.gd').read_text().replace('Cmatch',name+'match').replace('for pair in [[[0],[0]],[[1],[1]],[[2],[2]],[[0],[1]],[[0],[2]],[[1],[2]],','for pair in ['))
