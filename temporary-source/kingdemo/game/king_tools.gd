extends RefCounted

# The open tray is local UI state. Commands still use the same paths as hotkeys.
const P=preload("res://production.gd")
const RTS=preload("res://rts.gd")
enum { CLOSED, ORDERS, TRAIN, BUILD }
const RESERVE=11
const WALL=12
const SETTLE=13
const TRAINING=[P.VILLAGER,P.SOLDIER,P.ARCHER,P.SCOUT,P.CAVALRY,P.SIEGE,RESERVE]
const BUILDINGS=[P.FARM,SETTLE,P.ARMORY,P.STABLE,P.ACADEMY,P.TOWER,WALL]
const NAMES=["","Orders","Train","Build"]
const ICONS=["","flag","soldier","settle"]
const HELP=["","Select a squad or direct your selected units.",
 "Recruit soldiers and villagers or deploy the royal guard.","Place farms, settlements, military buildings and defenses."]
var page=CLOSED

func current(h):
 if h.city.opened: return CLOSED
 if page==CLOSED and h.game.squad_ui.ids.size(): return ORDERS
 return page

func tab(h,i):
 return Rect2(h.court().end.x+6+(i-1)*106,h.court().position.y,102,36)

func dock(h):
 return h.court().merge(h.city.button(h))

func tray(h):
 match current(h):
  ORDERS: return h.army_bounds()
  TRAIN,BUILD: return Rect2(h.size.x*.5-308,h.court().position.y-71,616,65)
 return Rect2()

func top(h):
 var r=tray(h)
 return r.position.y if r.has_area() else h.court().position.y

func items(h):
 match current(h):
  TRAIN: return TRAINING
  BUILD: return BUILDINGS
 return []

func tile(h,index):
 var slot=items(h).find(index)
 if slot<0: return Rect2()
 return Rect2(tray(h).position+Vector2(4+87*slot,4),Vector2(84,57))

func click(h,p):
 var g=h.game
 for i in [ORDERS,TRAIN,BUILD]:
  if not tab(h,i).has_point(p): continue
  var active=current(h)==i
  h.city.opened=false
  g.placement=-1
  page=CLOSED if active or (i==ORDERS and g.squad_ui.ids.size()) else i
  if active and i==ORDERS: g.squad_ui.locate(g)
  return true
 if not tray(h).has_point(p): return false
 if current(h)==ORDERS:
  if not g.squad_ui.click(h,p): h.KingHUD.group_click(h,p)
  if g.placement>=0 or g.squad_ui.ids.size(): page=CLOSED
  return true
 for j in items(h):
  if not tile(h,j).has_point(p): continue
  if page==BUILD:
   page=CLOSED
   if not g.squad_ui.worker(g): g.squad_ui.clear()
  match j:
   SETTLE: g.placement=g.squad_ui.NEW_TOWN
   WALL: g.squad_ui.start_wall(g)
   _: h.production_click(j)
  return true
 return true

func draw(h,sim,a,totals):
 var g=h.game
 var ui=g.squad_ui
 ui.prune(g)
 for i in [ORDERS,TRAIN,BUILD]:
  var r=tab(h,i)
  var active=current(h)==i
  var tint=h.GOLD if active else h.IVORY
  h.Field.plate(h,r)
  if active or h.hovered(r):
   h.draw_rect(r,Color(h.GOLD,.14 if active else .07))
   h.box(r.position.x,r.position.y,r.size.x,2,h.GOLD)
  h.glyph(ICONS[i],r.position.x+21,r.get_center().y,h.GOLD if active else h.Field.LIFE,.81)
  h.label(r.position.x+41,r.position.y+23,NAMES[i],16,tint,h.bold)
  var hint="Click to locate your selection. Esc clears it." if i==ORDERS and ui.ids.size() else HELP[i]
  h.explain(r,NAMES[i],hint)
 if current(h)==ORDERS:
  h.KingHUD.command_panel(h,a,totals.army)
 elif ui.drag and ui.start.distance_to(ui.end)>=6:
  ui.draw_drag(h)
 h.Field.Command.selection(h)
 if items(h).is_empty(): return
 h.Field.plate(h,tray(h))
 var crown=sim.crowns[a.t]
 for j in items(h):
  var r=tile(h,j)
  if j<RESERVE:
   h.production_tile(sim,a,j,crown.race,sim.banks[a.t],totals)
   continue
  var icon="guard"
  var name="Royal guard"
  var key="U"
  var hint="Two defenders for 60 gold, 80 stone and %d food."%(2*P.FOOD)
  if j==WALL:
   icon="rampart"
   name="Wall"
   key="R"
   hint="%d wood + %d stone per section. Choose both ends near a keep or settlement."%[RTS.Wall.WOOD,RTS.Wall.STONE]
  elif j==SETTLE:
   icon="settle"
   name="Settlement"
   key="B"
   hint="%d wood + %d stone. Establish a new base for recruitment and construction."%[RTS.WOOD,RTS.STONE]
  elif crown.fort.reinforced:
   icon="check"
   hint="Already deployed"
  h.draw_rect(r,Color(h.GOLD,.15 if h.hovered(r) else .05))
  var center=Vector2(r.get_center().x,r.position.y+20)
  if icon=="check": h.glyph(icon,center.x,center.y,h.TEAMS[0])
  else: h.art.badge(h,center,h.art.TROOPS[icon],32,h.BRASS)
  h.label(r.position.x+8,r.position.y+14,key,13,h.GOLD,h.bold,true)
  h.label(r.get_center().x,r.end.y-7,name,14,h.IVORY,h.bold,true)
  h.explain(r,name+"   ·   "+key,hint)
