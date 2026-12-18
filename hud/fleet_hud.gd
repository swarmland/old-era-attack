extends RefCounted
const Cmd=preload("res://sim/commands.gd")
const Navy=preload("res://sim/navy.gd")
const TOP=214
const PANEL=Rect2(18,TOP,259,128)
const HEADER=Rect2(24,TOP+4,247,32)
const SEA=Color("7ae1dc")
const DIM=Color("78909e")
const ICONS=["anchor","warship","transport","sail","transfer"]
const NAMES=["Shipbuilding","Warship","Transport","Sail fleet","Transfer troops"]
const HINTS=["Unlock both ships at the University.","Engages visible enemies automatically.","Carries six troops or one trained siege engine. Siege boards first.",
 "Click at sea or on the coast. Press J over the map for an immediate order.","Within 12 m, empty ships board troops and loaded ships land them. Sinking loses passengers."]

const STRIP=Rect2(16,84,235,36)
const LOCATE=Rect2(16,84,45,36)

static func bounds(f,compact=false):
 if compact: return STRIP if f.age>=2 else Rect2()
 return Rect2(18,TOP,259,42) if f.age<2 else PANEL

static func button(i,compact=false):
 if compact: return Rect2(LOCATE.end.x+38*i,STRIP.position.y,36,36)
 return Rect2(25+i*50,TOP+38,45,52)

static func click(game,p):
 var sim=game.sim
 var a=sim.u[game.me]
 if sim.crowns[a.t].fort.age<2: return
 var ships=sim.navy.fleet(sim,a.t)
 var compact=game.hud.focused()
 var locate=LOCATE if compact else HEADER
 if locate.has_point(p) and not ships.is_empty():
  var next=0
  for i in ships.size():
   if game.focus.distance_to(ships[i].p)<2.: next=(i+1)%ships.size()
  game.focus=ships[next].p
  game.placement=-1
 for i in 5:
  if not button(i,compact).has_point(p): continue
  var action=Cmd.SHIPBUILDING+i
  if action==Cmd.SAIL and sim.navy.restriction(sim,a.t,action,ships)=="":
   game.placement=-1 if game.placement==action else action
  else:
   game.placement=-1
   game.issue(action,Vector2.ZERO)

static func draw(h,sim,a):
 var f=sim.crowns[a.t].fort
 var compact=h.focused()
 var panel=bounds(f,compact)
 if not panel.has_area(): return
 h.frame(panel.position.x,panel.position.y,panel.size.x,panel.size.y)
 if not compact: h.glyph("anchor",40,TOP+21,SEA,.86)
 if f.age<2:
  h.label(58,TOP+27,"Fleet",16,h.IVORY,h.bold)
  h.glyph("lock",154,TOP+21,h.FAINT,.72)
  h.label(173,TOP+27,"Steel age",15,h.FAINT,h.bold)
  h.explain(panel,"Fleet   ·   Steel age","Build a University and invest in Craft and Steel through City (F2).")
  return
 var ships=sim.navy.fleet(sim,a.t)
 var ready=f.get("naval",false)
 var loaded=0
 var seats=0
 for b in ships:
  if b.k=="transport":
   seats+=Navy.BERTHS
   loaded+=Navy.occupied_seats(b)
 if not compact: h.label(58,TOP+27,"FLEET",16,h.GOLD,h.bold)
 if compact:
  var center=LOCATE.get_center()
  h.glyph("warship",center.x-8,center.y,SEA,.7)
  h.label(center.x+10,center.y+5,str(ships.size()),13,h.IVORY,h.bold,true)
  h.explain(LOCATE,"Locate fleet","Click to cycle ships. %d/%d hulls   ·   %d/%d seats occupied."%[ships.size(),Navy.LIMIT,loaded,seats])
 elif ready:
  h.glyph("warship",139,TOP+20,h.IVORY,.78)
  h.label(154,TOP+26,"%d/%d"%[ships.size(),Navy.LIMIT],15,h.IVORY,h.bold)
  h.glyph("villager",211,TOP+20,SEA,.7)
  h.label(225,TOP+26,"%d/%d"%[loaded,seats],15,SEA,h.bold)
  h.explain(HEADER,"Locate fleet","Click to cycle through ships. Counts show hulls and occupied seats.")
 else:
  h.label(137,TOP+27,"Steel age",15,SEA,h.bold)
  h.explain(HEADER,"Shipbuilding","Research at a University to launch ships.")
 var selected=-1
 for i in 5:
  var r=button(i,compact)
  var reason=sim.navy.restriction(sim,a.t,Cmd.SHIPBUILDING+i,ships)
  var active=i==3 and h.game.placement==Cmd.SAIL
  var hover=h.hovered(r)
  var c=SEA if active or hover else (h.IVORY if reason=="" else DIM)
  if hover: selected=i
  h.gradient(r,Color(c,.21 if active or hover else .10),h.BASE)
  h.draw_rect(r,SEA if active else h.LINE,false,1.)
  if i in [1,2]:
   var pos=Vector2(r.get_center().x,r.get_center().y if compact else TOP+55)
   h.art.badge(h,pos,h.art.TROOPS[ICONS[i]],26,SEA if active else h.LINE,Color.WHITE if reason=="" else DIM)
  else: h.glyph("check" if i==0 and ready else ICONS[i],r.get_center().x,r.get_center().y if compact else TOP+55,SEA if i==0 and ready else c,.98)
  if not compact: h.label(r.get_center().x,TOP+85,"IOPJK"[i],14,h.GOLD if reason=="" else DIM,h.bold,true)
  var text=HINTS[i]
  if i in [1,2]: text="%d food   ·   "%sim.Production.FOOD+text
  if i<3: text=("%d gold  ·  %d wood\n"%Navy.COST[i])+text
  h.explain(r,NAMES[i]+"   ·   "+"IOPJK"[i],text+("\n"+reason if reason!="" else ""))
 if compact: return
 if selected<0 and not ready:
  if not sim.has(a.t,"academy"):
   h.label(148,TOP+114,"Build a University",14,h.FAINT,h.bold,true)
   return
  selected=0
 if selected in [0,1,2] and not (selected==0 and ready):
  var cost=Navy.COST[selected]
  h.label(28,TOP+114,["Research","Warship","Transport"][selected],14,h.FAINT,h.bold)
  for j in 2:
   h.atlas.resource(Vector2(139+67*j,TOP+109),j,1.25)
   h.label(152+67*j,TOP+114,str(cost[j]),15,h.IVORY if sim.banks[a.t][j]>=cost[j] else h.TEAMS[1],h.bold)
 else:
  var tip="Click header to locate fleet" if ships.size() else "Choose a ship to launch"
  if h.game.placement==Cmd.SAIL: tip="Select coast or sea    ·    Esc"
  elif selected==4: tip="Transfer range    ·    12 m"
  h.label(148,TOP+114,tip,14,SEA,h.bold,true)

static func mark(h,b,p):
 h.box(p.x-34,p.y-24,68,27,h.INK)
 h.glyph(b.k,p.x-19,p.y-11,SEA,.8)
 h.label(p.x+11,p.y-6,("Siege" if b.get("heavy",false) else "%d/%d"%[b.aboard,Navy.BERTHS]) if b.k=="transport" else "%d%%"%roundi(b.hp*100/b.cap),12,h.IVORY,h.bold,true)
 h.bar(p.x-34,p.y+2,68,3,b.hp/b.cap,SEA)

static func preview(h,cam):
 var cursor=h.get_local_mouse_position()
 if h.atlas.expanded or h.atlas.panel.has_point(cursor) or h.king_panel_at(cursor): return
 var sim=h.game.sim
 var p=sim.clamp_map(h.game.world.point(cursor))
 var target=cam.unproject_position(h.game.world.pos(Vector2(sim.navy.destination(p))*Navy.CELL))
 var frame=Rect2(294,94,h.size.x-328,h.size.y-248)
 if h.focused(): frame=Rect2(32,66,h.size.x-64,h.size.y-162)
 var offscreen=not frame.has_point(target)
 target=target.clamp(frame.position,frame.end)
 if offscreen: h.label(target.x,target.y+35,"M   View coast",14,h.IVORY,h.bold,true)
 if cursor.distance_to(target)>1: h.draw_dashed_line(cursor,target,SEA,1.8,5.)
 h.draw_circle(target,17,h.INK)
 h.glyph("anchor",target.x,target.y,h.GOLD,1.)
