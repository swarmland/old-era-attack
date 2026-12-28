from pathlib import Path
d=Path('.tmp/opt')
w=Path('world.gd').read_text()
w+='''\nvar _time=0
var _part={}
func split(key):
 var now=Time.get_ticks_usec()
 _part[key]=_part.get(key,0)+now-_time
 _time=now
'''
for line,key in [('var data = JSON','start'),('var canopy=Shader','json'),('for lifts in range','textures'),('add_child(cam)','meshes'),('landscape.setup','hud'),('cover_budget()\n plinth','landscape'),('character_maps.pump','skip'),('arcana.terrain','sight'),('pasture.follow','weather'),('var follow=Roster','fog'),('formation.start','canopy'),('retire_models(sim,menu)\n for','prep'),('for b in units:\n  if b.hp<=0 and b.t!=t','retire'),('# Attach after interpolation','models'),('impacts.render(self','batch')]:
 token='\n '+line
 assert token in w,token
 w=w.replace(token,'\n split("'+key+'")\n '+line,1)
w=w.replace(' if cutaway and not strategy_bounds',' if cutaway and not strategy_bounds').replace('   var footfall=n.pose','   split("other")\n   var footfall=n.pose').replace('   if b.k=="villager" and b.cargo','   split("pose")\n   if b.k=="villager" and b.cargo')
w=w.replace('impacts.render(self,sim.effects,dt,menu,detail)','impacts.render(self,sim.effects,dt,menu,detail)\n split("impacts")')
(d/'benchworld.gd').write_text(w)
(d/'benchgame.gd').write_text(Path('game.gd').read_text().replace('res://world.gd','res://.tmp/opt/benchworld.gd'))
b=Path('benchmark.gd').read_text().replace('load("res://main.tscn").instantiate()','load("res://.tmp/opt/benchgame.gd").new()').replace('   stats(["","First','   print(g.world._part)\n   g.world._part.clear()\n   stats(["","First').replace('else 120','else 60')
(d/'scene.gd').write_text(b)
