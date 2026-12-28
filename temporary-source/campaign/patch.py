from pathlib import Path
p=Path('vale.gd')
s=p.read_text().replace('const RIVER_WIDTH','const LIMIT=Vector2(102,59)\nconst EXTENT=Vector2(216,124)\nconst RIVER_WIDTH').replace('9.,35.','9.,69.').replace('absf(p.x)<35','absf(p.x)<69').replace('rich=false,guards=[]','rich=false,guards=[],owner=-1,claim_end=0.')
s=s.replace('  sim.spawn("palace",t,Vector2(-41*sign_x,0))','  sim.crowns[t].fort.keep=sim.spawn("palace",t,sim.Fort.point(t,sim.Fort.KEEP)).id').replace('-32*sign_x','-65*sign_x').replace('-39*sign_x','-70*sign_x').replace('-31*sign_x','-64*sign_x')
s=s.replace(' for sign_x in [1,-1]:',''' for t in 2:
  sim.Fort.install(sim,t)
  var side=1-2*t
  for p in [Vector2(-52,27),Vector2(-55,-31),Vector2(-27,41),Vector2(-12,-43),Vector2(-80,30),Vector2(-72,-28)]:
   for j in 3: sim.spawn("tree",2,(p+Vector2(j*2.6,j%2*2))*side)
  for i in 4:
   var p=[Vector2(-46,18),Vector2(-47,-17),Vector2(-33,-34),Vector2(-23,33)][i]*side
   var site=sim.spawn(sim.SITES[i],2,p)
   site.rich=true
   site.stock=300
   site.capacity=300
   for j in 2:
    var g=sim.spawn("guard",2,p+Vector2.from_angle(j*2.1)*3.4*side)
    Guardians.setup(g,site,i,j)
  for i in 4:
   sim.spawn(sim.SITES[i],2,Vector2(-69-i*4,16 if i%2 else -16)*side)
 for sign_x in [1,-1]:''')
s=s.replace(' site.stock-=amount',' sim.Fort.harvest(sim,a,site,amount)\n site.stock-=amount')
p.write_text(s)
p=Path('kingdoms.gd')
s=p.read_text().replace('var goal=Vector2(41-82*t,0)','var goal=preload("res://stronghold.gd").point(1-t,88.)').replace('return {race=t','return {fort=preload("res://stronghold.gd").create(),race=t')
p.write_text(s)
p=Path('bots.gd')
s=p.read_text().replace('Vector2(41-82*a.t,0)','sim.Fort.point(1-a.t,sim.Fort.KEEP)')
p.write_text(s)
p=Path('shooter.gd')
s=p.read_text().replace('if sim.clamp_map(next)!=next: break','if sim.clamp_map(next)!=next or sim.Fort.constrain(sim,a,next)!=next: break')
p.write_text(s)
