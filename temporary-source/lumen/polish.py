from pathlib import Path
p=Path('arc.gd')
s=p.read_text().replace('const SPARK="fff1ca"','const SPARK="fff1ca"\nconst TIPS=[-.77,-1.09]').replace('var previous_slot=-1','''var previous_slot=-1
var halo=MeshInstance3D.new()
var glow=ShaderMaterial.new()
var inertia=Vector2.ZERO
var last_look=Vector3.ZERO
var detailed=true''')
s=s.replace(' var end=-1.09 if long else -.77',' var end=TIPS[int(long)]')
s=s.replace('var tip=.079+.052*sin(i*14.3)','var tip=.052+.039*sin(i*14.3)').replace('tangent*.021','tangent*.011')
s=s.replace('shell(Vector3.ZERO,[[.16,.091,.081,-.385],[-.13,.086,.092,-.218],[-.29,.096,.079,-.141],[-.46,.081,.062,-.092]],LEATHER,18)','''shell(Vector3(-.045,0,0),[[-.119,.068,.072,-.22],[-.29,.078,.072,-.141],[-.46,.081,.062,-.092]],LEATHER,18)''')
s=s.replace(' for z in [-.143,-.189]:',''' for z in [-.012,-.071,-.143,-.189]:''').replace('trim(-.06,-.20-(z+.143)*.61,z,.094,.095,.018,BRASS,16)','''var y=-.201-(z+.143)*.7
  trim(-.06,y,z,.094,.097,.018,LEATHER,20)
  trim(-.06,y,z,.095,.098,.005,BRASS,20)''')
s=s.replace(' surf=null',''' surf=null
 var quad=QuadMesh.new()
 quad.size=Vector2(.42,.42)
 glow.shader=preload("res://arc_flare.gdshader")
 quad.material=glow
 halo.mesh=quad
 halo.visible=false
 halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(halo)

func set_detail(level):
 detailed=level>=2
 paint.set_shader_parameter("detailed",detailed)

func look_offset(dt):
 var look=get_parent().basis.z
 if last_look!=Vector3.ZERO and look.dot(last_look)>.8:
  var relative=get_parent().basis.transposed()*last_look
  inertia=(inertia+Vector2(relative.x,relative.y)*.13).limit_length(.034)
 else: inertia=Vector2.ZERO
 last_look=look
 inertia*=exp(-11.*dt)
 return Vector3(-inertia.x,-inertia.y,0.)*(1.-.78*focus)''')
s=s.replace(' position=offset+Vector3(0.,breath,0.)',' position=offset+Vector3(0.,breath,0.)+look_offset(dt)')
s=s.replace(' paint.set_shader_parameter("flare",impulse*impulse)',''' var intensity=impulse*impulse
 halo.visible=detailed and intensity>.02
 if halo.visible:
  halo.position=Vector3(0,.019,TIPS[a.weapon]-.074)
  glow.set_shader_parameter("strength",intensity)
  glow.set_shader_parameter("tint",COLORS[a.lineage])
 paint.set_shader_parameter("flare",intensity)''')
s=s.replace('var impulse=1.-smoothstep(.0,.16,clock-a.shot_at) if a.weapon<2 and clock>=a.shot_at else 0.', 'var impulse=1.-smoothstep(.0,.16,clock-a.shot_at) if a.weapon<2 and 0.<=clock-a.shot_at and clock-a.shot_at<.16 else 0.')
s=s.replace('var impulse=1.-smoothstep(.0,.16,clock-a.shot_at) if a.weapon<2 and 0.<=clock-a.shot_at and clock-a.shot_at<.16 else 0.', 'var age=clock-a.shot_at\n var impulse=1.-smoothstep(.0,.16,age) if a.weapon<2 and age>=0. else 0.')
p.write_text(s)
p=Path('arc.gdshader')
s=p.read_text().replace('uniform float charge;', 'uniform float charge;\nuniform bool detailed = true;')
s=s.replace('float grain=(noise3','float grain=detailed?(noise3').replace('length(fwidth(local))));','length(fwidth(local)))):0.;')
s=s.replace('(.59+.53*light+.12*n.y)','(.47+.42*light+.11*n.y)').replace('*.08*grain','*.11*grain')
s=s.replace('c+=tint*(.18*edge+.20*line+.12*glint);','''float patina=.5+.24*sin(local.z*87.+local.y*33.)+.13*sin(local.y*126.+local.x*76.);
  c*=.76+.29*patina+.23*grain;
  c+=tint*(.14*edge+.19*line+.18*glint);''')
s=s.replace('c=mix(rune,vec3(1.),.19+.36*pulse)*(.8+.23*light+.48*pulse);','c=mix(rune,vec3(1.),.11+.18*pulse)*(.82+.16*light+.21*pulse);')
s=s.replace('c=mix(rune,vec3(1.),.29+.67*flare);','c=mix(rune,vec3(1.),.16+.69*flare);')
s=s.replace('c+=flare*rune*(.16+.35*light)','c+=flare*rune*(.13+.27*light)')
s=s.replace(' ALBEDO=c;',''' // Soft contact shadows under the inlays and around the cuff.
 if(kind<=3 || kind==5){
  float seam=min(abs(local.z-.16),abs(local.z+.19));
  c*=1.-.24*exp(-74.*seam);
  c*=.84+.16*smoothstep(-.17,.1,local.y);
 }
 ALBEDO=c;''')
p.write_text(s)
p=Path('world.gd')
s=p.read_text().replace(' detail=level\n ocean.', ' detail=level\n view_model.set_detail(level)\n ocean.')
p.write_text(s)
p=Path('landscape.gd')
s=p.read_text().replace('  var size=Vector3(length/count/world.kit.bridge2.get_aabb().size.x,1.,1.93)','  # Keep the lamp columns outside the walkable mask, including its pixel edges.\n  var size=Vector3(length/count/world.kit.bridge2.get_aabb().size.x,1.,1.93)')
p.write_text(s)
