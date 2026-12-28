from pathlib import Path
p=Path('world.gd')
s=p.read_text().replace('if key=="39d5de": return .1','if key=="39d5de": return .114').replace('  if water_sites.size()==20: daylight.mesh.material.set_shader_parameter("springs",water_sites)','''  if not water_sites.is_empty(): pasture.exclude_springs(water_sites)
  if water_sites.size()==20: daylight.mesh.material.set_shader_parameter("springs",water_sites)''').replace('   if b.k=="tree":\n    if b.id%4','''   if b.k=="water":
    var lilies=mesh_node(kit.spring_bank,Vector3.ZERO,node)
    lilies.name="Rushes"
    lilies.rotation.y=b.id*2.4
    lilies.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if b.k=="tree":
    if b.id%4''').replace('  if b.k=="tree":\n   var far','''  if b.k=="water": n.get_node("Rushes").visible=detail>=2 and not wide
  if b.k=="tree":
   var far''')
p.write_text(s)
p=Path('pasture.gd')
s=p.read_text().replace('func follow(cam,level,menu):','''# Punch holes only in the grass mask. The map and its walkability stay unchanged.
func exclude_springs(sites):
 var mask=Isles.surface.duplicate()
 for p in sites:
  var center=Vector2i(p)+Isles.HALF
  mask.fill_rect(Rect2i(center-Vector2i(2,2),Vector2i(4,4)),Color.BLACK)
 paint.get_shader_parameter("surface").update(mask)

func follow(cam,level,menu):''')
p.write_text(s)
p=Path('landscape.gd')
s=p.read_text().replace(' river_plants(banks,reeds)',' world.kit.spring_bank=spring_plants()\n river_plants(banks,reeds)')
i=s.index('    var color=Color("489868")')
j=s.index('\nfunc falling_leaves',i)
lily='\n'.join(line[3:] for line in s[i:j].splitlines()).replace('pad%2','index%2').replace('if pad==0','if index==0')
s=s[:i]+'''    lily(surf,p,radius,pad)

func lily(surf,p,radius,index):
'''+lily+'''

# One mesh shared by all sources. Never consume the landscape placement RNG.
func spring_plants():
 var paint=material("field")
 paint.set_shader_parameter("fade_end",48.)
 var surf=blades(paint)
 for cluster in [0.,1.13,3.87,4.26]:
  for j in 14:
   var a=cluster+sin(7.33*j)*.135
   var d=Vector3(cos(a),0,sin(a))
   var root=d*(1.44+.23*cos(4.33*j))+Vector3.UP*.025
   var outward=d.rotated(Vector3.UP,2.4*j)
   var w=outward.cross(Vector3.UP)
   var tip=Vector3.UP*(.55+.22*sin(j*1.6+cluster))
   Flowers.reed(surf,root,outward,w,tip)
   if j%6==0: Flowers.rush(surf,root,tip+outward*.098,w,outward)
 for j in 7:
  var angle=(.24 if j<4 else 3.63)+.31*(j%4)
  var p=Vector3(cos(angle),0,sin(angle))*(.88+.25*cos(j*3.))
  lily(surf,p+Vector3.UP*(.052+.006*(j%3)),.17+.039*sin(j*1.7),j%4)
 return surf.commit()
''' +s[j:]
p.write_text(s)
p=Path('enamel.gdshader')
s=p.read_text().replace(' bool pool=COLOR.a>.075 && COLOR.a<.125;',''' bool pool=COLOR.a>.075 && COLOR.a<.125;
 // Packed alpha is quantized to bytes. Water must never round into the brass range.
 if(pool) kind=0.;''')
i=s.index(' }else if(kind==0.){')
j=s.index('  if(pool){',i)
k=s.index(' if(COLOR.a>.015',j)
s=s[:i]+''' }else if(pool){
  vec2 q=p.xz;
  float spring=step(.107,COLOR.a);
  float drift=texture(noise_map,q*.38+vec2(.047,.063)*TIME).r;
  float ripple=texture(noise_map,q.yx*.63+vec2(-.057,.04)*TIME).r;
  float radius=length(q);
  float shoal=smoothstep(.49,1.58,radius+.34*(drift-.5))*spring;
  float rings=sin(22.*length(q-vec2(.21,.08))+drift*3.2-TIME*3.);
  vec2 flow=vec2(drift,ripple)-.5;
  vec3 bed=texture(cliff_diff,q*.53+flow*.082).rgb;
  float caustic=1.-smoothstep(.005,.075,abs(drift+ripple-.98));
  height=dot(flow,vec2(.026,.019))+.0024*rings;
  base=mix(vec3(.035,.292,.322),bed*vec3(.71,1.19,.91),shoal*.88);
  base+=vec3(.044,.147,.125)*(caustic*(.32+.7*shoal)+.11*rings+.36*drift);
  base*=1.-.44*smoothstep(1.29,1.68,radius)*spring;
'''+s[i:j]+''' }
'''+s[k:]
s=s.replace('  EMISSION=light*(.15+.57*rim)+vec3(.015,.085,.092);','  EMISSION=light*(.19+.56*rim)+base*.32;')
p.write_text(s)
