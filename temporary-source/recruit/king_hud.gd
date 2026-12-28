extends RefCounted
const K=preload("res://kingdoms.gd")
const ORDER_NAMES=["Gather","Auto","March","Guard","Home"]
const ORDER_KEYS=["Q","G","E","⇧ E","F"]
const ORDER_HELP=["Click a deposit to assign all workers. Each farm uses one farmer. Shift + Q sends one worker.",
 "Distribute workers across nearby deposits.","Click a destination or right-click the field to advance.",
 "Click to hold a position or Shift + right-click the field.","Return all groups to the castle. Request help during an alarm."]

static func worker_box(h):
 if h.focused(): return Rect2(h.army_bounds().position,Vector2(36,36))
 return Rect2(h.army_bounds().position+Vector2(293,6),Vector2(100,26))

static func command_panel(h,a,counts):
 var crown=h.game.sim.crowns[a.t]
 var area=h.army_bounds()
 var x=area.position.x
 var y=area.position.y
 h.frame(x,y,area.size.x,area.size.y)
 if h.game.squad_ui.draw(h): return
 var workers=worker_box(h)
 if h.focused():
  h.glyph("villager",x+18,y+18,h.GOLD,.88)
 else:
  h.label(x+14,y+25,"ARMY",15,h.GOLD,h.bold)
  h.label(x+85,y+25,K.GROUPS[h.game.army],16,h.IVORY,h.bold)
  var stance="Guard" if crown.guard[maxi(1,h.game.army)] else "Advance"
  if h.game.army==0:
   for i in [2,3]:
    if crown.guard[i]!=crown.guard[1] or crown.orders[i]!=crown.orders[1]: stance="Split orders"
  h.label(x+197,y+25,stance,14,h.TEAMS[a.t],h.bold)
  h.draw_rect(workers,Color(h.GOLD,.18 if h.hovered(workers) else .07))
  h.glyph("villager",x+309,y+19,h.GOLD,.74)
  h.label(x+324,y+24,"Next   N",14,h.IVORY,h.bold)
 h.explain(workers,"Next villager   ·   N","Select a worker to gather, farm or settle. Drag a box to select several.")
 for i in 4:
  var r=h.squad_box(i)
  var selected=h.game.army==i
  h.gradient(r,Color(h.GOLD,.24) if selected else Color(h.IVORY,.1 if h.hovered(r) else .045),h.BASE)
  h.draw_rect(r,h.GOLD if selected else h.LINE,false,1.)
  if h.focused():
   h.glyph(["flag","soldier","archer","cavalry"][i],r.get_center().x,r.position.y+12,h.GOLD if selected else h.IVORY,.72)
   h.label(r.get_center().x,r.end.y-2,str(counts[i]),11,h.TEAMS[a.t],h.bold,true)
  else:
   h.glyph(["flag","soldier","archer","cavalry"][i],r.position.x+23,r.get_center().y,h.GOLD if selected else h.IVORY,.94)
   h.label(r.position.x+61,r.get_center().y+6,counts[i],17,h.TEAMS[a.t],h.bold,true)
  h.explain(r,K.GROUPS[i]+"   ·   "+str(counts[i]),"Select this group. Click again to locate a unit. T cycles groups.")
 for i in 5:
  var r=h.order_box(i)
  var hot=h.hovered(r) or h.game.placement==h.order_action(i)
  var tint=h.GOLD if hot else (Color("83dcc7") if i<2 else h.IVORY)
  h.draw_rect(r,Color(tint,.13 if hot else .05))
  h.draw_rect(r,tint if hot else h.LINE,false)
  if h.focused():
   h.Field.order(h,r,ORDER_NAMES[i],tint)
  else:
   h.label(r.get_center().x,r.position.y+19,ORDER_NAMES[i],14,tint,h.bold,true)
   h.label(r.get_center().x,r.end.y-7,ORDER_KEYS[i],13,h.GOLD,h.bold,true)
  h.explain(r,ORDER_NAMES[i]+"   ·   "+ORDER_KEYS[i],ORDER_HELP[i])

static func court_panel(h,sim,a):
 var r=h.court()
 var x=r.position.x
 var y=r.position.y
 var f=sim.crowns[a.t].fort
 var race=sim.crowns[a.t].race
 h.frame(x,y,r.size.x,r.size.y)
 h.gradient(r,Color(h.TEAMS[a.t],.09),Color(h.TEAMS[a.t],0.),true)
 h.art.portrait(h,Vector2(x+48,y+52),34,h.Roster.KING,race,h.BRASS,a.hp<=0)
 h.label(x+95,y+42,h.Guide.AGES[f.age],21,h.IVORY,h.title)
 h.glyph("heart",x+103,y+64,h.TEAMS[a.t],.66)
 h.label(x+120,y+69,"%d / %d"%[ceili(a.hp),a.cap],15,h.IVORY,h.bold)
 h.bar(x+96,y+79,133,5,a.hp/a.cap,h.TEAMS[a.t])
 var progress=clampf(f.study/sim.Fort.RESEARCH,0.,1.)
 h.glyph("academy",x+25,y+113,h.GOLD,.84)
 h.bar(x+48,y+110,130,7,progress,h.GOLD)
 for i in [1,2]: h.box(x+48+130.*i/3.,y+108,2,11,h.IVORY)
 h.label(x+208,y+119,"%d%%"%floori(progress*100),14,h.GOLD,h.bold,true)
 h.explain(Rect2(x,y,248,94),"Locate King   ·   Space","Click to return to the courtyard. Drag to select units. The King stays here.\n"+K.ARMY[race])
 h.explain(Rect2(x,y+94,248,54),"Research   ·   M","Each mark opens a choice in City (F2). Invest at a University to advance.")

static func group_click(h,p):
 var game=h.game
 if worker_box(h).has_point(p):
  game.squad_ui.next_worker(game)
  return
 for j in 4:
  if not h.squad_box(j).has_point(p): continue
  game.placement=-1
  if game.army==j:
   for b in game.sim.u.values():
    var group=K.group(b.k)
    if b.t==game.side and b.hp>0 and b.job!=-2 and not b.has("royal") and group>0 and j in [0,group]:
     game.focus=b.p
     break
  game.army=j
 for i in 5:
  if not h.order_box(i).has_point(p): continue
  var action=h.order_action(i)
  if action in [game.Cmd.AUTO_GATHER,game.Cmd.HOME_GUARD]:
   game.placement=-1
   game.issue(action,Vector2.ZERO)
  else: game.placement=action if game.placement!=action else -1
