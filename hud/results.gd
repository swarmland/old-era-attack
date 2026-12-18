extends RefCounted
const Roster=preload("res://sim/roster.gd")
const Fort=preload("res://sim/stronghold.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const INK=Color("09131c")
const EDGE=Color("c2aa77")
const REVEAL=3.15
const SETTLED=4.6

# Use the public city location. No hidden attacker or final position is
# needed for a spectator, a remote player or a player whose hero fell.
var display:MeshInstance3D
var light:OmniLight3D
var ruins:MeshInstance3D
var smoke:MeshInstance3D
var rubble:MultiMeshInstance3D
var dust:MultiMeshInstance3D
const Fall=preload("res://render/masonry_fall.gd")

func build(world):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://render/shaders/pageant.gdshader")
 surface.set_material(paint)
 var rng=RandomNumberGenerator.new()
 rng.seed=81534
 for wave in 4:
  var origin=Vector3(-3.-wave*.67,10.+1.55*(wave%2),(-1. if wave%2 else 1.)*(7.+wave))
  for i in 126:
   var angle=i*2.39996
   var axis=2.*(i+.5)/126.-1.
   var radial=sqrt(1.-axis*axis)
   var delta=Vector3(radial*cos(angle),axis,radial*sin(angle))*rng.randf_range(.29,.47)
   surface.set_color(Color(.5+delta.x,.5+delta.y,.5+delta.z))
   surface.set_uv2(Vector2(wave,rng.randf()))
   for pt in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
    surface.set_uv(pt)
    surface.add_vertex(origin)
 display=world.mesh_node(surface.commit(),Vector3.ZERO)
 display.extra_cull_margin=14.
 display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 light=OmniLight3D.new()
 display.add_child(light)
 light.position=Vector3(5.4,8.2,1.6)
 light.omni_range=12.
 light.omni_attenuation=1.3
 light.light_color=Color("ffb363")

func siege_view(world,side,age,t):
 if not is_instance_valid(ruins):
  var shell=world.kit["palace0"]
  ruins=world.mesh_node(shell,Vector3.ZERO)
  var charred=ShaderMaterial.new()
  charred.shader=preload("res://render/shaders/fallen_keep.gdshader")
  for key in ["blocks_diff","noise_map"]:
   charred.set_shader_parameter(key,shell.surface_get_material(0).get_shader_parameter(key))
  ruins.material_override=charred
  var paths=Fall.trajectories()
  rubble=Fall.build(ruins,charred,paths)
  dust=Fall.dust(ruins,charred,paths)
  var cloud=QuadMesh.new()
  cloud.size=Vector2(10.,8.)
  var vapour=ShaderMaterial.new()
  vapour.shader=preload("res://render/shaders/keep_smoke.gdshader")
  vapour.set_shader_parameter("noise_map",charred.get_shader_parameter("noise_map"))
  cloud.material=vapour
  smoke=world.mesh_node(cloud,Vector3.ZERO,ruins)
  smoke.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var shell_key="palace"+str(side)
 if ruins.mesh!=world.kit[shell_key]: ruins.mesh=world.kit[shell_key]
 var keep=Fort.point(side,Fort.KEEP)
 var along=1.-side*2.
 ruins.position=Vector3(keep.x,0.,keep.y)
 ruins.rotation.y=PI*.5*along
 ruins.visible=true
 ruins.material_override.set_shader_parameter("collapse",smoothstep(.11,1.34,age))
 rubble.multimesh.mesh.surface_get_material(0).set_shader_parameter("elapsed",minf(age,3.))
 dust.visible=age>=.5 and age<4.5
 if dust.visible: dust.multimesh.mesh.material.set_shader_parameter("elapsed",age)
 display.layers=0
 display.position=ruins.position
 display.rotation.y=0. if side==0 else PI
 light.position=Vector3(4.7,5.6,1.4)
 light.light_color=Color("ff843b")
 light.light_energy=9.+sin(age*11.)*2.
 var cam=world.cam
 cam.position=ruins.position+Vector3(along*(13.7-2.9*t),9.9-2.1*t,along*(7.1-1.3*t))
 cam.look_at(ruins.position+Vector3.UP*(6.1-3.41*smoothstep(.21,1.71,age)))
 smoke.global_position=ruins.position+Vector3(along*2.27,6.4,along*.57)
 smoke.look_at(cam.position,Vector3.UP,true)
 smoke.mesh.material.set_shader_parameter("rise",smoothstep(.19,1.24,age))

# Frame a separate copy of the public scoreboard hero. A hidden
# battlefield unit must never be moved or revealed by the result shot.
var sitter
var subject=""
var key_light:OmniLight3D
var rim:OmniLight3D

static func portrait_center(width):
 return (width-676.)*.5

func portrait(world,sim,size,age):
 if age<REVEAL:
  if is_instance_valid(sitter): sitter.visible=false
  return
 var best=featured(sim)
 var id=best if best>=0 else Roster.king(sim.winner)
 var role=Roster.role(id)
 var race=Loadouts.lineage(sim,sim.u[id])
 var team_id=Roster.team(id)
 var model=world.portrait_model(race,team_id,role)
 if not is_instance_valid(sitter) or subject!=model:
  if is_instance_valid(sitter):
   sitter.visible=false
   sitter.queue_free()
  subject=model
  sitter=world.Gait.new()
  world.cam.add_child(sitter)
  sitter.assemble(world,model,0)
  for part in sitter.find_children("*","MeshInstance3D",true,false):
   part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  key_light=OmniLight3D.new()
  sitter.add_child(key_light)
  key_light.position=Vector3(-1.27,2.25,1.25)
  key_light.omni_range=3.5
  rim=OmniLight3D.new()
  sitter.add_child(rim)
  rim.position=Vector3(1.37,1.48,-.72)
  rim.omni_range=3.25
  key_light.light_color=Color("ffe1ac")
 var burning=sim.u[sim.crowns[1-sim.winner].fort.keep].hp<=0
 key_light.light_energy=.23 if burning else .77
 rim.light_color=Color("ff7b28") if burning else Color("ffce88")
 rim.light_energy=9.2+.83*sin(age*11.) if burning else 2.1
 sitter.visible=true
 var progress=smoothstep(REVEAL,REVEAL+.86,age)
 var depth=3.72
 var span=2.*depth*tan(deg_to_rad(world.cam.fov*.5))
 var x=portrait_center(size.x)
 var y=size.y-.056*size.y+(1.-progress)*size.y*.76
 sitter.position=Vector3((x-size.x*.5)*span/size.y,(size.y*.5-y)*span/size.y,-depth)
 var scale_factor=world.fighter_size(race) if role in [0,2] else Vector3.ONE
 # Leave room above the tallest staff heads and under the title.
 var framing=.92 if role==Roster.KING else .96
 if role==Roster.WIZARD: framing=[.74,.69,.94,.65][race]
 if role==Roster.WARRIOR: framing=[.96,.88,.94,.86][race]
 sitter.scale=scale_factor*framing*minf(1.,900./size.y)
 sitter.rotation=Vector3(.06,(.23 if burning else .12)+.46*(1.-progress)+.046*sin(age*.73),0.)
 sitter.breath_time=age*2.35
 sitter.pose({k=Roster.ROLES[role],wait=0.,hit=0.},Vector3.ZERO,0.,null)

func end_shot():
 if is_instance_valid(sitter):
  sitter.visible=false
  sitter.queue_free()
  sitter=null
 if is_instance_valid(display): display.visible=false
 if is_instance_valid(ruins): ruins.visible=false

func camera(world,team,age,won,siege):
 var cam=world.cam
 if not is_instance_valid(display): build(world)
 var t=1.-pow(1.-clampf(age/SETTLED,0.,1.),3.)
 var keep=Fort.point(team,Fort.KEEP)
 var aim=Vector3(keep.x,9.1+1.06*t,keep.y)
 var along=1.-team*2.
 display.visible=true
 display.position=Vector3(keep.x,0.,keep.y)
 display.rotation.y=0. if team==0 else PI
 # Retire the sparks while retaining the light attached to the mesh.
 display.layers=1 if won and not siege and age<3.86 else 0
 var paint=display.mesh.surface_get_material(0)
 if display.layers:
  paint.set_shader_parameter("elapsed",age)
  paint.set_shader_parameter("tint",Vector3(.11,.79,1.) if team==0 else Vector3(1.,.16,.04))
 light.light_energy=4.15+1.21*exp(-age*.84)*sin(age*9.52) if won else .6
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.near=.25
 cam.far=192.
 cam.fov=43.
 if siege:
  siege_view(world,1-team,age,t)
  cam.position+=cam.basis.x*1.27*smoothstep(2.55,SETTLED,age)
  return
 if is_instance_valid(ruins): ruins.visible=false
 light.position=Vector3(5.4,8.2,1.6)
 light.light_color=Color("ffb363")
 cam.position=Vector3(keep.x+along*(17.7-1.7*t),7.3-2.1*t,keep.y+along*(7.1-1.9*t))
 cam.look_at(aim)
 cam.position+=cam.basis.x*1.51*smoothstep(2.55,SETTLED,age)

static func sparks(h,age):
 # Motes on the opening crest drift out before the scoreboard settles.
 var fade=smoothstep(0.,.23,age)*(1.-smoothstep(1.6,SETTLED,age))
 if fade<=0.: return
 for i in 66:
  var side=1. if i%2 else -1.
  var speed=54.+43.*sin(13.2*i)
  var beat=age*speed
  var x=side*(109.+fmod(91.3*i,460.)+beat*.64)
  var y=85.+fmod(53.5*i,378.)-beat
  var hue=Color(h.GOLD,fade*(.41+.37*sin(8.*age+i)))
  var p=Vector2(h.size.x*.5+x+11.*sin(3.*age+i),y)
  h.draw_line(p,p+Vector2(side*1.5,-3.)*(speed*.014),hue,1.65,true)

static func team(h,sim,a,side,x,y):
 var c=h.TEAMS[side]
 var win=side==sim.winner
 var king=sim.u[Roster.king(side)]
 var kills=0
 for id in Roster.members(side): kills+=sim.u[id].kills
 h.box(x,y,596,352,Color("081019ed"))
 h.gradient(Rect2(x,y,596,75),Color(c,.23 if win else .14),Color(c,.018),true)
 h.box(x,y,596,2,c)
 h.crown(Vector2(x+36,y+33),c,.82)
 h.label(x+67,y+42,Roster.TEAMS[side],32,h.IVORY,h.title)
 h.label(x+185,y+39,"YOUR TEAM" if side==a.t else "OPPONENTS",15,c,h.bold)
 h.label(x+385,y+39,"%d hero kill%s"%[kills,"" if kills==1 else "s"],17,h.IVORY,h.bold,true)
 h.label(x+518,y+39,"%d shrine%s"%[king.captures,"" if king.captures==1 else "s"],17,h.GOLD,h.bold,true)
 var palace=ceili(h.palace_health(sim,side)*100.)
 var state="King alive" if sim.king_alive(side) else "King down"
 h.label(x+22,y+69,"%s    ·    Palace %d%%"%[state,palace],16,h.FAINT,h.bold)
 h.box(x+18,y+84,560,1,Color(EDGE,.42))
 h.label(x+23,y+107,"HERO",14,EDGE,h.bold)
 h.label(x+251,y+107,"LINEAGE",14,EDGE,h.bold)
 for j in 3: h.label(x+451+j*57,y+107,["K","D","A"][j],15,h.GOLD,h.bold,true)
 for role in 4:
  var id=Roster.slot(side,role)
  var unit=sim.u[id]
  var race=Loadouts.lineage(sim,unit)
  var cy=y+141+role*59
  if id==a.id:
   h.gradient(Rect2(x,cy-28,596,56),Color(c,.28),Color(c,.06),true)
   h.box(x,cy-28,3,56,c)
  elif role%2==0: h.box(x,cy-28,596,56,Color("ffffff06"))
  h.art.portrait(h,Vector2(x+37,cy),20,role,race,c)
  h.label(x+72,cy-1,h.role_names[role],19,h.IVORY,h.title)
  h.label(x+72,cy+19,Loadouts.TITLES[role][race],15,h.FAINT,h.body)
  var person="YOU" if id==a.id else ("PLAYER" if sim.humans.has(id) else "AI")
  h.label(x+204,cy+5,person,14,c if id==a.id else Color("d6dce0"),h.bold,true)
  h.label(x+251,cy+6,Roster.RACES[race],17,h.IVORY,h.body)
  for j in 3:
   h.label(x+451+j*57,cy+7,str([unit.kills,unit.deaths,unit.assists][j]),20,h.IVORY,h.bold,true)

# Credit a standout only if the match has a unique leader.
static func leader(sim):
 var high=0
 var best=-1
 for id in Roster.SIZE:
  var hero=sim.u[id]
  var total=hero.kills+hero.assists
  if total==high: best=-1
  if total>high:
   best=id
   high=total
 return best

static func regicide(sim):
 if sim.winner<0: return -1
 var killer=sim.u[Roster.king(1-sim.winner)].get("slain_by",-1)
 if killer is int and Roster.valid(killer) and Roster.team(killer)==sim.winner: return killer
 return -1

static func featured(sim):
 var killer=regicide(sim)
 return killer if killer>=0 else leader(sim)

static func contribution(hero):
 var kills="%d kill"%hero.kills+("" if hero.kills==1 else "s")
 var assists="%d assist"%hero.assists+("" if hero.assists==1 else "s")
 return kills+"    ·    "+assists

static func draw(h,sim,a):
 h.buttons.clear()
 var g=h.game
 var age=maxf(0.,g.elapsed-g.result_time) if g.result_time>=0. else SETTLED
 var show_stats=age>=REVEAL
 var entrance=smoothstep(REVEAL,REVEAL+.62,age)
 var center=lerpf(h.size.x*.5,portrait_center(h.size.x),smoothstep(2.55,3.63,age))
 var left=h.size.x-636.
 var win=sim.winner==a.t
 var color=h.TEAMS[sim.winner]
 var reveal=smoothstep(.47,.96,age)
 h.gradient(Rect2(0,0,h.size.x,372),Color("030911e8"),Color("03091100"))
 if show_stats:
  h.gradient(Rect2(0,h.size.y-320,h.size.x,320),Color(INK,0.),Color(INK,.98))
  h.gradient(Rect2(h.size.x-832,0,832,h.size.y),Color(INK,0.),Color(INK,.96),true)
 if win and not sim.king_alive(1-sim.winner): sparks(h,age)
 elif not win: h.box(0,0,h.size.x,h.size.y,Color("0a14285c"))
 var crest=Vector2(center,59)
 var slide=Vector2(0.,-18.*(1.-reveal))
 h.draw_set_transform(slide)
 if reveal>0.: h.art.laurels(h,crest,reveal)
 if reveal>.12: h.crown(crest+slide,Color(color,reveal),1.08+.1*sin(PI*reveal))
 h.draw_set_transform(slide)
 for sign_x in [-1,1]:
  var edge=center+sign_x*47.
  var end=edge+sign_x*166.*reveal
  h.draw_line(Vector2(edge,59),Vector2(end,59),Color(h.GOLD,.7*reveal),1.5)
  h.diamond(end,59,4.,Color(h.GOLD,reveal))
 var title="VICTORY" if win else "DEFEAT"
 var baseline=161.-10.*reveal
 h.label(center,baseline+3,title,74,Color(Color("040b13"),.8*reveal),h.display,true)
 h.label(center,baseline,title,74,Color(h.GOLD if win else h.IVORY,reveal),h.display,true)
 var reason="by regicide" if not sim.king_alive(1-sim.winner) else "by siege"
 var elapsed="%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60]
 var caption=Roster.TEAMS[sim.winner]+" wins "+reason+"    ·    "+elapsed
 h.gradient(Rect2(center-239,164,239,37),Color(INK,0.),Color(INK,.78*reveal),true)
 h.gradient(Rect2(center,164,239,37),Color(INK,.78*reveal),Color(INK,0.),true)
 h.label(center,193,caption,23,Color(INK,reveal),h.bold,true)
 h.label(center,191,caption,23,Color(h.IVORY,reveal),h.bold,true)
 h.draw_set_transform(Vector2.ZERO)
 if show_stats:
  var panel=h.size.x-636.+(1.-entrance)*646.
  var top=(h.size.y-900.)*.5+32.
  for side in 2: team(h,sim,a,side,panel,top+side*372.)
  var best=featured(sim)
  var id=best if best>=0 else Roster.king(sim.winner)
  var hero=sim.u[id]
  var accent=h.TEAMS[hero.t]
  var caption_y=h.size.y-189.
  var honor="MOST TAKEDOWNS" if best>=0 else "WINNING CROWN"
  if regicide(sim)>=0: honor="SLEW THE "+Roster.TEAMS[1-sim.winner].to_upper()+" KING"
  var title_line=Roster.TEAMS[hero.t]+" "+h.role_names[Roster.role(id)]
  h.gradient(Rect2(0,caption_y-119,center*2.,191),Color(INK,0.),Color(INK,.86))
  h.gradient(Rect2(0,caption_y+72,center*2.,117),Color(INK,.86),Color(INK,.26))
  h.label(center,caption_y,honor,18,h.GOLD,h.bold,true)
  h.label(center,caption_y+42,title_line,36,h.IVORY,h.title,true)
  var detail=contribution(hero) if best>=0 else Loadouts.TITLES[Roster.KING][Loadouts.lineage(sim,hero)]
  h.label(center,caption_y+74,detail,20,accent,h.bold,true)
  h.ornament(center,caption_y+93,380,h.GOLD)
 else:
  h.gradient(Rect2(0,h.size.y-108,h.size.x,108),Color("07101900"),INK)
  h.box(40,h.size.y-96,h.size.x-80,1,Color(EDGE,.59))
 var town=sim.crowns[a.t].town
 var text="%d city gold   ·   %d food delivered   ·   %d staffed springs"%[sim.banks[a.t][0],town.delivered,town.supplied]
 if a.role!=Roster.KING:
  var total=0
  for id in Roster.members(1-a.t): total+=sim.u[id].deaths
  text="%d gold    ·    "%a.gold+contribution(a)
  if total>0: text+="   ·   %d%% participation"%roundi(100.*(a.kills+a.assists)/total)
 if not show_stats:
  h.gradient(Rect2(0,h.size.y-109,h.size.x,109),Color(INK,0.),INK)
  h.label(left+298,h.size.y-42,text,19,h.IVORY,h.bold,true)
 else: h.label(left+4,h.size.y-61,text,18,h.IVORY,h.bold)
 if show_stats: h.label(left+4,h.size.y-32,"K   Kills      D   Deaths      A   Assists",16,h.IVORY,h.body)
 var buttons=portrait_center(h.size.x)
 if g.mode=="solo":
  h.button(buttons-263,h.size.y-77,236,55,34,"Return to hall")
  h.button(buttons-11,h.size.y-77,274,55,6,"PLAY AGAIN     ›")
 else: h.button(buttons-170,h.size.y-77,340,55,34,"Return to hall")
