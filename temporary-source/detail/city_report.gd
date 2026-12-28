extends RefCounted

# A read-only view of the local team's state. Clicks use the same selection,
# placement and training paths as the field controls.
const P=preload("res://production.gd")
const Guide=preload("res://.tmp/detail/objective_guide.gd")
const RTS=preload("res://rts.gd")
const KINDS=P.JOBS+["warship","transport"]
const SEA=Color("6ae3cc")
var investments=preload("res://.tmp/detail/investment_panel.gd").new()
var siege_open=false
var opened=false:
 set(value):
  opened=value
  if not value:
   investments.reset()
   siege_open=false
var last_kind=""
var last_id=-1

func button(h):
 if h.focused(): return Rect2(h.tools.tab(h,h.tools.BUILD).end.x+6,h.court().position.y,162,h.court().size.y)
 return Rect2(284,84,160,36)

func wall_button(h):
 if h.focused(): return Rect2()
 return Rect2(button(h).end.x+5,84,84,36)

func panel(h):
 var height=444
 if h.focused() and not investments.active: height=320 if siege_open else 244
 return Rect2(16 if h.focused() else 284,124,400,height)

func siege_button(h):
 return Rect2(panel(h).position+Vector2(12,158),Vector2(376,30))

func water_button(h):
 return Rect2(panel(h).position+Vector2(12,194),Vector2(376,40))

func chip(h,i):
 return Rect2(panel(h).position+Vector2(10+i*48,36),Vector2(44,44))

func action(h):
 return Rect2(panel(h).position+Vector2(12,277),Vector2(376,32))

func contains(h,p):
 return wall_button(h).has_point(p) or button(h).has_point(p) or (opened and panel(h).has_point(p))

func toggle(g):
 g.hud.tools.page=g.hud.tools.CLOSED
 opened=not opened
 if opened:
  g.placement=-1
  g.squad_ui.drag=false

static func groups(g):
 var out={}
 for kind in KINDS: out[kind]=PackedInt32Array()
 for b in g.sim.u.values():
  if b.t!=g.side or b.hp<=0 or not out.has(b.k): continue
  if RTS.controls(b,g.side) or b.k in ["warship","transport"]: out[b.k].append(b.id)
 return out

func locate(g,kind):
 var ids=groups(g)[kind]
 if ids.is_empty(): return
 var index=(ids.find(last_id)+1)%ids.size() if last_kind==kind else 0
 last_id=ids[index]
 last_kind=kind
 var b=g.sim.u[last_id]
 if kind in P.JOBS: g.squad_ui.select(g,ids,false)
 else: g.squad_ui.clear()
 g.placement=-1
 g.focus=b.p
 var region=g.sim.Vale.Isles.region(b.p)
 var where=g.sim.Vale.Isles.NAMES[region] if region>=0 else ("Sea" if not kind in P.JOBS else "Bridge")
 g.sim.note(g.sim.u[g.me],"%s   %d/%d   ·   %s"%[kind.capitalize(),index+1,ids.size(),where])

static func siege_step(sim,t,plan=null):
 for need in P.CATALOG[P.SIEGE].needs:
  if not sim.has(t,P.CATALOG[need].kind):
   for b in sim.u.values():
    if b.t==t and b.hp>0 and b.get("blueprint","")==P.CATALOG[need].kind:
     return {label=P.display_name(b.blueprint)+" under construction",index=-1}
   return {label="Build "+P.display_name(P.CATALOG[need].kind),index=need}
 if not sim.crowns[t].fort.ready:
  if not plan: plan=Guide.plan(sim,sim.u[sim.Roster.king(t)])
  return {label=plan.action+"   ·   Map",index=-1,map=true}
 return {label="Train siege",index=P.SIEGE}

func click(h,p):
 var g=h.game
 if wall_button(h).has_point(p):
  g.squad_ui.start_wall(g)
  return true
 if button(h).has_point(p):
  toggle(g)
  return true
 if not opened or not panel(h).has_point(p): return false
 if investments.active:
  investments.click(h,panel(h),p)
  return true
 if investments.tab(panel(h)).has_point(p):
  investments.active=true
  return true
 if h.focused():
  if siege_button(h).has_point(p):
   siege_open=not siege_open
   return true
  if not siege_open and water_button(h).has_point(p):
   g.toggle_water()
   return true
 if p.y<panel(h).position.y+32: opened=false
 for i in KINDS.size():
  if chip(h,i).has_point(p): locate(g,KINDS[i])
 if (not h.focused() or siege_open) and action(h).has_point(p):
  var step=siege_step(g.sim,g.side)
  if step.index<0:
   if step.get("map",false): g.set_map(true)
  else:
   if step.index>=P.ARMORY and not g.squad_ui.worker(g): g.squad_ui.clear()
   h.production_click(step.index)
 return true

static func growth(sim,t,n):
 var cap=sim.Pop.capacity(sim,t)
 if n>=sim.Pop.LIMIT: return "Maximum population reached"
 if n>=cap: return "Staff a rich spring with two villagers"
 if sim.crowns[t].town.relief: return "Emergency food   ·   1 to recruit a villager"
 var missing=P.FOOD-sim.crowns[t].town.food
 if missing>0: return "Deliver %d more food to recruit"%missing
 return "%d open slots   ·   %d food per recruit"%[cap-n,P.FOOD]

static func next_age(sim,f):
 if sim.Cmd.Invest.unlocked(sim,f)>f.picks.size(): return sim.Cmd.Invest.TIERS[f.picks.size()]+" available   ·   Invest below"
 if f.study>=sim.Fort.RESEARCH: return "Research complete"
 if f.supply<=0: return "Start by harvesting a gold-ringed site"
 var threshold=sim.Fort.RESEARCH*(f.age+1)/3.
 var eta=ceili(maxf(0.,threshold-f.study)/sim.Fort.research_rate(f))
 return "%s in ~%d:%02d   ·   %d rich held"%[["Craft","Steel","Full research"][f.age],eta/60,eta%60,f.held]

func draw(h,sim,a):
 if h.atlas.expanded or h.game.roster or h.game.tutorial: return
 var f=sim.crowns[a.t].fort
 var pending=sim.Cmd.Invest.unlocked(sim,f)>f.picks.size()
 if not h.focused():
  var wall=wall_button(h)
  var tint=SEA if h.game.placement==h.game.squad_ui.NEW_WALL else h.GOLD
  h.Field.plate(h,wall)
  h.glyph("rampart",wall.position.x+16,wall.position.y+17,tint,.88)
  h.label(wall.position.x+31,wall.position.y+22,"Wall  R",13,tint,h.bold)
  var cost="%d wood + %d stone per section   ·   %d HP"%[RTS.Wall.WOOD,RTS.Wall.STONE,RTS.Wall.HEALTH]
  h.explain(wall,"Stone wall   ·   R",cost+"\nClick the start and end near a keep or settlement. Leave a gap for troops.")
 var b=button(h)
 var p=b.position
 if h.focused() and opened: h.finish.parchment(h,b)
 else: h.finish.face(h,b,h.hovered(b),opened)
 if h.focused():
  h.art.badge(h,p+Vector2(27,28),h.art.TROOPS.academy,38,h.BRASS)
  h.label(p.x+55,p.y+34,"City",19,h.Build.RED if opened else h.IVORY,h.title)
  h.keycap(p.x+95,p.y+17,"F2")
  h.label(p.x+138,p.y+33,["I","II","III"][f.age],16,h.Build.BROWN if opened else SEA,h.bold,true)
  if pending: h.diamond(p.x+145,p.y+11,5,h.Build.RED if opened else h.GOLD)
 else:
  h.glyph("academy",p.x+17,p.y+17,h.GOLD,.78)
  h.label(p.x+34,p.y+22,"City   F2",16,h.IVORY,h.bold)
  h.label(p.x+124,p.y+22,["I","II","III"][f.age],14,SEA,h.bold,true)
  h.label(p.x+145,p.y+22,"×" if opened else ("!" if pending else "+"),17,h.GOLD,h.bold,true)
 h.bar(p.x+1,b.end.y-4,b.size.x-2,3,f.study/sim.Fort.RESEARCH,h.GOLD)
 if not opened:
  h.explain(b,"City   ·   "+h.Guide.AGES[f.age],"Locate units, check siege requirements and manage population.\n"+next_age(sim,f))
  return
 var area=panel(h)
 var x=area.position.x
 var y=area.position.y
 h.frame(x,y,400,area.size.y)
 h.box(x+5,y+5,390,area.size.y-10,Color(h.BASE,.52))
 if investments.active:
  investments.draw(h,sim,a,area)
  return
 h.label(x+14,y+23,"Locate units",19,h.IVORY,h.title)
 h.label(x+148,y+22,"Click again to cycle locations",14,h.FAINT)
 h.label(x+378,y+24,"×",20,h.GOLD,h.bold,true)
 var roster=groups(h.game)
 for i in KINDS.size():
  var kind=KINDS[i]
  var ids=roster[kind]
  var r=chip(h,i)
  var mid=r.get_center().x
  var active=ids.size()>0 and (ids==h.game.squad_ui.ids or (kind not in P.JOBS and last_kind==kind and h.game.squad_ui.ids.is_empty()))
  h.Field.plate(h,r)
  if active: h.log_rect(r,SEA,false,1.5)
  h.glyph(kind,mid,y+50,h.IVORY if ids.size() else h.FAINT,.81)
  h.label(mid,y+75,str(ids.size()),13,SEA if ids.size() else h.FAINT,h.bold,true)
  var help="Select all deployed units of this type. Gold rings mark them on the map." if kind in P.JOBS else "Locate ships. Use fleet controls for orders."
  h.explain(r,"%s   ·   %d"%[kind.capitalize(),ids.size()],help)
 h.label(x+14,y+105,h.Guide.AGES[f.age],18,h.GOLD,h.title)
 h.label(x+133,y+105,next_age(sim,f),13,h.IVORY,h.bold)
 h.bar(x+14,y+115,372,6,f.study/sim.Fort.RESEARCH,h.GOLD)
 for i in [1,2]: h.box(x+14+i*124,y+113,2,10,h.IVORY)
 var tab=investments.tab(area)
 h.log_rect(tab,Color(SEA,.22 if pending or h.hovered(tab) else .09))
 h.label(x+24,y+143,"University   ·   Upgrades",14,SEA,h.bold)
 h.label(x+306,y+143,"Choose now  ›" if pending else "View choices  ›",13,h.GOLD,h.bold,true)
 h.explain(tab,"University","Harvest rich sites to unlock choices. Pay for one upgrade per tier. Steel opens shipbuilding.")
 h.box(x+12,y+152,376,1,h.LINE)
 if h.focused():
  var toggle_rect=siege_button(h)
  h.log_rect(toggle_rect,Color(SEA,.22 if h.hovered(toggle_rect) else .09))
  h.glyph("siege",x+28,y+173,SEA,.78)
  h.label(x+46,y+178,"Siege",14,SEA,h.bold)
  var status="Requirements  ›"
  if siege_open: status="Hide details  −"
  elif siege_step(sim,a.t).index==P.SIEGE: status="Train siege  ›"
  h.label(x+306,y+178,status,13,h.GOLD,h.bold,true)
  h.explain(toggle_rect,"Siege",P.price(sim,P.SIEGE)+"\nShow readiness, required buildings and the next step.")
  if not siege_open:
   water_summary(h,sim,a)
   return
 else:
  h.label(x+14,y+176,"Siege",16,h.GOLD,h.bold)
 var item=P.CATALOG[P.SIEGE]
 if not h.focused(): h.label(x+95,y+176,P.price(sim,P.SIEGE),14,h.IVORY,h.bold)
 var plan=h.Guide.plan(sim,a)
 for i in 4:
  var pos=Vector2(x+14+(i%2)*192,y+186+(i/2)*25)
  var done=plan.fractions[i]>=1.
  h.glyph("check" if done else h.Guide.ICONS[i],pos.x+8,pos.y+10,SEA if done else h.GOLD,.62)
  h.label(pos.x+23,pos.y+15,["Rich sites","Rich yield","Hero levels","Research"][i],13,h.IVORY)
  h.label(pos.x+111,pos.y+15,plan.counts[i],12,SEA if done else h.GOLD,h.bold)
  h.explain(Rect2(pos,Vector2(183,24)),h.Guide.LABELS[i],h.Guide.detail(sim,a,i))
 for i in 2:
  var k=P.CATALOG[item.needs[i]].kind
  var has_site=sim.has(a.t,k)
  var left=x+14+i*192
  h.glyph("check" if has_site else k,left+8,y+247,SEA if has_site else h.GOLD,.65)
  h.label(left+23,y+252,P.display_name(k),13,h.IVORY)
 var step=siege_step(sim,a.t,plan)
 var tip="University unlocks siege, cavalry and shipbuilding."
 if step.index==P.SIEGE:
  tip=P.prerequisite_error(sim,a.t,P.SIEGE)
  if tip=="": tip=P.price(sim,P.SIEGE)+"   ·   1 population"
 var row=action(h)
 h.log_rect(row,Color(SEA,.22 if h.hovered(row) else .1))
 h.log_rect(row,SEA,false)
 var text=step.label
 if step.index>=0: text+="   ·   "+str(step.index+1)
 h.label(x+200,y+298,text,14,SEA,h.bold,true)
 if step.get("map",false): h.explain(row,"Assault progress",Guide.detail(sim,a,plan.focus))
 if step.index>=0:
  var price=P.price(sim,step.index)
  h.explain(row,step.label,price+"\n"+P.hint(sim,a.t,step.index))
 if not h.focused(): population(h,sim,a,x,y)

func water_summary(h,sim,a):
 var r=water_button(h)
 var n=sim.Pop.census(sim,a.t)
 var cap=sim.Pop.capacity(sim,a.t)
 var town=sim.crowns[a.t].town
 var c=h.GOLD if n>=cap else SEA
 h.log_rect(r,Color(SEA,.2 if h.hovered(r) else .06))
 var p=r.position
 h.glyph("villager",p.x+16,p.y+17,c,.76)
 h.label(p.x+34,p.y+22,"%d / %d"%[n,cap],14,c,h.bold)
 h.label(p.x+111,p.y+22,"%d staffed springs"%town.supplied,13,h.IVORY,h.bold)
 h.label(p.x+294,p.y+22,"Water map  ›",13,h.GOLD,h.bold,true)
 h.bar(p.x+6,p.y+33,364,3,float(n)/cap,c)
 h.explain(r,"Population   ·   L",growth(sim,a.t,n)+"\n"+sim.Pop.spring_help(sim,a.t))

static func population(h,sim,a,x,y):
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var cap=sim.Pop.capacity(sim,a.t)
 h.label(x+14,y+335,"Population   %d / %d"%[n,cap],16,h.GOLD,h.bold)
 h.label(x+222,y+335,"%d castle food"%town.food,14,SEA,h.bold)
 h.label(x+14,y+357,"Springs   %d staffed   ·   %d held"%[town.supplied,town.claims],14,h.IVORY,h.bold)
 h.label(x+14,y+379,"Extra springs provide backup." if cap==sim.Pop.LIMIT else "Send two villagers to a captured spring.",13,h.IVORY)
 h.bar(x+14,y+390,372,5,float(n)/cap,SEA)
 h.label(x+14,y+416,growth(sim,a.t,n),14,h.GOLD if n>=cap or town.food<P.FOOD else SEA,h.bold)
 h.label(x+14,y+435,"Y   Farm      L   Water map      1   Recruit villager",12,h.FAINT)
 var help="Maximum population   %d\n"%sim.Pop.LIMIT+sim.Pop.spring_help(sim,a.t)
 h.explain(Rect2(x+10,y+316,380,105),"Population and recruitment",help)
