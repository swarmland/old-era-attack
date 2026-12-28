from pathlib import Path
def patch(f,items):
 s=(Path('.tmp/real/before263')/f).read_text()
 for old,new in items:
  assert s.count(old)==1,old
  s=s.replace(old,new)
 Path(f).write_text(s)
patch('formation.gd',[('# Sample the two axles','''# Stagger a rank along the contour instead of letting every soldier
# balance on exactly the same line. Keep the offset continuous across
# the crest and rim, independent of facing, camera and animation LOD.
static func hillside_stance(point:Vector2,id:int,mounted:bool,crowns:Array) -> Vector2:
 for crown in crowns:
  if not crown.has("summit"): continue
  var d:Vector2=point-crown.summit.p
  if d.length_squared()>=Arcana.RANGE*Arcana.RANGE: continue
  var r=d.length()
  var weight=smoothstep(0.,2.8,r)*(1.-smoothstep(Arcana.RANGE-2.6,Arcana.RANGE,r))
  var spread=.225 if mounted else .32
  var lateral=sin(id*2.399963)*spread
  var downhill=.10*cos(id*1.731)
  return point+(d.orthogonal()*lateral+d*downhill)*(weight/maxf(.001,r))
 return point

# Sample the two axles''')])
patch('world.gd',[('''  var goal = pos(b.p)
  if batchable and b.k in ["cavalry","scout"]:
   goal=pos(formation.mount_space(b.p,b.face,n.scale.z,hero_points))
   if not n.initialized: n.position=goal''','''  var site:Vector2=b.p
  if batchable:
   var riding=b.k in ["cavalry","scout"]
   if arcana.crowns: site=formation.hillside_stance(site,b.id,riding,arcana.crowns)
   if riding: site=formation.mount_space(site,b.face,n.scale.z,hero_points)
  var goal=pos(site)
  if batchable and not n.initialized and (site!=b.p or b.k in ["cavalry","scout"]): n.position=goal''')])
patch('test_graphics.gd',[(' var cached=slope.support(at)',''' var line=Vector2(0.,5.)
 var stance=world.formation.hillside_stance(line,3,false,slope.crowns)
 check(stance.distance_to(line)>.1 and stance.distance_to(line)<.35,"Cross-slope stance stays inside the unit footprint")
 check(stance!=world.formation.hillside_stance(line,4,false,slope.crowns),"Neighbours stagger along the contour")
 check(world.formation.hillside_stance(line,3,false,[])==line,"Hidden hills do not displace formations")
 var rim=Vector2(radius,0.)
 check(world.formation.hillside_stance(rim,3,true,slope.crowns)==rim,"Mounted formation meets the flat approach at the rim")
 var cached=slope.support(at)''')])
patch('summit.gdshader',[
 ('vec3 p=local*.64;', 'vec3 p=local*.89;'),('p.xz+.64*course_offset','p.xz+.89*course_offset'),
 (' ALBEDO=color;', ''' // Fine fragments in the hollows interrupt the broad slab projection.
 // Preserve the moss and trail transitions on the gentler approach.
 float fracture_mask=smoothstep(.24,.63,.51*grit+.36*rubble+.13*strata);
 float lee=smoothstep(.32,.79,.55*strata+.45*flecks);
 float rock_band=(1.-paving)*(1.-apron)*smoothstep(.036,.144,1.-hill.y);
 float eroded=rock_band*(1.-proud)*(.28+.57*lee)*fracture_mask;
 color=mix(color,gravel*vec3(.87,.83,.74),eroded);
 float occluded=(1.-fracture_mask)*rock_band;
 color*=1.-.21*occluded*(1.-lip_height);
 ALBEDO=color;'''.replace('lip_height','proud'))])
patch('pasture.gdshader',[('shoulder*(.96-.39*roots)','shoulder*(.97-.74*roots*roots)')])
