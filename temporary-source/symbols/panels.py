p='hud.gd'
s=open(p).read()
def swap(start,end,value):
 global s
 a=s.index(start)
 b=s.index(end,a)
 s=s[:a]+value+s[b:]
swap(' crown(Vector2(x+32,295)', ' for i in 2:\n  var r=village_action', ''' glyph("villager",x+32,295,tint)
 label(x+60,302,"%d / %d"%[n,cap],21,IVORY,bold)
 if status.begins_with("Birth"):
  glyph("clock",x+224,295,aqua,.78)
  label(x+276,301,"+1  ~%ds"%ceili((1.-town.progress)/rate),16,aqua,bold,true)
 else: label(x+247,301,status,14,tint,bold,true)
 explain(Rect2(x,263,338,58),"Population   ·   %d idle"%town.idle,"Water sets capacity. Surplus food speeds up growth. "+status)
 box(x+13,322,312,1,LINE)
 var c=warn if net<0 else GOLD
 wheat(Vector2(x+24,342),c,.8)
 label(x+42,347,"%d"%town.food,17,IVORY,bold)
 label(x+111,347,"%+d"%net,16,c,bold)
 glyph("clock",x+245,342,FAINT,.78)
 label(x+282,347,"%ds"%ceili(maxf(0.,town.meal-sim.clock)),16,IVORY,bold,true)
 bar(x+14,355,310,4,float(town.food)/maxi(n,1),c)
 explain(Rect2(x,322,338,39),"Castle food   ·   %d per meal"%n,"A negative balance risks starvation. The timer shows the next meal.")
 glyph("cart",x+24,378,GOLD,.86)
 label(x+45,383,str(cargo),16,IVORY,bold)
 glyph("villager",x+134,378,FAINT,.8)
 label(x+155,383,str(farmers),16,IVORY,bold)
 glyph("villager",x+245,378,GOLD,.8)
 label(x+265,383,str(town.idle),16,GOLD,bold)
 explain(Rect2(x,361,338,30),"Delivery and workers","%d grain in transit   ·   %d farmers   ·   %d idle residents"%[cargo,farmers,town.idle])
 atlas.resource(Vector2(x+24,403),3,1.3)
 label(x+44,408,"%d / 4"%town.claims,15,aqua,bold)
 wheat(Vector2(x+135,402),aqua,.78)
 label(x+155,408,"%d / %d"%[mini(plots,farms),farms],15,warn if farms>plots else IVORY,bold)
 explain(Rect2(x,391,338,26),"Water supply","Springs held and irrigated farms. Claim springs and gather water to expand.")
''')
s=s.replace('  label(r.position.x+39,442,"Farm" if i==0 else "Water map",15,IVORY,bold)','''  if i==0: wheat(Vector2(r.position.x+60,436),tone)
  else:
   glyph("map",r.position.x+72,436,tone)
   atlas.resource(Vector2(r.position.x+103,436),3,1.3)
  explain(r,"Build a farm   ·   Y" if i==0 else "Water map   ·   L","Assign a farmer with Q to deliver grain to the castle." if i==0 else "Find springs, see claims and check irrigation.")''')
s=s.replace('func sidebar_click(p,role):','''func offer_box(i:int,role:int) -> Rect2:
 var width=60 if role==Roster.SHOOTER else 80
 return Rect2(29+i*width,119,width-4,89)

func passive_y(a):
 return 353 if a.points>0 else 270

func sidebar_click(p,role):''').replace('   if Rect2(28,122+32*i,237,31).has_point(p):','   if offer_box(i,role).has_point(p):').replace('  return Rect2(18,78,259,452 if game.sim.u[game.me].points>0 else 366).has_point(p)','''  var hero=game.sim.u[game.me]
  if hero.points>0 and Rect2(29,302,236,35).has_point(p):
   game.issue(Cmd.STRENGTH if p.x<147 else Cmd.FORTITUDE)
   return true
  return Rect2(18,78,259,passive_y(hero)+72-78).has_point(p)''')
swap('   var hint="F7   Shop"', 'func wizard_display', '''   glyph("bag",167,98,FAINT,.85)
   label(212,103,"F7" if not a.points else "+%d"%a.points,15,GOLD,bold,true)
   explain(Rect2(18,78,259,39),"Shop   ·   F7","Return to the full HUD to view upgrades and talents.")
   return
  draw_shop(a)

const OFFERS=["power","heart","blast","prism"]
const OFFER_NAMES=["Power","Vitality","Blast radius","Prism"]
const OFFER_COLORS=[Color("ff985f"),Color("ff7484"),Color("77d9ff"),Color("da9aff")]

func draw_shop(a):
 frame(18,78,259,181)
 glyph("bag",45,99,GOLD,.92)
 label(69,105,"%d / 4"%a.items.size(),15,FAINT,bold)
 atlas.resource(Vector2(185,99),0,1.1)
 label(203,105,str(a.gold),17,GOLD,bold)
 explain(Rect2(18,78,259,40),"Shop   ·   Four item slots","Use the number keys to purchase an upgrade. Bought items fill the slots below.")
 var bonuses=["+10%" if "Power" in a.items else "+20%","+35" if "Vitality" in a.items else "+60","+0.85 m","2 hits"]
 for i in (4 if a.role==Roster.SHOOTER else 3):
  var tile_box=offer_box(i,a.role)
  var x=tile_box.get_center().x
  var cost=100 if i==3 else Cmd.ITEM_COST
  var owned=i==3 and "Prism" in a.items
  var ready=not owned and a.gold>=cost and a.items.size()<Cmd.ITEM_LIMIT
  var hue=OFFER_COLORS[i] if ready or owned else FAINT
  gradient(tile_box,Color(hue,.18),Color(hue,.02))
  draw_rect(tile_box,Color(hue,.52),false,1.)
  glyph(OFFERS[i],x+5,143,hue,1.12)
  label(tile_box.position.x+5,135,str(i+1),13,IVORY,bold)
  label(x,175,bonuses[i],14,IVORY,bold,true)
  if owned: glyph("check",x,193,TEAMS[0],.71)
  else:
   atlas.resource(Vector2(x-15,194),0,.86)
   label(x+7,199,str(cost),14,GOLD if ready else FAINT,bold,true)
  if hovered(tile_box):
   var requirement="Owned" if owned else ("Inventory full" if a.items.size()>=Cmd.ITEM_LIMIT else "%d gold"%cost)
   var change=["attack power","max health","area radius","to trigger your passive"][i]
   explain(tile_box,OFFER_NAMES[i]+"   ·   "+str(i+1),bonuses[i]+" "+change+"   ·   "+requirement)
 for i in 4:
  var x=29+i*60
  box(x,216,56,32,PANEL)
  if i>=a.items.size(): diamond(x+28,232,3,FAINT)
  else:
   var item=3 if a.items[i]=="Prism" else Cmd.ITEMS.find(a.items[i])
   if item>=0:
    glyph(OFFERS[item],x+28,232,OFFER_COLORS[item],.84)
    explain(Rect2(x,216,56,32),OFFER_NAMES[item],"Equipped   ·   Slot %d"%(i+1))
 if a.points>0:
  frame(18,270,259,72)
  label(147,293,"+%d"%a.points,17,GOLD,bold,true)
  for i in 2:
   var x=29+119*i
   keycap(x,307,str(4+i))
   glyph(OFFERS[i],x+46,318,OFFER_COLORS[i],.9)
   label(x+69,324,["+7%","+30"][i],16,IVORY,bold)
   explain(Rect2(x,302,117,35),"Spend a talent point   ·   "+str(4+i),["Increase attack power by 7%.","Increase maximum health by 30."][i])

func passive(a,accent,detail):
 var y=passive_y(a)
 frame(18,y,259,72)
 crest(Vector2(48,y+36),a.lineage,.95)
 label(82,y+27,Loadouts.TITLES[a.role][a.lineage],19,accent,title)
 explain(Rect2(18,y,259,72),Roster.RACES[a.lineage]+"   ·   "+role_names[a.role],detail)

''')
swap(' var y=371 if a.points>0 else 282',' if preview.walls:', ''' if not focused():
  var y=passive_y(a)
  var hint="Open ground" if race==Roster.Race.DWARF else "Tree in reach"
  if not preview.site: hint="Ground blocked" if race==Roster.Race.DWARF else "Aim closer to a tree"
  passive(a,col,"F   ·   "+hint+". Basic hits restore 4 mana. Counts show active summons and walls.")
  var allies=0
  var walls=0
  for b in sim.u.values():
   if b.hp<=0 or b.get("summoner",-1)!=a.id: continue
   if b.k=="wall": walls+=1
   else: allies+=1
  keycap(82,y+36,"F")
  glyph("check" if preview.site else "lock",123,y+47,TEAMS[0] if preview.site else FAINT,.76)
  glyph("villager",158,y+47,FAINT,.72)
  label(175,y+53,str(allies),15,IVORY,bold)
  glyph("tower",213,y+47,FAINT,.72)
  label(230,y+53,str(walls),15,IVORY,bold)
''')
swap(' var y=371 if a.points>0 else 282','const S=preload', ''' var y=passive_y(a)
 var full=a.momentum==W.MAX_STACKS
 passive(a,col,"Three hits empower Q. Refresh within 6 seconds. "+W.BONUS[a.lineage])
 keycap(82,y+36,"Q",col if full else FAINT)
 for i in 3: box(117+45*i,y+43,40,8,col if i<a.momentum else LINE)
 if a.momentum>0: bar(117,y+55,130,3,(a.expires-sim.clock)/W.WINDOW,col)
 if a.frenzy>sim.clock or a.shield>0 or a.empowered_until>sim.clock:
  var buff="Frenzy" if a.frenzy>sim.clock else ("Shield" if a.shield>0 else "Empowered")
  var seconds=a.frenzy-sim.clock if a.frenzy>sim.clock else (a.shield if a.shield>0 else a.empowered_until-sim.clock)
  box(18,y+76,259,26,INK)
  label(148,y+94,"%s   %.1fs"%[buff,seconds],15,col,bold,true)

''')
swap(' frame(18,282,259,102)','var chat_top=', ''' var renewal="Heal 25   ·   Ally +35 in 15 m"
 if a.renew_at>sim.clock: renewal="Heal 25   ·   Ally heal in %.1fs"%(a.renew_at-sim.clock)
 passive(a,col,S.TRAITS[a.lineage]+"   ·   %d hits. "%count+["Mark for +12% team damage",renewal,"Gain a 30 HP barrier"][a.lineage])
 for i in count:
  diamond(94+i*26,317,8,col if lit or i<a.charge else LINE)
 if a.charge>0: bar(84,333,76,3,cooldown,col)
 label(218,322,"%d / %d"%[a.charge,count],15,IVORY,bold,true)

''')
open(p,'w').write(s)
