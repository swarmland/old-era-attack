from pathlib import Path
def edit(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,(file,a)
  s=s.replace(a,b)
 p.write_text(s)
edit('match',('const Gear=', 'const Garrison=preload("res://garrison.gd")\nconst Gear='),(' for t in 2: RTS.Wall.install(self,t)',' for t in 2: RTS.Wall.install(self,t)\n Garrison.install(self)'),(' if b.k=="tower": return TOWER_SIGHT',' if b.k=="tower": return TOWER_SIGHT if Garrison.staffed(b) else 4'),(' if a.k=="vine":\n  a.wait=', ''' if a.k=="tower":
  if not Garrison.staffed(a): return
  a.crew.hit=maxf(0.,a.crew.hit-dt)
 if a.k=="vine":
  a.wait='''),(' var target = null\n var head = false',' var target = null\n var post=null\n var head = false'),('   if b.k=="dragon": height=4.9','   if b.k=="tower": height=Garrison.deck(b)\n   if b.k=="dragon": height=4.9'),('  if minf(entry,critical)>=dist: continue','''  if weapon==Gear.SNIPER and b.k=="tower" and Garrison.staffed(b):
   var deck=floor_y+Garrison.deck(b)
   var hit=Gear.contact(start,a.aim,b.p,Garrison.RADIUS,deck,deck+Garrison.HEIGHT)
   if hit<minf(entry,dist):
    dist=hit
    target=b.crew
    post=b
    head=start.y+a.aim.y*hit>=deck+1.55
    continue
  if minf(entry,critical)>=dist: continue
  post=null'''),('   note(a,"Sniper shots cannot damage towers")','   note(a,"Aim at the archer" if Garrison.staffed(target) else "Empty tower")'),('   if target.hp<before: Shooter.impact(self,a,target,before,head)','''   if target.hp<before: Shooter.impact(self,a,target,before,head)
   if post and target.hp<=0:
    post.erase("crew")
    note(u[Roster.king(post.t)],"Tower empty   ·   Send an archer")
    note(a,"Archer down   ·   Tower silenced")'''))
edit('rts',('TRAIN, RALLY, WALL }','TRAIN, RALLY, WALL, GARRISON }'),(' if verb==WALL: return', ' if verb==GARRISON: return sim.Garrison.dispatch(sim,king,units,sim.u.get(target))\n if verb==WALL: return'),(' if d.verb==BUILD: return',' if d.verb==GARRISON: return sim.Garrison.approach(sim,b,dt,speed)\n if d.verb==BUILD: return'),(' if building.k=="rampart": building.face=site.face',' if building.k=="rampart": building.face=site.face\n if building.k=="tower": building.face=site.face'),(' sim.note(sim.u[R.king(b.t)],P.display_name(site.blueprint)+" complete")',' var message="Tower empty   ·   Send an archer" if building.k=="tower" else P.display_name(site.blueprint)+" complete"\n sim.note(sim.u[R.king(b.t)],message)'))
edit('bots',(' Cmd.Invest.govern(sim,king)',' Cmd.Invest.govern(sim,king)\n sim.Garrison.govern(sim,king)'))
edit('population',('n+=b.get("aboard",0)','n+=b.get("aboard",0)+sim.Garrison.residents(b)'),('  if b.k=="transport": people.append_array', '  if sim.Garrison.residents(b): people.append(b.crew)\n  if b.k=="transport": people.append_array'))
edit('hud',('totals.population+=b.get("aboard",0)','totals.population+=b.get("aboard",0)+sim.Garrison.residents(b)'))
edit('team_view',('   view.u[b.id]=appearance(b)','''   view.u[b.id]=appearance(b)
   if seen and b.k=="tower" and sim.Garrison.staffed(b):
    view.u[b.id].crew={hp=b.crew.hp,cap=b.crew.cap,hit=b.crew.hit}'''))
edit('test_shooter',(' var tower=m.spawn("tower",1,Vector2(24,0))',' var tower=m.spawn("tower",1,Vector2(24,0))\n m.Garrison.station(m,tower,m.spawn("archer",1,tower.p))'))
edit('production',('return "%d m sight   ·   %d m attack   ·   Immune to Star rifle shots"','return "Needs 1 archer   ·   %d m sight   ·   %d m attack"'))
