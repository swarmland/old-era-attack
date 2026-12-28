p='stronghold.gd'
s=open('.tmp/tuning/'+p).read().replace("const WAVE=75.",'''const WAVE=75.
const DIVERT=.4

# An intact gate absorbs part of each siege hit. The final hit spills
# through so even a nearly destroyed gate only absorbs its remaining HP.
static func intercept(sim,a,keep,damage):
 var id=sim.crowns[keep.t].fort.gate
 if not living(sim,id): return damage
 var gate=sim.u[id]
 var absorbed=minf(gate.hp,damage*DIVERT)
 sim.hurt(a,gate,absorbed)
 return damage-absorbed
''')
open(p,'w').write(s)
p='match.gd'
s=open('.tmp/tuning/'+p).read().replace(' if b.k in ["dragon","whelp"]:\n  if a.t',' if b.k=="palace": d=Fort.intercept(self,a,b,d)\n if b.k in ["dragon","whelp"]:\n  if a.t').replace('  b.respawn=8.','  b.respawn=8.+2.*mini(5,floori(clock/300.))')
s=s.replace('  if raiding and not Fort.inside(1-a.t,a.p):','''  var crossing=false
  if raiding and not Fort.inside(1-a.t,a.p):''').replace('   elif absf(a.p.x)>60: dest=Fort.point(1-a.t,Fort.FRONT+2. if absf(a.p.y)<2. else Fort.FRONT-3.)','''   elif a.p.x*(1-2*a.t)>55. and not Fort.living(self,gate):
    # Walk through the door while firing. Ranged heroes otherwise stop
    # outside forever when a defender or passing wave is in reach.
    crossing=true
    dest=Fort.point(1-a.t,Fort.FRONT+4. if absf(a.p.y)<1.8 else Fort.FRONT-3.)''').replace('    if (not escort and not rallying) or a.p.distance_to(dest)<4.:','    if not crossing and ((not escort and not rallying) or a.p.distance_to(dest)<4.):')
s=s.replace('   if hunting and a.k=="shooter"','   if raiding and b.has("royal"): score-=20.\n   if hunting and a.k=="shooter"')
open(p,'w').write(s)
