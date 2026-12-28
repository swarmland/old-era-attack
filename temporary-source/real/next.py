exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('camera_motion.gd',('var pan_speed=Vector2.ZERO','''var pan_speed=Vector2.ZERO
var horizon_offset=0.
var last_height=INF'''),('  cam.position=base+Vector3.UP*g.FPS.eye(a)','''  # Soften small elevation changes without delaying a teleport or aiming.
  if absf(last_height-base.y)<.45:
   horizon_offset=clampf(horizon_offset+last_height-base.y,-.12,.12)*exp(-19.*dt)
  else: horizon_offset=0.
  last_height=base.y
  cam.position=base+Vector3.UP*(g.FPS.eye(a)+horizon_offset)'''),(' elif follows:\n  # North',' elif follows:\n  last_height=INF\n  # North'))
edit('sound.gd',('var previous_weapon=-1','var previous_weapon=-1\nvar left_step=false'),('func reset():\n previous_weapon','func reset():\n left_step=false\n previous_weapon'),(' cue(surface,-25 if hero.role!=Roster.SHOOTER or hero.duck>.5 else -19)',''' if muted or not enabled: return
 var step=voices[cursor]
 var gain=-25. if hero.role!=Roster.SHOOTER or hero.duck>.5 else -19.
 # Subtle alternating accents keep a paired gait across surface changes.
 left_step=not left_step
 cue(surface,gain+(.48 if left_step else -.48))
 step.pitch_scale*=.986 if left_step else 1.014'''),('  play(voices[index],key,gain-best[key]*.72)','''  var fade=smoothstep(23.,32.,best[key])
  play(voices[index],key,gain-best[key]*.72-32.*fade)'''))
edit('hud.gd',('   var y=center.y-radius-30.\n   box(center.x-45,y,90,22,Color(INK,.86*fade))\n   label(center.x,y+16,game.marker_label,14,tint,bold,true)','''   var y=center.y-radius-30.
   if y<48.: y=center.y+radius+8.
   var x=clampf(center.x,51.,size.x-51.)
   if Rect2(Vector2.ZERO,size).has_point(center):
    box(x-45,y,90,22,Color(INK,.86*fade))
    label(x,y+16,game.marker_label,14,tint,bold,true)'''),('  box(x+590-span,y+86,span*2.,2.,Color(c,.87))','''  # The winning team's colour washes out from behind the crest.
  var wash=Rect2(x+3,y+3,1174,81)
  draw_rect(wash,Color(c,.095*reveal))
  box(x+590-span,y+86,span*2.,2.,Color(c,.87))
  if reveal<1.:
   for side in [-1,1]:
    diamond(x+590+span*side,y+87,4.,Color(IVORY,1.-reveal))'''))
edit('impacts.gd',('if style not in [Style.FIRE,Style.FROST]','if style not in [Style.FIRE,Style.FROST,Style.STORM]'),('   light.light_energy=3.4*pow(1.-e.time/.76,2.)','   light.light_energy=4.2*pow(1.-e.time/.76,1.65)'),('   light.position=center','   light.position=center-Vector3.UP*.27'))
edit('lingering.gdshader',('  ALBEDO=kind<1.5?ash+vec3(.94,.21,.028)*cracks*(1.-age):mix(vec3(.42,.64,.75),vec3(.92,.99,1.),fine);','''  float heat=1.-smoothstep(.0,.46,age);
  vec3 ember=kind>3.5?vec3(.47,.59,1.):vec3(.94,.21,.028);
  float burn=1.-smoothstep(.24,.47,abs(n-.49)+.12*rim);
  ALBEDO=kind>1.5 && kind<2.5?mix(vec3(.42,.64,.75),vec3(.92,.99,1.),fine):ash*(1.-.46*burn)+ember*cracks*heat;'''),('ALPHA=.69*charred','ALPHA=.83*charred'))
