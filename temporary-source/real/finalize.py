exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('pasture.gd',('func exclude_springs(sites):\n paint.get_shader_parameter("surface").update(grass_mask(sites))','''var plots=[]
var last_plots=[]

func update_plots(sites):
 # Build a separate mask only after a visible worksite changes. Never
 # expose hidden enemy foundations or modify the navigation surface.
 if plots!=last_plots:
  paint.get_shader_parameter("surface").update(grass_mask(sites+plots))
  last_plots.assign(plots)
 plots.clear()

func exclude_springs(sites):
 paint.get_shader_parameter("surface").update(grass_mask(sites))
 last_plots.clear()'''))
edit("world.gd",('  if b.k=="foundation":\n   Architecture.construction(n,b,kit,detail)','''  if b.k=="foundation":
   Architecture.construction(n,b,kit,detail)
  if b.k in Architecture.HALLS or (b.k=="foundation" and b.blueprint in Architecture.HALLS):
   pasture.plots.append(b.p)'''),(' formation.finish()',' formation.finish()\n pasture.update_plots(water_sites)'))
edit('meadow.gdshader',(' float waterline=',''' // Loose road grit and lamp spill at both ends of the ford bridge.
 float apron=abs(q.x-2.85);
 float approach=(1.-smoothstep(.04,.78,apron+.47*(split-.5)))*(1.-smoothstep(2.23,3.04,q.y));
 land=mix(land,stone*vec3(.68,.64,.57),approach*(.37+.41*grain));
 vec2 lamp_gap=q-vec2(2.09,2.67);
 land+=vec3(.136,.069,.016)*max(0.,1.-dot(lamp_gap,lamp_gap)*.31);
 float waterline='''),('  stream*=.91+.24*current+.16*(ripple-.5);','''  stream*=.91+.24*current+.16*(ripple-.5);
  stream+=vec3(.13,.098,.039)*max(0.,1.-dot(lamp_gap,lamp_gap)*.5)*(.42+.73*current);'''))
edit('lantern.gdshader',('ALPHA=flicker*','ALPHA=.61*flicker*'))
edit('enamel.gdshader',('  EMISSION+=base*vec3(.54,.268,.062)*spill*spill;', '  EMISSION+=(base+vec3(.11,.077,.033))*vec3(.78,.389,.095)*spill*spill;'))
edit('test_motion.gd',(' events[0][0]=Vector2(800.,800.)',''' rig.contact_reaction(state,[[mage.p,mage.p+Vector2.RIGHT,Color.ORANGE,2.]],world.sight)
 check(rig.impact_side>.99,"Area impacts push away from a visible center")
 events[0][0]=Vector2(800.,800.)'''))
edit('test_graphics.gd',(' var site={blueprint="armory",progress=.09}',''' var pasture=world.pasture
 pasture.plots.append(Vector2(28,12))
 pasture.update_plots(world.water_sites)
 check(pasture.last_plots.size()==1,"Visible worksites suppress grass")
 pasture.update_plots(world.water_sites)
 check(pasture.last_plots.is_empty(),"Leaving a site restores the grass mask")
 var site={blueprint="armory",progress=.09}'''))
