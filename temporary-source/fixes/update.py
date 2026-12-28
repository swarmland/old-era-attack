from pathlib import Path
def edit(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b,1)
 p.write_text(s)
edit('archipelago',('static var surface:Image','static var surface:Image\nstatic var nearby_deck:Image'),(' surface=terrain.duplicate()',' surface=terrain.duplicate()\n nearby_deck=Image.create(terrain.get_width(),terrain.get_height(),false,Image.FORMAT_R8)'),('  raster(deck,8,surface)','''  raster(deck,8,surface)
  # Use pixels only to find a candidate. A diagonal railing must remain straight.
  var margin=n.normalized()
  n+=margin
  a-=margin.orthogonal()*-1.
  b+=margin.orthogonal()*-1.
  raster(PackedVector2Array([a+n,b+n,b-n,a-n]),decks.size(),nearby_deck)'''),(''' if not surface: bake()
 return absf(p.x)<=LIMIT.x and absf(p.y)<=LIMIT.y and surface.get_pixel(floori(p.x)+HALF.x,floori(p.y)+HALF.y).r>0.''',''' return region(p)>=0 or bridge(p)'''),(' return walkable(p) and surface.get_pixel(floori(p.x)+HALF.x,floori(p.y)+HALF.y).r>.029',''' if not nearby_deck: bake()
 if absf(p.x)>LIMIT.x or absf(p.y)>LIMIT.y: return false
 var index=roundi(nearby_deck.get_pixel(floori(p.x)+HALF.x,floori(p.y)+HALF.y).r*255.)-1
 return index>=0 and Geometry2D.is_point_in_polygon(p,decks[index])'''))
edit('archipelago',('  a-=margin.orthogonal()*-1.\n  b+=margin.orthogonal()*-1.','  var along=a.direction_to(b)\n  a-=along\n  b+=along'))
edit('landscape',('1.,1.93)','1.,(Vale.Isles.HALF_DECK+.6)/2.33)'))
edit('match',('func open_space(p,radius):','''func arrival_position(a,origin):
 # Test the curtain from the destination side, independently of the old location.
 var probe={id=a.id,k=a.k,t=a.t,r=a.r,p=origin}
 for ring in 7:
  var count=maxi(1,ring*8)
  for i in count:
   var q=origin+Vector2.from_angle(i*TAU/count)*ring*.85
   if Fort.constrain(self,probe,q).is_equal_approx(q) and open_space(q,a.r,a.id): return q
 return origin

func open_space(p,radius,exclude=-1):'''),('if b.hp>0 and b.p.distance_to(p)<b.r+radius+.4','if b.id!=exclude and b.hp>0 and b.p.distance_to(p)<b.r+radius+.4'),('  a.p=Fort.point(a.t,76.5','  var arrival=Fort.point(a.t,76.5'),('else a.home\n  a.goal=a.p','else a.home\n  a.p=arrival_position(a,arrival)\n  a.goal=a.p'),(' if blocked_step and not navigation.routes.has(a.id) and before.distance_squared_to(p)>1.:',''' if blocked_step and before==a.p and navigation.routes.has(a.id) and Vale.Isles.walkable(waypoint):
  # Slide around the corner of a shore cell without skipping a movement tick.
  var stride=(waypoint-before).limit_length(speed*dt)
  for angle in [PI/4.,-PI/4.,PI/2.,-PI/2.]:
   var side=before+stride.rotated(angle)
   if not Vale.Isles.walkable(side): continue
   direct_step(a,side,dt,speed)
   if a.p!=before: break
 if blocked_step and not navigation.routes.has(a.id) and before.distance_squared_to(p)>1.:'''),('  tick_unit(a,dt)\n  # Includes','''  tick_unit(a,dt)
  if a.id<Roster.SIZE and a.role!=Roster.KING and a.hp>0: separate_hero(a)
  # Includes'''),('func update_economy():','''# Also resolve contact when both actors have stopped to attack.
func separate_hero(a):
 for i in positions.size():
  var radius:float=a.r+radii[i]
  if a.p.distance_squared_to(positions[i])>=radius*radius: continue
  var b=bodies[i]
  if b.id==a.id or b.hp<=0 or (b.id>=Roster.SIZE and b.k!="siege"): continue
  var away=b.p.direction_to(a.p)
  if away==Vector2.ZERO: away=Vector2.RIGHT if a.id<b.id else Vector2.LEFT
  var q=Fort.constrain(self,a,clamp_map(b.p+away*(radius+.02)))
  if Vale.Isles.walkable(q) and not overlaps_solid(a,q) and q.distance_squared_to(b.p)>a.p.distance_squared_to(b.p): a.p=q

func update_economy():'''),('Vector2(24*(1-2*a.t),0)','Vector2(24*(1-2*a.t),(a.role-1)*2.5)'),(' var enemy = null\n var best = 999.', ''' # Finish the approach instead of stopping in lane for a ranged duel.
 if plan.hunting and a.p.distance_to(Dragon.DEN)>Dragon.RADIUS: return null
 var enemy = null
 var best = 999.'''),(' var before=enemy.hp\n if a.k=="wizard"', ''' if a.k=="shooter":
  var height=1.3 if enemy.id<Roster.SIZE else .95
  if enemy.k=="whelp": height=Dragon.height(enemy,clock)
  elif enemy.k=="dragon": height=2.45
  elif enemy.k=="shooter": height+=enemy.lift-.53*enemy.duck
  a.aim=Vector3(dir.x,height-Shooter.eye(a),dir.y).normalized()
  Shooter.trigger(self,a)
  return
 var before=enemy.hp
 if a.k=="wizard"'''),(' if a.k=="shooter" and before>0: Shooter.impact(self,a,enemy,before,false)\n',''),(' if a.k=="shooter": a.wait=.30 if enemy.id<Roster.SIZE else .45\n',''),('func govern(t):','var fallback_archer=[false,false]\n\nfunc govern(t):'))
edit('resurrection',(' b.p=b.home\n b.goal=b.home',' b.p=sim.arrival_position(b,b.home)\n b.goal=b.p'))
edit('bots',(' a.scope=false\n a.goal=a.p',''' a.scope=false
 if a.role==Roster.SHOOTER:
  a.stance=0
  if not human and a.weapon>=2: sim.Shooter.equip(a,a.previous if a.previous<2 else 0)
 a.goal=a.p'''),(' var troop=choose_troop(sim,t,race,wave)\n if troop>=0: Production.order(sim,king,troop,Vector2.ZERO)',''' var troop=choose_troop(sim,t,race,wave)
 if troop>=0:
  Production.order(sim,king,troop,Vector2.ZERO)
 elif Production.affordable(money,Production.ARCHER):
  # Count successful fallback orders, since eligible waves are always even.
  troop=Production.ARCHER if sim.fallback_archer[t] else Production.SOLDIER
  if Production.order(sim,king,troop,Vector2.ZERO): sim.fallback_archer[t]=not sim.fallback_archer[t]'''),(' # Preserve the fallback budget of one archer, including on infantry waves.\n if Production.affordable(sim.banks[t],Production.ARCHER): return Production.ARCHER if wave%2 else Production.SOLDIER\n',''))
