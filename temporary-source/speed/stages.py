from pathlib import Path
base=Path('.tmp/speed')
for name,link in [('game.gd','hud.gd'),('main.tscn','game.gd'),('benchmark.gd','main.tscn')]:
 s=Path(name).read_text().replace('res://'+link,'res://.tmp/speed/stage_'+link)
 if name=='benchmark.gd':
  s=s.replace('  stats("Main update",cpu)','  stats("Main update",cpu)\n  print("stage means ",g.hud.stages)\n  g.hud.stages.fill(0.)')
 (base/('stage_'+name)).write_text(s)
s=Path('hud.gd').read_text().replace('func _draw():','var stages=[0.,0.,0.,0.,0.,0.]\nfunc _draw():\n var at=Time.get_ticks_usec()')
for i,part in enumerate([' draw_world_labels(sim,a)\n',' draw_score(sim,a)\n',' draw_action_bar(sim,a)\n',' draw_overlays(sim,a,objective)\n',' draw_tip()\n']):
 s=s.replace(part,part+' stages['+str(i)+']+=(Time.get_ticks_usec()-at)/150000.\n at=Time.get_ticks_usec()\n',1)
s=s.replace(' atlas.draw()\n',' var map_begin=Time.get_ticks_usec()\n atlas.draw()\n stages[5]+=(Time.get_ticks_usec()-map_begin)/150000.\n')
(base/'stage_hud.gd').write_text(s)
