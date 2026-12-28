from pathlib import Path
def patch(name,*changes):
 p=Path(name)
 s=p.read_text()
 for a,b in changes:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
patch('match.gd',('const Fort=', 'const Dragon=preload("res://dragon.gd")\nvar raid=Dragon.create()\nconst Fort='),
(' "guard":[120',' "dragon":[5400,0,16,25,1.25,2.6],"whelp":[85,0,15,12,1.6,.69],\n "guard":[120'),
('  if strike.has("guardian"):', '  if strike.has("dragon"):\n   Dragon.impact(self,caster,strike)\n   continue\n  if strike.has("guardian"):'),
(' if a.has("summoner"): a=u[a.summoner]', ''' if b.k in ["dragon","whelp"]:
  if a.t not in [0,1] or Dragon.DEN.distance_to(a.p)>Dragon.RADIUS: return
  Dragon.provoke(self)
  if b.k=="dragon": d*=1.-.12*raid.brood.size()
 if Dragon.protected_unit(self,b): d*=1.-Dragon.ARMOR
 if a.has("summoner"): a=u[a.summoner]'''),
(' if b.has("gate"): announce',''' if b.k=="dragon": return Dragon.victory(self,a.t)
 if b.k=="whelp":
  raid.brood.erase(b.id)
  return
 if b.has("gate"): announce'''),
('  if b.id==a.id or b.hp<=0 or b.k=="water": continue\n  if b.has("gate")','  if b.id==a.id or b.hp<=0 or b.k in ["water","whelp"]: continue\n  if b.has("gate")'),
('  if lateral>b.r: continue','''  if b.k=="dragon": h=4.9
  if b.k=="whelp":
   var height=Dragon.height(b,clock)
   if absf(closest.y-height)>.72: continue
   h=height+.72
  if lateral>b.r: continue'''),
('  head=not solid(b) and closest.y>h*.69','  head=b.k!="whelp" and not solid(b) and closest.y>h*.69'),
(' resolve_strikes()\n update_shrine(dt)',' Dragon.update(self)\n resolve_strikes()\n update_shrine(dt)'),
('  if a.blind>0:\n   if a.has("camp"):', '''  if a.k in ["dragon","whelp"]:
   Dragon.tick(self,a,dt)
   continue
  if a.blind>0:
   if a.has("camp"):'''),
('  var raiding=false','  var hunting=false\n  var raiding=false'),
('   elif not runner and fort.focus>=0', '''   elif Dragon.seeking(self,a.t):
    hunting=true
    runner=false
    a.task=Bots.Task.DRAGON
    dest=Dragon.DEN
   elif not runner and fort.focus>=0'''),
('   if b.t==2 and not player and not clearing and d>4: continue','''   if b.k in ["dragon","whelp"]:
    if a.p.distance_to(Dragon.DEN)>Dragon.RADIUS: continue
   elif b.t==2 and not player and not clearing and d>4: continue'''),
('   if score<best and s[2]>6','''   if hunting and a.k=="shooter" and b.k=="whelp": score-=30.
   if score<best and s[2]>6'''))
patch('bots.gd',('"Clear camp","Storm gate"]','"Clear camp","Storm gate","Dragon raid"]'),('CLEAR, RAID }','CLEAR, RAID, DRAGON }'))
patch('game.gd',(' sim.crowns=state[10]',' sim.crowns=state[10]\n sim.raid=state[11]'),('sim.feed,sim.crowns])','sim.feed,sim.crowns,sim.raid])'))
patch('vale.gd',('return not crossing(p.y) and','return p.y>-32. and not crossing(p.y) and'),('Vector2(-12,-43)','Vector2(-24,-48)'),('  sim.spawn("gold",2,Vector2(-35,-15)*sign_x)','''  sim.spawn("gold",2,Vector2(-35,-15)*sign_x)
  sim.spawn("gold",2,Vector2(16*sign_x,-46))
  sim.spawn("gold",2,Vector2(16*sign_x,46))'''))
patch('landscape.gd',('if Vale.crossing(z): continue','if z< -32. or Vale.crossing(z): continue'),('  if absf(p.x-Vale.river_x(p.z))<2.7','  if Vector2(p.x,p.z+46.).length()<12.: continue\n  if absf(p.x-Vale.river_x(p.z))<2.7'),('   if absf(z)<3.65','   if z< -32. or absf(z)<3.65'),('  if absf(p.z)<3.86','  if Vector2(p.x,p.z+46.).length()<12.: continue\n  if absf(p.z)<3.86'))
patch('meadow.gdshader',('float river=abs(p.x-1.45*sin(p.y*.24));','float river=length(vec2(p.x-1.45*sin(p.y*.24),min(0.,p.y+32.)));'),(' float wet=', ''' float basin=1.-smoothstep(9.,15.,length(p-vec2(0.,-46.))+edge*2.);
 land=mix(land,earth*vec3(.53,.45,.47)+stone*.19+vec3(.15,.065,.01)*smoothstep(.61,.81,grain),basin);
 float wet='''),(' slope=mix(clamp',' slope=mix(slope,dirt_n*.33,basin);\n slope=mix(clamp'))
patch('daylight.gdshader',('abs(wp.z)>60.8','wp.z< -32. || wp.z>60.8'))
