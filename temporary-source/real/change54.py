from pathlib import Path
def edit(file,*edits):
 p=Path(file)
 s=p.read_text()
 for a,b in edits:
  assert a in s,a
  s=s.replace(a,b,1)
 p.write_text(s)
edit('world.gd',('func field(index,p,r,col,progress,objective,quiet=false):','func field(index,p,r,col,progress,objective,quiet=false,friendly=false):'),(' obj.material_override.set_shader_parameter("quiet",quiet)',' obj.material_override.set_shader_parameter("quiet",quiet)\n obj.material_override.set_shader_parameter("friendly",friendly)'),('field(index,strike.p,strike.r,col,1.-(strike.ends-sim.clock)/strike.duration,false)','field(index,strike.p,strike.r,col,1.-(strike.ends-sim.clock)/strike.duration,false,false,ally)'))
edit('telegraph.gdshader',('uniform bool quiet=false;', 'uniform bool quiet=false;\nuniform bool friendly=false;'),(' float stripes=step(.75,fract((p.x+p.y)*7.-TIME*1.8));',''),(' ALPHA=(quiet?.48:1.)*cut*(shrine ? .12+edge*.8+inner*.52+tick+rune*.8+fill*.23 : .17+edge*.8+stripes*.14+fill*.31+inner*.43);',''' if(shrine){
  ALPHA=(quiet?.48:1.)*cut*(.12+edge*.8+inner*.52+tick+rune*.8+fill*.23);
 }else{
  // An allied cast leaves the terrain legible inside its footprint.
  // Keep the danger hatching and higher contrast for hostile strikes.
  float clock_arc=smoothstep(-.014,.014,progress-fract(a/TAU+.75));
  float width=clamp(fwidth(r),.004,.032);
  float outline=1.-smoothstep(.003,.009+width,abs(r-.978));
  float shoulder=smoothstep(.78,.98,r);
  float urgency=.53+.47*clock_arc;
  if(friendly){
   ALBEDO=mix(vec3(.42,.67,.73),vec3(.74,.92,.93),clock_arc);
   ALPHA=cut*(.018+.086*shoulder+.64*outline*urgency+.32*tick);
  }else{
   float stripes=step(.75,fract((p.x+p.y)*7.-TIME*1.8));
   ALPHA=cut*(.17+edge*.8+stripes*.14+fill*.31+inner*.43);
  }
 }'''))
edit('arcana_art.gd',('var spheres={}','var spheres={}\nvar firelights=PackedVector3Array()'),('func magic(world,sim,team):','func magic(world,sim,team):\n firelights.clear()'),
('  sphere(world,4+side,pos,.52,Color("ff5f15ef"))\n  sphere(world,6+side,pos,.72,Color("ffb22468"))','''  # The hot core leads a turbulent wake along the tangent of the arc.
  var tangent=world.pos(strike.p,.45)-world.pos(start,1.7)+Vector3.UP*(3.*PI*cos(t*PI))
  var wake=-tangent.normalized()
  sphere(world,4+side,pos,.39,Color("ff5f15ef"))
  sphere(world,6+side,pos+wake*.27,.66,Color("ffb224ba"))
  for key in [4+side,6+side]:
   spheres[key].mesh.material.set_shader_parameter("wake",wake)
  if world.detail==3 and world.in_sight(Vector2(pos.x,pos.z)):
   firelights.append(pos)'''))
edit('impacts.gd',('func illuminate(tier,mouth,heat):','func illuminate(tier,mouth,heat,firelights):'),
('   light.position=center-Vector3.UP*.27','   light.position=center-Vector3.UP*.27'),
('   light.visible=true\n   count+=1\n   if count==lights.size(): break','''   if e.style==Style.FIRE:
    var radius=e.pose.basis.x.length()
    light.position.y+=.83*e.time
    light.light_color=Color("ffac58").lerp(Color("ff5c22"),e.time)
    light.omni_range=clampf(radius*1.62,3.3,7.6)
    light.light_energy=6.2*pow(1.-e.time/.76,1.17)
   light.visible=true
   count+=1
   if count==lights.size(): break
  # In-flight light uses only slots left by actual impacts.
  for point in firelights:
   if count==lights.size(): break
   var light=lights[count]
   light.position=point
   light.light_color=Color("ff923a")
   light.omni_range=4.6
   light.light_energy=2.8
   light.visible=true
   count+=1'''),
(' illuminate(tier,world.dragon_mouth,heat)',' illuminate(tier,world.dragon_mouth,heat,world.arcana.firelights)'))
edit('tracer.gdshader',('  float path=smoothstep(-.32,.02,travel-UV.y);','''  // The bright front leaves a short fading trail instead of lighting
  // the entire span at once, especially at close range.
  float behind=travel-UV.y;
  float path=smoothstep(-.11,.02,behind)*(1.-smoothstep(.045,.49,behind));'''),('(.51*path+.21+.85*hot)','(.36*path+.87*hot)'))
