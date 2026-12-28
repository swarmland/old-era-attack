from pathlib import Path
s=Path('climb.gd').read_text().replace(' for scene in shots:', ''' for trial in 7:
  var scene=shots[0]''').replace('p+Vector2(-3.,1.5)','p+Vector2(-3.+.87*trial,1.5-.84*trial)').replace('goals.append(troop.p+Vector2(2.5,-5.))','goals.append(troop.p+Vector2(2.5,-5.).rotated(trial*.76))').replace('print("BOOT ",troop.id','print("BOOT ",trial," ",troop.id')
for rev in ['','source243/','source255/']:
 Path(rev+'traverse.gd').write_text(s)
