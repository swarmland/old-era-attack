exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('formation.gd',(' # riders upright',' # riders upright') if False else ('# riders upright across the slope and limit pitch at the steepest lip.','# the saddle close to level across the slope while the hooves follow it.'),('  if actor.rotation.x!=0.: actor.rotation.x=0.','  if actor.rotation.x!=0. or actor.rotation.z!=0.: actor.rotation=Vector3(0.,actor.rotation.y,0.)'),(' actor.rotation.x=clampf(atan2(rear-front,2.*half_stride.length()),-.59,.59)',''' var side=half_stride.orthogonal()*.44
 var cross_grade=terrain.height(center+side)-terrain.height(center-side)
 var pitch=clampf(atan2(rear-front,2.*half_stride.length()),-.64,.64)
 var bank=clampf(atan2(cross_grade,2.*side.length()),-.29,.29)
 actor.rotation=Vector3(pitch,yaw,bank)'''))
edit('summit.gdshader',(' float snow=smoothstep(.74,.96,local.y/height+.25*(rock.g-.45)+.65*(n.y-1.));',''' float cap=smoothstep(.71,.97,local.y/height);'''),(' float strata=texture(noise_map,vec2((local.x+local.z)*.084,local.y*.117+local.x*.032)).r;', ' float strata=texture(noise_map,local.xz*.054+vec2(.19,.35)).r;'),(' snow*=smoothstep(.18,.61,rubble+.62*(grit-.5));',''' float exposed=cap*smoothstep(.15,.83,rubble+.32*(grit-.5));'''),(' vec3 ice=vec3(.78,.83,.86)*(.79+.38*rock.g);',''' vec3 shale=mix(rock,vec3(.49,.468,.425),.47)*(.77+.47*grit);'''),('ice,snow','shale,exposed'),(' NORMAL=mat3(VIEW_MATRIX)*normalize(mix(n,axis,.66*snow));',' NORMAL=mat3(VIEW_MATRIX)*normalize(mix(n,axis,.31*exposed));'),(' EMISSION=vec3(1.,.47,.12)*fissure*(.17+.49*smoothstep(.24,.68,rubble));',' EMISSION=vec3(.78,.41,.18)*fissure*smoothstep(.34,.71,rubble)*.42;'),(' ROUGHNESS=.89-.21*snow;', ' ROUGHNESS=.89-.13*exposed;'))
edit('canopy.gdshader',(' if(UV.x>=0. && hero_depth>0. && -VERTEX.z<hero_depth-.24){',''' if(hero_depth>0. && -VERTEX.z<hero_depth-.24){
  // Open the same sight line through leaves and their supporting twigs.
  // Clip the nearest branches completely to avoid a stippled silhouette.
  if(-VERTEX.z<hero_depth*.59 && height>.14) discard;'''),('  float foreground=smoothstep(.37,.76,-VERTEX.z/hero_depth);\n  if(grain>mix(.14,1.,visibility)*mix(.06,1.,foreground)) discard;','''  if(grain>mix(.13,1.,visibility)) discard;'''))
edit('impacts.gd', ('var scars=[]','''var scars=[]
var terrain_count=0
var terrain_burns=PackedVector4Array()

func shade_terrain(world):
 # Bound the work per terrain pixel. Older strikes keep their particles.
 if scars.is_empty() and terrain_count==0: return
 terrain_count=mini(scars.size(),4)
 terrain_burns.resize(4)
 for i in terrain_count:
  var e=scars[-1-i]
  var p=e.pose.origin
  var radius=e.pose.basis.x.length()
  var intensity=1.-smoothstep(.38,1.,e.time)
  terrain_burns[i]=Vector4(p.x,p.z,1./(radius*radius),-intensity if e.style==Style.FROST else intensity)
 world.meadow.set_shader_parameter("burn_count",terrain_count)
 if terrain_count>0: world.meadow.set_shader_parameter("burns",terrain_burns)
'''),(' animate(scars,ground_marks,SCARS[tier],dt)',' animate(scars,ground_marks,SCARS[tier],dt)\n shade_terrain(world)'))
edit('meadow.gdshader',('varying vec2 p;', '''varying vec2 p;
uniform int burn_count;
uniform vec4 burns[4];'''),(' slope=clamp(slope,vec2(-.45),vec2(.45));',''' // The substrate retains the original cobble joints and soil relief.
 for(int i=0;i<burn_count;i++){
  vec2 delta=p-burns[i].xy;
  float d=dot(delta,delta)*burns[i].z+.51*(grain-.5)+.28*(dust-.5);
  float weight=abs(burns[i].w)*(1.-smoothstep(.16,1.2,d));
  vec3 soot=land*vec3(.29,.22,.18)+vec3(.057,.049,.04)*fine;
  land=mix(land,burns[i].w<0.?land*.46+vec3(.32,.4,.44):soot,weight);
  slope+=weight*(dirt_n*.25+.12*delta*(1.-smoothstep(.1,.74,d)));
 }
 slope=clamp(slope,vec2(-.45),vec2(.45));'''))
edit('lingering.gdshader',('ALPHA=.93*charred','ALPHA=.58*charred'),('ALPHA=fade*.72;', 'ALPHA=fade*.48;'))
edit('test_graphics.gd',(' check(fx.ground_marks.visible_instance_count==1,',' check(fx.terrain_count==1 and fx.terrain_burns[0].w<0.,"Frost affects the actual terrain below the particles")\n check(fx.ground_marks.visible_instance_count==1,'),(' check(fx.ground_marks.visible_instance_count==0,',' check(fx.terrain_count==0,"Ground colour recovers when the mark expires")\n check(fx.ground_marks.visible_instance_count==0,'))
edit('game.gd',('const HERO_DISTANCE=14.5','const HERO_DISTANCE=13.5'))
edit('hud.gd',('   icons.ring(self,at,clampf(410/game.zoom,7,18),Color("71ffedcc"),1.6)','''   var ring=clampf(370/game.zoom,6.,16.)
   # Keep the centre open so a packed group still shows the horses.
   for side in [0.,PI]:
    draw_arc(at,ring,side+.38,side+PI-.38,16,Color("71ffedce"),1.45,true)'''),('  draw_rect(wash,Color(c,.095*reveal))','''  gradient(wash,Color(c,.19*reveal),Color(c,.023),true)
  # A pair of opening laurel sprays keeps the result legible after
  # the initial flare and distinguishes the winner from the field roster.
  for side in [-1.,1.]:
   for i in 7:
    var angle=side*(.35+.274*i)
    var stem=Vector2(sin(angle),cos(angle))
    var edge=stem.orthogonal()*side
    var root=Vector2(x+56,y+50)+stem*24.
    var blade=clampf(reveal*2.-i*.15,0.,1.)
    if blade>.01:
     draw_colored_polygon(PackedVector2Array([root,root+(stem*5.+edge*2.)*blade,root+(stem*7.+edge*8.)*blade,root+edge*5.*blade]),Color(GOLD,.77*blade))'''))
