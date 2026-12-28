extends RefCounted

const I=preload("res://investments.gd")
const SEA=Color("6ae3cc")
var active=false
var selected=-1
var quote=-1

func reset():
 active=false
 selected=-1
 quote=-1

static func tab(area):
 return Rect2(area.position+Vector2(12,125),Vector2(376,26))

static func card(area,i):
 return Rect2(area.position+Vector2(12+(i%2)*192,85+(i/2)*94),Vector2(184,65))

static func confirm(area):
 return Rect2(area.position+Vector2(12,398),Vector2(376,34))

func click(h,area,p):
 var g=h.game
 var sim=g.sim
 var f=sim.crowns[g.side].fort
 if p.y<area.position.y+38:
  reset()
  return
 for i in I.OFFERS.size():
  if card(area,i).has_point(p) and i/2>=f.picks.size():
   selected=i
   quote=I.action(sim,f,i)
   return
 if not confirm(area).has_point(p): return
 if not sim.has(g.side,"academy"):
  reset()
  if not g.squad_ui.worker(g): g.squad_ui.clear()
  h.production_click(sim.Production.ACADEMY)
 elif selected>=0 and I.reason(sim,g.side,selected)=="":
  if quote>I.action(sim,f,selected):
   quote=I.action(sim,f,selected)
   return
  g.issue(quote,Vector2.ZERO)
  selected=-1

static func price(i,f):
 var item=I.OFFERS[i]
 var material="%d wood"%item.wood if item.wood else "%d stone"%item.stone
 return "%d gold + "%I.gold(i,I.discount(f))+material

func draw(h,sim,a,area):
 var f=sim.crowns[a.t].fort
 var x=area.position.x
 var y=area.position.y
 var tier=f.picks.size()
 var available=I.unlocked(sim,f)
 h.label(x+14,y+24,"‹   City",15,SEA,h.bold)
 h.label(x+200,y+24,"University",18,h.GOLD,h.bold,true)
 h.label(x+14,y+48,"Each held rich site saves 10% gold, up to 30%.",13,h.IVORY)
 h.label(x+360,y+48,"−%d%%"%(I.discount(f)*10),14,SEA,h.bold,true)
 for n in I.TIERS.size():
  var line=y+78+94*n
  var state="Chosen" if n<tier else ("Choose one" if n==tier else "Previous tier required")
  if n>=available: state="%d%% research"%ceili((n+1)*100./3.)
  h.label(x+14,line,I.TIERS[n],15,h.GOLD,h.bold)
  h.label(x+285,line,state,12,SEA if n<available else h.FAINT,h.bold,true)
 for i in I.OFFERS.size():
  var item=I.OFFERS[i]
  var r=card(area,i)
  var mid=r.get_center().x
  var top=r.position.y
  var owned=i in f.picks
  var locked=i/2<tier and not owned
  var marked=owned or selected==i
  var color=SEA if marked else (h.FAINT if locked else h.IVORY)
  h.draw_rect(r,Color(SEA,.16 if marked else (.09 if h.hovered(r) and not locked else .035)))
  h.draw_rect(r,SEA if marked else h.LINE,false)
  if i==I.GRANARIES and not owned: h.wheat(Vector2(mid-72,top+15),color,.74)
  else: h.glyph("check" if owned else item.icon,mid-72,top+15,color,.74)
  h.label(mid+6,top+20,item.title,14,color,h.bold,true)
  h.label(mid,top+39,item.effect,12,color,h.body,true)
  if i==I.ENGINES:
   var help="Trained siege deals 25%% more damage. Cavalry and trained siege take %d%% less damage from heroes."%I.HERO_RESISTANCE
   h.explain(r,item.title,help+" They keep full damage against high-level heroes.")
  h.label(mid,top+56,"Active" if owned else ("Passed over" if locked else price(i,f)),12,SEA if owned else (h.FAINT if locked else h.GOLD),h.bold,true)
 var message="Pick one per tier. Choices last the whole match."
 var label="Select an upgrade"
 var enabled=false
 if tier==I.TIERS.size():
  message="Your three upgrades are permanent."
  label="All investments complete"
 elif not sim.has(a.t,"academy"):
  label="Build University   ·   9"
  enabled=true
 elif selected>=0:
  var error=I.reason(sim,a.t,selected)
  var changed=quote>I.action(sim,f,selected)
  if error!="": label=error
  elif changed: label="Price changed   ·   Refresh quote"
  else:
   message="Locks out "+I.OFFERS[selected^1].title+" for this match."
   label="Buy "+I.OFFERS[selected].title+"   ·   "+price(selected,f)
  enabled=error==""
 h.label(x+200,y+386,message,13,h.IVORY,h.bold,true)
 var row=confirm(area)
 h.draw_rect(row,Color(SEA,.22 if enabled and h.hovered(row) else .08))
 h.draw_rect(row,SEA if enabled else h.LINE,false)
 h.label(x+200,y+420,label,14,SEA if enabled else h.FAINT,h.bold,true)
