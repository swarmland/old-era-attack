from pathlib import Path
p=Path('hud.gd')
s=p.read_text()
def part(a,b,content):
 global s
 i=s.index(a)
 s=s[:i]+content+s[s.index(b,i):]
part('func squad_box','func kingdom_totals','''const CITY=Rect2(18,78,259,348)
const RESERVE=Rect2(28,382,239,36)
const ARMY=Rect2(18,434,259,78)
const SHORTCUTS=Rect2(18,18,259,48)
const CHAT_BUTTON=Rect2(129,18,78,48)

func squad_box(i):
 return Rect2(29+i*60,465,56,38)

func production_row(index:int) -> Rect2:
 if index>=Production.ARMORY:
  return Rect2(29+60*(index-Production.ARMORY),325,56,50)
 return Rect2(29+80*(index%3),207+floori(index/3.)*54,76,50)

''')
part(' frame(18,593','func menu():',''' frame(ARMY.position.x,ARMY.position.y,ARMY.size.x,ARMY.size.y)
 label(31,456,K.GROUPS[game.army],15,GOLD,bold)
 label(238,456,"Tab",14,FAINT,bold,true)
 explain(Rect2(28,435,239,30),"Army groups   ·   Tab","Cycle groups. E advances and Shift + E guards a location.")
 for i in 4:
  var r=squad_box(i)
  var selected=game.army==i
  draw_rect(r,Color("304651") if selected or hovered(r) else PANEL)
  draw_rect(r,GOLD if selected else LINE,false,1.)
  glyph(["flag","soldier","archer","cavalry"][i],r.position.x+15,r.get_center().y,GOLD if selected else IVORY,.77)
  label(r.position.x+39,r.get_center().y+5,counts[i],13 if counts[i]>=100 else 15,TEAMS[a.t],bold,true)
  explain(r,K.GROUPS[i]+"   ·   %d"%counts[i],"E advances this group. Shift + E guards a location.")

''')
part('func village_action','func town_panel','''func village_bounds():
 return Rect2(size.x-358,263,338,145)

func village_action(index):
 var panel=village_bounds()
 return Rect2(panel.position.x+12+index*160,panel.end.y-48,154,38)

''')
part(' frame(x,263','func offer_box',''' var panel=village_bounds()
 frame(x,panel.position.y,panel.size.x,panel.size.y)
 gradient(Rect2(x+2,265,334,49),Color(tint,.15),Color(tint,0.),true)
 draw_circle(Vector2(x+29,289),18,BASE)
 draw_arc(Vector2(x+29,289),17,-PI/2,TAU*town.progress-PI/2,40,tint,3,true)
 glyph("villager",x+29,289,tint,.84)
 label(x+57,296,"%d / %d"%[n,cap],19,IVORY,bold)
 if status.begins_with("Birth"):
  glyph("clock",x+220,289,aqua,.76)
  label(x+275,295,"+1  ~%ds"%ceili((1.-town.progress)/rate),16,aqua,bold,true)
 else: label(x+250,295,status,14,tint,bold,true)
 explain(Rect2(x,263,338,51),"Population   ·   %d idle"%town.idle,"Water sets capacity. Surplus food speeds up growth. "+status)
 box(x+13,313,312,1,LINE)
 var c=warn if net<0 else GOLD
 wheat(Vector2(x+25,334),c,.8)
 label(x+45,339,str(town.food),16,IVORY,bold)
 label(x+105,339,"%+d"%net,15,c,bold)
 glyph("clock",x+246,334,FAINT,.75)
 label(x+282,339,"%ds"%ceili(maxf(0.,town.meal-sim.clock)),15,IVORY,bold,true)
 bar(x+14,349,310,3,float(town.food)/maxi(n,1),c)
 var delivery="%d grain in transit   ·   %d farmers   ·   %d idle residents"%[cargo,farmers,town.idle]
 explain(Rect2(x,314,338,42),"Castle food   ·   %d per meal"%n,delivery+"\\nA shortfall at mealtime risks starvation.")
 for i in 2:
  var r=village_action(i)
  var active=hovered(r) or (i==0 and game.placement==Cmd.FARM)
  var tone=GOLD if i==0 else aqua
  draw_rect(r,Color(tone,.22 if active else .08))
  draw_rect(r,Color(tone,1. if active else .4),false,1.)
  var cy=r.get_center().y
  keycap(r.position.x+8,cy-11,"Y" if i==0 else "L",tone)
  if i==0:
   wheat(Vector2(r.position.x+56,cy),tone)
   label(r.position.x+105,cy+5,"%d / %d"%[mini(plots,farms),farms],15,warn if farms>plots else IVORY,bold,true)
   explain(r,"Build a farm   ·   Y","%d wood. %d of %d farms have irrigation. Assign a farmer with Q to deliver grain."%[Production.CATALOG[Production.FARM].cost,mini(plots,farms),farms])
  else:
   atlas.resource(Vector2(r.position.x+56,cy),3,1.35)
   label(r.position.x+105,cy+5,str(town.claims),16,IVORY,bold,true)
   explain(r,"Water map   ·   L","%d springs held. Claim springs and gather water to support more residents and farms."%town.claims)

''')
s=s.replace('Rect2(size.x-358,263,338,205)','village_bounds()').replace('Rect2(18,593,259,153).has_point(p)','ARMY.has_point(p)').replace('Rect2(18,78,259,503).has_point(p)','CITY.has_point(p)').replace('Rect2(27,544,239,32).has_point(p)','RESERVE.has_point(p)').replace('frame(18,78,259,503)','frame(CITY.position.x,CITY.position.y,CITY.size.x,CITY.size.y)').replace('var y=478 if a.role==3 else 264','var y=village_bounds().end.y+10 if a.role==3 else 264')
s=s.replace('  glyph("villager",215,104,FAINT,.78)\n  label(235,110,str(working.reduce(func(x,y): return x+y)),15,IVORY,bold)','  glyph("villager",214,104,GOLD,.78)\n  label(232,110,str(sim.crowns[a.t].town.idle),15,IVORY,bold)').replace('Workers gathering resources','Idle residents available to train')
s=s.replace('   glyph("villager",p.x+83,p.y+16,FAINT,.56)\n   label(p.x+102,p.y+22,str(working[i]),14,FAINT,bold,true)','   if working[i]>0:\n    glyph("villager",p.x+83,p.y+16,FAINT,.56)\n    label(p.x+102,p.y+22,str(working[i]),14,FAINT,bold,true)')
part('   for j in mini(working',' else:\n  if focused():','''  for j in Production.FARM:
   production_tile(sim,a,j,race,bank)
  box(29,318,235,1,LINE)
  if game.placement==Cmd.SAIL: label(33,405,"Choose coast or sea    ·    Esc",14,GOLD,bold)
  elif game.placement>=0: label(33,405,"Click ground   ·   Esc cancels",14,GOLD,bold)
  else:
   var deployed=sim.crowns[a.t].fort.reinforced
   keycap(33,389,"U")
   glyph("soldier",79,400,GOLD,.80)
   label(101,405,"Royal guard",15,IVORY,bold)
   if deployed: glyph("check",235,400,TEAMS[0],.74)
   else: label(224,405,"+2",15,GOLD,bold)
   explain(RESERVE,"Royal guard   ·   U","Reserve deployed" if deployed else "Add two defenders to the courtyard for 60 gold and 80 stone.")
''')
s=s.replace('const OFFERS=', '''func production_tile(sim,a,j,race,bank):
 var row=production_row(j)
 var item=Production.CATALOG[j]
 var locked=not Production.unlocked(sim.crowns[a.t].fort,j)
 var enough=Production.affordable(bank,j)
 var color=Roster.COLORS[race] if item.kind==K.SPECIALTY[race] else IVORY
 var chosen=game.placement==Cmd.production(j)
 var hot=hovered(row) or chosen
 if locked or not enough: color=FAINT
 gradient(row,Color(color,.18 if hot else .075),Color(color,.02),true)
 draw_rect(row,GOLD if hot else LINE,false,1.)
 var key=str((j+1)%10)
 label(row.position.x+6,row.position.y+15,key,13,GOLD if enough and not locked else FAINT,bold)
 glyph(item.kind,row.get_center().x+3,row.get_center().y+2,color,1.13)
 if locked: glyph("lock",row.end.x-11,row.position.y+12,FAINT,.56)
 if not hovered(row): return
 var verb="Build" if item.source==Production.BUILDING else "Train"
 var price="%d %s"%[item.cost,sim.Vale.RESOURCES[Production.resource(item)].to_lower()]
 if item.stone: price+="   ·   %d stone"%item.stone
 var reason=Production.prerequisite_error(sim,a.t,j)
 var hint=Production.hint(sim,a.t,j)
 if reason!="": hint=reason+"\\n"+hint
 explain(row,verb+" "+K.name_of(item.kind,race)+"   ·   "+key,price+"\\n"+hint)

const OFFERS=''')
p.write_text(s)
