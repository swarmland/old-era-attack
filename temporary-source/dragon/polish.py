def edit(p,a,b):
 s=open(p).read()
 assert a in s,a
 open(p,"w").write(s.replace(a,b,1))
edit('dragon.gd','  r.id=boss.id','  boss.face=0.\n  r.id=boss.id')
edit('match.gd',' return p.clamp(-Vale.LIMIT,Vale.LIMIT)',''' var q=p.clamp(-Vale.LIMIT,Vale.LIMIT)
 # The north ridge folds forward into two spurs behind the mines.
 if q.y< -48. and absf(q.x)<22.:
  var edge=-56.+8.*clampf(1.-absf(absf(q.x)-15.)/5.,0.,1.)
  q.y=maxf(q.y,edge)
 return q''')
edit('match.gd','  Shooter.impact(self,a,target,before,head)','  if target.hp<before or target.k not in ["dragon","whelp"]: Shooter.impact(self,a,target,before,head)')
edit('world.gd','"dragon","crags"]','"dragon","crags","hoard"]')
edit('world.gd','func _ready():','var hoard:MeshInstance3D\nfunc _ready():')
edit('world.gd',' veil.visible=not menu',''' if not hoard:
  hoard=mesh_node(kit.hoard2,pos(sim.Dragon.DEN))
 hoard.visible=not menu and sim.Dragon.awake(sim) and in_sight(sim.Dragon.DEN)
 veil.visible=not menu''')
edit('world.gd','  n.position=n.position.lerp(goal,1.-exp(-18.*dt))','  n.position=goal if b.k=="whelp" else n.position.lerp(goal,1.-exp(-18.*dt))')
s=open('hud.gd').read()
i=s.index(' frame(x,94,352,46)')
j=s.index(' var raid=sim.raid',i)
k=s.index(' if sim.Dragon.awake(sim)',j)
l=s.index('  var dragon=',k)
s=s[:i]+s[j:k]+s[k:l].replace(' if ',' var show_boss=').replace('DEN):','DEN)')+' if not show_boss:\n'+''.join(' '+r for r in s[i:j].splitlines(True))+' if show_boss:\n'+s[l:]
open('hud.gd','w').write(s)
edit('hud.gd',' if f.alarm>sim.clock:\n  title_text=', ''' var progress=f.study/sim.Fort.RESEARCH
 if sim.Dragon.awake(sim) and a.p.distance_to(sim.Dragon.DEN)<=sim.Dragon.RADIUS:
  var count=sim.raid.brood.size()
  title_text="Brood shield   %d%%"%(count*12) if count else "Exposed"
  goal_text="Kill hatchlings to weaken Veyra" if count else "Last hit wins the hoard and armor"
  progress=float(count)/sim.Dragon.MAX_BROOD
  colour=sim.Dragon.FIRE
 if f.alarm>sim.clock:
  progress=f.study/sim.Fort.RESEARCH
  title_text=''')
edit('hud.gd','488,3,f.study/sim.Fort.RESEARCH,colour','488,3,progress,colour')
edit('render_review.gd','  g.sim.u[g.sim.raid.id].face=0.', '''  if k=="play-dragon-scale":
   g.sim.hurt(g.sim.u[role],g.sim.u[g.sim.raid.id],9999.)''')
edit('render_review.gd',' await shot("play-dragon-map"', ''' await shot("play-dragon-scale",2,Vector2(1,-35),-.14,0.)
 await shot("play-dragon-map"''')
