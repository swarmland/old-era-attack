from pathlib import Path
def replace(f,a,b):
 p=Path(f)
 s=p.read_text()
 assert s.count(a)==1
 p.write_text(s.replace(a,b))
replace('arcana_art.gd','  var pos=world.pos(start,1.7).lerp','''  # Accelerate the descent on short casts so the hot core clears
  # mounted silhouettes until the last instant. Preserve both endpoints.
  var close=1.-smoothstep(4.,11.,start.distance_to(strike.p))
  t=lerpf(t,t*t,close)
  var pos=world.pos(start,1.7).lerp''')
replace('camera_motion.gd','  cam.fov=46.','''  # At close zoom leave room above the hero for casting and approaching
  # units. Preserve the wider view when inspecting distant ground.
  var close=1.-smoothstep(10.5,19.,g.hero_distance)
  cam.fov=46.-2.*close''')
replace('camera_motion.gd','base+Vector3.UP*.85+cam.basis.z','base+Vector3.UP*(.85+.61*close)+cam.basis.z')
replace('test_graphics.gd',' enemy.p=Vector2(400.,400.)\n world.sight.rebuild(m,units,0)\n world.arcana.magic(world,m,0)',''' var spell=m.strikes.back()
 spell.p=enemy.p+Vector2.RIGHT*3.
 spell.ends=m.clock+.15
 world.arcana.magic(world,m,0)
 check(core.position.y-world.pos(spell.p).y>2.8,"Short cast clears a mounted silhouette on approach")
 spell.ends=m.clock
 world.arcana.magic(world,m,0)
 check(core.position.is_equal_approx(world.pos(spell.p,.45)),"A diving spell still lands on the resolution tick")
 enemy.p=Vector2(400.,400.)
 world.sight.rebuild(m,units,0)
 world.arcana.magic(world,m,0)''')
