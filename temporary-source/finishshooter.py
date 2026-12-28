from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("arsenal",("const Cmd=",'const Fort=preload("res://stronghold.gd")\nconst Cmd='),('return a.p.distance_to(a.home)<=HOME','return a.p.distance_to(a.home)<=HOME or Fort.inside(a.t,a.p)'),('if not cache(site) or site.p.distance_to(a.p)>CHEST_RANGE','if not cache(site) or chest_point(site).distance_to(a.p)>CHEST_RANGE'),('static func restock(sim,a):','''static func chest_point(site):
 return site.p+Vector2.DOWN*(site.r+.8)

static func restock(sim,a):'''),(' if home(a):\n  if stock(a,4)==0: fill(a,4)\n  return',' if home(a): return'),(' if not owned(a,i): return -1',' if not owned(a,i): return -1'))
change("supply_art",('world.pos(site.p+Vector2.DOWN*(site.r+.8))','world.pos(sim.Gear.chest_point(site))'))
change("shooter",(' a.buffer_until=-1.\n a.scope=false',' a.buffer_until=-1.\n a.release_fire=false\n a.scope=false'),(' if Gear.toss(sim,a,short_throw):',' if Gear.toss(sim,a,short_throw):\n  a.release_fire=not short_throw'),(' if Gear.home(a) and not a.claimed:', ''' if Gear.home(a) and Gear.stock(a,4)==0: Gear.purchase(sim,a,Cmd.SUPPLY+4)
 if Gear.home(a) and not a.claimed:'''),('  for i in [4,0,2,1]:','  for i in [0,2,1]:'))
change('match',('  if a.fire or a.buffer_until>=clock: Shooter.trigger(self,a)','  if not a.fire: a.release_fire=false\n  if not a.release_fire and (a.fire or a.buffer_until>=clock): Shooter.trigger(self,a)'),(' if Roster.click_hero(a.role): Progress.bot(self,a)',''' if Roster.click_hero(a.role): Progress.bot(self,a)
 elif a.role==Roster.SHOOTER and a.items.size()==Cmd.ITEM_LIMIT:
  var action=Cmd.TUNE if a.tuning[0]<3 else Cmd.SWIFT_ARMOR
  var cost=Gear.price(a,action)
  if cost>=0 and a.gold>=cost+30: command(a.id,action,a.p)'''),('      if a.weapon in Gear.BOMBS:','      if a.weapon in Gear.BOMBS:') if False else ('   critical=Gear.contact(start,a.aim,b.p+forward*.95','   critical=Gear.contact(start,a.aim,b.p+forward*.79'))
change('resonance',('not sim.seen(b.p,a.t)','not sim.visible_to(b,a.t)'))
change('wizard',('if preview and b.t!=a.t and sim.active(b) and not sim.seen(b.p,a.t):','if preview and b.t!=a.t and sim.active(b) and not sim.visible_to(b,a.t):'))
change('playtest/controller',('   if a.weapon!=int(o.weapon): issue(m,id,C.EQUIP+int(o.weapon))','''   var slot=int(o.weapon)
   if not m.Gear.owned(a,slot) and a.gold>=m.Gear.PRICE[slot]: issue(m,id,C.BUY_GUN+slot)
   if m.Gear.home(a):
    for i in [4,0,1]:
     var cost=m.Gear.price(a,C.SUPPLY+i)
     if cost>=0 and a.gold>=cost and m.Gear.stock(a,i)<=m.Gear.CAPACITY[i]: issue(m,id,C.SUPPLY+i)
   if m.Gear.stock(a,slot)==0: slot=0 if m.Gear.stock(a,0)>0 else 4
   if m.Gear.stock(a,slot)==0 and not m.Gear.home(a):
    input(m,a,Vector2.ZERO,null)
    if a.return_cd<=0: issue(m,id,C.RECALL)
    continue
   if a.weapon!=slot: issue(m,id,C.SELECT+slot)'''),('gap<(33 if a.weapon==0 else 49)','gap<m.Gear.RANGE[a.weapon]-3'))
change("snapshot",('const Loadouts=', 'const Gear=preload("res://arsenal.gd")\nconst Loadouts='),('static func valid_units','''static func valid_kit(a):
 if not a.get("owned") is int or not a.get("weapon") is int or not Gear.owned(a,a.weapon): return false
 if not a.get("boots") is int or a.boots<0 or a.boots>3 or not a.get("caches") is Dictionary: return false
 if not number(a.get("smoke_at")) or not a.get("prone") is bool or not number(a.get("crawl")): return false
 for key in ["ammo","reserve","tuning"]:
  if not a.get(key) is Array or a[key].size()!=Gear.NAMES.size(): return false
  for i in a[key].size():
   var cap=3
   if key=="ammo": cap=Gear.CAPACITY[i]
   if key=="reserve": cap=Gear.RESERVE[i]
   if not a[key][i] is int or a[key][i]<0 or a[key][i]>cap: return false
 return true

static func valid_units'''),('   if not number(hero.get("respawn")):', '   if hero.role==Roster.SHOOTER and not valid_kit(hero): return false\n   if not number(hero.get("respawn")):'),('  if strike.has("fire_from")','''  if strike.has("orb") and strike.orb not in Gear.BOMBS: return false
  if strike.has("origin") and (not strike.origin is Vector2 or not strike.origin.is_finite()): return false
  if strike.has("fire_from")'''))
