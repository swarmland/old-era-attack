p="match.gd"
s=open(p).read().replace('   var score = d-', '   var score = d+(3. if hero and not player and b.has("summoner") else 0.)-')
s=s.replace('      var site=Wizard.summon_site(self,a,a.p+a.p.direction_to(enemy.p)*3.)','      var site=Wizard.bot_site(self,a,enemy)')
s=s.replace('  if a.k=="wizard" and not solid','  if a.k=="wizard" and not solid')
s=s.replace('    var g = spawn("guard",2,p+Vector2.from_angle(j*2.1)*3.4)','    var g = spawn("guard",2,p+Vector2.from_angle(j*2.1)*3.4*m)')
s=s.replace(' if a.claimed or a.hp<=0: return',' if a.claimed or a.hp<=0: return')
open(p,'w').write(s)
p='wizard.gd'
s=open(p).read().replace('[7,6,17,14],[6,5,11,12]', '[7,6,21,14],[6,4,11,12]').replace('[260,450,360,200]','[260,450,275,230]').replace('20.,18.','16.,18.').replace('ground for 20s.', 'ground for 16s.').replace('minf(15.,before-b.hp)','minf(25.,before-b.hp)').replace('deal 85','deal 85')
s=s.replace('# The preview and server','''static func bot_site(sim,a,enemy):
 if a.lineage==Race.DWARF:
  return summon_site(sim,a,a.p+a.p.direction_to(enemy.p)*3.)
 var nearest={}
 var distance=12.
 for b in sim.u.values():
  if b.k!="tree" or b.hp<=0 or a.p.distance_to(b.p)>REACH: continue
  var d=b.p.distance_to(enemy.p)
  if d<distance:
   nearest=b
   distance=d
 return nearest

# The preview and server''')
open(p,'w').write(s)
p='warrior.gd'
s=open(p).read().replace('150 within 8 m','135 within 6 m').replace('[8,4,6,5][race]+rad,[150,150,120,130]','[6,4,6,5][race]+rad,[135,150,120,130]').replace('     a.frenzy=sim.clock+4.', '     a.shield=maxf(a.shield,1.)\n     a.frenzy=sim.clock+4.')
open(p,'w').write(s)
