extends RefCounted
const Cmd=preload("res://commands.gd")
const Navy=preload("res://navy.gd")
const PANEL=Rect2(18,752,259,128)
const HEADER=Rect2(24,756,247,32)
const SEA=Color("7ae1dc")
const DIM=Color("78909e")
const ICONS=["anchor","warship","transport","sail","transfer"]
const NAMES=["Shipbuilding","Warship","Transport","Sail fleet","Transfer troops"]
const HINTS=["Unlock both ships at the University.","Engages visible enemies automatically.","Carries six soldiers, archers, scouts or cavalry.",
 "Click at sea or on the coast. Press J over the map for an immediate order.","Within 12 m, empty ships board troops and loaded ships land them. Sinking loses passengers."]

static func button(i):
 return Rect2(25+i*50,790,45,52)

static func click(game,p):
 var sim=game.sim
 var a=sim.u[game.me]
 var ships=sim.navy.fleet(sim,a.t)
 if HEADER.has_point(p) and not ships.is_empty():
  var next=0
  for i in ships.size():
   if game.focus.distance_to(ships[i].p)<2.: next=(i+1)%ships.size()
  game.focus=ships[next].p
  game.placement=-1
 for i in 5:
  if not button(i).has_point(p): continue
  var action=Cmd.SHIPBUILDING+i
  if action==Cmd.SAIL and sim.navy.restriction(sim,a.t,action,ships)=="":
   game.placement=-1 if game.placement==action else action
  else:
   game.placement=-1
   game.issue(action,Vector2.ZERO)

static func draw(h,sim,a):
 var ships=sim.navy.fleet(sim,a.t)
 var f=sim.crowns[a.t].fort
 var ready=f.get("naval",false)
 var loaded=0
 var seats=0
 for b in ships:
  if b.k=="transport":
   seats+=Navy.BERTHS
   loaded+=b.aboard
 h.frame(PANEL.position.x,PANEL.position.y,PANEL.size.x,PANEL.size.y)
 h.glyph("anchor",40,773,SEA,.86)
 h.label(58,779,"FLEET",16,h.GOLD,h.bold)
 if ready:
  h.glyph("warship",139,772,h.IVORY,.78)
  h.label(154,778,"%d/%d"%[ships.size(),Navy.LIMIT],15,h.IVORY,h.bold)
  h.glyph("villager",211,772,SEA,.7)
  h.label(225,778,"%d/%d"%[loaded,seats],15,SEA,h.bold)
  h.explain(HEADER,"Locate fleet","Click to cycle through ships. Counts show hulls and occupied seats.")
 else:
  h.glyph("academy",135,773,SEA if sim.has(a.t,"academy") else DIM,.77)
  for j in 3:
   h.box(156+j*25,769,21,7,SEA if f.age>=j else h.LINE)
  h.glyph("lock" if f.age<2 else "anchor",248,772,h.GOLD,.72)
  h.explain(HEADER,"Civilization level %d / 3"%(f.age+1),"Reach level 3 and build a University to research shipbuilding.")
 var selected=-1
 for i in 5:
  var r=button(i)
  var reason=sim.navy.restriction(sim,a.t,Cmd.SHIPBUILDING+i,ships)
  var active=i==3 and h.game.placement==Cmd.SAIL
  var hover=h.hovered(r)
  var c=SEA if active or hover else (h.IVORY if reason=="" else DIM)
  if hover: selected=i
  h.gradient(r,Color(c,.21 if active or hover else .10),h.BASE)
  h.draw_rect(r,SEA if active else h.LINE,false,1.)
  h.glyph("check" if i==0 and ready else ICONS[i],r.get_center().x,807,SEA if i==0 and ready else c,.98)
  h.label(r.get_center().x,837,"IOPJK"[i],14,h.GOLD if reason=="" else DIM,h.bold,true)
  var text=HINTS[i]
  if i<3: text=("%d gold  ·  %d wood\n"%Navy.COST[i])+text
  h.explain(r,NAMES[i]+"   ·   "+"IOPJK"[i],text+("\n"+reason if reason!="" else ""))
 if selected<0 and not ready:
  if f.age<2 or not sim.has(a.t,"academy"):
   h.label(148,866,"Level 3   ·   University required" if f.age<2 else "Build a University",14,h.FAINT,h.bold,true)
   return
  selected=0
 if selected in [0,1,2] and not (selected==0 and ready):
  var cost=Navy.COST[selected]
  h.label(28,866,["Research","Warship","Transport"][selected],14,h.FAINT,h.bold)
  for j in 2:
   h.atlas.resource(Vector2(139+67*j,861),j,1.25)
   h.label(152+67*j,866,str(cost[j]),15,h.IVORY if sim.banks[a.t][j]>=cost[j] else h.TEAMS[1],h.bold)
 else:
  var tip="Click header to locate fleet" if ships.size() else "Choose a ship to launch"
  if h.game.placement==Cmd.SAIL: tip="Select coast or sea    ·    Esc"
  elif selected==4: tip="Transfer range    ·    12 m"
  h.label(148,866,tip,14,SEA,h.bold,true)

static func mark(h,b,p):
 h.box(p.x-34,p.y-24,68,27,h.INK)
 h.glyph(b.k,p.x-19,p.y-11,SEA,.8)
 h.label(p.x+11,p.y-6,"%d/%d"%[b.aboard,Navy.BERTHS] if b.k=="transport" else "%d%%"%roundi(b.hp*100/b.cap),12,h.IVORY,h.bold,true)
 h.bar(p.x-34,p.y+2,68,3,b.hp/b.cap,SEA)

static func preview(h,cam):
 var cursor=h.get_local_mouse_position()
 if h.atlas.expanded or h.atlas.panel.has_point(cursor) or PANEL.has_point(cursor): return
 var sim=h.game.sim
 var p=sim.clamp_map(h.game.world.point(cursor))
 var target=cam.unproject_position(h.game.world.pos(Vector2(sim.navy.destination(p))*Navy.CELL))
 var frame=Rect2(294,94,h.size.x-328,h.size.y-248)
 var offscreen=not frame.has_point(target)
 target=target.clamp(frame.position,frame.end)
 if offscreen: h.label(target.x,target.y+35,"M   View coast",14,h.IVORY,h.bold,true)
 if cursor.distance_to(target)>1: h.draw_dashed_line(cursor,target,SEA,1.8,5.)
 h.draw_circle(target,17,h.INK)
 h.glyph("anchor",target.x,target.y,h.GOLD,1.)
