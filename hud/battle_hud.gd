extends RefCounted
const Roster=preload("res://sim/roster.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const Rescue=preload("res://hud/rescue_hud.gd")
const DARK=Color("20100af5")
const READY=Color("7aeac0")
const WARN=Color("ff9877")

static func score(h,sim,a):
 var mid=h.size.x*.5
 for team in 2:
  var dir=team*2-1
  var x=mid-304 if team==0 else mid+56
  var health=h.palace_health(sim,team)
  var tint=h.TEAMS[team]
  var alive=sim.king_alive(team)
  var race=sim.crowns[team].race
  var edge=PackedVector2Array([Vector2(mid+dir*331,0),Vector2(mid+dir*304,48),Vector2(mid,48),Vector2(mid,0)])
  h.draw_colored_polygon(edge,DARK)
  h.draw_polyline(edge,h.BRASS,1.3,true)
  h.finish.surface(h,Rect2(x,0,248,42),h.finish.WALNUT,.72)
  h.gradient(Rect2(x,0,248,42),Color(tint,.22),Color(tint,0.))
  var badge=mid+dir*282
  if alive: h.crest(Vector2(badge,20),race,.68)
  else: h.glyph("heart",badge,20,h.FAINT,.84)
  h.label(mid+dir*219,27,Roster.TEAMS[team].to_upper() if alive else "FALLEN",18,tint if alive else h.FAINT,h.bold,true)
  if team==a.t: h.diamond(mid+dir*168,21,4,h.GOLD)
  h.label(mid+dir*137,27,"Keep",15,h.IVORY,h.bold,true)
  var percent="%d%%"%ceili(health*100.)
  h.label(mid+dir*90,27,percent,17,h.IVORY,h.bold,true)
  h.box(x,41,248,5,h.LINE)
  h.box(x+(248*(1.-health) if team==0 else 0.),41,248*health,5,tint)
  h.explain(Rect2(x,0,248,48),Roster.TEAMS[team]+"   ·   "+Roster.RACES[race],("Your keep" if team==a.t else "Enemy keep")+"   ·   "+percent+" health")
 var face=PackedVector2Array([Vector2(mid-65,0),Vector2(mid-54,48),Vector2(mid+54,48),Vector2(mid+65,0)])
 h.draw_colored_polygon(face,Color("4b1610"))
 h.draw_polyline(face,h.GOLD,1.5,true)
 h.label(mid,32,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],24,h.IVORY,h.bold,true)

static func shrine(h,sim,joined):
 var s=sim.shrine
 var open=sim.shrine_open()
 var owned=s.owner>=0
 var x=h.size.x*.5-(304 if joined else 114)
 var rect=Rect2(x,50,226,36)
 var tint=h.GOLD
 var side="North" if s.p.y<0 else "South"
 if s.p.x!=0: side="West" if s.p.x<0 else "East"
 var seconds=ceili((s.closes if open else s.opens)-sim.clock)
 var detail="Opens in %ds"%seconds
 var status="%ds"%seconds
 var symbol="clock"
 if owned:
  tint=h.TEAMS[s.owner]
  status=Roster.TEAMS[s.owner]
  detail=status+" secured"
  symbol="check"
 elif open:
  if absf(s.progress)>.01: tint=h.TEAMS[0 if s.progress>0 else 1]
  if s.contested: tint=WARN
  symbol="power" if s.contested else "flag"
  detail=("Contested" if s.contested else "Open")+"   ·   %ds remaining"%seconds
 h.draw_rect(rect,DARK)
 h.gradient(rect,Color(tint,.17),Color(tint,0.),true)
 h.diamond(x+19,67,9,tint)
 h.diamond(x+19,67,4,h.INK)
 h.label(x+36,73,side+" shrine",16,h.IVORY,h.bold)
 h.glyph(symbol,x+158,67,tint,.78)
 h.label(x+192,73,status,15,tint,h.bold,true)
 if open:
  h.box(x,83,226,3,h.LINE)
  h.box(x,83,226*clampf(absf(s.progress)/sim.HOLD_SECONDS,0.,1.),3,tint)
 var tip="Hold for four seconds to summon two treants. Both teams inside pause capture."
 if s.p.x!=0: tip="Three wins in a row moved this shrine to the side road. Hold it for four seconds to summon two treants."
 h.explain(rect,side+" shrine   ·   "+detail,tip)

# Project on the camera's horizontal axes without foreshortening steep views.
static func bearing(delta:Vector2,axis:Basis) -> Vector2:
 var right=Vector2(axis.x.x,axis.x.z).normalized()
 return Vector2(delta.dot(right),delta.dot(Vector2(-right.y,right.x))).normalized()

static func squad(h,sim,a,y):
 var x=h.size.x-358
 h.box(x,y,338,56,DARK)
 for slot in Roster.members(a.t):
  if slot==a.id: continue
  var b=sim.u[slot]
  var down=b.hp<=0
  var tint=WARN if b.hp<=b.cap*.4 else h.TEAMS[a.t]
  var delta=b.p-a.p
  var distance="%dm"%roundi(delta.length())
  var status="Player" if sim.humans.has(slot) else "AI"
  var center=Vector2(x+26,y+25)
  var fraction=b.hp/b.cap
  if down:
   distance="%ds"%ceili(b.respawn) if b.respawn>0 else "×"
   status="Down" if b.respawn>0 else "Fallen"
   fraction=b.respawn/b.respawn_time if b.respawn>0 else 0.
   tint=h.GOLD if b.respawn>0 else h.FAINT
  h.gradient(Rect2(x,y,110,56),Color(tint,.13),Color(tint,0.),true)
  h.art.portrait(h,center,19,b.role,Loadouts.lineage(sim,b),tint,down)
  h.atlas.champion(Vector2(x+41,y+38),tint,b.role,1.18)
  var p=Vector2(x+78,y+14)
  if b.has("carrier"):
   Rescue.emblem(h,p,8,Rescue.LIGHT)
   status="Being carried"
  elif down: h.glyph("clock",p.x,p.y,tint,.67)
  elif b.recall>0 or sim.Bots.rally_order(sim,b):
   h.glyph("home" if b.recall>0 else "flag",p.x,p.y,h.GOLD,.72)
   status="Recalling" if b.recall>0 else "Rallying"
  elif delta.length_squared()>1.:
   var dir=bearing(delta,h.game.world.cam.global_basis)
   var side=dir.orthogonal()*6
   h.draw_colored_polygon(PackedVector2Array([p+dir*8,p-dir*6+side,p-dir*3,p-dir*6-side]),tint)
  else: h.diamond(p.x,p.y,4,tint)
  h.label(x+78,y+41,distance,15,tint if down else h.IVORY,h.bold,true)
  h.bar(x+7,y+49,96,4,fraction,tint)
  h.explain(Rect2(x,y,110,56),h.role_names[b.role]+"   ·   "+status+"   ·   "+distance,"%d / %d HP"%[ceili(b.hp),b.cap])
  x+=114

# Keep the bar attached to its troop. Search nearby rows only so a
# dense group cannot push the next health bar across the battlefield.
const BAR_ROWS=[0.,-9.,-18.,9.,-27.,18.]
const NEIGHBOURS=[Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN,
 Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]

const FALL_NEIGHBOURS=NEIGHBOURS+[Vector2i(-1,-2),Vector2i(0,-2),Vector2i(1,-2),Vector2i(-1,2),Vector2i(0,2),Vector2i(1,2)]

static func troop_width(zoom):
 return clampf(884./zoom,26.,40.)

static func over_hero(labels,point):
 for box in labels:
  if box.has_point(point): return true
 return false

# Prefer the nearest side of a badge over covering its portrait with a
# health bar. Only already painted, visible labels reserve screen space.
static func clear_badges(labels,at,width):
 var q=at
 for box in labels:
  if not box.intersects(Rect2(q-Vector2(width*.5,1.),Vector2(width,8.))): continue
  var half=width*.5+3.
  q.x=box.position.x-half if q.x<box.get_center().x else box.end.x+half
 return q

static func troop_bar_anchor(h,at:Vector2,width:float,departure=false)->Vector2:
 var pitch=Vector2(width+4.,9.)
 var occupied:Dictionary=h.troop_bar_cells
 var bottom:float=h.size.y-134.
 # Keep the fading interval in a separate column when it would crowd
 # the active troop. Try the other side before resorting to rows.
 var origin=clear_badges(h.hero_labels,at,width)
 for i in range(BAR_ROWS.size()+(2 if departure else 0)):
  var q=origin
  if departure and (i==1 or i==2):
   q.x+=pitch.x*(1. if i==1 else -1.)
  else:
   q.y+=BAR_ROWS[i-2 if departure and i>2 else i]
  if q.y<90. or q.y>bottom or q.x<width*.5 or q.x>h.size.x-width*.5: continue
  if q!=origin and clear_badges(h.hero_labels,q,width)!=q: continue
  var cell=Vector2i((q/pitch).floor())
  var clear=true
  # Same-cell conflicts are most common in tight formations.
  for delta in (FALL_NEIGHBOURS if departure else NEIGHBOURS):
   var other:Vector2=occupied.get(cell+delta,Vector2.INF)
   if absf(other.x-q.x)<pitch.x and absf(other.y-q.y)<(17. if departure else 9.):
    clear=false
    break
  if clear:
   occupied[cell]=q
   return q
 return at

# Finish the lost-health interval even when the simulation removes the
# troop at impact. Live bars claim their rows first. Only confirmed
# visible falls are retained by the world.
static func last_contacts(h,departures,cam,zoom):
 var w=troop_width(zoom)
 for entry in departures:
  if entry.age>=2.1 or entry.id<Roster.SIZE: continue
  var actor=entry.node
  if actor.previous_cap<=0. or actor.previous_hp<=0.: continue
  if actor.champion_rig.role not in ["soldier","archer"]: continue
  var lift=3.22 if actor.champion_rig.steed else 2.29
  var pos=actor.position+Vector3.UP*lift
  if cam.is_position_behind(pos): continue
  var at=cam.unproject_position(pos)
  if at.y<90. or at.y>h.size.y-134. or at.x<0. or at.x>h.size.x: continue
  var age=entry.age
  # Once the health interval has drained, mark the visible resting
  # position briefly. Heroes in the rescue system have their own UI.
  if age>=.55:
   var ground=cam.unproject_position(actor.position)
   fallen_mark(h,ground,age,h.TEAMS[actor.team])
   continue
  var alpha=1.-smoothstep(.29,.55,age)
  # Follow the falling chest, keeping the marker out of the live rows.
  var rig=actor.champion_rig
  var chest=rig.rig.to_global(rig.rig.get_bone_global_pose(rig.bones.Spine2).origin)
  var tip=cam.unproject_position(chest)
  at.x=tip.x
  var anchor=troop_bar_anchor(h,at,w,true)
  if tip.distance_squared_to(anchor)>49.:
   var start=anchor+Vector2(0.,2.)
   var end_point=tip+tip.direction_to(start)*3.
   h.draw_line(start,end_point,Color(h.INK,alpha),3.,true)
   h.draw_line(start,end_point,Color(h.IVORY,.91*alpha),1.2,true)
  var left=anchor-Vector2(w*.5,0.)
  var lost=clampf(actor.damage_trail(actor.previous_hp)/actor.previous_cap,0.,1.)
  var drain=w*lost*(1.-smoothstep(.09,.43,age))
  var ember=Color("fff3bc").lerp(Color("dc7735"),smoothstep(.05,.36,age))
  h.box(left.x-1.,left.y-1.,w+2.,8.,Color(h.INK,alpha))
  if drain>.5: h.box(left.x,left.y+2.,drain,2.,Color(ember,alpha))
  # The final loss is the last visible health, not the excess damage
  # or any earlier, still fading segment of the bar.
  queue_loss(h,anchor,ceili(actor.previous_hp),actor.team,age,alpha,true)
  var end=left+Vector2(drain,3.)
  h.draw_line(end-Vector2(0,4),end+Vector2(0,4),Color(h.IVORY,alpha),1.6,true)

# Selection rings already identify the group. Reserve health bars for
# injured troops and individual inspection.
static func full_bar(kind,selected,count,focused):
 if kind in ["guard","whelp"]: return true
 return selected and (count==1 or focused) and kind in ["soldier","cavalry","archer"]

static func begin_labels(h):
 h.troop_bar_cells.clear()
 h.troop_losses.clear()
 h.marker_exclusions.clear()
 h.hero_labels.clear()

static func lost_health(h,model,b,q,w,thickness,compact):
 var remaining=h.bar_width(w,b.hp/b.cap)
 var loss=h.bar_width(w,model.damage_trail(b.hp)/b.cap)-remaining
 if compact and model.last_loss>=b.cap*.2 and model.hit_time<.94:
  var alpha=1.-smoothstep(.61,.94,model.hit_time)
  queue_loss(h,q,ceili(model.last_loss),model.team,model.hit_time,alpha,false)
 if loss<=.5: return
 var ember=Color("fff3bc").lerp(Color("dc7735"),smoothstep(.05,.46,model.hit_time))
 # The solid fill always represents current health. The thin trail
 # indicates lost health even at the brightest frame of the flash.
 var inset=2 if compact else 0
 h.box(q.x-w/2+remaining,q.y+inset,loss,thickness-2*inset,ember)

# One readout for neighbouring troops who took the same visible loss
# on the same beat. Keep separate teams and fatal blows distinct.
static func queue_loss(h,at,amount,team,age,alpha,final):
 var count=h.troop_losses.size()
 for i in range(count-1,maxi(-1,count-17),-1):
  var group=h.troop_losses[i]
  if group.amount!=amount or group.team!=team or group.final!=final or absf(group.age-age)>.025: continue
  var area=group.area.expand(at)
  if area.size.x>104. or area.size.y>138.: continue
  if at.y<group.lead.y: group.lead=at
  group.area=area
  group.count+=1
  return
 h.troop_losses.append({lead=at,area=Rect2(at,Vector2.ZERO),amount=amount,team=team,age=age,alpha=alpha,final=final,count=1})

# Wait for the last bar to take its place before drawing numbers. Never
# cover the unit above with text, even in a tightly packed selection.
static func covers_bar(cells:Dictionary,rect:Rect2,pitch:Vector2)->bool:
 # Text may be wider than a bar, especially near the far zoom limit.
 # Test the actual readout against bar origins in the expanded bounds.
 var half=(pitch.x-4.)*.5
 var bounds=rect.grow_individual(half+2.,9.,half+2.,3.)
 var first=Vector2i((bounds.position/pitch).floor())
 var last=Vector2i((bounds.end/pitch).floor())
 for y in range(first.y,last.y+1):
  for x in range(first.x,last.x+1):
   if bounds.has_point(cells.get(Vector2i(x,y),Vector2.INF)): return true
 return false

static func draw_losses(h,zoom):
 if h.troop_losses.is_empty(): return
 var pitch=Vector2(troop_width(zoom)+4.,9.)
 # A bar also has a body below it. Leave space for the reaction of
 # the rank behind this one, even if its bar clears the text itself.
 var clearance=clampf(1340./zoom,32.,76.)
 var rows=ceili(clearance/pitch.y)
 var labels=[]
 for index in h.troop_losses.size():
  var loss=h.troop_losses[index]
  var at=Vector2(loss.area.get_center().x,loss.area.position.y)
  var grouped=loss.count>1
  if at.y<(128. if grouped else 110.): continue
  var cell=Vector2i((at/pitch).floor())
  var clear=true
  for dy in range(0,-rows-1,-1):
   for dx in range(-1,2):
    var q:Vector2=h.troop_bar_cells.get(cell+Vector2i(dx,dy),Vector2.INF)
    if q.y<at.y and q.y>at.y-clearance and absf(q.x-at.x)<pitch.x:
     clear=false
     break
   if not clear: break
  if not clear or clear_badges(h.hero_labels,at-Vector2(0,16),pitch.x)!=at-Vector2(0,16): continue
  var amount="−%d"%loss.amount
  if grouped: amount+=" each"
  var caption="%d units"%loss.count if grouped else ""
  var points=h.fit(amount,h.bold,19 if grouped else 21,67. if grouped else pitch.x-4.)
  var width=h.bold.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
  if grouped: width=maxf(width,h.bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
  var height=40. if grouped else 24.
  # Separate simultaneous reports over adjacent ranks. Point each
  # displaced label back to its own first visible bar.
  if grouped:
   var shift=0.
   # Use the same bounded neighbourhood as loss grouping.
   for j in range(maxi(0,index-16),mini(index+17,h.troop_losses.size())):
    var other=h.troop_losses[j]
    if other.count<2 or absf(other.age-loss.age)>.025: continue
    var dx=at.x-other.area.get_center().x
    if absf(dx)<1. or absf(dx)>98. or absf(at.y-other.area.position.y)>61.: continue
    shift+=signf(dx)*minf(22.,.5*(98.-absf(dx)))
   at.x=clampf(at.x+clampf(shift,-22.,22.),width*.5+4.,h.size.x-width*.5-4.)
  # Leave a clear lane above the struck helmets and ease away from
  # the rank, stopping at the objective strip on short displays.
  var rise=(34. if grouped else 7.)+13.*smoothstep(.02,.63,loss.age)
  var rect=Rect2(roundf(at.x-width*.5)-3.,maxf(83.,floorf(at.y-height-rise)),ceilf(width)+6.,height)
  if rect.position.x<0. or rect.end.x>h.size.x or rect.end.y>at.y-4.: continue
  if intersects_any(labels,rect) or intersects_any(h.hero_labels,rect): continue
  if covers_bar(h.troop_bar_cells,rect,pitch): continue
  labels.append(rect.grow(2.))
  var ink=Color(h.INK,.91*loss.alpha)
  var tint=Color("fff7db").lerp(Color("ffd693"),smoothstep(.05,.39,loss.age))
  if loss.final: tint=Color("ff9974")
  if grouped:
   # Point to the actual leading bar, even for a staggered group.
   var start=Vector2(rect.get_center().x,rect.end.y)
   var end=loss.lead-Vector2(0.,6.)
   var lane=Rect2(start,Vector2.ZERO).expand(end).grow(1.5)
   if end.y>start.y+4. and not intersects_any(h.hero_labels,lane) and not covers_bar(h.troop_bar_cells,lane,pitch):
    h.draw_line(start,end,ink,3.8,true)
    h.draw_line(start,end,Color(tint,.98*loss.alpha),1.75,true)
  h.draw_rect(rect,ink)
  if grouped:
   h.draw_rect(Rect2(rect.position,Vector2(rect.size.x,1.5)),Color(h.TEAMS[loss.team],loss.alpha))
   h.draw_string(h.bold,rect.position+Vector2(3.,36.),caption,HORIZONTAL_ALIGNMENT_CENTER,width,14,Color(Color.WHITE,loss.alpha))
  h.draw_string(h.bold,rect.position+Vector2(3.,20. if grouped else 18.),amount,HORIZONTAL_ALIGNMENT_CENTER,width,points,Color(tint,loss.alpha))

static func selection_ring(h,cam,feet):
 var at=cam.unproject_position(feet+Vector3.UP*.12)
 var ring=clampf(370/h.game.zoom,6.,16.)
 if not h.game.world.departures.is_empty():
  # Reserve the whole silhouette above the ring while bodies are visible.
  h.marker_exclusions.append(Rect2(at-Vector2(ring,ring*2.6),Vector2(2.*ring,ring*3.6)))
 # Leave the rear arc open where the legs meet the ground.
 var tilt=clampf(absf(cam.global_basis.z.y),.55,1.)
 h.draw_set_transform(at,0.,Vector2(1.,tilt))
 h.draw_arc(Vector2.ZERO,ring,.03,PI-.03,22,Color("79ffefde"),1.63,true)
 for angle in [PI+.08,TAU-.68]:
  h.draw_arc(Vector2.ZERO,ring,angle,angle+.6,6,Color("79ffefae"),1.32,true)
 h.draw_set_transform(Vector2.ZERO)

const MARK_OFFSETS=[Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,
 Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]

static func mark_position(h,point):
 for offset in MARK_OFFSETS:
  var candidate=point+offset*29.
  var rect=Rect2(candidate-Vector2(13,13),Vector2(26,26))
  if rect.position.x<0. or rect.end.x>h.size.x or rect.position.y<90. or rect.end.y>h.size.y-134.: continue
  if intersects_any(h.marker_exclusions,rect) or intersects_any(h.hero_labels,rect): continue
  h.marker_exclusions.append(rect)
  return candidate
 return Vector2.INF

static func intersects_any(rects,rect):
 for other in rects:
  if rect.intersects(other): return true
 return false

static func fallen_mark(h,ground,age,team_color):
 var opacity=smoothstep(.55,.69,age)*(1.-smoothstep(1.67,2.1,age))
 if opacity<=0.: return
 var point=mark_position(h,ground)
 if not point.is_finite(): return
 var dark=Color(h.INK,.90*opacity)
 var bone=Color(team_color.lightened(.23),opacity)
 h.draw_circle(point,12.,dark)
 h.draw_arc(point,11.,0.,TAU,24,Color(team_color,opacity),2.,true)
 h.draw_circle(point+Vector2(0,-2),6.,bone)
 h.draw_rect(Rect2(point.x-3.,point.y+1.,6.,5.),bone)
 for x in [-2.5,2.5]:
  h.draw_circle(point+Vector2(x,-1),1.65,dark)
 h.draw_line(point+Vector2(0,4),point+Vector2(0,6),dark,1.)
