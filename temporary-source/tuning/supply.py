p='stronghold.gd'
s=open(p).read().replace("const DIVERT=.4","""const DIVERT=.4
const SITE_LIMIT=3

static func supply_factor(held):
 return 0. if held<=0 else 1.-.15*(SITE_LIMIT-mini(held,SITE_LIMIT))

static func engine_health(f,clock):
 return roundf((3200.+clampf((clock-f.opened)*10.,0.,6400.))*supply_factor(f.held))
""").replace("mini(f.held,3)","mini(f.held,SITE_LIMIT)").replace("engine.cap=3200.+minf(6400.,(sim.clock-f.opened)*10.)","engine.cap=engine_health(f,sim.clock)").replace('sim.announce("Royal siege deployed",t)','sim.announce("Royal siege   ·   %d HP"%int(engine.cap),t)')
open(p,'w').write(s)
p='match.gd'
s=open(p).read().replace('  var group_index=Kingdoms.group(a.k)','  if a.job==-2: dest=Fort.point(1-a.t,Fort.KEEP)\n  var group_index=Kingdoms.group(a.k)')
open(p,'w').write(s)
