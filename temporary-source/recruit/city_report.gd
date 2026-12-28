extends RefCounted

# A read-only view of the local team's state. Clicks use the same selection,
# placement and training paths as the field controls.
const P=preload("res://production.gd")
const Guide=preload("res://objective_guide.gd")
const RTS=preload("res://rts.gd")
const KINDS=P.JOBS+["warship","transport"]
const SEA=Color("6ae3cc")
var investments=preload("res://investment_panel.gd").new()
var opened=false:
 set(value):
  opened=value
  if not value: investments.reset()
var last_kind=""
var last_id=-1

func button(h):
 return Rect2(256 if h.focused() else 284,84,160,36)

func wall_button(h):
 return Rect2(button(h).end.x+5,84,84,36)

func panel(h):
 return Rect2(16 if h.focused() else 284,124,400,444)

func chip(h,i):
 return Rect2(panel(h).position+Vector2(10+i*48,36),Vector2(44,44))

func action(h):
 return Rect2(panel(h).position+Vector2(12,277),Vector2(376,32))

func contains(h,p):
 return wall_button(h).has_point(p) or button(h).has_point(p) or (opened and panel(h).has_point(p))

func toggle(g):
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
 if p.y<panel(h).position.y+32: opened=false
 for i in KINDS.size():
  if chip(h,i).has_point(p): locate(g,KINDS[i])
 if action(h).has_point(p):
  var step=siege_step(g.sim,g.side)
  if step.index<0:
   if step.get("map",false): g.set_map(true)
  else:
   if step.index>=P.ARMORY and not g.squad_ui.worker(g): g.squad_ui.clear()
   h.production_click(step.index)
 return true

static func growth(sim,t,n):
 var town=sim.crowns[t].town
 var cap=sim.Pop.capacity(sim,t)
 if town.food<n: return "Short %d food   ·   Starvation risk"%(n-town.food)
 if n>=sim.Pop.LIMIT: return "Maximum population reached"
 if n>=cap:
  if n>=sim.Pop.access(town): return "Claim another rich spring to grow"
  return "Gather %d more water to grow"%((n+1)*sim.Pop.WATER_PER_PERSON-sim.banks[t][3])
 var rate=sim.Pop.rate(town,n)
 if rate<=0.: return "Deliver more food to grow"
 return "Next resident in ~%ds at this surplus"%ceili((1.-town.progress)/rate)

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
 var wall=wall_button(h)
 var tint=SEA if h.game.placement==h.game.squad_ui.NEW_WALL else h.GOLD
 h.Field.plate(h,wall)
 h.glyph("rampart",wall.position.x+16,wall.position.y+17,tint,.88)
 h.label(wall.position.x+31,wall.position.y+22,"Wall  R",13,tint,h.bold)
 var cost="%d wood + %d stone per section   ·   %d HP"%[RTS.Wall.WOOD,RTS.Wall.STONE,RTS.Wall.HEALTH]
 h.explain(wall,"Stone wall   ·   R",cost+"\nClick the start and end near a keep or settlement. Leave a gap for troops.")
 var b=button(h)
 var p=b.position
 h.Field.plate(h,b)
 h.glyph("academy",p.x+17,p.y+17,h.GOLD,.78)
 h.label(p.x+34,p.y+22,"City   F2",14,h.IVORY,h.bold)
 h.label(p.x+124,p.y+22,["I","II","III"][f.age],14,SEA,h.bold,true)
 h.label(p.x+145,p.y+22,"×" if opened else ("!" if pending else "+"),17,h.GOLD,h.bold,true)
 h.bar(p.x+1,b.end.y-4,158,3,f.study/sim.Fort.RESEARCH,h.GOLD)
 if not opened:
  h.explain(b,"City   ·   "+h.Guide.AGES[f.age],"Locate units, check siege requirements and manage population.\n"+next_age(sim,f))
  return
 var area=panel(h)
 var x=area.position.x
 var y=area.position.y
 h.frame(x,y,400,444)
 h.box(x+2,y+2,396,440,h.BASE)
 if investments.active:
  investments.draw(h,sim,a,area)
  return
 h.label(x+14,y+23,"Locate units",16,h.IVORY,h.bold)
 h.label(x+148,y+22,"Click again to cycle locations",12,h.FAINT)
 h.label(x+378,y+24,"×",20,h.GOLD,h.bold,true)
 var roster=groups(h.game)
 for i in KINDS.size():
  var kind=KINDS[i]
  var ids=roster[kind]
  var r=chip(h,i)
  var mid=r.get_center().x
  var active=ids.size()>0 and (ids==h.game.squad_ui.ids or (kind not in P.JOBS and last_kind==kind and h.game.squad_ui.ids.is_empty()))
  h.Field.plate(h,r)
  if active: h.draw_rect(r,SEA,false,1.5)
  h.glyph(kind,mid,y+50,h.IVORY if ids.size() else h.FAINT,.81)
  h.label(mid,y+75,str(ids.size()),13,SEA if ids.size() else h.FAINT,h.bold,true)
  var help="Select all deployed units of this type. Gold rings mark them on the map." if kind in P.JOBS else "Locate ships. Use fleet controls for orders."
  if kind=="siege": help+=" Royal siege travels automatically and is excluded."
  h.explain(r,"%s   ·   %d"%[kind.capitalize(),ids.size()],help)
 h.label(x+14,y+105,h.Guide.AGES[f.age],16,h.GOLD,h.bold)
 h.label(x+133,y+105,next_age(sim,f),13,h.IVORY,h.bold)
 h.bar(x+14,y+115,372,6,f.study/sim.Fort.RESEARCH,h.GOLD)
 for i in [1,2]: h.box(x+14+i*124,y+113,2,10,h.IVORY)
 var tab=investments.tab(area)
 h.draw_rect(tab,Color(SEA,.22 if pending or h.hovered(tab) else .09))
 h.label(x+24,y+143,"University   ·   Upgrades",14,SEA,h.bold)
 h.label(x+306,y+143,"Choose now  ›" if pending else "View choices  ›",13,h.GOLD,h.bold,true)
 h.explain(tab,"University","Harvest rich sites to unlock choices. Pay for one upgrade per tier. Steel opens shipbuilding.")
 h.box(x+12,y+152,376,1,h.LINE)
 h.label(x+14,y+176,"Siege",16,h.GOLD,h.bold)
 var item=P.CATALOG[P.SIEGE]
 h.label(x+95,y+176,"%d gold   +   %d stone   +   1 villager"%[item.cost,item.stone],14,h.IVORY,h.bold)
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
  tip="Hold a rich site for free royal siege every %ds."%int(sim.Fort.WAVE)
  if f.held>0: tip="Free royal siege in %ds   ·   Automatic every %ds"%[ceili(maxf(0.,f.next_engine-sim.clock)),int(sim.Fort.WAVE)]
 h.label(x+14,y+271,tip,12,h.FAINT)
 var row=action(h)
 h.draw_rect(row,Color(SEA,.22 if h.hovered(row) else .1))
 h.draw_rect(row,SEA,false)
 var text=step.label
 if step.index>=0: text+="   ·   "+str(step.index+1)
 h.label(x+200,y+298,text,14,SEA,h.bold,true)
 if step.get("map",false): h.explain(row,"Assault progress",Guide.detail(sim,a,plan.focus))
 if step.index>=0:
  var choice=P.CATALOG[step.index]
  var price="%d %s + %d stone"%[choice.cost,sim.Vale.RESOURCES[P.resource(choice)].to_lower(),choice.stone]
  h.explain(row,step.label,price+"\n"+P.hint(sim,a.t,step.index))
 population(h,sim,a,x,y)

static func population(h,sim,a,x,y):
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var cap=sim.Pop.capacity(sim,a.t)
 var meal=ceili(maxf(0.,town.meal-sim.clock))
 var warn=town.food<n
 h.label(x+14,y+335,"Population   %d / %d"%[n,cap],16,h.GOLD,h.bold)
 h.label(x+222,y+335,"%d idle residents"%town.idle,14,SEA,h.bold)
 h.label(x+14,y+357,"Food   %d stored   −   %d in %ds"%[town.food,n,meal],14,h.TEAMS[1] if warn else h.IVORY,h.bold)
 h.label(x+14,y+379,"Water   %d stored ÷ %d   ·   Springs allow %d"%[sim.banks[a.t][3],sim.Pop.WATER_PER_PERSON,sim.Pop.access(town)],13,h.IVORY)
 h.bar(x+14,y+390,372,5,town.progress if n<cap else 0.,SEA)
 h.label(x+14,y+416,growth(sim,a.t,n),14,h.TEAMS[1] if warn else SEA,h.bold)
 h.label(x+14,y+435,"Y   Farm      L   Water map      1   Recruit idle resident",12,h.FAINT)
 var help="Farmers deliver grain to the castle. More surplus speeds growth. A shortage at mealtime can kill residents."
 help+="\nEach rich spring adds up to 45 places and 3 irrigated fields. Maximum population is %d."%sim.Pop.LIMIT
 h.explain(Rect2(x+10,y+316,380,105),"Growth   ·   automatic",help)
