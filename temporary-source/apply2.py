from pathlib import Path
for name in ('match.gd','kingdoms.gd'):
 p=Path(name)
 p.write_text((Path('.tmp/mod2')/name).read_text())
def update(name,*pairs):
 p=Path(name)
 s=p.read_text()
 for old,new in pairs:
  assert old in s,old
  s=s.replace(old,new)
 p.write_text(s)
update('shooter.gd',('15% more damage','12% more damage'),('Heal 25 HP, gain haste and heal one ally for 35 every 3s.', 'Heal 25, gain haste and heal an ally 35 within 15 m every 3s.'))
update('hud.gd',('+15% team damage','+12% team damage'),('+15%% incoming','+12%% incoming'),('Heal 25   ·   Ally heal ready','Heal 25   ·   Ally +35 in 15 m'))
update('kingdoms.gd',('Call two Vanguard for 20s beside an ally.','Call two Vanguard for 20s with a 1.5s shield.'))
update('test_shooter.gd',('hp-11.5','hp-11.2'),('hp-21.5','hp-21.2'),('hp-31.5','hp-31.2'))
update('test_king.gd',('base[2]+1','base[2]+2'),('m.u[before].shield==4 and m.u[before+1].shield==4','m.u[before].shield==1.5 and m.u[before+1].shield==1.5'))
update('README.md',('take 15% extra damage','take 12% extra damage'),('Once every 4s it also heals the most wounded allied hero within 9 m for 25 HP.', 'Once every 3 seconds it also restores 35 HP to the allied hero with the lowest health percentage within 15 m.'),('20 seconds beside a friendly unit or building','20 seconds beside a friendly unit or building. They arrive shielded for 1.5 seconds'),('heals living allies for 65 HP and speeds them up for five seconds','heals living allies for 50 HP and speeds them up for three seconds'),('Each power also shields allies','Each power also shields existing allies'))
