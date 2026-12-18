extends RefCounted
const Roster=preload("res://sim/roster.gd")
enum { SITES, SUPPLIES, LEVELS, RESEARCH }
const ICONS=["flag","cart","prism","academy"]
const AGES=["Settlement","Craft age","Steel age"]
const LABELS=["Rich sites","Supplies","Hero levels","Research"]

# A live claim boosts research. Only distinct harvests count toward the two-site goal.
static func plan(sim,a):
 var f=sim.crowns[a.t].fort
 var king=a.role==Roster.KING
 var limits=[sim.Fort.REQUIRED_SITES,sim.Fort.LOADS,sim.Fort.LEVELS,sim.Fort.RESEARCH]
 var values=[f.sites.size(),f.supply,sim.Fort.levels(sim,a.t),f.study]
 var focus=SITES
 var action="Send workers to a rich site" if king else "Clear a gold-ringed camp"
 if values[SITES]==1:
  action="Gather at a second site" if king else "Clear a second rich site"
 elif values[SITES]>=limits[SITES]:
  if f.supply<sim.Fort.LOADS:
   focus=SUPPLIES
   action="Gather from rich sites" if king else "Protect the gatherers"
   if f.held==0: action="Reclaim a rich site"
  elif values[LEVELS]<sim.Fort.LEVELS:
   focus=LEVELS
   action="Level up at camps" if a.role in [Roster.WARRIOR,Roster.WIZARD] else "Help Warrior & Wizard level"
  else:
   focus=RESEARCH
   action="Hold rich sites" if f.held>=sim.Fort.SITE_LIMIT else "Claim sites to speed research"
   if f.study>=sim.Fort.RESEARCH: action="Preparing assault"
 var fractions=[]
 var counts=[]
 for i in LABELS.size():
  fractions.append(minf(1.,float(values[i])/limits[i]))
  counts.append("%d%%"%floori(100.*fractions[i]) if i==RESEARCH else "%d/%d"%[mini(values[i],limits[i]),limits[i]])
 return {focus=focus,action=action,fractions=fractions,counts=counts}

static func detail(sim,a,focus):
 var f=sim.crowns[a.t].fort
 match focus:
  SITES:
   if a.role==Roster.KING: return "Shift+Q sends a worker or calls a raid if guards remain. Harvest two different gold-ringed sites."
   return "Defeat the guards so villagers can gather. Your team needs a harvest from two different gold-ringed sites."
  SUPPLIES: return "Rich harvests count even after you spend the resources. Keep villagers working and protect their routes."
  LEVELS: return "Warrior and Wizard levels count together. Both gain experience from rich harvests and fighting."
 var remaining=sim.Fort.research_eta(f)
 if remaining<=0: return "Research complete." if remaining==0 else "Gather at a rich site to start research."
 return "About %d:%02d left at this rate. Hold up to three rich sites to speed up research."%[int(remaining/60),remaining%60]

static func next_step(h,sim,a,y):
 var p=plan(sim,a)
 var i=p.focus
 var rect=Rect2(h.size.x*.5+(-76 if y==50 else -190),y,380,36)
 h.objective_rect=rect
 var x=rect.position.x
 h.draw_rect(rect,h.PANEL if h.hovered(rect) else h.BASE)
 h.gradient(rect,Color(h.GOLD,.11),Color(h.GOLD,0.),true)
 h.glyph(ICONS[i],x+20,y+17,h.GOLD,.83)
 h.label(x+41,y+23,p.action,15,h.IVORY,h.bold)
 h.label(x+290,y+23,p.counts[i],15,h.GOLD,h.bold,true)
 h.keycap(x+346,y+6,"M",h.FAINT)
 h.bar(x+2,y+33,376,3,p.fractions[i],h.GOLD)
 h.explain(rect,LABELS[i]+"   ·   "+p.counts[i],detail(sim,a,i)+"\nM opens the full assault checklist.")

# Leave the second row to time-critical objectives whenever one is active.
static func compact_step(h,sim,a):
 var p=plan(sim,a)
 var i=p.focus
 var rect=Rect2(h.size.x*.5-158,51,316,30)
 var x=rect.position.x
 h.objective_rect=h.objective_rect.merge(rect)
 h.draw_rect(rect,Color("17100ef0") if a.role!=Roster.SHOOTER else Color("0c1017de"))
 h.glyph(ICONS[i],x+15,65,h.GOLD,.7)
 h.label(x+31,70,p.action,h.fit(p.action,h.bold,15,186),h.IVORY,h.bold)
 h.label(x+253,70,p.counts[i],14,h.GOLD,h.bold,true)
 h.keycap(x+288,54,"M")
 for j in LABELS.size():
  var color=h.TEAMS[0] if p.fractions[j]>=1. else h.GOLD
  h.bar(x+2+j*79,78,75,3,p.fractions[j],color)
 h.explain(rect,LABELS[i]+"   ·   "+p.counts[i],detail(sim,a,i)+"\nM   View all four assault goals.")
