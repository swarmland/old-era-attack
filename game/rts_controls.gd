extends RefCounted
const RTS=preload("res://sim/rts.gd")
const P=preload("res://sim/production.gd")
const Cmd=preload("res://sim/commands.gd")
const ORDER_NAMES={
 RTS.MOVE:"Moving",RTS.MARCH:"Marching",RTS.HOLD:"Holding",RTS.ATTACK:"Attacking",
 RTS.BUILD:"Building",RTS.GARRISON:"Heading to tower"
}
const NEW_TOWN=1001
const NEW_WALL=1002
var anchor=null
var ids=PackedInt32Array()
var groups={}
var start=Vector2.ZERO
var end=Vector2.ZERO
var drag=false
var previous=PackedInt32Array()
var last_worker=-1

const Display=preload("res://hud/rts_hud.gd")

func locate(g):
 if not ids.is_empty(): g.focus=g.sim.u[ids[0]].p

func select(g,chosen,center):
 clear()
 ids=chosen.duplicate()
 g.placement=-1
 prune(g)
 if center: locate(g)

func save_group(key):
 if ids.is_empty(): groups.erase(key)
 else: groups[key]=ids.duplicate()

func recall_group(g,key):
 if groups.has(key): select(g,groups[key],true)

func next_worker(g,idle_only=false):
 var found=null
 for b in g.sim.u.values():
  if b.k!="villager" or not RTS.controls(b,g.side): continue
  if idle_only and Display.duty(g.sim,b)!=4: continue
  if not found: found=b
  if b.id>last_worker:
   found=b
   break
 if found:
  clear()
  last_worker=found.id
  ids.append(found.id)
  g.focus=found.p
  g.placement=-1
 elif idle_only: g.sim.note(g.sim.u[g.me],"All villagers busy")

func clear():
 ids.clear()
 drag=false

func prune_list(g,list):
 for i in range(list.size()-1,-1,-1):
  var b=g.sim.u.get(list[i])
  if not RTS.controls(b,g.side) and not RTS.centre(b,g.side): list.remove_at(i)

func prune(g):
 prune_list(g,ids)
 for key in groups.keys():
  prune_list(g,groups[key])
  if groups[key].is_empty(): groups.erase(key)

func worker(g): return has_kind(g,"villager")

func has_kind(g,kind):
 for id in ids:
  if g.sim.u.has(id) and g.sim.u[id].k==kind: return true
 return false

func pick(g,e):
 prune(g)
 start=e.position
 end=start
 drag=true
 previous=ids.duplicate() if e.shift_pressed else PackedInt32Array()
 ids=previous.duplicate()
 var p=g.world.point(start)
 var chosen=null
 var best=INF
 for b in g.sim.u.values():
  var building=RTS.centre(b,g.side)
  if not building and not RTS.controls(b,g.side): continue
  var foot=g.world.cam.unproject_position(g.world.pos(b.p))
  var head=g.world.cam.unproject_position(g.world.pos(b.p,3. if building else 1.4))
  var dist=Geometry2D.get_closest_point_to_segment(start,foot,head).distance_to(start)
  if dist>maxf(9.,(b.r+.2)*g.hud.size.y/g.zoom): continue
  var score=dist+(.1*b.p.distance_to(p))+(100 if building else 0)
  if score<best:
   best=score
   chosen=b
 if not chosen: return
 if RTS.centre(chosen,g.side):
  ids=PackedInt32Array([chosen.id])
  return
 if ids.size() and RTS.centre(g.sim.u.get(ids[0]),g.side): ids.clear()
 if e.double_click:
  for b in g.sim.u.values():
   if b.k==chosen.k and RTS.controls(b,g.side) and not ids.has(b.id) and g.world.cam.is_position_in_frustum(g.world.pos(b.p)) and ids.size()<RTS.LIMIT: ids.append(b.id)
 elif ids.has(chosen.id): ids.remove_at(ids.find(chosen.id))
 elif ids.size()<RTS.LIMIT: ids.append(chosen.id)

func box():
 return Rect2(start,end-start).abs()

func input(g,e):
 if not drag: return false
 if e is InputEventMouseMotion:
  end=e.position
  return true
 if not e is InputEventMouseButton: return false
 drag=false
 if e.button_index!=1 or e.pressed: return false
 end=e.position
 if start.distance_to(end)<6: return true
 ids=box_members(g)
 return true

func box_members(g):
 var chosen=previous.duplicate()
 prune_list(g,chosen)
 if chosen.size() and RTS.centre(g.sim.u.get(chosen[0]),g.side): chosen.clear()
 var rect=box()
 for b in g.sim.u.values():
  if chosen.size()>=RTS.LIMIT: break
  if not RTS.controls(b,g.side) or chosen.has(b.id): continue
  if rect.has_point(g.world.cam.unproject_position(g.world.pos(b.p,.65))): chosen.append(b.id)
 return chosen

func context(g,p,shift=false):
 prune(g)
 if ids.is_empty(): return
 if RTS.centre(g.sim.u[ids[0]],g.side): return g._unit_command(RTS.RALLY,p)
 var chosen=context_target(g,p)
 if chosen:
  if chosen.t==g.side and chosen.k=="tower": return g._unit_command(RTS.GARRISON,chosen.p,chosen.id)
  var work=chosen.k in g.sim.SITES or chosen.t==g.side
  return g._unit_command(RTS.WORK if work else RTS.ATTACK,chosen.p,chosen.id)
 g._unit_command(RTS.MARCH if shift else RTS.MOVE,p)

func context_target(g,p):
 var workers=worker(g)
 var archers=has_kind(g,"archer")
 var best=INF
 var chosen=null
 for b in g.sim.u.values():
  if b.hp<=0: continue
  var d=p.distance_to(b.p)
  if archers and b.k=="tower" and b.t==g.side:
   var roof=g.world.point(g.world.cam.unproject_position(g.world.pos(b.p,g.sim.Garrison.deck(b)+2.)))
   d=p.distance_to(Geometry2D.get_closest_point_to_segment(p,b.p,roof))
   if d<best and d<=b.r+g.zoom*.025:
    chosen=b
    best=d
   continue
  if d>=best or d>b.r+g.zoom*.025: continue
  var job=b.k in g.sim.SITES or (b.t==g.side and b.k in ["farm","foundation"])
  if (workers and job) or RTS.hostile(g.sim,g.side,b):
   chosen=b
   best=d
 return chosen

func shortcut(g,e):
 prune(g)
 if e.keycode>=KEY_1 and e.keycode<=KEY_9:
  if e.ctrl_pressed:
   save_group(e.keycode)
   return true
  if e.alt_pressed:
   recall_group(g,e.keycode)
   return true
 if e.keycode==KEY_N:
  next_worker(g,e.shift_pressed)
  return true
 if e.keycode==KEY_T:
  clear()
  g.placement=-1
 if e.keycode==KEY_B:
  g.placement=NEW_TOWN
  return true
 if ids.is_empty(): return false
 if e.keycode in [KEY_H,KEY_G,KEY_E,KEY_Q]: g.placement=-1
 if e.keycode==KEY_H:
  g._unit_command(RTS.HOLD)
  return true
 if e.keycode==KEY_G:
  g._unit_command(RTS.AUTO)
  return true
 if e.keycode==KEY_E:
  g._unit_command(RTS.MARCH,g.aim_point())
  return true
 if e.keycode==KEY_Q:
  if e.shift_pressed: return false
  var pin=g.hud.pinned_resource(g.get_viewport().get_mouse_position())
  context(g,pin.p if pin and worker(g) else g.aim_point())
  return true
 return false

func start_wall(g):
 g.hud.city.opened=false
 g.placement=NEW_WALL
 drag=false
 anchor=null
 if not worker(g): clear()

func place(g,p):
 prune(g)
 var index=Cmd.production_index(g.placement)
 if g.placement==NEW_WALL:
  if anchor==null:
   anchor=RTS.Wall.snap(g.sim,g.side,g.sim.clamp_map(p))
   return
  if not g._unit_command(RTS.WALL,anchor,-1,RTS.Wall.shape(anchor,p)): return
  anchor=null
 elif g.placement==NEW_TOWN or index>=P.ARMORY:
  if not g._unit_command(RTS.BUILD,p,-1,RTS.SETTLE if g.placement==NEW_TOWN else index): return
 elif ids.size() and g.placement==Cmd.GATHER: context(g,p)
 elif ids.size() and Cmd.is_march(g.placement): g._unit_command(RTS.MARCH,p)
 else: g.issue(g.placement,p)
 g.placement=-1

func train(g,index):
 prune(g)
 if ids.size():
  var b=g.sim.u[ids[0]]
  if RTS.centre(b,g.side):
   return g._unit_command(RTS.TRAIN,Vector2.ZERO,-1,index)
 g.issue(Cmd.production(index))

func click(h,p):
 var g=h.game
 prune(g)
 if ids.is_empty(): return false
 var workers=worker(g)
 if RTS.centre(g.sim.u[ids[0]],g.side):
  if h.order_box(0).has_point(p): train(g,P.VILLAGER)
  if h.order_box(4).has_point(p):
   clear()
   g.placement=-1
  return true
 for i in 5:
  if not h.order_box(i).has_point(p): continue
  g.placement=-1
  match i:
   0: g.placement=Cmd.GATHER if workers else Cmd.ADVANCE
   1: g._unit_command(RTS.HOLD)
   2:
    if workers: g.placement=Cmd.FARM
    else: g._unit_command(RTS.AUTO)
   3:
    if workers: g.placement=NEW_TOWN
    else: g._unit_command(RTS.MARCH,g.sim.Fort.point(g.side,g.sim.Fort.MUSTER))
   4: clear()
 return true

func draw_drag(h):
 if drag and start.distance_to(end)>=6:
  h.draw_rect(box(),Color("60f5d32a"))
  h.draw_rect(box(),Color("60f5d3"),false,1.5)
  Display.drag_preview(h,box_members(h.game),end)

func draw(h):
 draw_drag(h)
 var g=h.game
 prune(g)
 if ids.is_empty(): return false
 var b=g.sim.u[ids[0]]
 var town=RTS.centre(b,g.side)
 var workers=worker(g)
 var area=h.army_bounds()
 var x=area.position.x+14
 var y=area.position.y
 var counts={}
 for id in ids:
  var k=g.sim.u[id].k
  counts[k]=counts.get(k,0)+1
 var names=[]
 for k in counts:
  var title=P.display_name(k)
  if counts[k]>1 and k not in ["siege","cavalry"]: title+="s"
  names.append("%d %s"%[counts[k],title])
 if not h.focused(): h.label(x,y+23,"   ".join(names).left(42),16,h.GOLD,h.bold)
 var task="Right-click to move or focus an enemy"
 if workers: task="Right-click a resource, farm or building site"
 elif has_kind(g,"archer"): task="Right-click a tower to station one archer"
 if town: task="Train with 1–6   ·   Right-click sets rally"
 if not h.focused(): h.label(x,y+46,task,15,h.IVORY,h.bold)
 var detail="Ctrl + 1–9   Save    ·    Alt + 1–9   Recall"
 if town:
  detail="Rally set" if b.has("rally_point") else "Recruits muster here"
  if b.k=="academy":
   task=P.CATALOG[P.ACADEMY].hint
   detail="Cavalry · Siege · Fleet"
 elif b.has("directive"):
  var d=b.directive
  detail=Display.march_status(ids,g.world.models) if d.verb==RTS.MARCH else ORDER_NAMES.get(d.verb,"")
  if d.verb==RTS.BUILD and g.sim.u.has(d.target):
   var project=g.sim.u[d.target]
   detail+=" %s   ·   %d%%"%[P.display_name(project.blueprint),project.progress*100]
 elif b.k=="villager" and g.sim.u.has(b.job): detail="Working   ·   "+g.sim.u[b.job].k.capitalize()
 if not h.focused(): h.label(x,y+70,detail,14,h.TEAMS[g.side],h.bold)
 var order=Display.summary(h,names,task,detail) if h.focused() else -1
 var labels=["Gather","Hold","Farm","Settle","Clear"] if workers else ["March","Hold","Auto","Home","Clear"]
 var keys=["Q","H","Y","B","Esc"] if workers else ["E","H","G","","Esc"]
 if town:
  labels=["Worker","","","","Clear"]
  keys=["1","","","","Esc"]
 for i in 5:
  if labels[i]=="": continue
  var r=h.order_box(i)
  if h.focused():
   var active=false
   if not town:
    if g.placement>=0:
     active=(i==0 and g.placement==(Cmd.GATHER if workers else Cmd.ADVANCE)) or (workers and ((i==2 and g.placement==Cmd.FARM) or (i==3 and g.placement==NEW_TOWN)))
    else:
     active=(i==0 and not workers and order==RTS.MARCH) or (i==1 and order==RTS.HOLD)
   var tint=h.GOLD if h.hovered(r) or active else h.IVORY
   h.finish.face(h,r,h.hovered(r),active)
   if active: h.box(r.position.x+2,r.end.y-3,r.size.x-4,2,h.GOLD)
   var icon=Rect2(r.position+Vector2(0,2),Vector2(r.size.x,27))
   h.Field.order(h,icon,labels[i],h.GOLD)
   h.label(r.get_center().x,r.end.y-6,labels[i],16,tint,h.bold,true)
   h.explain(r,labels[i]+"   "+keys[i],Display.HELP[labels[i]])
  else:
   h.draw_rect(r,Color(h.GOLD,.15 if h.hovered(r) else .05))
   h.draw_rect(r,h.GOLD if h.hovered(r) else h.LINE,false)
   h.label(r.get_center().x,r.position.y+19,labels[i],14,h.IVORY,h.bold,true)
   h.label(r.get_center().x,r.end.y-7,keys[i],13,h.GOLD,h.bold,true)
  if i==3 and workers: h.explain(r,"Settlement   ·   125 wood + 40 stone","Scout open land 42 m from either castle. Build and recruit within 27 m.")
 return true
