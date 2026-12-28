exec(open('.tmp/feel/edit.py').read().split("edit('gait")[0])
edit('pasture.gdshader',('uniform float map_cover;', '''uniform float map_cover;
uniform bool trample;
uniform vec4 footpath;'''),('  VERTEX.y=VERTEX.y*height-.008;','''  VERTEX.y=VERTEX.y*height-.008;
  if(trample && UV2.y<.5 && distance(p,footpath.xy)<5.){
   vec2 trail=footpath.zw-footpath.xy;
   float along=clamp(dot(p-footpath.xy,trail)/max(.001,dot(trail,trail)),0.,1.);
   vec2 away=p-footpath.xy-along*trail;
   float bend=(1.-smoothstep(.19,.87,length(away)))*(1.-.61*along*smoothstep(.0,.65,length(trail)));
   VERTEX.xz+=bend*tip*height*(away*.48+.07*trail);
   VERTEX.y*=1.-.73*bend;
  }'''))
edit('world.gd',(' pasture.follow(cam,detail,menu)',''' pasture.follow(cam,detail,menu)
 pasture.track(sim.u[me] if not menu and not eagle else null,dt)
 impacts.start_smoke()'''),('  if b.k=="villager": n.get_node','''  if not menu and detail>=2 and not wide and b.k in ["armory","palace","settlement","stable","academy","tower"]:
   if n.position.distance_squared_to(cam.position)<6400.:
    impacts.building_smoke(n,b)
  if b.k=="villager": n.get_node'''))
