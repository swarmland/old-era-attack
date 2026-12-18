extends RefCounted

const Gait=preload("res://render/gait.gd")
const RTS=preload("res://sim/rts.gd")
const P=preload("res://sim/production.gd")
const Cmd=preload("res://sim/commands.gd")
const SEA=Color("6ae3cc")
const BANK=Rect2(16,16,400,32)
const IDLE=Rect2(200,52,75,28)
const FARMERS=Rect2(279,52,67,28)
const TEAL=Color("123739")

static func resource_box(i):
 return Rect2(BANK.position+Vector2(100*i,0),Vector2(100,32))

static func worker_box(i):
 if i==4: return IDLE
 if i==5: return FARMERS
 return resource_box(i)

static func duty(sim,b):
 if b.has("directive"): return 4 if b.directive.verb==RTS.HOLD else -1
 var job=sim.u.get(b.job)
 if not job or job.hp<=0: return 4
 return 5 if job.k=="farm" else sim.SITES.find(job.k)

static func farm_help(sim,t):
 var food=sim.Pop.load_food(sim.crowns[t].fort)
 return "One farmer delivers %d food per load to the castle."%food

static func farm_label(h,b,q):
 if b.staffed: return
 h.box(q.x-61,q.y-23,122,22,h.INK)
 h.label(q.x,q.y-7,"Need farmer",13,h.GOLD,h.bold,true)

static func bank(h,a,totals):
 var sim=h.game.sim
 var bank=sim.banks[a.t]
 h.Field.plate(h,BANK)
 for i in 6:
  var r=worker_box(i)
  var p=r.position
  var n=totals.working[i] if i<4 else (totals.free_workers if i==4 else totals.farmers)
  var tint=SEA if n else h.FAINT
  var title=""
  var info=""
  if i<4:
   title=sim.Vale.RESOURCES[i].capitalize()
   info="%d stored"%bank[i]
   h.atlas.resource(p+Vector2(15,16),i,1.12)
   h.label(p.x+29,p.y+21,str(bank[i]),16 if bank[i]<1000 else 13,h.IVORY,h.bold)
   h.glyph("villager",p.x+76,p.y+16,tint,.54)
   h.label(p.x+90,p.y+20,str(n),13,tint,h.bold,true)
   if i: h.box(p.x,p.y+7,1,18,h.LINE)
  else:
   h.Field.plate(h,r)
   if i==4:
    title="Idle villagers"
    info="N cycles villagers. Shift + N finds idle workers."
    tint=h.GOLD if n else h.FAINT
    h.glyph("clock",p.x+15,p.y+14,tint,.65)
   else:
    title="Farmers"
    info="%d farms   ·   %d food in transit"%[totals.farms,totals.cargo]
    h.wheat(p+Vector2(14,14),h.GOLD,.64)
   h.glyph("villager",p.x+36,p.y+14,tint,.59)
   h.label(p.x+52,p.y+19,str(n),13,tint,h.bold,true)
  if h.hovered(r):
   h.draw_rect(r,h.GOLD,false)
   var hint="Click to select. Click again to locate." if n else "No villagers here."
   h.explain(r,title+"   ·   "+str(n),info+"\n"+hint)

static func selection_box(h,i,count=-1):
 if count<0: count=members(h.game).size()
 return Rect2(Vector2(h.size.x*.5-6+(i-count)*65,h.tools.top(h)-43),Vector2(62,38))

static func group_box(h,i):
 return Rect2(Vector2(h.size.x*.5+6+i*50,h.tools.top(h)-43),Vector2(47,38))

# The selection tray shares the width of the city and training dock.
# Keep the compact group picker when no unit is selected.
static func order_tray(h):
 var extent=Vector2(616,62) if h.game.squad_ui.ids.size() else Vector2(384,36)
 return Rect2(Vector2(h.size.x*.5-extent.x*.5,h.court().position.y-extent.y-6),extent)

static func order_button(h,i):
 var tray=order_tray(h)
 if h.game.squad_ui.ids.is_empty():
  return Rect2(tray.position+Vector2(194+i*38,1),Vector2(36,34))
 return Rect2(tray.position+Vector2(207+i*81,4),Vector2(79,54))

static func summary_box(h):
 var tray=order_tray(h)
 return Rect2(tray.position,Vector2(204,tray.size.y))

static func members(g):
 var types={}
 for id in g.squad_ui.ids:
  var b=g.sim.u.get(id)
  if not b: continue
  if not types.has(b.k): types[b.k]=PackedInt32Array()
  types[b.k].append(id)
 return types

static func slots(g):
 var groups=g.squad_ui.groups
 var open=not g.squad_ui.ids.is_empty()
 var keys=[]
 for i in 9:
  if groups.has(KEY_1+i): keys.append(i)
  elif open:
   keys.append(i)
   open=false
 return keys

static func panel_at(h,p):
 if BANK.has_point(p) or IDLE.has_point(p) or FARMERS.has_point(p): return true
 if p.y>=h.tools.top(h) or p.y<h.tools.top(h)-43: return false
 for i in slots(h.game):
  if group_box(h,i).has_point(p): return true
 var count=members(h.game).size()
 for i in count:
  if selection_box(h,i,count).has_point(p): return true
 return false

static func click(h,e):
 var g=h.game
 var ui=g.squad_ui
 var p=e.position
 ui.prune(g)
 for i in 6:
  if not worker_box(i).has_point(p): continue
  var chosen=PackedInt32Array()
  for b in g.sim.u.values():
   if b.k=="villager" and RTS.controls(b,g.side) and duty(g.sim,b)==i: chosen.append(b.id)
  if chosen.size(): ui.select(g,chosen,chosen==ui.ids)
  else: g.sim.note(g.sim.u[g.me],"No villagers on this task")
  return true
 if h.tools.current(h)==h.tools.ORDERS and ui.ids.size() and summary_box(h).has_point(p):
  ui.locate(g)
  return true
 for i in slots(g):
  if not group_box(h,i).has_point(p): continue
  var key=KEY_1+i
  if e.ctrl_pressed or not ui.groups.has(key): ui.save_group(key)
  else: ui.recall_group(g,key)
  return true
 var types=members(g)
 var index=0
 for kind in types:
  if selection_box(h,index,types.size()).has_point(p):
   if e.shift_pressed:
    var kept=PackedInt32Array()
    for id in ui.ids:
     if g.sim.u[id].k!=kind: kept.append(id)
    ui.select(g,kept,false)
   else: ui.select(g,types[kind],types.size()==1)
   return true
  index+=1
 return false

static func symbol(h,k,p,color):
 var icon="home" if k in ["settlement","palace"] else k
 h.glyph(icon if h.icons.strokes.has(icon) else "flag",p.x,p.y,color,.82)

static func selection(h):
 var g=h.game
 var ui=g.squad_ui
 var i=0
 var by_type=members(g)
 for kind in by_type:
  var r=selection_box(h,i,by_type.size())
  var p=r.position
  var count=0
  var hp=0.
  var cap=0.
  for id in by_type[kind]:
   var b=g.sim.u[id]
   count+=1
   hp+=b.hp
   cap+=b.cap
  var color=SEA if hp>cap*.35 else h.TEAMS[1]
  h.Field.plate(h,r)
  symbol(h,kind,p+Vector2(17,16),h.IVORY)
  h.label(p.x+43,p.y+21,str(count),14,h.GOLD,h.bold,true)
  h.bar(p.x+5,p.y+30,52,4,hp/maxf(1.,cap),color)
  h.explain(r,"%s   ·   %d / %d HP"%[P.display_name(kind),hp,cap],"Click to isolate this type or locate it. Shift-click to remove it from the selection.")
  i+=1
 for slot in slots(g):
  var key=KEY_1+slot
  var r=group_box(h,slot)
  var group=ui.groups.get(key,PackedInt32Array())
  var p=r.position
  var active=group.size()>0 and group==ui.ids
  h.draw_rect(r,TEAL if active else h.INK)
  h.draw_rect(r,h.GOLD if active or h.hovered(r) else h.LINE,false)
  h.label(p.x+5,p.y+14,str(slot+1),11,h.GOLD,h.bold)
  if group.is_empty():
   h.glyph("plus",p.x+26,p.y+19,SEA,.69)
   h.explain(r,"Save selection   ·   Ctrl + %d"%(slot+1),"Store these units as a control group.")
  else:
   var leader=g.sim.u.get(group[0])
   symbol(h,leader.k if leader else "flag",p+Vector2(29,13),SEA)
   h.label(p.x+24,p.y+35,str(group.size()),12,h.IVORY,h.bold,true)
   h.explain(r,"Group %d   ·   Alt + %d"%[slot+1,slot+1],"Click to select and locate. Ctrl-click to replace, or clear with no units selected.")

# Preserve the assigned order while showing active contact. Only use
# the selected troops' own rendered actions and damage reactions.
static func march_status(ids,models):
 for id in ids:
  var actor=models.get(id)
  if actor is Gait and (actor.action>0. or actor.hit_time<.55):
   return "March · In combat"
 return "Marching"

static func shared_order(units,ids):
 var first=units[ids[0]]
 var order=first.get("directive",{}).get("verb",-1)
 for id in ids:
  var unit=units[id]
  if unit.get("directive",{}).get("verb",-1)!=order or unit.job!=first.job:
   return -2
 return order

static func summary(h,names,task,detail):
 var ui=h.game.squad_ui
 var r=summary_box(h)
 var p=r.position
 var title=names[0] if names.size()==1 else "%d units"%ui.ids.size()
 var line=detail
 var order=shared_order(h.game.sim.u,ui.ids)
 if order==-2: line="Mixed orders"
 elif detail.begins_with("Ctrl"): line="Right-click to order"
 elif detail.begins_with("Working"): line=detail.replace("Working   ·   ","")
 var combat=line=="March · In combat"
 var tint=Color("ffb16b") if combat else SEA
 h.gradient(r.grow(-4),Color(tint,.13),Color(tint,0.),true)
 h.box(p.x+4,p.y+6,3,r.size.y-12,tint)
 h.label(p.x+16,p.y+25,title,h.fit(title,h.bold,19,152),h.IVORY,h.bold)
 h.draw_string(h.bold,p+Vector2(16,48),line,HORIZONTAL_ALIGNMENT_LEFT,180,h.fit(line,h.bold,17,180),tint)
 h.glyph("expand",r.end.x-17,p.y+20,h.GOLD,.72)
 h.explain(r,"   ".join(names),task+"\n"+line+"\nClick to locate the selection.")
 return order

const HELP={
 "Worker":"Recruit a villager at this building.",
 "Gather":"Choose a resource, field or construction site for the selected villagers.",
 "Hold":"Stop moving and hold position.",
 "Farm":"Place a farm. One villager automatically harvests and delivers each load.",
 "Settle":"Establish a new settlement.",
 "Clear":"Deselect these units.",
 "March":"Choose a destination. Troops engage enemies along the way.",
 "Auto":"Release selected troops to their army orders.",
 "Home":"Regroup at the castle muster point."
}

static func notice(h,sim,a):
 var g=h.game
 var hint=""
 if g.placement>=0:
  if g.placement==Cmd.SAIL: hint="Choose coast or sea"
  elif g.placement==Cmd.GATHER: hint="Choose a resource or farm"
  elif Cmd.is_march(g.placement): hint="Guard this position" if g.placement>=Cmd.DEFEND else "Choose a destination"
  elif g.placement==g.squad_ui.NEW_WALL:
   hint="Wall   ·   Choose start" if g.squad_ui.anchor==null else "Wall   ·   Choose end   ·   Leave a gap"
  elif g.placement==g.squad_ui.NEW_TOWN: hint="Settlement   ·   %d wood + %d stone"%[RTS.WOOD,RTS.STONE]
  else:
   var index=Cmd.production_index(g.placement)
   if index<0: return
   var item=P.CATALOG[index]
   hint=P.building_name(index).capitalize()+"   ·   %d wood"%item.cost
   if item.stone: hint+=" + %d stone"%item.stone
  hint+="   ·   Esc cancels"
 elif sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock: hint=sim.notices[a.id][0]
 if hint.is_empty(): return
 var y=h.tools.top(h)-88 if h.focused() else h.court().position.y-49
 h.frame(h.size.x*.5-236,y,472,36)
 h.label(h.size.x*.5,y+24,hint,16,h.GOLD,h.bold,true)

# Project a circle on the ground plane, including the camera's foreshortening.
static func footprint(h,cam,p,r,color,filled):
 var points=PackedVector2Array()
 var world=h.game.world
 var center=world.pos(p)
 var right=cam.unproject_position(center+Vector3.RIGHT*r)
 var down=cam.unproject_position(center+Vector3.BACK*r)
 var origin=cam.unproject_position(center)
 for i in 65:
  var d=Vector2.from_angle(TAU*i/64.)
  points.append(origin+(right-origin)*d.x+(down-origin)*d.y)
 if filled: h.draw_colored_polygon(points.slice(0,64),Color(color,.21))
 h.draw_polyline(points,color,2.,true)

static func wall_preview(h,sim,a,cam,cursor,units,where):
 var anchor=h.game.squad_ui.anchor
 var start=RTS.Wall.snap(sim,a.t,where) if anchor==null else anchor
 var line=RTS.Wall.plan(sim,a.t,units,start,RTS.Wall.shape(start,where))
 var tint=SEA if line.error=="" else h.TEAMS[1]
 var delta=Vector2.from_angle(line.angle)*RTS.Wall.STEP*.5
 for p in line.points:
  var left=cam.unproject_position(h.game.world.pos(p-delta,.18))
  var right=cam.unproject_position(h.game.world.pos(p+delta,.18))
  h.draw_line(left,right,h.INK,9.)
  h.draw_line(left,right,tint,5.)
  footprint(h,cam,p,RTS.Wall.RADIUS,tint,true)
 var n=line.points.size()
 var cost="%d   ·   %d wood + %d stone"%[n,n*RTS.Wall.WOOD,n*RTS.Wall.STONE]
 var x=clampf(cursor.x,144.,h.size.x-144.)
 var y=clampf(cursor.y-68,128.,h.size.y-240.)
 h.box(x-140,y,280,51,h.INK)
 h.label(x,y+19,cost,14,h.IVORY,h.bold,true)
 var hint="Click start" if anchor==null else "Click to build"
 if line.moves.size(): hint+="   ·   %d step aside"%line.moves.size()
 h.label(x,y+40,line.error if line.error!="" else hint,14,tint,h.bold,true)

static func build_preview(h,sim,a,cam,cursor):
 var g=h.game
 var settle=g.placement==g.squad_ui.NEW_TOWN
 var index=RTS.SETTLE if settle else Cmd.production_index(g.placement)
 if index<P.ARMORY and g.placement!=g.squad_ui.NEW_WALL: return
 var where=sim.clamp_map(g.world.point(cursor))
 var units=[]
 for id in g.squad_ui.ids:
  var b=sim.u.get(id)
  if RTS.controls(b,a.t) or RTS.centre(b,a.t): units.append(b)
 if g.placement==g.squad_ui.NEW_WALL: return wall_preview(h,sim,a,cam,cursor,units,where)
 var plan=RTS.build_plan(sim,a.t,units,index,where)
 var valid=plan.error==""
 var tint=SEA if valid else h.TEAMS[1]
 var radius=3. if settle else P.radius(sim,index)
 if not settle:
  footprint(h,cam,sim.Fort.point(a.t,sim.Fort.KEEP),27.,Color(SEA,.5),false)
  for b in sim.u.values():
   if b.k=="settlement" and b.t==a.t and b.hp>0 and where.distance_to(b.p)<75.: footprint(h,cam,b.p,27.,Color(SEA,.5),false)
 if index==P.FARM and valid:
  var drop=cam.unproject_position(g.world.pos(sim.Pop.gate(a.t,where)))
  h.draw_dashed_line(cursor,drop,h.GOLD,2.,6.)
  h.diamond(drop.x,drop.y,6,h.GOLD)
 footprint(h,cam,where,radius,tint,true)
 var p=cam.unproject_position(g.world.pos(where))
 h.draw_circle(p,15,h.INK)
 if index==P.FARM: h.wheat(p,tint,.9)
 else: symbol(h,plan.item.kind,p,tint)
 var msg=plan.error if not valid else ("%d builder"%plan.workers.size()+("s" if plan.workers.size()!=1 else ""))
 if valid and index==P.FARM:
  msg="Auto farm   ·   %d food per delivery"%sim.Pop.load_food(sim.crowns[a.t].fort)
 if valid and plan.moves.size(): msg+="   ·   %d step aside"%plan.moves.size()
 var width=h.bold.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+30
 var x=clampf(p.x,width*.5+8,h.size.x-width*.5-8)
 var y=p.y+radius*h.size.y/g.zoom+8
 if y>h.court().position.y-130: y=p.y-radius*h.size.y/g.zoom-38
 h.box(x-width*.5,y,width,28,h.INK)
 h.label(x,y+19,msg,14,tint,h.bold,true)

# Keep the order readable across pale paving without drawing a dark
# uninterrupted stripe over the combatants. Only a visible impact near
# the segment can attenuate it. The destination marker stays opaque.
static func route(h,cam,start,end,tint):
 var span=end-start
 var length=span.length()
 if length<1.: return
 var axis=span/length
 var events=[]
 for strike in h.game.world.impacts.bursts:
  var center=cam.unproject_position(strike.pose.origin)
  var radius=clampf(strike.pose.basis.x.length()*h.size.y/h.game.zoom,14.,92.)
  var distance=center.distance_to(Geometry2D.get_closest_point_to_segment(center,start,end))
  if distance>=radius: continue
  events.append(Vector4(center.x,center.y,radius,1.-smoothstep(.49,.92,strike.time)))
 var count=ceili(length/15.)
 for i in count:
  var a=start+axis*(i*15.)
  var b=start+axis*minf(length,i*15.+8.)
  var center=(a+b)*.5
  var opacity=1.
  for event in events:
   var d=center.distance_to(Vector2(event.x,event.y))/event.z
   opacity=minf(opacity,1.-event.w*(1.-smoothstep(.52,1.,d)))
  if opacity<.04: continue
  h.draw_line(a-axis,b+axis,Color(h.INK,.79*opacity),4.3,true)
  h.draw_line(a,b,Color(tint.lightened(.23),opacity),2.2,true)

static func orders(h,sim,a,cam):
 var g=h.game
 if a.hp<=0 or h.atlas.expanded or g.roster or g.options or g.placement>=0 or g.squad_ui.drag: return
 var drawn={}
 for id in g.squad_ui.ids:
  var b=sim.u.get(id)
  if not b or b.hp<=0 or b.t!=a.t: continue
  var dest=b.p
  var icon="flag"
  var tint=SEA
  if b.has("rally_point"): dest=b.rally_point
  elif b.has("directive"):
   var d=b.directive
   if d.verb==RTS.HOLD: continue
   dest=d.get("anchor",d.p)
   if d.verb in [RTS.MARCH,RTS.MOVE] and d.has("anchor"):
    # Mark the open spaces troops will occupy. Fade each marker as
    # its unit arrives, keeping the group flag on the actual click.
    var slot=cam.unproject_position(g.world.pos(d.p,.08))
    var weight=smoothstep(.6,2.,b.p.distance_to(d.p))
    if weight>0. and Rect2(Vector2.ZERO,h.size).has_point(slot):
     var radius=clampf(136./g.zoom,3.,6.)
     h.draw_arc(slot,radius,0.,TAU,12,Color(h.INK,.64*weight),3.,true)
     h.draw_arc(slot,radius,0.,TAU,12,Color(SEA,.92*weight),1.4,true)
   if d.verb==RTS.ATTACK:
    var target=sim.u.get(d.target)
    if not RTS.hostile(sim,a.t,target): continue
    dest=target.p
    icon="power"
    tint=h.TEAMS[1]
   elif d.verb==RTS.GARRISON: icon="archer"
   elif d.verb==RTS.BUILD: icon="settle"
   elif d.verb==RTS.MARCH: icon="march"
  elif b.k=="villager" and sim.u.has(b.job):
   dest=b.drop if b.cargo>0 else sim.u[b.job].p
   icon="home" if b.cargo>0 else "pick"
   tint=h.GOLD
  else: continue
  # Limit formation noise to one destination per kind of order.
  if drawn.has(icon): continue
  var start=cam.unproject_position(g.world.pos(b.p))
  var end=cam.unproject_position(g.world.pos(dest))
  if start.distance_to(end)<24: continue
  var screen=Rect2(Vector2.ZERO,h.size)
  if not screen.has_point(start) and not screen.has_point(end): continue
  drawn[icon]=true
  var delta=end-start
  var dir=delta.normalized()
  if delta.length()>h.size.length(): end=start+dir*h.size.length()
  route(h,cam,start+dir*10.,end-dir*12.,tint)
  if screen.has_point(end):
   h.draw_circle(end,14,h.INK)
   h.draw_arc(end,13.,0.,TAU,30,tint,1.8,true)
   h.glyph(icon,end.x,end.y,tint,.8)

static func targeting(h,sim,a,cam):
 var g=h.game
 if h.atlas.expanded or g.roster or g.options: return
 if g.placement<0:
  if g.squad_ui.ids.size() and not g.squad_ui.drag:
   if h.can_hover and not h.king_panel_at(h.pointer) and not h.atlas.panel.has_point(h.pointer): context_badge(h,sim,a)
  return
 var cursor=h.pointer
 if not Rect2(Vector2.ZERO,h.size).has_point(cursor): return
 if h.king_panel_at(cursor) or h.atlas.panel.has_point(cursor): return
 if g.placement==Cmd.SAIL: h.FleetHUD.preview(h,cam)
 elif Cmd.is_march(g.placement) or g.placement==Cmd.GATHER:
  h.draw_arc(cursor,18,0,TAU,32,h.GOLD,1.8,true)
  h.glyph("pick" if g.placement==Cmd.GATHER else ("guard" if g.placement>=Cmd.DEFEND else "march"),cursor.x,cursor.y,h.GOLD,.86)
 else: build_preview(h,sim,a,cam,cursor)

static func drag_preview(h,chosen,end):
 var g=h.game
 for id in chosen:
  var at=g.world.cam.unproject_position(g.world.pos(g.sim.u[id].p,.12))
  h.icons.ring(h,at,clampf(410/g.zoom,7,18),SEA,1.6)
 var p=(end+Vector2(14,14)).clamp(Vector2.ZERO,h.size-Vector2(62,32))
 h.box(p.x,p.y,59,28,h.INK)
 h.glyph("flag",p.x+13,p.y+14,SEA,.64)
 h.label(p.x+38,p.y+19,str(chosen.size()),14,h.IVORY,h.bold,true)

static func context_badge(h,sim,a):
 var g=h.game
 var ui=g.squad_ui
 var first=sim.u.get(ui.ids[0])
 if not first or not Rect2(Vector2.ZERO,h.size).has_point(h.pointer): return
 var icon="flag"
 var color=SEA
 if not RTS.centre(first,a.t):
  var pin=h.pinned_resource(h.pointer) if ui.worker(g) else null
  var target=pin if pin else ui.context_target(g,g.world.point(h.pointer))
  if not target: return
  if target.k in sim.SITES or target.t==a.t:
   icon="archer" if target.k=="tower" else ("settle" if target.k=="foundation" else "pick")
   color=h.GOLD
  else:
   icon="power"
   color=h.TEAMS[1]
 var p=h.pointer+Vector2(21,22)
 h.draw_circle(p,13,h.INK)
 h.glyph(icon,p.x,p.y,color,.72)

# Only called for deposits currently in sight. Red shows dwindling stock,
# blue the elapsed share of a refill, so zero never looks like a full site.
static func stock_pin(h,sim,b,at,index):
 var remaining=float(b.stock)/maxf(1.,b.capacity)
 var low=remaining<=.2
 var tint=h.TEAMS[1] if low else h.atlas.RESOURCE_COLORS[index]
 if low:
  var wait=ceili(maxf(0.,b.ready_at-sim.clock))
  var caption="Empty  %ds"%wait if not b.stock else "%d left"%b.stock
  h.box(at.x-35,at.y+18,70,18,h.INK)
  h.label(at.x,at.y+31,caption,12,tint,h.bold,true)
  if not b.stock:
   remaining=1.-clampf(float(wait)/sim.Vale.REST,0.,1.)
   tint=h.Field.MANA
 h.bar(at.x-17,at.y+14,34,4,remaining,tint)

static func tower_crew(h,sim,b,q):
 if sim.Garrison.staffed(b): return
 var coming=sim.Garrison.incoming(sim,b)
 var rect=Rect2(q.x-58,q.y-39,116,24)
 h.box(rect.position.x,rect.position.y,116,24,h.INK)
 var tint=SEA if coming else h.GOLD
 h.glyph("archer",q.x-44,q.y-27,tint,.7)
 h.label(q.x+9,q.y-22,"On the way" if coming else "Send archer",14,tint,h.bold,true)
 h.explain(rect,"Vacant tower","Train an archer with 3 after building an Armory.\nSelect the archer and right-click this tower to restore sight and attacks.")
