extends Control
var game
var atlas=preload("res://tactical_map.gd").new(self)
var title = SystemFont.new()
var body = SystemFont.new()
var bold = SystemFont.new()
const INK = Color("0d1b29")
const PANEL = Color("152837")
const IVORY = Color("fff3d9")
const GOLD = Color("f5bf60")
const FAINT = Color("a9bfc9")
const TEAMS = [Color("49d8d2"),Color("ff7764"),Color("d79aff")]
const NAMES = ["Warrior","Shooter","Wizard","King"]
const NOTES = ["Front line   /   Click to move","First person   /   Precision fire","Third person   /   Shape terrain","Overhead   /   Build a kingdom"]
const GUIDE = ["Click to move or chase  ·  Auto-strike nearby foes","WASD move  ·  Mouse aim  ·  Hold LMB fire  ·  RMB scope","WASD move  ·  LMB attack  ·  Shift + Q self-heal  ·  Hold RMB to preview R","WASD pan  ·  Wheel zoom  ·  Space center  ·  Q gather  ·  Shift+Q one  ·  G auto  ·  E march"]
var buttons = []
func _ready():
 mouse_filter=MOUSE_FILTER_IGNORE
 title.font_names=["Georgia","DejaVu Serif"]
 body.font_names=["Avenir Next","Helvetica Neue","Arial"]
 bold.font_names=body.font_names
 bold.font_weight=700

func box(x,y,w,h,c):
 draw_rect(Rect2(x,y,w,h),c)

func label(x,y,s,n=18,c=IVORY,f=body,center=false):
 var align = f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x*.5 if center else 0.
 draw_string(f,Vector2(x-align,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func diamond(x,y,r,c):
 draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),c)

func button(x,y,w,h,id,txt,selected=false):
 var rect = Rect2(x,y,w,h)
 buttons.append([rect,id])
 var hover = rect.has_point(get_local_mouse_position())
 var fill = GOLD if id==6 else (Color("294354") if hover or selected else PANEL)
 box(x,y,w,h,fill.lightened(.1) if hover else fill)
 draw_rect(rect,GOLD if selected else Color("415465"),false,1)
 label(x+w/2,y+h/2+6,txt,17,INK if id==6 else (GOLD if selected else IVORY),bold,true)

func click(p):
 for b in buttons:
  if not b[0].has_point(p): continue
  game.sound.cue(3)
  var i = b[1]
  if i==9: game.toggle_graphics()
  elif i>=11 and game.pick==0: game.warrior_race=i-11
  elif i>=11 and game.pick==1: game.shooter_race=i-11
  elif i>=11 and game.pick==2: game.wizard_race=i-11
  elif i>=11: game.race=i-11
  elif i<4:
   game.pick=i
  elif i<6: game.side=i-4
  else: game.start(["solo","host","join"][i-6])
  return

const Z=preload("res://wizard.gd")
const W=preload("res://warrior.gd")
const K=preload("res://kingdoms.gd")
func crest(p,race,scale_factor=1.):
 var c=W.COLORS[race]
 draw_set_transform(p,0,Vector2.ONE*scale_factor)
 draw_colored_polygon(PackedVector2Array([Vector2(-20,-19),Vector2(20,-19),Vector2(17,10),Vector2(0,24),Vector2(-17,10)]),c)
 draw_colored_polygon(PackedVector2Array([Vector2(-18,-17),Vector2(18,-17),Vector2(15,9),Vector2(0,21),Vector2(-15,9)]),INK)
 match race:
  0:
   draw_colored_polygon(PackedVector2Array([Vector2(-12,-8),Vector2(-5,-2),Vector2(0,-12),Vector2(5,-2),Vector2(12,-8),Vector2(9,5),Vector2(-9,5)]),c)
   box(-8,7,16,2,c)
  1:
   draw_colored_polygon(PackedVector2Array([Vector2(-8,5),Vector2(-7,-4),Vector2(9,-13),Vector2(8,1),Vector2(-3,9)]),c)
   draw_line(Vector2(-8,11),Vector2(5,-7),INK,2.5,true)
   draw_line(Vector2(-10,13),Vector2(2,-3),c,1.5,true)
  2:
   for i in [-1,1]:
    draw_polyline(PackedVector2Array([Vector2(-12,5),Vector2(-3,-10),Vector2(8,7)])*Transform2D(0,Vector2(i,1),0,Vector2.ZERO),c,3,true)
   diamond(0,8,4,c)
  3:
   for i in [-1,1]:
    draw_polyline(PackedVector2Array([Vector2(12*i,-11),Vector2(10*i,0),Vector2(3*i,7),Vector2(0,-4)]),c,3,true)
   diamond(0,10,3,c)
 draw_set_transform(Vector2.ZERO)

func hero_picker():
 var mage=game.pick==2
 var race=game.wizard_race if mage else game.warrior_race
 var hero=Z if mage else W
 var x=(size.x+532)/2.-418
 var y=size.y-326
 var col=W.COLORS[race]
 frame(x,y,836,300)
 label(x+22,y+34,"03    CHOOSE YOUR WIZARD" if mage else "03    CHOOSE YOUR WARRIOR",15,GOLD,bold)
 label(x+521,y+34,"Personal choice   /   20 mana per spell" if mage else "Personal choice   /   No mana cost",16,FAINT)
 for i in 4:
  var bx=x+21+i*201
  var c=W.COLORS[i]
  var rect=Rect2(bx,y+51,191,76)
  buttons.append([rect,11+i])
  var chosen=i==race
  draw_rect(rect,c.darkened(.75 if chosen else .85) if chosen or rect.has_point(get_local_mouse_position()) else PANEL)
  draw_rect(rect,c if chosen else Color("405261"),false,2 if chosen else 1)
  crest(Vector2(bx+30,y+88),i,.96)
  label(bx+59,y+84,W.NAMES[i],21,c if chosen else IVORY,title)
  label(bx+59,y+109,hero.TITLES[i],16,IVORY if chosen else FAINT)
  if chosen: diamond(bx+175,y+65,5,c)
 for i in 4:
  var bx=x+23+(i%2)*400
  var by=y+156+int(i/2)*53
  label(bx,by,["Q","E","F","R"][i]+"    "+hero.SKILLS[race][i],16,col,bold)
  label(bx+162,by,str(hero.TIMES[race][i])+"s",15,FAINT)
  label(bx,by+21,hero.DETAILS[race][i],16,IVORY)
 box(x+19,y+249,798,36,col.darkened(.85))
 if mage:
  diamond(x+40,y+267,7,col)
  label(x+61,y+273,"Basic hits restore 4 mana",16,col,bold)
  label(x+328,y+273,"Shift + Q   Self-heal      /      Hold RMB   Preview wall",16,IVORY)
  return
 for i in 3: diamond(x+36+i*13,y+267,5,col)
 label(x+82,y+273,"3 basic hits empower Q",16,col,bold)
 label(x+308,y+273,W.BONUS[race],16,IVORY)

func race_picker():
 var shooter=game.pick==1
 var race=game.shooter_race if shooter else game.race
 var x=(size.x+532)/2.-405
 var y=size.y-303
 frame(x,y,810,276)
 label(x+24,y+34,"03    CHOOSE YOUR PEOPLE",15,GOLD,bold)
 label(x+462,y+34,"Your Shooter chooses independently." if shooter else "The first King locks the race for the team.",16,FAINT)
 for i in 3:
  var bx=x+23+257*i
  var chosen=i==race
  var c=K.COLORS[i]
  var rect=Rect2(bx,y+52,248,83)
  buttons.append([rect,11+i])
  draw_rect(rect,c.darkened(.73 if chosen else .84) if chosen or rect.has_point(get_local_mouse_position()) else PANEL)
  draw_rect(rect,c if chosen else Color("3e5361"),false,2 if chosen else 1)
  crest(Vector2(bx+37,y+93),i,1.17)
  label(bx+76,y+89,K.NAMES[i],25,c if chosen else IVORY,title)
  label(bx+76,y+115,S.TITLES[i] if shooter else ["Gold   /   Infantry","Wood   /   Archers","Stone   /   Siege"][i],16,FAINT)
  if chosen: diamond(bx+228,y+70,6,c)
 if shooter:
  label(x+25,y+170,S.TRAITS[race],17,K.COLORS[race],bold)
  label(x+179,y+170,S.PASSIVE_TEXT[race],17,IVORY)
  label(x+25,y+203,"R   "+S.POWERS[race],17,K.COLORS[race],bold)
  label(x+179,y+203,S.ACTIVE_TEXT[race],17,IVORY)
  label(x+25,y+242,"Land 3 direct hits on units to trigger your trait. Charge fades after 4s without a hit.",16,FAINT)
  return
 var lines=[K.ECONOMY[race],K.ARMY[race],K.DECREE[race]]
 for i in 3:
  var yy=y+170+33*i
  label(x+25,yy,["Income",K.SPECIALISTS[race],"R   "+K.POWERS[race]][i],17,K.COLORS[race],bold)
  label(x+179,yy,lines[i],17,IVORY)
 label(x+25,y+260,"Every royal power shields nearby allies for 4s and costs 15 water.",15,FAINT)

func squad_box(i):
 return Rect2(30+(i%2)*119,632+floori(i/2.)*38,114,33)

func command_panel(a,sim):
 var race=sim.crowns[a.t].race
 var counts=[0,0,0,0]
 for b in sim.u.values():
  var group_index=K.group(b.k)
  if b.t==a.t and b.hp>0 and group_index>0 and b.job!=-2:
   counts[group_index]+=1
   counts[0]+=1
 frame(18,593,259,153)
 label(33,620,"Army",20,IVORY,title)
 label(133,619,"Tab   Cycle group",15,FAINT)
 for i in 4:
  var r=squad_box(i)
  var selected=game.army==i
  var hover=r.has_point(get_local_mouse_position())
  draw_rect(r,Color("304651") if selected or hover else PANEL)
  draw_rect(r,GOLD if selected else Color("3e5361"),false,1)
  label(r.position.x+9,r.position.y+22,K.GROUPS[i],15,GOLD if selected else IVORY,bold)
  label(r.end.x-18,r.position.y+22,counts[i],15,TEAMS[a.t],bold,true)
 label(33,728,"E   Advance      Shift+E   Guard",15,IVORY,bold)
 var point=get_local_mouse_position()
 var msg=""
 for j in 10:
  if not Rect2(28,223+j*29+(28 if j>=6 else 0),237,28).has_point(point): continue
  msg=["Gathers nearby resources","Armory + villager","Armory + villager","Stable","Stable + university","Armory + university + villager","Unlocks infantry and archers","Unlocks scouts and cavalry","Unlocks cavalry and siege","Defends the city"][j]
  if K.SPECIALTY[race]==sim.ORDERS[j]: msg+="   ·   "+K.ARMY[race]
 if Rect2(size.x/2.+337,size.y-125,144,69).has_point(point): msg=K.DECREE[race]+"   ·   15 water"
 if msg!="":
  var w=body.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+36
  frame(size.x/2.-w/2,size.y-224,w,36)
  label(size.x/2,size.y-200,msg,16,IVORY,body,true)

func menu():
 buttons.clear()
 var y = (size.y-900)/2
 box(0,0,532,size.y,Color("0c1926fc"))
 box(530,0,2,size.y,GOLD)
 for j in 80: box(532+j,0,1,size.y,Color(0,0,0,.25*(1-j/80.)))
 var crown = PackedVector2Array([Vector2(53,51),Vector2(67,63),Vector2(78,44),Vector2(89,63),Vector2(103,51),Vector2(98,78),Vector2(58,78)])
 for i in crown.size(): crown[i].y+=y
 draw_colored_polygon(crown,GOLD)
 box(58,82+y,40,3,GOLD)
 label(122,y+73,"T H E   S U N D E R E D   V A L E",15,GOLD,bold)
 label(48,y+157,"Crownfall",93,IVORY,title)
 label(54,y+202,"4  v  4     /     Destroy the palace. Slay the King.",18,FAINT)
 label(54,y+256,"01    CHOOSE YOUR BANNER",15,GOLD,bold)
 button(54,y+275,206,46,4,"Tide  /  West",game.side==0)
 button(270,y+275,206,46,5,"Ember  /  East",game.side==1)
 label(54,y+365,"02    CHOOSE YOUR ROLE",15,GOLD,bold)
 for j in 4:
  var yy = y+382+j*65
  button(54,yy,422,56,j,"",game.pick==j)
  diamond(79,yy+28,8,GOLD if game.pick==j else FAINT)
  if game.pick!=j: diamond(79,yy+28,5,PANEL)
  label(102,yy+36,NAMES[j],23,IVORY,title)
  label(221,yy+34,NOTES[j],15,FAINT)
 button(54,y+669,422,58,6,"PLAY WITH BOTS     ›")
 button(54,y+741,134,45,7,"Host 4v4")
 button(198,y+741,106,45,8,"Join")
 game.address.position=Vector2(314,y+741)
 game.address.size=Vector2(162,45)
 label(54,y+822,game.status if game.status!="" else "Open roles are filled by bots.   /   UDP 28470",16,FAINT)
 button(54,y+839,422,38,9,"F8    /    Graphics     "+("Performance" if game.fast else "Quality"))
 if game.pick in [0,2]: hero_picker()
 else: race_picker()

func bar(x,y,w,h,value,c):
 box(x-1,y-1,w+2,h+2,INK)
 box(x,y,w,h,Color("35414a"))
 box(x,y,w*clampf(value,0,1),h,c)

func frame(x,y,w,h):
 var rect=Rect2(x,y,w,h)
 draw_rect(rect.grow(2),Color("07132099"))
 draw_rect(rect,Color("091824ea"))
 draw_rect(rect,Color("b19b6888"),false,1)
 for dx in [0,w]:
  for dy in [0,h]: diamond(x+dx,y+dy,2,GOLD)

func sigil(p,index,c):
 draw_circle(p,24,Color("0b1723"))
 draw_arc(p,22,0,TAU,48,c.darkened(.4),1.6,true)
 draw_arc(p,19,0,TAU,48,c.darkened(.63),1,true)
 draw_set_transform(p)
 match index:
  0,4:
   draw_arc(Vector2(-1,-1),13,.4,4.36,24,c,4,true)
   draw_line(Vector2(-8,8),Vector2(11,-11),c,3,true)
  1,7,13:
   for i in [-9,0]:
    draw_polyline(PackedVector2Array([Vector2(i,-10),Vector2(i+10,0),Vector2(i,10)]),c,4,true)
  2,15:
   draw_polyline(PackedVector2Array([Vector2(0,-12),Vector2(10,-8),Vector2(8,4),Vector2(0,12),Vector2(-8,4),Vector2(-10,-8),Vector2(0,-12)]),c,2.5,true)
   diamond(0,0,5,c)
  3,5,9:
   for j in 8:
    var dir=Vector2.from_angle(j*PI/4.)
    draw_line(dir*7,dir*(15 if j%2==0 else 11),c,2.5,true)
   diamond(0,0,5,c)
  6:
   draw_arc(Vector2.ZERO,9,0,TAU,32,c,2,true)
   for j in 4:
    var dir=Vector2.from_angle(j*PI/2.)
    draw_line(dir*4,dir*15,c,2,true)
  8:
   box(-3,-12,6,24,c)
   box(-12,-3,24,6,c)
  10,12:
   for i in 3:
    draw_colored_polygon(PackedVector2Array([Vector2(-7-i*2,i*6-3),Vector2(0,-13+i*5),Vector2(7+i*2,i*6-3)]),c)
   box(-2,8,4,6,c)
  11:
   for j in 3: box(-12+9*j,-7 if j!=1 else -13,6,17 if j!=1 else 23,c)
  14:
   draw_polyline(PackedVector2Array([Vector2(-12,-2),Vector2(0,-12),Vector2(12,-2)]),c,3,true)
   box(-8,-2,16,12,c)
   box(-2,2,4,8,INK)
 draw_set_transform(Vector2.ZERO)

func keycap(x,y,key,c=GOLD):
 box(x,y,24,22,Color("273845"))
 draw_rect(Rect2(x,y,24,22),Color("4b5c66"),false,1)
 label(x+12,y+16,key,15,c,bold,true)

func sidebar_click(p,role):
 if Rect2(18,18,259,48).has_point(p): return true
 if role==0:
  for i in 3:
   if Rect2(28,122+32*i,237,31).has_point(p):
    game.issue(5+i)
    return true
  return Rect2(18,78,259,452 if game.sim.u[game.me].points>0 else 366).has_point(p)
 if role==3 and Rect2(18,593,259,153).has_point(p):
  for j in 4:
   if squad_box(j).has_point(p): game.army=j
  return true
 if role==3 and Rect2(18,78,259,503).has_point(p):
  for j in 10:
   if Rect2(28,223+j*29+(28 if j>=6 else 0),237,28).has_point(p):
    if j<6: game.issue(20+j)
    else: game.placement=20+j
    break
  return true
 return false

func sidebar(a,sim):
 frame(18,18,259,48)
 label(33,48,game.mode.to_upper(),16,GOLD,bold)
 label(96,48,"%d AI"%(8-sim.humans.size()),15,IVORY,bold)
 label(145,48,"T  Roster",15,GOLD,bold)
 label(224,48,"Esc",15,FAINT)
 if a.role==3:
  frame(18,78,259,503)
  var race=sim.crowns[a.t].race
  command_panel(a,sim)
  crest(Vector2(47,104),race,.77)
  label(72,112,K.NAMES[race],22,K.COLORS[race],title)
  var bank=sim.banks[a.t]
  var working=[0,0,0,0]
  for b in sim.u.values():
   if b.t==a.t and b.k=="villager" and b.hp>0 and sim.u.has(b.job):
    var resource=sim.SITES.find(sim.u[b.job].k)
    if resource>=0: working[resource]+=1
  label(184,111,"%d assigned"%working.reduce(func(x,y): return x+y),13,FAINT,bold)
  for i in 4:
   var p=Vector2(44+i%2*112,139+31*floori(i/2.))
   atlas.resource(p,i,1.15)
   label(p.x+17,p.y+5,str(bank[i]),16,IVORY,bold)
   label(p.x+54,p.y+5,["Gold","Wood","Stone","Water"][i],14,FAINT)
   if working[i]>0:
    for j in mini(working[i],10): box(p.x-5+j*8,p.y+11,6,2,K.COLORS[race])
  for j in 10:
   var y=226+j*29+(28 if j>=6 else 0)
   if j in [0,6]:
    label(34,y-10,"TRAIN" if j==0 else "BUILD",13,GOLD,bold)
    box(97,y-15,162,1,Color("49524f"))
   if game.placement==20+j or Rect2(28,y-3,237,28).has_point(get_local_mouse_position()):
    box(27,y-3,239,28,Color("384850"))
   keycap(33,y,str((j+1)%10))
   var cost=sim.COST[j]
   var extra=j in [5,8,9]
   var index=1 if j>=6 else 0
   var enough=bank[index]>=cost and (not extra or bank[2]>=20)
   var unit_color=K.COLORS[race] if sim.ORDERS[j]==K.SPECIALTY[race] else IVORY
   label(68,y+17,K.name_of(sim.ORDERS[j],race),16,unit_color if enough else FAINT)
   label(167,y+17,str(cost),15,atlas.RESOURCE_COLORS[index] if bank[index]>=cost else TEAMS[1],bold)
   atlas.resource(Vector2(207,y+11),index,.93)
   if extra:
    label(220,y+17,"20",15,FAINT if bank[2]>=20 else TEAMS[1],bold)
    atlas.resource(Vector2(250,y+11),2,.88)
  label(33,565,"Click ground   ·   Esc cancels" if game.placement>=0 else ["+50% gold from mines","+50% wood from forests","+50% stone from quarries"][race],15,K.COLORS[race])
 else:
  frame(18,78,259,192)
  label(33,110,"Shop",23,IVORY,title)
  atlas.resource(Vector2(186,103),0,1.1)
  label(201,109,"%dg"%a.gold,17,GOLD,bold)
  for i in 3:
   var y=126+i*32
   if a.role==0 and Rect2(28,y-4,237,31).has_point(get_local_mouse_position()):
    box(27,y-4,239,31,Color("384850"))
   keycap(33,y,str(i+1))
   var offers=["Power  +10%" if "Power" in a.items else "Power  +20%","Vitality  +35" if "Vitality" in a.items else "Vitality  +60","Radius  +0.85 m"]
   label(70,y+17,offers[i],16,IVORY)
   label(219,y+17,"60g",15,GOLD if a.gold>=60 and a.items.size()<4 else FAINT,bold)
  if a.role==1:
   keycap(33,221,"4")
   label(70,238,"Prism   ·   2 hits",15,IVORY)
   label(205,238,"Owned" if "Prism" in a.items else "100g",14,GOLD if a.gold>=100 else FAINT,bold)
   label(33,261,"  ".join(a.items) if a.items else "4 open slots",13,FAINT)
   return
  for j in 4:
   var x=33+j*57
   var owned=j<a.items.size()
   box(x,228,52,26,Color("314554") if owned else Color("172b38"))
   if owned: label(x+26,246,a.items[j],13,IVORY,bold,true)
   else: diamond(x+26,241,3,Color("657881"))
  if a.points>0:
   frame(18,284,259,75)
   label(33,309,"Talent points   "+str(a.points),16,GOLD,bold)
   label(33,340,"4  +7% power     5  +30 HP",15,IVORY,bold)

func wizard_display(a,sim):
 var preview=game.world.spell_preview
 if preview.is_empty(): return
 var race=a.lineage
 var col=W.COLORS[race]
 var y=371 if a.points>0 else 282
 frame(18,y,259,158)
 crest(Vector2(49,y+34),race,.95)
 label(80,y+32,Z.TITLES[race],22,col,title)
 label(80,y+53,"%d / 100 mana"%a.mana,16,IVORY,bold)
 for i in 5: bar(34+i*46,y+66,42,7,(a.mana-i*20)/20.,Color("77c9ff"))
 var site=preview.site
 var hint="Open ground" if race==Z.Race.DWARF else "Tree in reach"
 if not site: hint="Ground blocked" if race==Z.Race.DWARF else "Aim closer to a tree"
 label(34,y+98,"F   "+hint,15,Color("80f5c6") if site else FAINT,bold)
 var allies=0
 var walls=0
 for b in sim.u.values():
  if b.hp<=0 or b.get("summoner",-1)!=a.id: continue
  if b.k=="wall": walls+=1
  else: allies+=1
 label(34,y+123,"Summons   %d      Walls   %d"%[allies,walls],15,IVORY)
 label(34,y+145,"Mana restored" if a.refund_until>sim.clock else "Basic hits restore 4 mana",14,col if a.refund_until>sim.clock else FAINT)
 if preview.walls:
  var count=0
  for section in preview.walls:
   if section.free: count+=1
  var mid=size.x*.5
  box(mid-167,size.y*.5+52,334,34,INK)
  label(mid,size.y*.5+75,"R   %s     /     %d of %d sections clear"%[Z.SKILLS[race][3],count,preview.walls.size()],16,Color("80f5c6") if count else TEAMS[1],bold,true)

func warrior_display(a,sim):
 var col=W.COLORS[a.lineage]
 var y=371 if a.points>0 else 282
 var full=a.momentum==W.MAX_STACKS
 frame(18,y,259,159)
 crest(Vector2(49,y+34),a.lineage,.95)
 label(80,y+32,W.TITLES[a.lineage],22,col,title)
 label(80,y+53,"Q empowered" if full else "Momentum",16,IVORY,bold)
 for i in 3: box(34+77*i,y+69,72,8,col if i<a.momentum else Color("33495b"))
 if a.momentum>0: bar(34,y+82,226,3,(a.expires-sim.clock)/W.WINDOW,col)
 label(33,y+107,"3 basic hits   /   6s to refresh",15,FAINT)
 label(33,y+129,W.BONUS[a.lineage],14,col if full else IVORY,bold)
 if a.frenzy>sim.clock: label(33,y+150,"Frenzy   %.1fs"%(a.frenzy-sim.clock),15,col,bold)
 elif a.shield>0: label(33,y+150,"Shield   %.1fs"%a.shield,15,col,bold)
 elif a.empowered_until>sim.clock: label(33,y+150,"Empowered "+W.SKILLS[a.lineage][0],15,col,bold)
 else: label(33,y+150,"Hover a skill for details",14,FAINT)
 for j in 4:
  if Rect2(size.x*.5-116+151*j,size.y-125,144,69).has_point(get_local_mouse_position()):
   frame(size.x*.5-56,size.y-237,535,43)
   label(size.x*.5+211,size.y-210,W.DETAILS[a.lineage][j]+"    /    "+str(W.TIMES[a.lineage][j])+"s",17,IVORY,body,true)

const S=preload("res://shooter.gd")
func shooter_display(a,sim):
 var col=K.COLORS[a.lineage]
 var count=S.threshold(a)
 var x=size.x*.5
 var y=size.y*.5
 var lit=a.proc_until>sim.clock
 var cooldown=clampf((a.charge_until-sim.clock)/4.,0.,1.)
 # Keep the charge state visible when the scope hides the crystal.
 for i in count:
  var px=x+(i-(count-1)*.5)*16
  diamond(px,y+34,6,INK)
  diamond(px,y+34,4, col if lit or i<a.charge else Color("637786"))
 if a.charge>0: bar(x-23,y+43,46,2,cooldown,col)
 if a.hit_until>sim.clock:
  var hit_color=TEAMS[1] if a.finish else (GOLD if a.critical else IVORY)
  for j in 4:
   var d=Vector2.from_angle(PI/4.+j*PI/2)
   draw_line(size*.5+d*8,size*.5+d*17,INK,4,true)
   draw_line(size*.5+d*8,size*.5+d*17,hit_color,2,true)
  var txt=str(a.hit_damage)
  if a.finish: txt+="  KO"
  elif a.critical: txt+="  CRIT"
  draw_string_outline(bold,Vector2(x+30,y-18),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,17,5,INK)
  label(x+30,y-18,txt,17,hit_color,bold)
 var message=""
 if lit: message=S.TRAITS[a.lineage]+" activated"
 elif a.haven_until>sim.clock: message="Haven   ·   %.1fs"%(a.haven_until-sim.clock)
 elif a.barrier>0: message="Barrier   +%d HP"%ceili(a.barrier)
 elif a.boost>0: message="Haste   ·   %.1fs"%a.boost
 if message!="":
  box(x-106,size.y-234,212,32,INK)
  label(x,size.y-212,message,16,col,bold,true)
 frame(18,282,259,102)
 crest(Vector2(48,317),a.lineage,.88)
 label(79,313,S.TITLES[a.lineage],21,col,title)
 label(79,337,S.TRAITS[a.lineage]+"   ·   %d hits"%count,15,IVORY,bold)
 var renewal="Heal 25   ·   Ally +35 in 15 m"
 if a.renew_at>sim.clock: renewal="Heal 25   ·   Ally heal in %.1fs"%(a.renew_at-sim.clock)
 label(33,366,["Mark for +12% team damage",renewal,"Gain a 30 HP barrier"][a.lineage],15,FAINT)

func events(sim,a):
 var mid=size.x/2
 var s=sim.shrine
 var x=mid-176
 var side="North" if s.p.y<0 else "South"
 var heading=side+" shrine"
 var c=GOLD
 var state="Opens in %ds"%ceili(s.opens-sim.clock)
 if s.owner>=0:
  c=TEAMS[s.owner]
  state=("Tide" if s.owner==0 else "Ember")+" secured"
 elif sim.shrine_open():
  if absf(s.progress)>.01: c=TEAMS[0] if s.progress>0 else TEAMS[1]
  state=("Contested" if s.contested else "Hold for 4s")+"   ·   %ds"%ceili(s.closes-sim.clock)
 frame(x,94,352,46)
 diamond(x+22,115,9,c)
 diamond(x+22,115,4,INK)
 label(x+42,121,heading,18,IVORY,title)
 label(x+264,121,state,15,c,bold,true)
 if sim.shrine_open():
  bar(x+5,133,342,4,absf(s.progress)/sim.HOLD_SECONDS,c)
 for j in sim.feed.size():
  var event=sim.feed[j]
  var y=267+j*34
  box(size.x-358,y,338,30,Color("071824dc"))
  box(size.x-358,y,4,30,TEAMS[event[1]])
  label(size.x-345,y+20,event[0],14,TEAMS[event[1]],bold)
 var action="B   Recall"
 if not sim.has(a.t,"palace"): action="Palace lost"
 elif a.return_cd>0: action="B   %ds"%ceili(a.return_cd)
 if a.recall>0:
  action="B   Cancel"
  frame(mid-170,size.y-254,340,52)
  label(mid,size.y-229,"Recalling   ·   %.1fs"%a.recall,17,IVORY,bold,true)
  bar(mid-150,size.y-219,300,6,1.-a.recall/sim.RECALL_SECONDS,TEAMS[a.t])
 var recall_x=mid-496+(72 if a.role==3 else 0)
 box(recall_x,size.y-169,119,29,INK)
 label(recall_x+59,size.y-149,action,15,GOLD if a.return_cd==0 else FAINT,bold,true)
 for strike in sim.strikes:
  if sim.u[strike.source].t==a.t or strike.p.distance_to(a.p)>strike.r+a.r: continue
  box(mid-113,size.y*.5+55,226,36,Color("691f20ed"))
  label(mid,size.y*.5+79,"MOVE   ·   %.1fs"%maxf(0.,strike.ends-sim.clock),18,IVORY,bold,true)
  break

func _draw():
 if game.me<0:
  menu()
  return
 var sim = game.sim
 var a = sim.u[game.me]
 var cam = game.world.cam
 var mid = size.x/2
 var cy = size.y/2
 var bottom = size.y
 var r = a.role
 for b in sim.u.values():
  if b.hp<=0 or not game.world.models.has(b.id): continue
  if not game.world.models[b.id].visible and b.id!=a.id: continue
  if b.k in sim.SITES:
   if r==3 and not atlas.expanded and game.placement<0 and (b.rich or b.k!="tree"):
    var at=cam.unproject_position(game.world.pos(b.p,3.7))
    if at.y>83 and at.y<bottom-145 and at.x>280 and (at.x<size.x-365 or at.y>260):
     var index=sim.SITES.find(b.k)
     var known=game.world.in_sight(b.p)
     box(at.x-18,at.y-18,36,36,INK)
     draw_rect(Rect2(at.x-18,at.y-18,36,36),GOLD if b.rich else FAINT,false,1.5)
     atlas.resource(at,index,1.32)
     if known:
      bar(at.x-17,at.y+15,34,3,float(b.stock)/b.capacity,atlas.RESOURCE_COLORS[index])
      if sim.Vale.guarded(sim,b): diamond(at.x+17,at.y-15,6,TEAMS[2])
   continue
  var c = TEAMS[b.t] if b.id!=a.id else Color.WHITE
  var p = game.world.pos(b.p,7 if b.k=="palace" else (4.5 if sim.solid(b) else (3.4 if b.id<8 else 2.4)))
  if b.has("camp") and b.kind!=4: p.y=3.6
  if cam.is_position_behind(p) or b.id==a.id and r in [1,2]: continue
  var q = cam.unproject_position(p)
  if q.y<90 or q.y>bottom-134: continue
  if r==3 and b.t==a.t and b.job!=-2 and K.group(b.k)>0 and game.army in [0,K.group(b.k)]:
   var at=cam.unproject_position(game.world.pos(b.p,.12))
   draw_arc(at,clampf(410/game.zoom,7,18),0,TAU,28,Color("71ffedcc"),1.6,true)
  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t:
   diamond(q.x-51,q.y-10,7,GOLD)
   diamond(q.x-51,q.y-10,4,INK)
  if b.id==a.target and r==0:
   draw_arc(cam.unproject_position(game.world.pos(b.p,.1)),30,0,TAU,44,TEAMS[1],2.5,true)
  if b.get("slow_until",0.)>sim.clock: diamond(q.x+44,q.y-8,6,Color("95ccff"))
  if b.id>=8 and b.hp==b.cap and b.k!="guard": continue
  if b.id<8 and b.t==a.t and r in [1,2] and b.p.distance_to(a.p)<3: continue
  if b.has("camp") and b.kind!=4 and (r in [0,3] or a.p.distance_to(b.p)<14.):
   var casting=b.casting>sim.clock
   var caption=sim.Guardians.MOVES[b.kind] if casting else sim.Guardians.NAMES[b.kind]
   box(q.x-55,q.y-23,110,22,Color("812823") if casting else INK)
   label(q.x,q.y-7,caption,14,IVORY if casting else sim.Guardians.COLORS[b.kind],bold,true)
  var w = 65 if b.id<8 else 42
  bar(q.x-w/2,q.y,w,5,b.hp/b.cap,c)
  if b.id==a.id:
   var center=cam.unproject_position(game.world.pos(a.p,.06))
   draw_arc(center,27,.2,PI-.2,28,GOLD,2,true)
   diamond(center.x,center.y+27,4,GOLD)
  if b.id<8:
   if sim.bounty(b)>0:
    box(q.x-34,q.y-45,68,20,INK)
    label(q.x,q.y-30,"+"+str(sim.bounty(b))+" gold",13,GOLD,bold,true)
   var text = NAMES[b.role] if b.id!=a.id else "YOU"
   if b.shield>0: text+="  ◆"
   box(q.x-44,q.y-23,88,22,INK)
   label(q.x,q.y-6,text,14,c,bold,true)
 if game.placement>=0:
  var p=get_local_mouse_position()
  var radius=sim.STATS[sim.ORDERS[game.placement-20]][5]*bottom/game.zoom
  var where=sim.clamp_map(game.world.point(p))
  var error=sim.placement_error(a.t,game.placement-20,where)
  var tint=TEAMS[0] if error=="" else TEAMS[1]
  draw_circle(p,radius,Color(tint,.25))
  draw_arc(p,radius,0,TAU,48,tint,2.5,true)
  if error!="" and p.x>280:
   var tx=clampf(p.x,140,size.x-140)
   box(tx-135,p.y+radius+4,270,31,INK)
   label(tx,p.y+radius+25,error,15,tint,bold,true)
 if game.marker>0:
  draw_arc(cam.unproject_position(game.world.pos(game.last_target)),9+game.marker*18,0,TAU,32,GOLD,3)
 if r in [1,2]:
  if a.scope:
   var rad=bottom*.405
   draw_arc(size*.5,rad+size.x*.5,0,TAU,180,Color("06101bdd"),size.x,true)
   draw_arc(size*.5,rad,0,TAU,180,GOLD,2,true)
   for j in 4:
    var v=Vector2.from_angle(j*PI*.5)
    draw_line(size*.5+v*42,size*.5+v*rad,INK,1.5,true)
    for k in 5:
     var h=size*.5+v*(62+k*30)
     draw_line(h-v.orthogonal()*6,h+v.orthogonal()*6,INK,2)
  for j in 4:
   var dir = Vector2.from_angle(j*PI/2)
   draw_line(size*.5+dir*4,size*.5+dir*13,INK,4)
   draw_line(size*.5+dir*4,size*.5+dir*13,IVORY,2)
 if r==0: warrior_display(a,sim)
 if r==1: shooter_display(a,sim)
 if r==2: wizard_display(a,sim)
 frame(mid-332,16,664,65)
 for t in 2:
  var x = mid-307+365*t
  var palace = 0.
  for b in sim.u.values():
   if b.t==t and b.k=="palace": palace=b.hp/b.cap
  label(x,43,("TIDE" if t==0 else "EMBER")+"  ·  "+K.NAMES[sim.crowns[t].race],14,TEAMS[t],bold)
  if t==a.t: diamond(x-12,38,4,TEAMS[t])
  label(x+149,43,"King "+("alive" if sim.u[3+t*4].hp>0 else "down"),15)
  bar(x,55,246,9,palace,TEAMS[t])
  for notch in range(1,10): box(x+24.6*notch,55,1,9,Color("07162166"))
 diamond(mid,48,40,Color("304052"))
 diamond(mid,48,38,INK)
 label(mid,56,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],23,IVORY,bold,true)
 sidebar(a,sim)
 events(sim,a)
 if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:
  var cursor=get_local_mouse_position()
  if cursor.x>280 and cursor.y<bottom-138 and (not atlas.panel.has_point(cursor) or atlas.bounds.has_point(cursor)):
   var site=sim.Vale.closest(sim,game.aim_point())
   if site:
    var workers=0
    for unit in sim.u.values():
     if unit.k=="villager" and unit.hp>0 and unit.t==a.t and unit.job==site.id: workers+=1
    var caption=sim.Vale.description(sim,site,a.t,workers,workers>0 or game.world.in_sight(site.p))
    frame(mid-268,bottom-249,536,43)
    label(mid,bottom-221,caption,16,GOLD,bold,true)
 if sim.Vale.submerged(a.p) and a.hp>0 and not atlas.expanded:
  box(mid-109,218,218,31,INK)
  label(mid,239,"River   ·   −38% speed",16,Color("93e3ff"),bold,true)
 if sim.clock>115 and fmod(sim.clock+5,40)<10:
  box(mid-153,144,306,34,INK)
  label(mid,168,"ROYAL SIEGE   /   Reinforcements",16,GOLD,bold,true)
 if a.get("mark_end",0.)>sim.clock:
  box(mid-161,184,322,32,INK)
  label(mid,206,"SUNMARK   +12%% incoming   ·   %.1fs"%(a.mark_end-sim.clock),16,Color("ff967a"),bold,true)
 frame(mid-496,bottom-136,992,122)
 label(mid-474,bottom-99,NAMES[r]+("   Lv. "+str(a.level) if r in [0,2] else ""),24,IVORY,title)
 bar(mid-474,bottom-84,207,11,a.hp/a.cap,TEAMS[a.t])
 if r==1 and a.barrier>0: bar(mid-474,bottom-68,207,5,a.barrier/30.,K.COLORS[a.lineage])
 if r==2: bar(mid-474,bottom-68,207,5,a.mana/100.,Color.CORNFLOWER_BLUE)
 label(mid-248,bottom-91,"%d / %d HP"%[a.hp,a.cap],15,IVORY,bold)
 if r in [0,2]: label(mid-248,bottom-66,"Max level" if a.level==sim.MAX_LEVEL else "%d / 100 XP"%a.xp,15,FAINT)
 for j in 4:
  var x = mid-116+j*151
  var hue=[Color("5ce0be"),Color("ff9b53"),Color("6cceff"),Color("eab4ff")][j]
  var royal=r==3 and j==3
  var racial=r==1 and j==3
  var ready=a.cd[j]<=0 and (a.role!=2 or a.mana>=20) and (not royal or sim.banks[a.t][3]>=15)
  if r==0 and j==0 and a.momentum==3: hue=W.COLORS[a.lineage]
  if racial: hue=K.COLORS[a.lineage]
  var accent=hue if ready else FAINT
  box(x,bottom-125,144,69,accent.darkened(.8))
  var duration=S.COOLDOWNS[a.lineage] if racial else sim.TIMES[r][j]
  if r==2: duration=Z.TIMES[a.lineage][j]
  if r==0: duration=W.TIMES[a.lineage][j]
  box(x,bottom-57,144*(1.-a.cd[j]/duration),2,accent)
  if racial: crest(Vector2(x+29,bottom-91),a.lineage,.95)
  elif royal: crest(Vector2(x+29,bottom-91),sim.crowns[a.t].race,.95)
  else: sigil(Vector2(x+29,bottom-91),r*4+j,accent)
  label(x+57,bottom-98,["Q","E","F","R"][j],16,accent,bold)
  var skill=Z.SKILLS[a.lineage][j] if r==2 else sim.SKILLS[r][j]
  if r==0:
   skill=W.SKILLS[a.lineage][j]
   if j==0 and a.momentum==W.MAX_STACKS: draw_rect(Rect2(x,bottom-125,144,69),W.COLORS[a.lineage],false,2)
  if racial: skill=S.POWERS[a.lineage]
  if royal:
   skill=K.POWERS[sim.crowns[a.t].race]
   if a.cd[j]<=0:
    atlas.resource(Vector2(x+121,bottom-103),3,.95)
    label(x+91,bottom-98,"15",14,FAINT if ready else TEAMS[1],bold)
  label(x+57,bottom-73,skill,15,IVORY if ready else FAINT)
  if not ready and (not royal or a.cd[j]>0): label(x+94,bottom-98,"%.1f"%a.cd[j] if a.cd[j]>0 else "20 MP",14,GOLD)
 label(mid,bottom-29,GUIDE[r],16,FAINT,body,true)
 if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:
  box(mid-195,bottom-192,390,39,INK)
  label(mid,bottom-166,sim.notices[a.id][0],17,GOLD,bold,true)
 atlas.draw()
 if game.roster: draw_roster(sim,a)
 if game.elapsed<game.graphics_notice:
  frame(mid-154,144,308,36)
  label(mid,168,"F8    /    "+("Performance" if game.fast else "Quality")+"    ·    %d FPS"%Engine.get_frames_per_second(),16,GOLD,bold,true)
 if a.blind>0: draw_rect(Rect2(Vector2.ZERO,size),Color(1,1,1,minf(1,a.blind)))
 if a.hit>0: draw_rect(Rect2(Vector2.ZERO,size),Color(1,.2,.1,.17))
 if game.roster and sim.winner<0: return
 if a.hp<=0 and atlas.expanded and sim.winner<0:
  box(mid-108,22,216,48,INK)
  label(mid,54,"Return in %d"%ceili(a.respawn),20,GOLD,bold,true)
 elif a.hp<=0 or sim.winner>=0:
  box(0,0,size.x,size.y,Color("081628bb"))
  var msg = "Return in %d"%ceili(a.respawn)
  if sim.winner>=0: msg="Victory" if sim.winner==a.t else "Defeat"
  label(mid,cy,msg,77,GOLD,title,true)
  label(mid,cy+61,"Esc to return to the hall" if sim.winner>=0 else "Your allies fight on",22,IVORY,body,true)

func draw_roster(sim,a):
 var x=size.x*.5-534
 var y=size.y*.5-241
 box(0,0,size.x,size.y,Color("04101d99"))
 frame(x,y,1068,482)
 label(x+30,y+46,"Field roster",32,IVORY,title)
 var count=sim.humans.size()
 label(x+258,y+44,"%d %s   /   %d AI"%[count,"player" if count==1 else "players",8-count],17,FAINT,bold)
 label(x+940,y+44,"T    Close",16,GOLD,bold)
 for team in 2:
  var left=x+26+team*516
  var c=TEAMS[team]
  var friendly=team==a.t
  var banner=["T I D E","E M B E R"][team]
  box(left,y+71,500,39,c.darkened(.78))
  box(left,y+71,4,39,c)
  label(left+16,y+97,banner,18,c,bold)
  label(left+365,y+97,"YOUR TEAM" if friendly else "OPPONENTS",14,c,bold)
  for role in 4:
   var b=sim.u[team*4+role]
   var human=sim.humans.has(b.id)
   var race=sim.crowns[team].race if role==3 else b.lineage
   var hero=[W.TITLES,S.TITLES,Z.TITLES,K.NAMES][role][race]
   var top=y+117+role*73
   box(left,top,500,67,Color("233c48") if b.id==a.id else Color("142838"))
   crest(Vector2(left+32,top+32),race,.86)
   label(left+64,top+28,NAMES[role],20,IVORY,bold)
   label(left+64,top+51,hero,16,W.COLORS[race])
   var who="YOU" if b.id==a.id else ("PLAYER" if human else "AI")
   label(left+228,top+39,who,15,c if human else GOLD,bold,true)
   if not friendly: continue
   var action="Player control" if human else sim.Bots.TASKS[b.task]
   if not human and b.escort>=0: action="Cover "+NAMES[b.escort%4]
   if b.hp<=0:
    action="Fallen" if role==3 and not sim.has(team,"palace") else "Return in %ds"%ceili(b.respawn)
   label(left+302,top+30,action,16,IVORY,bold)
   bar(left+302,top+43,172,5,b.hp/b.cap,c)
 var hint="V    Call an AI teammate for 10s"
 if a.call_ready>sim.clock: hint="Backup ready in %ds"%ceili(a.call_ready-sim.clock)
 elif not sim.Bots.helper_for(sim,a): hint="No AI teammate available"
 label(x+30,y+451,hint,17,GOLD,bold)
 label(x+802,y+451,"Match continues while open",16,FAINT)
