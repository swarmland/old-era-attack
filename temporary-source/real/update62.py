from pathlib import Path
def update(name,*edits):
 p=Path(name)
 s=p.read_text()
 for a,b in edits:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
update('rider.html',('<option value="rider44">','<option value="rider60">Full fire and recessed soil</option><option value="rider59">Level ground control</option><option value="rider44">'),('The earlier tests apply','Round 59 suppresses the fire effect after damage to isolate the fall on flat ground. The earlier tests apply'),('step(2)','step(8)'))
update('livefight.html',('<option value="livefight56">','<option value="livefight61">Diving cast and ash floor</option><option value="livefight60">Scorched ground cover</option><option value="livefight58">Recessed soil</option><option value="livefight56">'),('Reveal round 53','Reveal round 56'),("prior.src='livefight53/","prior.src='livefight56/"),('step(1)','step(8)'))
update('check.cjs',('["pass52",','["pass61","pass55","pass52",'),('n!==432','n!==464'),("['livefight56',","['livefight61','livefight60','livefight58','livefight56',"),('seen.size!==45','seen.size!==72'),("['rider36',","['rider59','rider60','rider36',"),('seen.size!==54','seen.size!==72'))
update('verify39.py',("('livefight56','fightcheck56',9)]","('livefight56','fightcheck56',9),('livefight58','fightcheck58',9),('livefight60','fightcheck60',9),('livefight61','fightcheck61',9),('rider59','flatcheck59',9),('rider60','ridecheck60',9),('pass61','p61',8),('pass62','p62',8)]"))
