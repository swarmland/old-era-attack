import re
p='hud.gd'
s=open(p).read()
i=s.index('func _draw():')
j=s.index('func draw_tutorial',i)
parts=s[i:j]
chunks=[
 ('draw_world_labels',' for b in sim.u.values():'),
 ('draw_targeting',' if game.placement>=0:'),
 ('draw_score',' frame(mid-332,16,664,65)'),
 ('draw_field_hints',' if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:'),
 ('draw_objective',' var f=sim.crowns[a.t].fort'),
 ('draw_action_bar',' frame(mid-496,bottom-136,992,122)'),
 ('draw_overlays',' atlas.draw()')]
starts=[parts.index('\n'+k+'\n')+1 for name,k in chunks]+[len(parts)]
out='''func _draw():
 if game.me<0:
  menu()
  return
 var sim=game.sim
 var a=sim.u[game.me]
 if sim.winner>=0:
  draw_roster(sim,a,true)
  return
 draw_world_labels(sim,a)
 draw_targeting(sim,a)
 draw_score(sim,a)
 sidebar(a,sim)
 events(sim,a)
 draw_field_hints(sim,a)
 var objective=draw_objective(sim,a)
 draw_action_bar(sim,a)
 draw_overlays(sim,a,objective)

'''
for index,(name,_) in enumerate(chunks):
 block=parts[starts[index]:starts[index+1]].replace(' sidebar(a,sim)\n events(sim,a)\n','')
 out+='func '+name+('(sim,a,goal_text):\n' if name=='draw_overlays' else '(sim,a):\n')
 for k,v in [('cam','game.world.cam'),('r','a.role'),('mid','size.x/2'),('cy','size.y/2'),('bottom','size.y'),('f','sim.crowns[a.t].fort')]:
  if k=='f' and name!='draw_overlays':continue
  if re.search(r'(?<!\.)\b'+k+r'\b',block):out+=' var '+k+'='+v+'\n'
 out+=block
 if name=='draw_objective':out+=' return goal_text\n'
 out+='\n'
open(p,'w').write(s[:i]+out+s[j:])
