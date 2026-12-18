extends RefCounted
const Roster=preload("res://sim/roster.gd")

# Same north-up coordinates and extents as the visibility texture.
const Vale=preload("res://sim/vale.gd")
const EXTENT=Vale.EXTENT
const INK=Color("091622")
const GOLD=Color("eac17b")
const PAPER=Color("fff4d9")
const MUTED=Color("afc5c5")
const STONE=Color("c1c5db")
const WATER=Color("59c6ff")
const TREES=Color("8ccd7a")
const ORE=Color("ffd263")
const GUARD=Color("e7a1ff")
const RESOURCE_COLORS=preload("res://hud/hud_icons.gd").SITE_COLORS
var expanded=false
var terrain: ImageTexture
var bounds=Rect2()
var panel=Rect2()
var scale=1.
var hud
var game
var hover_text=""
var hover_distance=INF
var sail_key=Vector4i()
var passage=PackedVector2Array()
var sailing_metres=0.

func _init(owner):
 hud=owner
 terrain=make_terrain()

func make_terrain():
 Vale.Isles.bake()
 var img=Image.create(int(EXTENT.x),int(EXTENT.y),false,Image.FORMAT_RGB8)
 var noise=FastNoiseLite.new()
 noise.frequency=.048
 var depth=Vale.Isles.shallows()
 var trails=Vale.Roads.bake()
 var palette=[Color("16394f"),Color("486747"),Color("356256"),Color("775744"),Color("536b46"),Color("526b48"),Color("857744"),Color.BLACK,Color("c8a76d")]
 for y in img.get_height():
  for x in img.get_width():
   var index=roundi(Vale.Isles.surface.get_pixel(x,y).r*255.)
   var c=palette[index]
   var p=Vector2(x,y)-EXTENT*.5
   if index==0:
    c=c.lerp(Color("62c7bc"),depth.get_pixel(x,y).r*.78)
   elif index==1:
    if Vale.submerged(p): c=WATER
    if p.distance_to(Vector2(0,-58))<19.: c=STONE
   if index in [1,2,3,4,5,6]: c=c.lerp(Color("ddbc83"),trails.get_pixel(x,y).r*.71)
   img.set_pixel(x,y,c.lightened(noise.get_noise_2d(x,y)*.15))
 return ImageTexture.create_from_image(img)

func layout():
 var s=hud.size
 if hud.focused() and not expanded:
  # Binary fraction keeps projected metre coordinates reversible at the screen edge.
  scale=10./64.
  bounds=Rect2(Vector2(s.x-18-EXTENT.x*scale,18),EXTENT*scale)
  panel=bounds.grow(3)
  return
 scale=186./EXTENT.y
 if expanded:
  scale=minf((s.x-390.)/EXTENT.x,(s.y-234.)/EXTENT.y)
  panel=Rect2((s-Vector2(EXTENT.x*scale+292,EXTENT.y*scale+130))*.5,Vector2(EXTENT.x*scale+292,EXTENT.y*scale+130))
  bounds=Rect2(panel.position+Vector2(24,70),EXTENT*scale)
 else:
  panel=Rect2(s.x-358,18,338,235)
  bounds=Rect2(panel.position+Vector2((panel.size.x-EXTENT.x*scale)*.5,42),EXTENT*scale)

func project(p):
 return bounds.get_center()+p*scale

func unproject(pixel):
 return (pixel-bounds.get_center())/scale

func poly(p,coords,c,s=1.):
 var points=PackedVector2Array()
 for i in range(0,coords.size(),2):
  points.append(p+Vector2(coords[i],coords[i+1])*s)
 hud.draw_colored_polygon(points,c)

func disc(p,r,c):
 hud.icons.stamp(hud,"dot" if r<4. else "disc",p,c,r*4./3.)

func ring(p,r,c,w=1.):
 hud.icons.ring(hud,p,r,c,w)

func line(p,q,c,w=1.):
 hud.draw_line(p,q,c,w,true)

func tag(p,text):
 if not expanded and not (hud.focused() and hud.hovered(bounds)): return
 var d=p.distance_to(hud.pointer)
 if d<(18 if expanded else 7) and d<hover_distance:
  hover_text=text
  hover_distance=d

func resource(p,i,s):
 hud.icons.stamp(hud,"site"+str(i),p,Color.WHITE,12.*s)

func castle(p,c,s):
 disc(p,11*s,INK)
 ring(p,10.5*s,c,1.6)
 poly(p,[-7,-5,-4,-5,-4,-2,-2,-2,-2,-7,2,-7,2,-2,4,-2,4,-5,7,-5,6,6,2,6,2,2,-2,2,-2,6,-6,6],c,s)

func champion(p,c,role,s):
 disc(p,7*s,INK)
 if role==3:
  ring(p,7*s,c,1.6)
  poly(p,[-5,-3,-2,0,0,-5,2,0,5,-3,4,4,-4,4],GOLD,s)
 else:
  ring(p,7*s,c,2.)
  match role:
   0:
    line(p+Vector2(-5,5),p+Vector2(5,-5),c,2.7)
    line(p+Vector2(-5,-1),p+Vector2(1,5),c,2.)
   1:
    ring(p,4.5,c,1.4)
    for j in 4:
     var d=Vector2.from_angle(j*PI*.5)
     line(p+d*2.5,p+d*7,c,1.6)
   2:
    poly(p,[0,-8,2,-2,7,0,2,2,0,8,-2,2,-7,0,-2,-2],c)

func view(a):
 var world=game.world
 if game.eagle or Roster.click_hero(a.role):
  var footprint=PackedVector2Array()
  for pixel in [Vector2.ZERO,Vector2(hud.size.x,0),hud.size,Vector2(0,hud.size.y)]:
   footprint.append(project(world.point(pixel)))
  var clip=PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),bounds.end,Vector2(bounds.position.x,bounds.end.y)])
  for poly in Geometry2D.intersect_polygons(footprint,clip):
   hud.draw_colored_polygon(poly,Color("fff9db0d"))
   poly.append(poly[0])
   hud.draw_polyline(poly,Color("fffae2ad"),1.45,true)
 elif a.role==Roster.KING:
  var corner1=world.point(Vector2.ZERO)
  var corner2=world.point(hud.size)
  var box=Rect2(project(corner1),project(corner2)-project(corner1)).abs().intersection(bounds)
  hud.draw_rect(box,Color("fff9db0d"))
  hud.draw_rect(box,Color("fffae2ad"),false,1.45,true)
  for p in [box.position,box.end,Vector2(box.end.x,box.position.y),Vector2(box.position.x,box.end.y)]:
   var d=(box.get_center()-p).sign()
   line(p,p+Vector2(d.x*8,0),PAPER,2)
   line(p,p+Vector2(0,d.y*8),PAPER,2)
 else:
  var p=project(a.p)
  var fov=atan(tan(deg_to_rad(world.cam.fov)*.5)*hud.size.aspect())
  var forward=Vector2(-sin(game.yaw),-cos(game.yaw))
  var fan=PackedVector2Array([p])
  for j in 25:
   var dir=forward.rotated(lerpf(-fov,fov,j/24.))
   var reach=scale*(23 if a.scope else 14)
   for axis in 2:
    if absf(dir[axis])>.0001:
     var edge=bounds.end[axis] if dir[axis]>0 else bounds.position[axis]
     reach=minf(reach,(edge-p[axis])/dir[axis])
   fan.append(p+dir*reach)
  hud.draw_colored_polygon(fan,Color("fff7b934"))
  line(p,fan[1],Color("fff9d67a"))
  line(p,fan[-1],Color("fff9d67a"))

func revealed(b,team):
 return b.t==team or b.k=="palace" or b.k in game.sim.SITES or (game.world.sight.detects(b) if team==game.world.sight_team else game.sim.visible_to(b,team))

var filter_index=-1
var preview_grid
var route_key=Vector2i(-1,-1)
var route=PackedVector2Array()
var distance_m=0
var preview_active=false
var pinned_id=-1

func filter_row(i):
 return Rect2(bounds.end.x+26,bounds.position.y+390+32*i,214,30)

func clear_rect():
 return Rect2(bounds.end.x+139,bounds.position.y+356,101,29)

func close_rect():
 return Rect2(panel.end.x-125,panel.position.y+18,106,37)

func dismiss_at(p):
 # The frame and legends are safe places to read and hover.
 if expanded: return close_rect().has_point(p) or not panel.has_point(p)
 return panel.has_point(p) and not bounds.has_point(p)

func toggle_filter(cursor):
 if not expanded or water_view or game.placement==game.Cmd.SAIL: return false
 if filter_index>=0 and clear_rect().has_point(cursor):
  filter_index=-1
  pinned_id=-1
  return true
 for i in 4:
  if filter_row(i).has_point(cursor):
   pinned_id=-1
   filter_index=-1 if filter_index==i else i
   return true
 return false

func pin_site(cursor):
 var site=site_at(cursor)
 pinned_id=site.id if site and site.id!=pinned_id else -1

func site_at(cursor):
 if not expanded or not bounds.has_point(cursor): return null
 if water_view: return spring_at(cursor)
 var closest=null
 var best=INF
 for b in hud.game.sim.u.values():
  if b.k not in hud.game.sim.SITES or b.hp<=0: continue
  if filter_index>=0 and b.k!=hud.game.sim.SITES[filter_index]: continue
  var d=cursor.distance_to(project(b.p))
  if d>(12. if b.rich else 7.): continue
  if d<best:
   best=d
   closest=b
 return closest

# A strategic estimate uses public terrain only. Never query a host's
# live collision grid for previews because it contains hidden structures.
func supply_route(sim,team,site):
 var key=Vector2i(team,site.id)
 if key==route_key: return
 route_key=key
 var nav=sim.navigation
 if not preview_grid: preview_grid=nav.terrain_grid(sim,.6,0)
 var home=sim.Fort.point(team,sim.Fort.MUSTER)
 var start=nav.nearest(preview_grid,home,site.p)
 var end=nav.nearest(preview_grid,site.p,home)
 route.clear()
 distance_m=0
 if start==null or end==null: return
 route=nav.corners(preview_grid,preview_grid.get_id_path(start,end))
 var length=0.
 for i in range(1,route.size()): length+=route[i].distance_to(route[i-1])
 distance_m=roundi(length)

func plot_route(sim,a,site):
 supply_route(sim,a.t,site)
 if route.is_empty(): return
 for i in range(1,route.size()):
  var start=project(route[i-1])
  var end=project(route[i])
  line(start,end,Color("071622da"),5.)
  hud.draw_dashed_line(start,end,Color("98ffe4"),2.5,5.)
 var origin=project(route[0])
 disc(origin,5,INK)
 disc(origin,3,PAPER)

func crossings():
 var cursor=hud.pointer
 var best=10.
 var name=""
 for span in Vale.Isles.SPANS:
  var start=project(Vector2(span[2],span[3]))
  var end=project(Vector2(span[4],span[5]))
  var gap=Geometry2D.get_closest_point_to_segment(cursor,start,end).distance_to(cursor)
  var active=expanded and gap<best
  if active:
   best=gap
   name=Vale.Isles.NAMES[span[0]]+"   ↔   "+Vale.Isles.NAMES[span[1]]+"   ·   %d m"%roundi(start.distance_to(end)/scale)
  var tint=GOLD if active else Color("d9bd90a8")
  line(start,end,Color("18242dbb"),7 if expanded else 2.8)
  line(start,end,tint,4 if expanded else 1.4)
  if expanded:
   for tip in [start,end]:
    disc(tip,4.5,INK)
    disc(tip,2.6,tint)
 if name!="": hover_text=name+"   ·   Bridge"

func fleet_target(a):
 if a.role!=Roster.KING or game.placement!=game.Cmd.SAIL or water_view: return
 var cursor=hud.pointer
 if not bounds.has_point(cursor): return
 var navy=game.sim.navy
 var ships=navy.fleet(game.sim,a.t)
 if ships.is_empty(): return
 var ship=ships[0]
 var from=Vector2i((ship.p/navy.CELL).round())
 var cell=navy.destination(game.sim.clamp_map(unproject(cursor)))
 var end=project(Vector2(cell)*navy.CELL)
 var key=Vector4i(from.x,from.y,cell.x,cell.y)
 if key!=sail_key:
  sail_key=key
  passage=navy.passage(ship,cell)
  sailing_metres=0.
  for i in range(1,passage.size()): sailing_metres+=passage[i-1].distance_to(passage[i])
 for i in range(1,passage.size()):
  var start=project(passage[i-1])
  var next=project(passage[i])
  line(start,next,INK,4.)
  line(start,next,WATER,2.)
 hud.draw_dashed_line(cursor,end,WATER,1.7,4.)
 disc(end,14,INK)
 ring(end,14,GOLD,1.5)
 hud.glyph("anchor",end.x,end.y,GOLD,.87)
 var seconds=ceili(sailing_metres/game.sim.STATS[ship.k][1])
 hover_text="Lead ship   ·   %d m   ·   ~%d s"%[roundi(sailing_metres),seconds] if not passage.is_empty() else "No sea route"

func draw_units(a):
 var sim=game.sim
 var sailing=expanded and game.placement==game.Cmd.SAIL
 var s=.85 if expanded else (.35 if hud.focused() else .43)
 var sites=[]
 var actors=[]
 var forts=[]
 var heroes=[]
 for b in sim.u.values():
  if b.k=="palace":
   forts.append(b)
   continue
  if b.hp<=0: continue
  if b.k in sim.SITES:
   if not sailing: sites.append(b)
   continue
  if not revealed(b,a.t): continue
  if b.id<Roster.SIZE: heroes.append(b)
  else: actors.append(b)
 hud.draw_texture_rect(game.world.fog_texture,bounds,false,Color(1,1,1,.77))
 crossings()
 if expanded:
  for region in [0,3,4,5]:
   var pos=project({0:Vector2(162,124),3:Vector2(-439,-55),4:Vector2(62,-347),5:Vector2(-411,-275)}[region])
   hud.label(pos.x,pos.y,Vale.Isles.NAMES[region].to_upper(),14,Color("ebdfbf"),hud.bold,true)
 view(a)
 for id in [1,5]:
  var owner=sim.u[id]
  if owner.haven_until>sim.clock and (owner.t==a.t or game.world.in_sight(owner.haven)):
   ring(project(owner.haven),scale*sim.Shooter.RADIUS,hud.TEAMS[owner.t],2.)
 var assigned={}
 if a.role==3 and not sailing:
  for unit in sim.u.values():
   if unit.k!="villager" or unit.t!=a.t or unit.hp<=0 or not sim.u.has(unit.job): continue
   assigned[unit.job]=assigned.get(unit.job,0)+1
   if expanded and unit.cargo>0:
    hud.draw_dashed_line(project(unit.p),project(unit.drop),GOLD,2.,5.)
   elif expanded and unit.p.distance_to(sim.u[unit.job].p)>Vale.GATHER_RANGE:
    hud.draw_dashed_line(project(unit.p),project(sim.u[unit.job].p),Color("90f2dfca"),1.5,5.)
 if expanded and a.role==Roster.SHOOTER:
  for site in sites:
   if sim.Gear.cache(site) and a.get("caches",{}).get(site.id,0.)<=sim.clock:
    var point=project(site.p)+Vector2(12,-11)
    hud.draw_circle(point,8,hud.BASE)
    hud.glyph("bag",point.x,point.y,hud.TEAMS[0],.57)
 var picked=site_at(hud.pointer) if game.placement<0 else null
 preview_active=picked!=null
 if not picked and expanded and game.placement<0 and pinned_id>=0:
  picked=sim.u.get(pinned_id)
  if picked and picked.hp<=0: picked=null
  preview_active=picked!=null
 if picked: plot_route(sim,a,picked)
 # Keep the compact map focused on objectives. Reveal ordinary timber
 # around the cursor on the full map and retain every assigned site.
 for b in sites:
  var filtered=expanded and filter_index>=0
  if filtered and b.k!=sim.SITES[filter_index]: continue
  var ordinary=not filtered and not b.rich and not assigned.has(b.id) and b.k!="water"
  if ordinary and not expanded: continue
  var p=project(b.p)
  if ordinary and b.k=="tree" and p.distance_to(hud.pointer)>48.: continue
  var i=sim.SITES.find(b.k)
  var known=assigned.has(b.id) or game.world.in_sight(b.p)
  var empty=known and b.stock==0
  if not expanded and hud.focused():
   disc(p,4.7 if b.rich else 3.,INK)
   if b.rich:
    ring(p,4.2,GOLD,1.2)
    if b.claim_end>sim.clock: ring(p,5.8,hud.TEAMS[b.owner],1.4)
   if empty:
    ring(p,3.,hud.TEAMS[1],1.5)
    line(p-Vector2(2,0),p+Vector2(2,0),hud.TEAMS[1],1.)
   elif b.rich: hud.diamond(p.x,p.y,2.7,RESOURCE_COLORS[i])
   else: disc(p,1.9,RESOURCE_COLORS[i])
   if hud.hovered(bounds) and p.distance_squared_to(hud.pointer)<36.:
    var label=Vale.RESOURCES[i].capitalize()
    if b.rich: label="Rich "+label.to_lower()
    if empty: label+="   ·   Depleted"
    elif known: label+="   ·   %d left"%b.stock
    if b.claim_end>sim.clock: label+="   ·   "+Roster.TEAMS[b.owner]
    tag(p,label)
  else:
   if b.rich:
    disc(p,12*s,INK)
    ring(p,10.5*s,GOLD,1.9)
    if b.claim_end>sim.clock: ring(p,13*s,hud.TEAMS[b.owner],2.)
    if known and Vale.guarded(sim,b): hud.diamond(p.x+8*s,p.y-8*s,4*s,GUARD)
   elif expanded and i!=1:
    disc(p,6,Color("041c2566"))
    ring(p,7,Color(RESOURCE_COLORS[i],.53))
   if empty:
    ring(p,6*s,hud.TEAMS[1],1.5)
    if expanded and a.role==3:
     var seconds=ceili(maxf(0.,b.ready_at-sim.clock))
     hud.box(p.x-14,p.y+11,28,16,INK)
     hud.label(p.x,p.y+23,"%ds"%seconds,11,hud.TEAMS[1],hud.bold,true)
    hud.draw_arc(p,6*s,-PI/2,TAU*clampf(1.-(b.ready_at-sim.clock)/Vale.REST,0.,1.)-PI/2,24,WATER,2.)
   else: resource(p,i,s*(.85 if i==1 else 1.))
  if assigned.has(b.id):
   var marker=13*s if b.rich else 9*s
   if not expanded and hud.focused(): marker=7.5 if b.rich else 4.5
   ring(p,marker,Color("70ffed"),1.5)
  if b==picked:
   var caption=Vale.description(sim,b,a.t,assigned.get(b.id,0),known)
   if b.rich and b.k=="water":
    if b.claim_end>sim.clock:
     caption+="   ·   %s %ds"%[Roster.TEAMS[b.owner],ceili(b.claim_end-sim.clock)]
    else:
     var gain=sim.Pop.spring_bonus(sim,a.t)
     caption+=("   ·   +%d capacity"%gain if gain else "   ·   Backup supply")
   hover_text=caption
   hover_distance=0.
 if picked:
  var pin=project(picked.p)
  ring(pin,15,PAPER,2.)
  if picked.id==pinned_id:
   disc(pin+Vector2(14,-14),10,INK)
   hud.glyph("flag",pin.x+14,pin.y-14,GOLD,.64)

 if hover_text!="": hover_distance=0.
 if a.hp>0 and not Roster.mouse_look(a.role) and a.goal.distance_to(a.p)>1. and a.target==-1:
  var destination=project(a.goal)
  hud.draw_dashed_line(project(a.p),destination,Color("ffe6a3dd"),1.7,5.)
  ring(destination,5*s,GOLD,2)
 if a.role==3:
  var crown=sim.crowns[a.t]
  var marked=[]
  for i in range(1,4):
   if game.army!=0 and game.army!=i: continue
   var dest=crown.orders[i]
   if dest in marked: continue
   marked.append(dest)
   var pt=project(dest)
   if crown.guard[i]: ring(pt,7*scale,Color("8be8e6b0"),1.5)
   line(pt,pt+Vector2(0,-14*s),PAPER,2)
   poly(pt,[0,-15,10,-11,0,-8],GOLD,s)
   tag(pt,"Guard" if crown.guard[i] else "Advance")
 var den=project(sim.Dragon.DEN)
 var raid=sim.raid
 var ready=sim.Dragon.awake(sim)
 var fire=sim.Dragon.FIRE if ready else Color("d6ae88")
 var wait=ceili(maxf(0.,raid.opens-sim.clock))
 var status="Veyra   ·   Awake" if ready else "Veyra   ·   %02d:%02d"%[int(wait/60),wait%60]
 if raid.until>sim.clock: status="Scale   ·   "+Roster.TEAMS[raid.owner]
 disc(den,12*s,INK)
 ring(den,12*s,fire,1.6)
 poly(den,[-10,-6,-3,-3,0,-7,3,-3,10,-6,6,2,3,1,0,8,-3,1,-6,2],fire,s)
 if expanded and not sailing:
  ring(den,sim.Dragon.RADIUS*scale,Color(fire,.42),1.5)
  hud.box(den.x-82,den.y-48,164,24,INK)
  hud.label(den.x,den.y-31,status,15,fire,hud.bold,true)
 tag(den,"Dragon   ·   Hoard and 5 min of team armor")
 var shrine=sim.shrine
 var center=project(shrine.p)
 var color=GOLD if shrine.owner<0 else hud.TEAMS[shrine.owner]
 if shrine.contested: color=Color("ffac61")
 if sim.shrine_open():
  var radius=maxf(6.,sim.SHRINE_RADIUS*scale)
  ring(center,radius,color,2.)
  ring(center,radius+3.+sin(sim.clock*4.)*2.,Color(color,.48))
 hud.diamond(center.x,center.y,10*s,INK)
 hud.diamond(center.x,center.y,8*s,color)
 hud.diamond(center.x,center.y,5*s,INK)
 hud.diamond(center.x,center.y,2*s,color)
 tag(center,"Shrine   ·   Hold for 4 seconds")
 if expanded and not sailing:
  var y=center.y+(-8.5 if shrine.p.y<0 else 8.5)*scale
  var caption_x=center.x+155.
  line(center,Vector2(caption_x-72,y),Color(color,.46),1.)
  hud.box(caption_x-72,y-13,144,27,INK)
  hud.label(caption_x,y+5,"Shrine   ·   "+("Open" if sim.shrine_open() else ("Held" if shrine.owner>=0 else "%ds"%ceili(shrine.opens-sim.clock))),15,color,hud.bold,true)
 # Compact-map troop dots are only a few pixels wide. Coalesce dots
 # that cover the same pixel, preserving team and selection indicators.
 var dots={}
 for b in actors:
  if b.k=="dragon" or (sailing and b.t==2): continue
  if not expanded and a.role!=Roster.KING and hud.focused() and b.t==a.t and b.k in ["villager","farm","wall"]: continue
  var p=project(b.p)
  var c=hud.TEAMS[b.t]
  var selected=a.role==3 and game.squad_ui.ids.has(b.id)
  if not expanded and b.k in ["soldier","archer","scout","cavalry","villager"]:
   var pixel=Vector3i(roundi(p.x),roundi(p.y),b.t+3*int(selected))
   if dots.has(pixel): continue
   dots[pixel]=true
  if selected: ring(p,6*s,GOLD,1.4)
  if b.k in ["transport","warship"]:
   if b.t==a.t and a.role==Roster.KING and b.goal.distance_to(b.p)>3. and expanded and not sailing:
    var end=project(b.goal)
    hud.draw_dashed_line(p,end,Color("7ae1dc99"),1.5,5.)
    ring(end,5,WATER,1.5)
   poly(p,[-10,-3,10,-3,5,5,-5,5],INK,s)
   poly(p,[-8,-2,8,-2,4,4,-4,4],c,s)
   poly(p,[-1,-12,-1,-4,7,-4],GOLD if b.k=="warship" else PAPER,s)
   if expanded:
    var cargo=""
    if b.t==a.t and b.k=="transport":
     cargo="   ·   Siege" if b.get("heavy",false) else "   ·   %d aboard"%b.aboard
    tag(p,b.k.capitalize()+cargo)
   continue
  if b.k=="farm":
   disc(p,8*s,INK)
   ring(p,7*s,c,1.5)
   for dx in [-3,0,3]:
    line(p+Vector2(dx,3)*s,p+Vector2(dx,-3)*s,GOLD,1.6)
   if expanded: tag(p,"Farm   ·   %d grain   ·   %d assigned"%[b.crop,assigned.get(b.id,0)])
   continue
  if b.k=="siege":
   hud.diamond(p.x,p.y,10*s,INK)
   hud.diamond(p.x,p.y,8*s,GOLD)
   hud.diamond(p.x,p.y,6*s,c)
   var bonus=sim.Fort.bonus_percent(b,sim.clock)
   tag(p,"Siege"+"   ·   %d / %d HP"%[ceili(b.hp),b.cap]+("   ·   Next keep hit +%d%%"%bonus if bonus else ""))
   continue
  if b.k=="rampart":
   var end=Vector2.from_angle(-b.face)*maxf(1.,scale*1.8)
   line(p-end,p+end,c,2.)
   continue
  if b.k in sim.BASES:
   hud.box(p.x-5*s,p.y-5*s,10*s,10*s,INK)
   hud.box(p.x-3*s,p.y-3*s,6*s,6*s,c)
  elif b.t==2:
   hud.diamond(p.x,p.y,4.5*s,INK)
   hud.diamond(p.x,p.y,3*s,GUARD)
  elif b.k=="wall":
   disc(p,1.7*scale,Color("313643"))
   ring(p,1.7*scale,c)
  else:
   var r=4.2 if b.k=="siege" else 2.6
   disc(p,(r+1)*s,INK)
   disc(p,r*s,c)
  if not expanded: continue
  if b.has("camp"):
   tag(p,sim.Guardians.NAMES[b.kind]+"   ·   %d/%d HP"%[ceili(b.hp),b.cap])
   continue
  tag(p,sim.Kingdoms.name_of(b.k,sim.crowns[b.t].race) if b.t<2 else b.k.capitalize())
 for b in forts:
  var p=project(b.p)
  if expanded:
   var name_pos=p+Vector2(0,-maxf(26.,scale*8.4))
   hud.box(name_pos.x-48,name_pos.y-12,96,24,Color("07151ccd"))
   hud.label(name_pos.x,name_pos.y+5,["T I D E","E M B E R"][b.t],14,hud.TEAMS[b.t],hud.bold,true)
  if b.hp>0:
   castle(p,hud.TEAMS[b.t],s if expanded else (.72 if hud.focused() else .88))
   if b.hit>0: ring(p,14*s,Color.WHITE,2)
  else:
   for j in [-1,1]: line(p+Vector2(-6,j*6),p+Vector2(6,-j*6),Color("ffc6a1"),3.)
  tag(p,Roster.TEAMS[b.t]+(" palace" if b.hp>0 else " ruins"))
 for b in heroes:
  if b.id==a.id: continue
  var p=project(b.p)
  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t: ring(p,10*s,GOLD,2.)
  champion(p,hud.TEAMS[b.t],b.role,s if expanded else .96)
  tag(p,Roster.TEAMS[b.t]+" "+hud.role_names[b.role])
 if a.hp>0:
  var p=project(a.p)
  var angle=a.face if not Roster.mouse_look(a.role) else game.yaw+PI
  var dir=Vector2(sin(angle),cos(angle))
  var side=dir.orthogonal()
  if not expanded: s=.67
  ring(p,(12.+sin(game.elapsed*4)*1.35)*s,Color("fff7c9ed"),1.8)
  disc(p,10*s,INK)
  for layer in 2:
   var k=1.4 if layer==0 else 1.1
   hud.draw_colored_polygon(PackedVector2Array([p+dir*10*s*k,p+(-dir*6+side*6)*s*k,p-dir*3*s*k,p+(-dir*6-side*6)*s*k]),INK if layer==0 else Color.WHITE)
  tag(p,"You")
 if game.marker>0:
  ring(project(game.last_target),6+game.marker*14,GOLD,2.)

func rally_flags(a):
 var sim=game.sim
 for caller in sim.rallies[a.t]:
  var order=sim.rallies[a.t][caller]
  var left=order.ends-sim.clock
  if left<=0: continue
  var p=project(order.p)
  var s=1. if expanded else .62
  if expanded and water_view:
   for site in springs():
    if order.p.distance_to(site.p)<4.:
     p.y-=22
     break
  var pulse=fmod(left,1.)
  var color=GOLD if caller==a.id else hud.TEAMS[a.t]
  ring(p,(10+12*(1.-pulse))*s,Color(color,pulse),2.)
  disc(p,5*s,INK)
  disc(p,3*s,color)
  var tip=p+Vector2.UP*26*s
  line(p,tip,INK,5*s)
  line(p,tip,color,2*s)
  poly(tip,[-1,-1,22,5,-1,15],INK,s)
  poly(tip,[1,1,17,5,1,12],color,s)
  if not expanded: continue
  if order.helper>=0:
   var b=sim.u[order.helper]
   var start=project(b.p)
   var dir=start.direction_to(p)
   for i in range(12,int(start.distance_to(p))-8,12):
    line(start+dir*i,start+dir*(i+6),Color(color,.78),2)
  var txt=hud.role_names[Roster.role(caller)]+"   ·   %ds"%ceili(left)
  var x=clampf(p.x,bounds.position.x+73,bounds.end.x-73)
  var y=p.y-54 if p.y>bounds.position.y+60 else p.y+13
  hud.box(x-71,y,142,25,INK)
  hud.label(x,y+18,txt,15,color,hud.bold,true)

func draw_legend(a,plan):
 var x=bounds.end.x+28
 var y=bounds.position.y
 var sim=game.sim
 var f=sim.crowns[a.t].fort
 var guide=hud.Guide
 hud.gradient(Rect2(x-8,y,228,168),hud.PANEL,hud.BASE)
 if f.ready:
  hud.label(x+3,y+24,"ASSAULT READY",14,Color("7aeac0"),hud.bold)
  hud.glyph("siege",x+15,y+54,GOLD,.86)
  hud.label(x+36,y+60,"Destroy the keep",16,PAPER,hud.bold)
  hud.label(x+36,y+82,"Escort siege engines",14,MUTED)
  hud.glyph("flag",x+15,y+113,GOLD,.86)
  hud.label(x+36,y+119,"Or defeat the King",16,PAPER,hud.bold)
  hud.label(x+3,y+146,"Break gate, then clear guards",14,MUTED)
 else:
  hud.label(x+3,y+23,"CASTLE ASSAULT",14,GOLD,hud.bold)
  hud.label(x+169,y+23,"%d / 4"%plan.fractions.count(1.),14,PAPER,hud.bold)
  for i in 4:
   var cy=y+47+i*31
   var done=plan.fractions[i]>=1.
   var tint=Color("7aeac0") if done else (GOLD if i==plan.focus else MUTED)
   if i==plan.focus: hud.draw_rect(Rect2(x-5,cy-14,222,29),Color(GOLD,.10))
   hud.glyph("check" if done else guide.ICONS[i],x+12,cy,tint,.74)
   hud.label(x+32,cy+5,guide.LABELS[i],15,tint,hud.bold)
   hud.label(x+171,cy+5,plan.counts[i],14,tint,hud.bold,true)
   hud.box(x+32,cy+11,174,2,hud.LINE)
   if plan.fractions[i]>0: hud.box(x+32,cy+11,174*plan.fractions[i],2,tint)
   if Rect2(x-5,cy-14,222,29).has_point(hud.pointer):
    hover_text=guide.detail(sim,a,i)
 for i in 2:
  var c=hud.TEAMS[i]
  castle(Vector2(x+12+i*110,y+194),c,1.)
  hud.label(x+32+i*110,y+200,"Allies" if a.t==i else "Enemy",15,c,hud.bold)
 for i in 4:
  var p=Vector2(x+12+110*(i%2),y+230+32*floori(i/2.))
  champion(p,hud.TEAMS[a.t],i,1.14)
  hud.label(p.x+19,p.y+5,hud.role_names[i],15,PAPER)
 hud.diamond(x+12,y+295,6,GUARD)
 hud.label(x+31,y+300,"Guardian",15,PAPER)
 hud.box(x+7,y+322,10,10,hud.TEAMS[a.t])
 disc(Vector2(x+122,y+327),5,hud.TEAMS[a.t])
 hud.label(x+31,y+332,"Building",15,PAPER)
 hud.label(x+141,y+332,"Troop",15,PAPER)
 if game.placement==game.Cmd.SAIL:
  hud.label(x,y+378,"FLEET",14,GOLD,hud.bold)
  for i in 4:
   var cy=y+405+33*i
   hud.glyph(["sail","anchor","transport","siege"][i],x+13,cy,WATER,.82)
   hud.label(x+36,cy+6,["Lead ship route","Click land for coast","K    Board or land","One engine per hull"][i],15,PAPER)
  return
 hud.label(x,y+378,"RESOURCES",15,GOLD,hud.bold)
 if filter_index>=0:
  var reset=clear_rect()
  hud.finish.face(hud,reset,reset.has_point(hud.pointer))
  hud.label(reset.get_center().x,y+376,"Clear filter",15,PAPER,hud.bold,true)
 else: hud.label(x+121,y+378,"Click to filter",14,MUTED,hud.bold)
 for i in 4:
  var row=filter_row(i)
  var chosen=filter_index==i
  hud.finish.face(hud,row,row.has_point(hud.pointer),chosen)
  if chosen: hud.glyph("check",x+191,row.get_center().y,GOLD,.7)
  resource(Vector2(x+13,y+405+i*32),i,1.35)
  hud.label(x+39,y+411+i*32,Vale.RESOURCES[i],17,PAPER)
 ring(Vector2(x+13,y+533),10,GOLD,2)
 hud.label(x+39,y+539,"Rich site   +6 yield",16,GOLD)
 hud.diamond(x+13,y+562,6,GUARD)
 hud.label(x+39,y+568,"Clear guards first",15,MUTED)

# Water overlay shares projection, fog and controls with the battlefield.
var water_view=false

func switch_rect():
 return Rect2(panel.end.x-274,panel.position.y+18,136,37)

func spring_row(i):
 return Rect2(bounds.end.x+15,bounds.position.y+137+25*i,238,24)

func springs():
 var out=[]
 for b in hud.game.sim.u.values():
  if b.k=="water" and b.rich and b.hp>0: out.append(b)
 out.sort_custom(func(a,b): return a.p.y<b.p.y)
 return out

var spring_sources=PackedVector2Array()
var spring_pins=PackedVector2Array()

# Only the map labels move. Their leader lines, routes and orders remain
# anchored to the actual spring. Cache by projected coordinates so changing
# window shape, zoom or sites always invalidates the arrangement.
func spring_positions(sites):
 var source=PackedVector2Array()
 for b in sites: source.append(project(b.p))
 if source==spring_sources: return spring_pins
 spring_sources=source
 spring_pins=source.duplicate()
 var safe=bounds.grow(-19)
 for pass_index in 16:
  var moved=false
  for i in spring_pins.size():
   for j in i:
    var delta=spring_pins[i]-spring_pins[j]
    if delta.length_squared()>=36.*36.: continue
    var shift=delta.normalized()*(36.-delta.length())*.5 if delta!=Vector2.ZERO else Vector2(18,0)
    spring_pins[i]=(spring_pins[i]+shift).clamp(safe.position,safe.end)
    spring_pins[j]=(spring_pins[j]-shift).clamp(safe.position,safe.end)
    moved=true
  if not moved: break
 return spring_pins

func spring_at(cursor):
 if not expanded or not water_view: return null
 var sites=springs()
 var pins=spring_positions(sites)
 var best=20.*20.
 var nearest=null
 for i in sites.size():
  if spring_row(i).has_point(cursor): return sites[i]
  if spring_sources[i].distance_squared_to(cursor)<16.: return sites[i]
  var distance=pins[i].distance_squared_to(cursor)
  if distance<best:
   best=distance
   nearest=sites[i]
 return nearest

func water_layer(a):
 var sim=game.sim
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var x=bounds.end.x+15
 var y=bounds.position.y
 var cursor=hud.pointer
 hud.draw_texture_rect(game.world.fog_texture,bounds,false,Color(1,1,1,.74))
 hud.draw_rect(bounds,Color("02182762"))
 view(a)
 var workers={}
 var fields=[]
 var heroes=[]
 for b in sim.u.values():
  if b.hp<=0: continue
  if b.t==a.t and b.k=="villager":
   workers[b.job]=workers.get(b.job,0)+1
   var site=sim.u.get(b.job)
   if b.cargo>0:
    hud.draw_dashed_line(project(b.p),project(b.drop),GOLD,2.,5.)
    disc(project(b.p),4,GOLD)
   elif site and site.k in ["water","farm"]:
    hud.draw_dashed_line(project(b.p),project(site.p),Color(WATER,.68),1.5,5.)
    disc(project(b.p),3,PAPER)
  if b.k=="water" and not b.rich:
   var p=project(b.p)
   resource(p,3,1.7)
   tag(p,Vale.description(sim,b,a.t,0,game.world.in_sight(b.p)))
  if b.k=="palace": castle(project(b.p),hud.TEAMS[b.t],1.35)
  if b.k=="farm" and revealed(b,a.t): fields.append(b)
  if b.id<Roster.SIZE and revealed(b,a.t): heroes.append(b)
 for field in fields:
  var p=project(field.p)
  disc(p,10,INK)
  ring(p,9,hud.TEAMS[field.t],2)
  hud.wheat(p,GOLD,.65)
  tag(p,"Farm   ·   %d grain"%field.crop)
 for hero in heroes:
  champion(project(hero.p),hud.TEAMS[hero.t],hero.role,1.18)
  if hero.id==a.id: ring(project(hero.p),12,PAPER,1.5)

 var cap=sim.Pop.capacity(sim,a.t)
 var gain=sim.Pop.spring_bonus(sim,a.t)
 hud.finish.inset(hud,Rect2(x,y,238,102))
 hud.gradient(Rect2(x,y,238,102),Color(WATER,.12),Color(WATER,0.))
 hud.label(x+12,y+23,"WATER SUPPLY",14,WATER,hud.bold)
 var stored="%d stored"%sim.banks[a.t][3]
 hud.label(x+180,y+23,stored,hud.fit(stored,hud.bold,14,100),PAPER,hud.bold,true)
 hud.label(x+12,y+48,"Population",17,PAPER,hud.bold)
 hud.label(x+180,y+48,"%d / %d"%[n,cap],18,GOLD if n>=cap else PAPER,hud.bold,true)
 hud.bar(x+12,y+57,214,6,float(n)/cap,GOLD if n>=cap else WATER)
 hud.label(x+12,y+87,"%d staffed   ·   %d held"%[town.supplied,town.claims],15,WATER,hud.bold)
 hud.label(x+4,y+121,"RICH SPRINGS",14,GOLD,hud.bold)
 hud.glyph("villager",x+151,y+116,MUTED,.65)
 hud.label(x+164,y+121,"%d per site"%sim.Pop.SPRING_CREW,14,MUTED,hud.bold)
 var sites=springs()
 var pins=spring_positions(sites)
 var active=spring_at(cursor)
 for i in sites.size():
  if pins[i].distance_squared_to(spring_sources[i])<=12.*12.: continue
  line(spring_sources[i],pins[i],INK,4.)
  line(spring_sources[i],pins[i],GOLD if sites[i]==active else WATER,1.5)
  disc(spring_sources[i],3.,WATER)
 for i in sites.size():
  var b=sites[i]
  var p=pins[i]
  var r=spring_row(i)
  var selected=b==active
  var held=b.claim_end>sim.clock
  var tone=hud.TEAMS[b.owner] if held else WATER
  var letter="ABCDEFGHIJKLMNOPQRSTUVWXYZ"[i]
  var known=game.world.in_sight(b.p)
  var status="%d m"%roundi(a.p.distance_to(b.p))
  var icon="unseen"
  if known:
   icon="soldier" if Vale.guarded(sim,b) else "check"
   status="guarded" if icon=="soldier" else "open"
   if b.stock==0:
    icon="clock"
    status="%ds"%ceili(maxf(0.,b.ready_at-sim.clock))
  if held:
   icon="flag"
   status="%d/2"%mini(2,town.staffing.get(b.id,0)) if b.owner==a.t else "%ds"%ceili(b.claim_end-sim.clock)
  var zone=Vale.Isles.NAMES[Vale.Isles.region(b.p)]
  if zone=="Crownlands":
   zone=("North" if b.p.y<0 else "South")+("west" if b.p.x<0 else "east")
  hud.draw_rect(r,Color(GOLD,.22) if selected else Color(INK,.42 if i%2 else .66))
  hud.box(x,r.position.y,2,r.size.y,tone if held or selected else hud.LINE)
  hud.label(x+14,r.position.y+17,letter,14,tone,hud.bold,true)
  hud.label(x+32,r.position.y+17,zone,14,PAPER,hud.bold)
  hud.glyph(icon,x+138,r.position.y+12,tone if known or held else MUTED,.64)
  hud.label(x+151,r.position.y+17,status,14,tone if known or held else MUTED,hud.bold)
  if workers.has(b.id): hud.label(x+210,r.position.y+17,"×%d"%workers[b.id],14,GOLD,hud.bold,true)
  if held: hud.bar(x+4,r.end.y-3,234,3,(b.claim_end-sim.clock)/sim.Fort.LEASE,tone)
  disc(p,16,Color(tone,.16))
  disc(p,12,INK)
  ring(p,12,tone,2.)
  hud.label(p.x,p.y+5,letter,14,PAPER,hud.bold,true)
  if held or (known and icon!="check"):
   disc(p+Vector2(10,-10),7,INK)
   hud.glyph(icon,p.x+10,p.y-10,tone,.5)
  if selected:
   ring(p,21,GOLD,2.)
   hud.draw_rect(r,GOLD,false,1.5)
   hover_text=Vale.description(sim,b,a.t,workers.get(b.id,0),known)
 var bonus="+%d capacity"%gain if gain>0 else "Cap reached"
 hud.label(x+4,y+560,bonus+"   ·   Max %d"%sim.Pop.LIMIT,15,WATER,hud.bold)
 var action="Shift+Q   Send one worker" if a.role==3 else "Hover and press Z to rally"
 hud.label(x+4,y+586,"Hover a spring for details" if game.tutorial_paused() else action,15,GOLD,hud.bold)


func compact_trim(a):
 for dx in [-1,1]:
  for dy in [-1,1]:
   var c=bounds.get_center()+bounds.size*.5*Vector2(dx,dy)
   line(c,c-Vector2(12*dx,0),GOLD,2.)
   line(c,c-Vector2(0,12*dy),GOLD,2.)
 if not hud.hovered(bounds): return
 var region=Vale.Isles.region(unproject(hud.pointer))
 var title=Vale.Isles.NAMES[region] if region>=0 else "Sea"
 if not hover_text.is_empty(): title=hover_text
 var hint="Click to inspect   ·   M   Full map"
 if a.role==Roster.SHOOTER and not game.eagle: hint="F   Eagle view   ·   M   Full map"
 hud.explain(bounds,title,hint)

func draw():
 game=hud.game
 layout()
 var a=game.sim.u[game.me]
 hover_text=""
 hover_distance=INF
 var x=panel.position.x
 var y=panel.position.y
 if expanded: hud.box(0,0,hud.size.x,hud.size.y,Color("150b06bd"))
 hud.frame(x,y,panel.size.x,panel.size.y)
 if expanded or not hud.focused():
  if expanded: hud.label(x+24,y+44,"The Sundered Vale",31,PAPER,hud.title)
  else:
   hud.glyph("map",x+24,y+21,GOLD,.91)
   for i in 4: resource(Vector2(x+86+34*i,y+21),i,1.22)
   hud.explain(Rect2(x,y,338,42),"Tactical map   ·   M","Gold, timber, stone and water. Open the map for its full legend. L shows water supply.")
  var key=panel.end.x-(118 if expanded else 93)
  var top=y+(22 if expanded else 9)
  if expanded:
   hud.finish.face(hud,close_rect(),close_rect().has_point(hud.pointer))
   top+=3
  hud.keycap(key,top,"M")
  if expanded: hud.label(key+32,top+17,"Close",16,PAPER,hud.bold)
  else: hud.glyph("expand",key+60,top+11,MUTED,.85)
 hud.draw_texture_rect(terrain,bounds,false)
 hud.draw_rect(bounds,Color(hud.BRASS,.52),false,1.5)
 if expanded:
  for i in range(1,6):
   var t=i/6.
   line(bounds.position+Vector2(bounds.size.x*t,0),bounds.end-Vector2(bounds.size.x*(1.-t),0),Color("fcf3d323"))
  for i in range(1,4):
   var t=i/4.
   line(bounds.position+Vector2(0,bounds.size.y*t),bounds.end-Vector2(0,bounds.size.y*(1.-t)),Color("fcf3d323"))
 if expanded and water_view: water_layer(a)
 else: draw_units(a)
 rally_flags(a)
 fleet_target(a)
 if not expanded or not water_view: hud.RescueHUD.map_icons(self,a)
 hud.draw_rect(bounds,Color("ffdf9975"),false,1.)
 if not expanded and hud.focused(): compact_trim(a)
 if expanded or not hud.focused():
  var north=bounds.position+Vector2(16,16)
  hud.label(north.x,north.y+2,"N",12,PAPER,hud.bold,true)
  poly(north,[-4,15,0,5,4,15,0,13],PAPER)
 if expanded:
  var f=game.sim.crowns[a.t].fort
  var plan=hud.Guide.plan(game.sim,a) if not water_view and not f.ready else null
  if not water_view: draw_legend(a,plan)
  var switch=switch_rect()
  var hover=switch.has_point(hud.pointer)
  hud.finish.face(hud,switch,hover,water_view,WATER)
  hud.keycap(switch.position.x+8,switch.position.y+7,"L",WATER)
  hud.label(switch.position.x+42,switch.position.y+24,"Battlefield" if water_view else "Water",16,PAPER,hud.bold)
  var details="%s   ·   %d sites held"%[hud.Guide.AGES[f.age],f.held]
  if plan: details+="   ·   "+plan.action
  if f.ready: details="Destroy the keep or defeat the King"
  if water_view: details=game.sim.Pop.spring_help(game.sim,a.t)
  if game.tutorial_paused():
   details="The gold ring marks your nearest spring" if water_view else "The gold ring marks the enemy keep"
  var summary=hover_text if hover_text!="" else details
  if a.hp<=0: summary="Return in %ds    ·    "%ceili(a.respawn)+summary
  var font_size=16
  while font_size>12 and hud.bold.get_string_size(summary,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>panel.size.x-660: font_size-=1
  if hud.bold.get_string_size(summary,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>panel.size.x-660:
   hud.draw_multiline_string(hud.bold,Vector2(x+368,y+29),summary,HORIZONTAL_ALIGNMENT_LEFT,panel.size.x-660,13,2,GOLD)
  else: hud.label(x+368,y+44,summary,font_size,GOLD if hover_text!="" else MUTED,hud.bold)
  if game.tutorial_paused(): return
  var hint=["Click   Inspect    ·    Right-click   Move",
   "Mouse look resumes when you close the map","Click   Inspect    ·    Right-click   Move","Q gather   ·   Shift+Q one / raid   ·   G auto   ·   E march"][a.role]
  if a.role==Roster.SHOOTER: hint="Click   Inspect" if game.eagle else "F   Eagle view     ·     Teal bags   Supply chests"
  if a.role==3 and not water_view:
   hint="Q   Gather all     E   March     RMB   Assign" if site_at(hud.pointer) else "Q   Gather     E   March     Shift+E   Defend"
   if filter_index<0 and not preview_active: hint+="     RMB   March"
   if preview_active and pinned_id<0: hint+="     Click   Pin"
   if game.sim.crowns[a.t].fort.get("naval",false): hint+="     J   Sail"
   if game.placement==game.Cmd.SAIL: hint="Click to sail    ·    Right-click to cancel"
  var rally="Z / V   Rally here"
  if a.call_ready>game.sim.clock: rally="Rally in %ds"%ceili(a.call_ready-game.sim.clock)
  if a.hp<=0: rally="Rally unavailable"
  hud.label(x+24,panel.end.y-24,rally,17,GOLD,hud.bold)
  hud.label(x+198,panel.end.y-24,hint,hud.fit(hint,hud.body,16,panel.size.x-548),MUTED)
  var status="Trails  +12%     /     River  −38%"
  if game.placement==game.Cmd.SAIL: status="Troop transfer   ·   12 m from shore"
  if not water_view and preview_active and distance_m>0:
   status="From gate   ·   ~%d m"%distance_m

  hud.label(panel.end.x-335,panel.end.y-24,status,15,MUTED)
