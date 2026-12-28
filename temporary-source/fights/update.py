from pathlib import Path
def edit(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('test_balance',('a.cap==360','a.cap==4150'),('a.cap==520','a.cap==5750'),('a.cap==550','a.cap==6010'),('adds 30 health','adds 260 health'),('m.hurt(a,enemy,500)','m.hurt(a,enemy,enemy.cap)'),('m.hurt(enemy,a,500)','m.hurt(enemy,a,a.cap)'),('a.cap==270','a.cap==4420'),(' a.hp=100',' m.hurt(m.u[4],a,a.cap-100)'),('is_equal_approx(a.hp,108.75)','is_equal_approx(a.hp,108.25)'))
edit('test',('m.hurt(m.u[1],m.u[4],500)','m.hurt(m.u[1],m.u[4],m.u[4].cap)'),('m.hurt(m.u[1],m.u[5],500)','m.hurt(m.u[1],m.u[5],m.u[5].cap)'),('m.u[0],1000)','m.u[0],m.u[0].cap)'))
edit('test_stronghold',('m.hurt(m.u[0],m.u[5],999.)','m.hurt(m.u[0],m.u[5],m.u[5].cap)'))
edit('test_shooter',('m.hurt(m.u[5],a,1000)','m.hurt(m.u[5],a,a.cap)'))
edit('test_king',('m.hurt(m.u[0],m.u[4],500)','m.hurt(m.u[0],m.u[4],m.u[4].cap)'))
edit('test_wizard',('friend.hp-=100','friend.hp-=200'),('friend.cap-100+Z.HEAL[race]','friend.cap-200+2*Z.HEAL[race]'))
edit('test_dragon',('hero.cap-82.','hero.cap-656.'))
edit('test_guardians',('a.cap-G.DAMAGE[kind]','a.cap-8*G.DAMAGE[kind]'))
edit('hud',('"+35" if "Vitality" in a.items else "+60"','"+%d"%Cmd.vitality_hp(a.items)'),('["+7%","+30"]','["+7%","+%d"%Cmd.FORTITUDE_HP]'),('"Increase maximum health by 30."','"Increase maximum health by %d."%Cmd.FORTITUDE_HP'),('glyph("heart",left+157','glyph("heart",left+142'),('label(left+211,bottom-110','label(left+201,bottom-110'),('   if r==2: help+="   ·   %d mana"%Z.COST','   if r==2:\n    if j==0: help+=" Double healing on other heroes."\n    help+="   ·   %d mana"%Z.COST'),('20 mana per spell    /    Basic hits restore 4 mana    /    Shift + Q heals you','Q heals other heroes for double    /    Shift + Q heals you    /    20 mana per spell'))
edit('render_review',('  hero.hp=42','  hero.hp=roundf(hero.cap*.19)'))
edit('fight_times',('func fight(roles,seed_index,late):','func fight(roles,seed_index,late,opposition):'),('  if a.role not in roles: continue','  if a.role not in (roles if a.t==0 else opposition): continue'),('  a.p=Vector2(-1.4 if a.t==0 else 1.4,2.6*a.role)','  a.p=Vector2(-1.4 if a.t==0 else 1.4,2.6*a.role if roles.size()>1 else 0.)'),('var times=fight(roles,i,late)','var times=fight(roles,i,late,roles)'))
