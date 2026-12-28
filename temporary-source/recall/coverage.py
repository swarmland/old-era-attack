from helpers import edit
edit('test_resurrection.gd',(' shooter.items=m.Armor.NAMES.duplicate()', ''' for count in range(m.Armor.NAMES.size()+1):
  shooter.items=m.Armor.NAMES.slice(0,count)
  check(Rescue.delay(shooter)==60.+count*10.,"Shooter delay with %d armor pieces"%count)'''),('func test_network():',''' m=party()
 m.Bots.handoff(m,0,false)
 m.u[0].return_cd=24.
 Rescue.update(m)
 for step in 200:
  m.tick(.05)
  if m.u[2].hp>0: break
 check(m.u[2].hp>0 and m.u[0].return_cd<24.,"Bot walks to the shrine when recall is cooling down")

func test_network():'''))
