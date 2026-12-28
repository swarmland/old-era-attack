extends "res://hud_canvas.gd"
const RescueHUD=preload("res://rescue_hud.gd")
const LobbyHUD=preload("res://lobby_hud.gd")
const TutorialHUD=preload("res://tutorial_hud.gd")
const Production=preload("res://production.gd")
const Loadouts=preload("res://loadouts.gd")
const Cmd=preload("res://commands.gd")
var atlas=preload("res://tactical_map.gd").new(self)
var role_names: Array = Roster.ROLES.map(func(job): return job.capitalize())
const NOTES = ["Front line   /   Click to move","First person   /   Precision fire","Third person   /   Shape terrain","Overhead   /   Build a kingdom"]
var buttons = []
var compact=false
var art=preload("res://hud_art.gd").new()

func focused() -> bool:
 return game.me>=0 and compact

func action_bounds() -> Rect2:
 return Rect2(size.x*.5-396,size.y-136,792,122)

func layout_button() -> Rect2:
 return Rect2(size.x*.5-384,size.y-49,83,30)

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
  if game.matcher.visible():
   LobbyHUD.choose(game,i)
   return
  if game.lobby.staging:
   if i==31: game.leave_match()
   elif i==6: game.launch_lobby()
   elif i==38: game.copy_invite()
   elif i==39:
    var lobby=game.lobby
    lobby.endpoint=lobby.addresses[(lobby.addresses.find(lobby.endpoint)+1)%lobby.addresses.size()]
    game.share_address.text=lobby.endpoint
    lobby.feedback_until=0.
   return
  if game.me>=0 and game.sim.winner>=0:
   if i==34: game.reset()
   elif i==6 and game.mode=="solo":
    game.reset()
    game.start("solo")
   return
  if game.roster:
   if i==35: game.set_roster(false)
   return
  if game.options:
   match i:
    6: game.set_options(false)
    9: game.toggle_graphics()
    24: game.sound.muted=not game.sound.muted
    37: compact=not compact
    38: game.copy_invite()
    31,32:
     game.confirm_leave=i==31
     buttons.clear()
    33: game.leave_match()
   return
  if game.mode=="connecting":
   if i==23: game.reset()
   return
  if i==36:
   game.start_tutorial()
   return
  if i in [20,21,22]:
   lobby_mode=i-20
   game.status=""
   game.address.release_focus()
   if lobby_mode==2 and game.address.text=="127.0.0.1": game.address.clear()
  elif i==40 or i==41: game.locked=i==40
  elif i==42:
   var invite=DisplayServer.clipboard_get().strip_edges()
   if game.Lobby.new().parse(invite):
    game.address.text=invite
    game.address.secret=invite.begins_with(game.Lobby.PREFIX)
    game.status=""
   else: game.status="Clipboard needs an invite or host address"
  elif i==24: game.sound.muted=not game.sound.muted
  elif i==9: game.toggle_graphics()
  elif i>=11: game.choose_lineage(i-11)
  elif i<4:
   game.pick=i
  elif i<6: game.side=i-4
  elif i==6: game.start(["solo","host","join"][lobby_mode],true,true)
  return

const Z=preload("res://wizard.gd")
const W=preload("res://warrior.gd")
const K=preload("res://kingdoms.gd")
var lobby_mode=0
const KEYS=["Q","E","F","R"]

func tile(rect,id,selected,c):
 buttons.append([rect,id])
 var hover=rect.has_point(get_local_mouse_position())
 var fill=Color("1c3547") if hover else Color("102436")
 gradient(rect,c.darkened(.73) if selected else fill,BASE,true)
 draw_rect(rect,c if selected else (FAINT if hover else LINE),false,1.5)
 if selected:
  box(rect.position.x,rect.position.y,4,rect.size.y,c)
  diamond(rect.end.x-18,rect.get_center().y,5,c)

func ability(x,y,index,name,text,cooldown,c):
 art.icon(self,Rect2(x,y-5,48,48),art.skill_id(game.pick,game.selection(),index))
 draw_rect(Rect2(x,y-5,48,48),BRASS,false,1.)
 keycap(x+59,y-3,KEYS[index],c)
 label(x+93,y+14,name,18,IVORY,bold)
 label(x+313,y+14,"%ss"%cooldown,15,c,bold)
 var font_size=16
 while font_size>13 and body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>355: font_size-=1
 label(x+59,y+40,text,font_size,FAINT)

func loadout():
 var r=game.pick
 var race=game.selection()
 var n=Loadouts.count(r)
 var accent=Roster.COLORS[race]
 var mid=(size.x+532)*.5
 var x=mid-424
 var y=size.y-324
 var titles=Loadouts.TITLES[r]
 gradient(Rect2(532,0,size.x-532,167),Color("061524f5"),Color("06152400"))
 gradient(Rect2(532,y-112,size.x-532,113),Color("06152400"),BASE)
 label(mid,39,["W A R R I O R","S H O O T E R","W I Z A R D","K I N G"][r],16,GOLD,bold,true)
 label(mid,93,titles[race],49,IVORY,title,true)
 var team=TEAMS[game.side]
 var banner=Roster.TEAMS[game.side].to_upper()+"    /    "+Roster.RACES[race].to_upper()
 var width_tag=bold.get_string_size(banner,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+52
 box(mid-width_tag*.5,109,width_tag,28,Color("071621e6"))
 for sign_x in [-1,1]: diamond(mid+sign_x*(width_tag*.5-12),123,4,team)
 label(mid,128,banner,14,team,bold,true)
 for sign_x in [-1,1]:
  ornament(mid+sign_x*175,34,104,BRASS)
  var start=PI if sign_x<0 else 0.
  draw_arc(Vector2(mid,(y+87)*.5),221,start-.73,start+.73,48,Color("ffdf9877"),1.5,true)
  diamond(mid+sign_x*221,(y+87)*.5,8,GOLD)
  diamond(mid+sign_x*221,(y+87)*.5,4,BASE)
 box(532,y,size.x-532,324,BASE)
 section(x,y+25,848,"03     LINEAGE")
 box(x+591,y+2,246,33,BASE)
 label(x+711,y+25,"←   Switch lineage   →",15,FAINT,bold,true)
 var width=(848.-(n-1)*10)/n
 for i in n:
  var left=x+i*(width+10)
  var c=Roster.COLORS[i]
  tile(Rect2(left,y+44,width,70),11+i,i==race,c)
  art.portrait(self,Vector2(left+34,y+79),25,r,i,c if i==race else LINE)
  label(left+65,y+74,Roster.RACES[i],22,c if i==race else IVORY,title)
  label(left+65,y+96,titles[i],15,FAINT)
 var tip=""
 if r in [0,2]:
  var kit=W if r==0 else Z
  for j in 4:
   ability(x+430*(j%2),y+137+floori(j/2.)*62,j,kit.SKILLS[race][j],kit.DETAILS[race][j],kit.TIMES[race][j],accent)
  tip=W.AURA_NAMES[race]+"   ·   8 m   /   "+W.AURA_TEXT[race] if r==0 else "Hold Shift for self heal, Frost pulse, Purify and Shatter. Each shares its usual key’s cooldown."
 else:
  var rows=([[S.TRAITS[race],S.PASSIVE_TEXT[race]],["R    "+S.POWERS[race],S.ACTIVE_TEXT[race]],["Charge","Land 3 hits on units. Charge fades after 4 seconds."]]
   if r==1 else [["Economy",K.ECONOMY[race]],[K.SPECIALISTS[race],K.ARMY[race]],["R    "+K.POWERS[race],K.DECREE[race]]])
  for j in 3:
   label(x+16,y+153+j*39,rows[j][0],17,accent,bold)
   label(x+181,y+153+j*39,rows[j][1],17,IVORY)
  tip="Each item grants +%d HP."%Cmd.SHOOTER_GEAR_HP if r==1 else "Royal power    /    15 water    /    20s cooldown    /    Shields allies for 4s"
 box(x,y+266,848,38,accent.darkened(.86))
 diamond(x+22,y+285,5,accent)
 label(x+42,y+291,tip,16,accent,bold)

func squad_box(i):
 return Rect2(30+(i%2)*119,632+floori(i/2.)*38,114,33)

func production_row(index:int) -> Rect2:
 var gap=20 if Production.CATALOG[index].source==Production.BUILDING else 0
 return Rect2(28+121*(index%2),211+floori(index/2.)*62+gap,116,58)

func command_panel(a,sim):
 var counts=[0,0,0,0]
 for b in sim.u.values():
  var group_index=K.group(b.k)
  if b.t==a.t and b.hp>0 and group_index>0 and not b.has("royal") and b.job!=-2:
   counts[group_index]+=1
   counts[0]+=1
 frame(18,593,259,153)
 glyph("flag",46,614,GOLD,.86)
 label(237,619,"Tab",15,FAINT,bold,true)
 for i in 4:
  var r=squad_box(i)
  var selected=game.army==i
  var hover=r.has_point(get_local_mouse_position())
  draw_rect(r,Color("304651") if selected or hover else PANEL)
  draw_rect(r,GOLD if selected else Color("3e5361"),false,1)
  glyph(["flag","soldier","archer","cavalry"][i],r.position.x+26,r.position.y+16,GOLD if selected else IVORY,.95)
  explain(r,K.GROUPS[i]+"   ·   %d"%counts[i],"Select this group for movement and guard orders.")
  label(r.end.x-18,r.position.y+22,counts[i],15,TEAMS[a.t],bold,true)
 keycap(39,713,"E")
 glyph("arrow",89,724)
 label(145,729,"Shift + E",15,GOLD,bold)
 glyph("soldier",235,724,IVORY,.82)
 explain(Rect2(28,602,234,27),"Army groups   ·   Tab","Cycle groups or select a formation below.")
 explain(Rect2(28,709,234,32),"Army orders","E advances the selected group. Shift + E guards a location.")

func menu():
 buttons.clear()
 var y=(size.y-900)*.5
 gradient(Rect2(0,0,532,size.y),Color("112a3b"),Color("07121f"))
 box(530,0,2,size.y,BRASS)
 gradient(Rect2(532,0,112,size.y),Color("06152688"),Color("06152600"),true)
 crown(Vector2(266,y+47),GOLD,1.15)
 for side in [-1,1]: ornament(266+side*115,y+48,124,BRASS)
 label(266,y+140,"Crownfall",87,IVORY,title,true)
 label(266,y+174,"T H E   S U N D E R E D   V A L E",15,GOLD,bold,true)
 section(46,y+227,440,"01     BANNER")
 for team in 2:
  var left=46+team*226
  var c=TEAMS[team]
  tile(Rect2(left,y+243,214,58),4+team,game.side==team,c)
  diamond(left+27,y+272,9,c)
  diamond(left+27,y+272,4,BASE)
  label(left+47,y+280,Roster.TEAMS[team],24,c,title)
  label(left+131,y+278,["West","East"][team],16,FAINT)
 section(46,y+344,440,"02     ROLE")
 for j in 4:
  var top=y+361+66*j
  var selected=game.pick==j
  tile(Rect2(46,top,440,58),j,selected,GOLD)
  role_icon(Vector2(82,top+29),j,GOLD if selected else FAINT)
  label(120,top+37,role_names[j],24,IVORY,title)
  label(249,top+35,["Click to chase","First-person aim","Heal and reshape terrain","Build and command"][j],16,FAINT)
 section(46,y+660,440,"MATCH    /    4v4")
 for j in 3:
  var left=46+j*148
  button(left,y+677,144,43,20+j,["Solo","Host","Join"][j],lobby_mode==j)
 game.address.position=Vector2(46,y+730)
 game.address.size=Vector2(334,40)
 if lobby_mode==0:
  button(46,y+730,440,40,36,"Tutorial    /    "+role_names[game.pick])
 elif lobby_mode==1:
  button(46,y+730,216,40,40,"Invite only",game.locked)
  button(270,y+730,216,40,41,"Open by IP",not game.locked)
 else:
  button(390,y+730,96,40,42,"Paste")
 if game.mode=="connecting":
  var phase="Syncing match" if game.joining_slot>=0 else "Connecting"
  if game.retry.until>0.: phase="Reconnecting   %ds"%ceili(maxf(0.,game.retry.until-game.elapsed))
  button(46,y+781,440,59,23,phase+"     /     Cancel")
 else:
  button(46,y+781,440,59,6,["PLAY WITH BOTS","CREATE LOBBY","FIND A SEAT"][lobby_mode]+"     ›")
 if game.status!="" and game.mode!="connecting":
  label(266,y+865,game.status,16,TEAMS[1],bold,true)
 else:
  button(46,y+853,216,34,9,"F8   "+game.GRAPHICS[game.graphics])
  button(270,y+853,216,34,24,"Sound   "+("Off" if game.sound.muted else "On"))
 loadout()

func village_action(index):
 return Rect2(size.x-346+index*176,417,168 if index==0 else 138,39)

func town_panel(a,sim):
 var x=size.x-358
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var cap=sim.Pop.capacity(sim,a.t)
 var plots=mini(sim.Pop.plots(town),floori(maxi(0,sim.banks[a.t][3]-ceili(n/10.))/float(sim.Pop.IRRIGATION)))
 var farms=0
 var cargo=0
 var farmers=0
 for b in sim.u.values():
  if b.t!=a.t or b.hp<=0: continue
  if b.k=="farm": farms+=1
  if b.k=="villager":
   cargo+=b.cargo
   if sim.u.has(b.job) and sim.u[b.job].k=="farm": farmers+=1
 var net=town.food-n
 var warn=Color("ff9368")
 var aqua=Color("75deea")
 var status=""
 var rate=sim.Pop.rate(town,n)
 if net<0:
  status="Assign a farmer"
  if farms==0: status="Build a farm"
  elif cargo>=-net: status="Awaiting delivery"
  elif plots==0: status="Gather water"
 elif n>=sim.Pop.LIMIT: status="Population full"
 elif n>=cap: status="Claim a spring" if cap==15+45*town.claims else "Gather water"
 elif rate<=0.: status="Grow more food"
 else: status="Birth in ~%ds"%ceili((1.-town.progress)/rate)
 var tint=warn if net<0 else (GOLD if n>=cap else aqua)
 frame(x,263,338,205)
 gradient(Rect2(x+2,265,334,57),Color(tint,.15),Color(tint,0.),true)
 draw_circle(Vector2(x+32,295),20,BASE)
 draw_arc(Vector2(x+32,295),19,-PI/2,TAU*town.progress-PI/2,40,tint,3,true)
 glyph("villager",x+32,295,tint)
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
 for i in 2:
  var r=village_action(i)
  var active=r.has_point(get_local_mouse_position()) or (i==0 and game.placement==Cmd.FARM)
  var tone=GOLD if i==0 else aqua
  draw_rect(r,Color(tone,.22 if active else .08))
  draw_rect(r,Color(tone,1. if active else .4),false,1.)
  keycap(r.position.x+7,425,"Y" if i==0 else "L",tone)
  if i==0: wheat(Vector2(r.position.x+60,436),tone)
  else:
   glyph("map",r.position.x+72,436,tone)
   atlas.resource(Vector2(r.position.x+103,436),3,1.3)
  explain(r,"Build a farm   ·   Y" if i==0 else "Water map   ·   L",
   "Assign a farmer with Q to deliver grain to the castle." if i==0 else "Find springs, see claims and check irrigation.")
 label(x+131,442,str(Production.CATALOG[Production.FARM].cost),15,GOLD,bold,true)
 atlas.resource(Vector2(x+161,436),1,1.1)

func offer_box(i:int,role:int) -> Rect2:
 var width=60 if role==Roster.SHOOTER else 80
 return Rect2(29+i*width,119,width-4,89)

func passive_y(a):
 return 353 if a.points>0 else (228 if a.items.is_empty() else 270)

func sidebar_click(p,role):
 if role==3 and Rect2(size.x-358,263,338,205).has_point(p):
  if village_action(0).has_point(p): game.placement=Cmd.FARM
  if village_action(1).has_point(p): game.toggle_water()
  return true
 if Rect2(18,18,259,48).has_point(p): return true
 if role==0:
  if focused():
   if not Rect2(18,78,259,39).has_point(p): return false
   compact=false
   return true
  for i in 3:
   if offer_box(i,role).has_point(p):
    game.issue(Cmd.POWER+i)
    return true
  var hero=game.sim.u[game.me]
  if hero.points>0 and Rect2(29,302,236,35).has_point(p):
   game.issue(Cmd.STRENGTH if p.x<147 else Cmd.FORTITUDE)
   return true
  return Rect2(18,78,259,139 if hero.items.is_empty() else 181).has_point(p) or (hero.points>0 and Rect2(18,270,259,72).has_point(p))
 if role==3 and Rect2(18,593,259,153).has_point(p):
  for j in 4:
   if squad_box(j).has_point(p): game.army=j
  return true
 if role==3 and Rect2(18,78,259,503).has_point(p):
  if game.placement<0 and Rect2(27,544,239,32).has_point(p):
   game.issue(Cmd.REINFORCE,Vector2.ZERO)
   return true
  for j in Production.FARM:
   if production_row(j).has_point(p):
    if Production.CATALOG[j].source!=Production.BUILDING: game.issue(Cmd.production(j))
    else: game.placement=Cmd.production(j)
    break
  return true
 return false

func sidebar(a,sim):
 frame(18,18,259,48)
 glyph("villager",43,42,TEAMS[a.t],.9)
 label(63,48,"%d / 8"%sim.humans.size(),16,IVORY,bold)
 keycap(132,31,"T")
 glyph("roster",179,42,FAINT,.86)
 label(214,48,"Esc",14,FAINT,bold)
 for j in 3: box(248,37+j*5,14,2,FAINT)
 explain(Rect2(18,18,189,48),"Roster   ·   T","%s   ·   %d humans and %d bots. View both teams."%[game.mode.capitalize(),sim.humans.size(),8-sim.humans.size()])
 explain(Rect2(207,18,70,48),"Match menu   ·   Esc","Role guide, sound, graphics and HUD options.")
 if a.role==3:
  frame(18,78,259,503)
  var race=sim.crowns[a.t].race
  command_panel(a,sim)
  town_panel(a,sim)
  crest(Vector2(47,104),race,.77)
  label(72,112,Roster.RACES[race],22,Roster.COLORS[race],title)
  var bank=sim.banks[a.t]
  var working=[0,0,0,0]
  for b in sim.u.values():
   if b.t==a.t and b.k=="villager" and b.hp>0 and sim.u.has(b.job):
    var resource=sim.SITES.find(sim.u[b.job].k)
    if resource>=0: working[resource]+=1
  glyph("villager",215,104,FAINT,.78)
  label(235,110,str(working.reduce(func(x,y): return x+y)),15,IVORY,bold)
  explain(Rect2(18,78,259,46),Roster.RACES[race],K.ECONOMY[race]+"   ·   Workers gathering resources")
  for i in 4:
   var p=Vector2(28+i%2*120,125+36*floori(i/2.))
   var tint=atlas.RESOURCE_COLORS[i]
   gradient(Rect2(p,Vector2(116,33)),Color(tint,.12),Color(tint,.02),true)
   atlas.resource(p+Vector2(13,16),i,1.25)
   var amount=str(bank[i])
   var digits=16 if amount.length()<5 else 14
   label(p.x+28,p.y+22,amount,digits,IVORY,bold)
   glyph("villager",p.x+83,p.y+16,FAINT,.56)
   label(p.x+102,p.y+22,str(working[i]),14,FAINT,bold,true)
   explain(Rect2(p,Vector2(116,33)),sim.Vale.RESOURCES[i],"%d stored   ·   %d assigned workers"%[bank[i],working[i]])
   for j in mini(working[i],10): box(p.x+4+j*11,p.y+30,8,2,tint)
  for j in Production.FARM:
   var row=production_row(j)
   var x=row.position.x
   var y=row.position.y
   var item=Production.CATALOG[j]
   var index=Production.resource(item)
   var enough=Production.affordable(bank,j) and Production.unlocked(sim.crowns[a.t].fort,j)
   var col=Roster.COLORS[race] if item.kind==K.SPECIALTY[race] else IVORY
   if not enough: col=FAINT
   var chosen=game.placement==Cmd.production(j)
   gradient(row,Color(col,.17 if hovered(row) or chosen else .07),Color(col,.02),true)
   draw_rect(row,GOLD if chosen else LINE,false,1.)
   keycap(x+5,y+5,str((j+1)%10))
   glyph(item.kind,x+61,y+18,col,1.13)
   if not Production.unlocked(sim.crowns[a.t].fort,j): glyph("lock",x+98,y+16,FAINT,.62)
   var offset=14 if item.stone else 36
   atlas.resource(Vector2(x+offset,y+43),index,1.05)
   label(x+offset+12,y+49,str(item.cost),15,atlas.RESOURCE_COLORS[index] if bank[index]>=item.cost else TEAMS[1],bold)
   if item.stone:
    atlas.resource(Vector2(x+73,y+43),Production.STONE,.95)
    label(x+86,y+49,str(item.stone),15,FAINT if bank[Production.STONE]>=item.stone else TEAMS[1],bold)
   if hovered(row):
    var verb="Build" if item.source==Production.BUILDING else "Train"
    explain(row,verb+" "+K.name_of(item.kind,race)+"   ·   "+str((j+1)%10),Production.hint(sim,a.t,j))
  box(29,403,235,1,BRASS)
  if game.placement>=0: label(33,565,"Click ground   ·   Esc cancels",14,GOLD,bold)
  else:
   keycap(33,548,"U")
   glyph("soldier",77,559,GOLD,.86)
   if sim.crowns[a.t].fort.reinforced: glyph("check",141,559,TEAMS[0])
   else:
    label(95,565,"+2",15,IVORY,bold)
    atlas.resource(Vector2(149,559),0,1.)
    label(161,565,"60",15,GOLD,bold)
    atlas.resource(Vector2(207,559),2,1.)
    label(221,565,"80",15,FAINT,bold)
   explain(Rect2(27,544,239,32),"Royal guard   ·   U","Reserve deployed" if sim.crowns[a.t].fort.reinforced else "Add two defenders to the courtyard for 60 gold and 80 stone.")
 else:
  if focused():
   frame(18,78,259,39)
   atlas.resource(Vector2(39,98),0,1.1)
   label(56,103,"%dg"%a.gold,16,GOLD,bold)
   glyph("bag",167,98,FAINT,.85)
   label(212,103,"F7" if not a.points else "+%d"%a.points,15,GOLD,bold,true)
   explain(Rect2(18,78,259,39),"Shop   ·   F7","Return to the full HUD to view upgrades and talents.")
   return
  draw_shop(a)

const OFFERS=["power","heart","blast","prism"]
const OFFER_NAMES=["Power","Vitality","Blast radius","Prism"]
const OFFER_COLORS=[Color("ff985f"),Color("ff7484"),Color("77d9ff"),Color("da9aff")]

func draw_shop(a):
 frame(18,78,259,139 if a.items.is_empty() else 181)
 glyph("bag",45,99,GOLD,.92)
 label(69,105,"%d / 4"%a.items.size(),15,FAINT,bold)
 atlas.resource(Vector2(185,99),0,1.1)
 label(203,105,str(a.gold),17,GOLD,bold)
 explain(Rect2(18,78,259,40),"Shop   ·   Four item slots","Use the number keys to purchase an upgrade. Bought items fill the slots below.")
 var bonuses=["+10%" if "Power" in a.items else "+20%","+%d"%Cmd.vitality_hp(a.items),"+0.85 m","2 hits"]
 for i in (4 if a.role==Roster.SHOOTER else 3):
  var tile_box=offer_box(i,a.role)
  var x=tile_box.get_center().x
  var cost=100 if i==3 else Cmd.ITEM_COST
  var owned=i==3 and "Prism" in a.items
  var ready=not owned and a.gold>=cost and a.items.size()<Cmd.ITEM_LIMIT
  var hue=OFFER_COLORS[i] if ready or owned else FAINT
  gradient(tile_box,Color(hue,.18),Color(hue,.02))
  draw_rect(tile_box,Color(hue,.52),false,1.)
  art.icon(self,Rect2(x-18,122,36,36),44+i,Color.WHITE if ready or owned else FAINT)
  box(tile_box.position.x+1,120,16,18,BASE)
  label(tile_box.position.x+5,134,str(i+1),13,IVORY,bold)
  label(x,175,bonuses[i],14,IVORY,bold,true)
  if owned: glyph("check",x,193,TEAMS[0],.71)
  else:
   atlas.resource(Vector2(x-15,194),0,.86)
   label(x+7,199,str(cost),14,GOLD if ready else FAINT,bold,true)
  if hovered(tile_box):
   var requirement="Owned" if owned else ("Inventory full" if a.items.size()>=Cmd.ITEM_LIMIT else "%d gold"%cost)
   var change=["attack power","max health","area radius","to trigger your passive"][i]
   if a.role==Roster.SHOOTER and not owned: change+="   ·   +%d HP"%Cmd.SHOOTER_GEAR_HP
   explain(tile_box,OFFER_NAMES[i]+"   ·   "+str(i+1),bonuses[i]+" "+change+"   ·   "+requirement)
 for i in (0 if a.items.is_empty() else 4):
  var x=29+i*60
  box(x,216,56,32,PANEL)
  if i>=a.items.size(): diamond(x+28,232,3,FAINT)
  else:
   var item=3 if a.items[i]=="Prism" else Cmd.ITEMS.find(a.items[i])
   if item>=0:
    art.icon(self,Rect2(x+13,217,30,30),44+item)
    explain(Rect2(x,216,56,32),OFFER_NAMES[item],"Equipped   ·   Slot %d"%(i+1))
 if a.points>0:
  frame(18,270,259,72)
  label(147,293,"+%d"%a.points,17,GOLD,bold,true)
  for i in 2:
   var x=29+119*i
   keycap(x,307,str(4+i))
   glyph(OFFERS[i],x+46,318,OFFER_COLORS[i],.9)
   label(x+69,324,["+%d%%"%Cmd.strength_percent(a.role),"+%d"%Cmd.FORTITUDE_HP][i],16,IVORY,bold)
   var effect=["Increase attack power by %d%%."%Cmd.strength_percent(a.role),"Increase maximum health by %d."%Cmd.FORTITUDE_HP][i]
   explain(Rect2(x,302,117,35),"Spend a talent point   ·   "+str(4+i),effect)

func wizard_display(a,sim):
 var preview=game.world.spell_preview
 if preview.is_empty() or preview.get("shift",false): return
 var race=a.lineage
 var col=Roster.COLORS[race]
 if not focused():
  var y=passive_y(a)
  var hint="Open ground" if race==Roster.Race.DWARF else "Tree in reach"
  if not preview.site: hint="Ground blocked" if race==Roster.Race.DWARF else "Aim closer to a tree"
  frame(18,y,259,41)
  explain(Rect2(18,y,259,41),"F   ·   "+hint,"Counts show active summons and walls. Basic hits restore 4 mana.")
  var allies=0
  var walls=0
  for b in sim.u.values():
   if b.hp<=0 or b.get("summoner",-1)!=a.id: continue
   if b.k=="wall": walls+=1
   else: allies+=1
  keycap(29,y+10,"F")
  glyph("check" if preview.site else "lock",73,y+21,TEAMS[0] if preview.site else FAINT,.76)
  glyph("villager",123,y+21,col,.81)
  label(143,y+27,str(allies),15,IVORY,bold)
  glyph("tower",202,y+21,FAINT,.8)
  label(224,y+27,str(walls),15,IVORY,bold)
 if preview.walls:
  var count=0
  for section in preview.walls:
   if section.free: count+=1
  var mid=size.x*.5
  box(mid-167,size.y*.5+52,334,34,INK)
  label(mid,size.y*.5+75,"R   %s     /     %d of %d sections clear"%[Z.SKILLS[race][3],count,preview.walls.size()],16,Color("80f5c6") if count else TEAMS[1],bold,true)

func warrior_display(a,sim):
 var col=Roster.COLORS[a.lineage]
 var y=passive_y(a)
 if a.frenzy>sim.clock or a.shield>0 or a.empowered_until>sim.clock:
  var buff="Frenzy" if a.frenzy>sim.clock else ("Shield" if a.shield>0 else "Empowered")
  var seconds=a.frenzy-sim.clock if a.frenzy>sim.clock else (a.shield if a.shield>0 else a.empowered_until-sim.clock)
  box(18,y,259,26,INK)
  label(148,y+18,"%s   %.1fs"%[buff,seconds],15,col,bold,true)

const S=preload("res://shooter.gd")
func shooter_display(a,sim):
 var col=Roster.COLORS[a.lineage]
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

var chat_top=375

func message_height(text):
 return 34+body.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,314,16,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE).y


func squad(sim,a,y):
 var x=size.x-358
 for slot in Roster.members(a.t):
  if slot==a.id: continue
  var b=sim.u[slot]
  var tint=TEAMS[a.t] if b.hp>b.cap*.4 else Color("ff9179")
  var status=("Player" if sim.humans.has(slot) else "AI")+"  ·  %dm"%roundi(b.p.distance_to(a.p))
  if b.hp<=0: status="Down %ds"%ceili(b.respawn) if b.respawn>0 else "Fallen"
  elif b.recall>0: status="Recalling"
  elif sim.Bots.rally_order(sim,b): status="Rally  ·  %dm"%roundi(b.p.distance_to(a.p))
  frame(x,y,110,56)
  art.portrait(self,Vector2(x+28,y+25),20,b.role,Loadouts.lineage(sim,b),tint,b.hp<=0)
  atlas.champion(Vector2(x+44,y+39),tint,b.role,1.15)
  var distance="%dm"%roundi(b.p.distance_to(a.p))
  if b.hp<=0: distance="%ds"%ceili(b.respawn) if b.respawn>0 else "×"
  label(x+78,y+31,distance,15,IVORY,bold,true)
  bar(x+7,y+48,96,4,b.hp/b.cap,tint)
  if b.has("carrier"): RescueHUD.emblem(self,Vector2(x+95,y+11),8,RescueHUD.LIGHT)
  elif b.recall>0 or sim.Bots.rally_order(sim,b): glyph("home" if b.recall>0 else "flag",x+95,y+10,GOLD,.55)
  explain(Rect2(x,y,110,56),role_names[b.role]+"   ·   "+status,"%d / %d HP"%[ceili(b.hp),b.cap])
  x+=114

func rally_beacon(order,a):
 var cam=game.world.cam
 var origin=game.focus if a.role==3 else a.p
 var dist=origin.distance_to(order.p)
 if dist<4. or (a.role==3 and dist<game.zoom*.42): return
 var target=game.world.pos(order.p,2.6)
 var center=size*.5
 var extent=center-Vector2(452,289)
 var point=Vector2.ZERO if cam.is_position_behind(target) else cam.unproject_position(target)
 var color=GOLD
 if cam.is_position_behind(target) or not Rect2(center-extent,extent*2).has_point(point):
  var delta=game.world.pos(order.p-origin)
  var axis=cam.global_basis
  var dir=Vector2(delta.dot(axis.x),delta.dot(axis.z)).normalized()
  point=center+dir*minf(extent.x/maxf(.001,absf(dir.x)),extent.y/maxf(.001,absf(dir.y)))
  var tip=point+dir*minf(90./maxf(.001,absf(dir.x)),22./maxf(.001,absf(dir.y)))
  var side=dir.orthogonal()*9
  var arrow=PackedVector2Array([tip+dir*14,tip+side,tip+dir*4,tip-side])
  draw_polyline(PackedVector2Array([arrow[0],arrow[1],arrow[2],arrow[3],arrow[0]]),INK,5,true)
  draw_colored_polygon(arrow,color)
 else:
  point.y-=42
  draw_line(point,point+Vector2.DOWN*42,INK,4)
  diamond(point.x,point.y+42,8,INK)
  diamond(point.x,point.y+42,5,color)
 box(point.x-87,point.y-14,174,28,INK)
 label(point.x,point.y+5,"%s  ·  %dm"%[order.title,roundi(dist)],15,color,bold,true)

func rally_card(sim,order,caller,a,y):
 var x=size.x-358
 var left=order.ends-sim.clock
 frame(x,y,338,64)
 box(x,y,4,64,GOLD)
 var icon=Vector2(x+30,y+30)
 diamond(icon.x,icon.y,19,Color("344252"))
 var site=sim.u.get(order.camp)
 if site and site.k in sim.SITES: atlas.resource(icon,sim.SITES.find(site.k),1.45)
 else: diamond(icon.x,icon.y,8,GOLD)
 var who="You" if caller==a.id else role_names[Roster.role(caller)]
 label(x+60,y+23,order.title+"   /   "+who,17,IVORY,bold)
 label(x+303,y+23,"%ds"%ceili(left),16,GOLD,bold,true)
 var info="Team notified"
 if order.helper>=0:
  var b=sim.u[order.helper]
  var distance=b.p.distance_to(order.p)
  info=role_names[b.role]+(" on site" if distance<=8 else "  ·  %dm away"%ceili(distance))
 if order.worker>=0: info+="   /   Worker queued"
 elif order.sent>=0:
  var worker=sim.u.get(order.sent)
  if worker and site and worker.hp>0 and worker.job==order.camp:
   info="Worker  ·  %dm to camp"%ceili(worker.p.distance_to(order.p))
   if site.owner==a.t and site.claim_end>sim.clock: info="Camp secured   /   Gathering"
 label(x+60,y+45,info,14,FAINT,bold)
 bar(x+60,y+53,262,3,left/(order.ends-order.started),GOLD)

func events(sim,a):
 var mid=size.x/2
 var s=sim.shrine
 var x=mid-246
 var side="North" if s.p.y<0 else "South"
 var heading=side+" shrine"
 var c=GOLD
 var state="Opens in %ds"%ceili(s.opens-sim.clock)
 if s.owner>=0:
  c=TEAMS[s.owner]
  state=Roster.TEAMS[s.owner]+" secured"
 elif sim.shrine_open():
  if absf(s.progress)>.01: c=TEAMS[0] if s.progress>0 else TEAMS[1]
  state=("Contested" if s.contested else "Hold for 4s")+"   ·   %ds"%ceili(s.closes-sim.clock)
 var raid=sim.raid
 var near_den=a.p.distance_to(sim.Dragon.DEN)<22. or (a.role==3 and game.focus.distance_to(sim.Dragon.DEN)<22.)
 var show_boss=sim.u.has(raid.id) and sim.Dragon.awake(sim) and near_den and game.world.in_sight(sim.Dragon.DEN)
 if not game.tutorial and not show_boss and (not focused() or sim.shrine_open() or (s.opens-sim.clock<=5. and s.owner<0)):
  var wide=sim.shrine_open() or s.owner>=0
  var width=352 if wide else 244
  var left=mid-width*.5
  var ribbon=Rect2(left,68,width,35)
  gradient(ribbon,Color("08111cec"),Color("08111cd6"))
  diamond(left+18,85,8,c)
  diamond(left+18,85,3,INK)
  label(left+37,91,heading,17,IVORY,title)
  if s.owner>=0:
   glyph("check",left+238,85,c)
   label(left+258,91,Roster.TEAMS[s.owner],16,c,bold)
  elif sim.shrine_open(): label(left+249,91,state,15,c,bold,true)
  else:
   glyph("clock",left+177,85,c,.8)
   label(left+196,91,"%ds"%ceili(s.opens-sim.clock),16,c,bold)
  explain(ribbon,heading+"   ·   "+state,"Hold the shrine for four seconds to summon two treants.")
  if sim.shrine_open(): bar(left,100,width,3,absf(s.progress)/sim.HOLD_SECONDS,c)
 if show_boss:
  var dragon=sim.u[raid.id]
  frame(x,94,492,46)
  var move="Enraged" if raid.angry else "Dragon"
  if not raid.fight: move="Approach to engage"
  if a.p.distance_to(sim.Dragon.DEN)>sim.Dragon.RADIUS and a.role!=3: move="Move closer"
  label(mid-232,119,"VEYRA   /   "+move,15,sim.Dragon.FIRE,bold)
  label(mid+117,119,"%d HP   ·   %d hatchlings"%[ceili(dragon.hp),raid.brood.size()],15,GOLD,bold,true)
  bar(mid-232,127,464,7,dragon.hp/dragon.cap,sim.Dragon.FIRE)
 elif raid.until>sim.clock or sim.Dragon.awake(sim) or (raid.opens>=sim.clock and raid.opens-sim.clock<=sim.Dragon.WARNING):
  var text="Veyra awake   ·   North mines"
  var tone=sim.Dragon.FIRE
  if raid.until>sim.clock:
   var left=ceili(raid.until-sim.clock)
   text=("Dragon Scale  +20% armor" if raid.owner==a.t else "Enemy Dragon Scale")+"   %d:%02d"%[int(left/60),left%60]
   tone=TEAMS[raid.owner]
  elif not sim.Dragon.awake(sim): text="Dragon wakes in %ds"%ceili(raid.opens-sim.clock)
  frame(mid-168,218,336,30)
  label(mid,239,text,15,tone,bold,true)
 # Allocate the right rail from the top down. Active rallies outrank
 # transient kill events. Reserve room for recent chat and the voice bar.
 var y=478 if a.role==3 else 264
 var chat=game.comms
 var end=size.y-182-(80 if chat.entry.visible else 34)-34
 if not chat.history.is_empty() and (chat.entry.visible or game.elapsed-chat.history.back().time<=8): end-=message_height(chat.history.back().text)
 var orders=sim.rallies[a.t]
 var calls=orders.keys().filter(func(id): return orders[id].ends>sim.clock)
 calls.sort_custom(func(i,j): return orders[i].started>orders[j].started)
 if calls.has(a.id):
  calls.erase(a.id)
  calls.push_front(a.id)
 if not calls.is_empty():
  var primary=calls.pop_front()
  if not atlas.expanded and not game.roster and a.hp>0: rally_beacon(orders[primary],a)
  if y+64<=end:
   rally_card(sim,orders[primary],primary,a,y)
   y+=70
 for caller in calls:
  if y+30>end: break
  var order=orders[caller]
  box(size.x-358,y,338,30,INK)
  label(size.x-346,y+20,"%s   /   %s   ·   %ds"%[order.title,role_names[Roster.role(caller)],ceili(order.ends-sim.clock)],15,GOLD,bold)
  y+=34
 if not focused() and y+56<=end:
  squad(sim,a,y)
  y+=62
 for event in sim.feed:
  if y+30>end: break
  box(size.x-358,y,338,30,Color("071824dc"))
  box(size.x-358,y,4,30,TEAMS[event[1]])
  label(size.x-345,y+20,event[0],14,TEAMS[event[1]],bold)
  y+=34
 chat_top=y
 if a.recall>0:
  frame(mid-170,size.y-254,340,52)
  label(mid,size.y-229,"Recalling   ·   %.1fs"%a.recall,17,IVORY,bold,true)
  bar(mid-150,size.y-219,300,6,1.-a.recall/sim.RECALL_SECONDS,TEAMS[a.t])
 for strike in sim.strikes:
  if sim.strike_team(strike)==a.t or strike.p.distance_to(a.p)>strike.r+a.r: continue
  box(mid-113,size.y*.5+55,226,36,Color("691f20ed"))
  label(mid,size.y*.5+79,"MOVE   ·   %.1fs"%maxf(0.,strike.ends-sim.clock),18,IVORY,bold,true)
  break

func _draw():
 can_hover=false
 tip_title=""
 tip_body=""
 pointer=get_local_mouse_position()
 if game.matcher.visible():
  LobbyHUD.draw_picker(self)
  return
 if game.lobby.staging:
  LobbyHUD.draw(self)
  return
 if game.me<0:
  menu()
  return
 var sim=game.sim
 var a=sim.u[game.me]
 if sim.winner>=0:
  draw_roster(sim,a,true)
  return
 can_hover=game.comms.active() and a.hp>0 and not game.stalled() and (game.comms.inspecting or (not Roster.mouse_look(a.role) and not game.comms.busy() and game.placement<0))
 draw_world_labels(sim,a)
 RescueHUD.draw(self,sim,a)
 draw_targeting(sim,a)
 draw_score(sim,a)
 sidebar(a,sim)
 events(sim,a)
 draw_field_hints(sim,a)
 var objective=draw_objective(sim,a)
 draw_action_bar(sim,a)
 draw_overlays(sim,a,objective)
 draw_tip()
 if game.stalled():
  frame(size.x*.5-190,134,380,40)
  label(size.x*.5,161,"Waiting for host   ·   Controls paused",17,GOLD,bold,true)

func draw_world_labels(sim,a):
 var cam=game.world.cam
 var r=a.role
 var bottom=size.y
 for b in sim.u.values():
  if b.hp<=0 or not game.world.models.has(b.id): continue
  if not game.world.models[b.id].visible and not game.world.models[b.id].get_meta("instanced",false) and b.id!=a.id: continue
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
  var p = game.world.pos(b.p,7 if b.k=="palace" else (4.5 if sim.solid(b) else (3.4 if b.id<Roster.SIZE else 2.4)))
  if b.k=="dragon": continue
  if b.k=="whelp": p.y=sim.Dragon.height(b,sim.clock)+.98
  if b.has("camp") and b.kind!=4: p.y=3.6
  if cam.is_position_behind(p) or b.id==a.id and r in [1,2]: continue
  var q = cam.unproject_position(p)
  if q.y<90 or q.y>bottom-134 or q.x< -85 or q.x>size.x+85: continue
  if r==3 and b.t==a.t and not b.has("royal") and b.job!=-2 and K.group(b.k)>0 and game.army in [0,K.group(b.k)]:
   var at=cam.unproject_position(game.world.pos(b.p,.12))
   icons.ring(self,at,clampf(410/game.zoom,7,18),Color("71ffedcc"),1.6)
  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t:
   diamond(q.x-51,q.y-10,7,GOLD)
   diamond(q.x-51,q.y-10,4,INK)
  if b.id==a.target and r==0:
   draw_arc(cam.unproject_position(game.world.pos(b.p,.1)),30,0,TAU,44,TEAMS[1],2.5,true)
  if b.get("slow_until",0.)>sim.clock: diamond(q.x+44,q.y-8,6,Color("95ccff"))
  if b.k=="villager" and b.cargo>0 and b.t==a.t and r==3:
   box(q.x-37,q.y-23,74,21,INK)
   label(q.x,q.y-7,"%d food"%b.cargo,14,GOLD,bold,true)
  elif b.k=="farm" and b.t==a.t and r==3:
   var text="%d grain"%b.crop if b.crop else ("Growing" if b.wet else "Dry field")
   box(q.x-50,q.y-23,100,22,INK)
   label(q.x,q.y-7,text,14,GOLD if b.crop else IVORY,bold,true)
  elif b.k=="siege" and (b.job==-2 or sim.Fort.bonus_percent(b,sim.clock)>0):
   var bonus=sim.Fort.bonus_percent(b,sim.clock)
   var tag="Royal siege   ·   %d"%ceili(b.hp)
   if bonus: tag="Next keep hit   +%d%%"%bonus
   box(q.x-79,q.y-23,158,22,INK)
   label(q.x,q.y-7,tag,13,GOLD,bold,true)
   if bonus: bar(q.x-78,q.y-4,156,3,(b.pressure_until-sim.clock)/sim.Fort.PRESSURE_WINDOW,GOLD)
  elif b.has("gate") or b.has("royal"):
   if b.t!=a.t and (r in [0,3] or b.p.distance_to(a.p)<22.):
    var tag="Royal guard" if b.has("royal") else ("Gate tower" if sim.crowns[a.t].fort.ready else "Gate sealed")
    box(q.x-51,q.y-22,102,21,INK)
    label(q.x,q.y-6,tag,13,GOLD,bold,true)
  elif b.id>=Roster.SIZE and b.hp==b.cap and b.k not in ["guard","whelp"]: continue
  if b.id<Roster.SIZE and b.t==a.t and r in [1,2] and b.p.distance_to(a.p)<3: continue
  if b.has("camp") and b.kind!=4 and (r in [0,3] or a.p.distance_to(b.p)<14.):
   var casting=b.casting>sim.clock
   var caption=sim.Guardians.MOVES[b.kind] if casting else sim.Guardians.NAMES[b.kind]
   box(q.x-55,q.y-23,110,22,Color("812823") if casting else INK)
   label(q.x,q.y-7,caption,14,IVORY if casting else sim.Guardians.COLORS[b.kind],bold,true)
  var w = 65 if b.id<Roster.SIZE else 42
  bar(q.x-w/2,q.y,w,5,b.hp/b.cap,c)
  if b.id==a.id:
   var center=cam.unproject_position(game.world.pos(a.p,.06))
   draw_arc(center,27,.2,PI-.2,28,GOLD,2,true)
   diamond(center.x,center.y+27,4,GOLD)
  if b.id<Roster.SIZE:
   var badge=q+Vector2(0,-17)
   draw_circle(badge,15,INK)
   if b.id==a.id: draw_arc(badge,15,0,TAU,32,GOLD,2,true)
   match b.role:
    Roster.WARRIOR: glyph("soldier",badge.x,badge.y,c,.92)
    Roster.SHOOTER:
     draw_arc(badge,7,0,TAU,20,c,1.7,true)
     for j in 4:
      var dir=Vector2.from_angle(j*PI*.5)
      draw_line(badge+dir*3,badge+dir*11,c,1.8,true)
    Roster.WIZARD:
     diamond(badge.x,badge.y,10,c)
     diamond(badge.x,badge.y,4,INK)
    Roster.KING: crown(badge,c,.48)
   if b.shield>0:
    draw_circle(badge+Vector2.RIGHT*24,10,INK)
    glyph("soldier",badge.x+24,badge.y,GOLD,.63)
   if sim.bounty(b)>0:
    box(q.x-33,q.y-55,66,21,INK)
    atlas.resource(q+Vector2(-21,-45),0,.86)
    label(q.x+7,q.y-40,"+%d"%sim.bounty(b),13,GOLD,bold,true)
   if game.comms.inspecting:
    explain(Rect2(q.x-33,q.y-32,66,39),role_names[b.role]+"   ·   "+Roster.TEAMS[b.t],"%d / %d HP"%[ceili(b.hp),b.cap])

func draw_targeting(sim,a):
 var cam=game.world.cam
 var r=a.role
 var bottom=size.y
 if game.placement>=0:
  var p=get_local_mouse_position()
  var index=Cmd.production_index(game.placement)
  var radius=Production.radius(sim,index)*bottom/game.zoom
  var where=sim.clamp_map(game.world.point(p))
  var error=Production.placement_error(sim,a.t,index,where)
  var tint=TEAMS[0] if error=="" else TEAMS[1]
  if game.placement==Cmd.FARM and error=="":
   var drop=cam.unproject_position(game.world.pos(sim.Pop.gate(a.t,where)))
   draw_dashed_line(p,drop,GOLD,2.,6.)
   diamond(drop.x,drop.y,6,GOLD)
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
 if r==0 and not focused(): warrior_display(a,sim)
 if r==1: shooter_display(a,sim)
 if r==2: wizard_display(a,sim)

func draw_score(sim,a):
 var mid=size.x/2
 for t in 2:
  var direction=2*t-1
  var x=mid-292 if t==0 else mid+58
  var hp=palace_health(sim,t)
  var tint=TEAMS[t]
  var alive=sim.king_alive(t)
  var race=sim.crowns[t].race
  var wing=PackedVector2Array([Vector2(mid,0),Vector2(mid+direction*327,0),Vector2(mid+direction*295,52),Vector2(mid,52)])
  draw_colored_polygon(wing,Color("08111cf5"))
  draw_polyline(wing,BRASS,1.4,true)
  gradient(Rect2(x,0,234,42),Color(tint,.19),Color(tint,0.))
  var badge=x+(14 if t==0 else 220)
  if alive: crest(Vector2(badge,21),race,.68)
  else: glyph("heart",badge,21,FAINT,.84)
  var name_x=x+(78 if t==0 else 156)
  label(name_x,28,Roster.TEAMS[t].to_upper() if alive else "FALLEN",18,tint if alive else FAINT,bold,true)
  if t==a.t: diamond(x+117,21,4,GOLD)
  atlas.castle(Vector2(x+(152 if t==0 else 82),21),tint,.98)
  label(x+(199 if t==0 else 35),28,"%d%%"%ceili(hp*100.),17,IVORY,bold,true)
  explain(Rect2(x,0,234,52),Roster.TEAMS[t]+"   ·   "+Roster.RACES[race],("Your keep" if t==a.t else "Enemy keep")+"   ·   %d%% health"%ceili(hp*100.))
  bar(x,42,234,5,hp,tint)
 var clock_face=PackedVector2Array([Vector2(mid-66,0),Vector2(mid-51,51),Vector2(mid,62),Vector2(mid+51,51),Vector2(mid+66,0)])
 draw_colored_polygon(clock_face,Color("101823"))
 draw_polyline(clock_face,GOLD,1.7,true)
 label(mid,35,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],24,IVORY,bold,true)
 diamond(mid,55,4,GOLD)

func draw_field_hints(sim,a):
 var r=a.role
 var mid=size.x/2
 var bottom=size.y
 if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:
  var cursor=get_local_mouse_position()
  if not Rect2(size.x-358,263,338,205).has_point(cursor) and cursor.x>280 and cursor.y<bottom-138 and (not atlas.panel.has_point(cursor) or atlas.bounds.has_point(cursor)):
   var site=sim.Vale.closest(sim,game.aim_point())
   var farm=sim.Pop.field_at(sim,a.t,game.aim_point())
   if farm:
    frame(mid-268,bottom-249,536,43)
    label(mid,bottom-221,"Q   Assign farmer   ·   3 water per 20 grain   ·   Deliver to castle",15,GOLD,bold,true)
   elif site:
    var workers=0
    for unit in sim.u.values():
     if unit.k=="villager" and unit.hp>0 and unit.t==a.t and unit.job==site.id: workers+=1
    var caption=sim.Vale.description(sim,site,a.t,workers,workers>0 or game.world.in_sight(site.p))
    if site.rich and game.world.in_sight(site.p) and sim.Vale.guarded(sim,site): caption="Shift + Q    Clear camp and send one worker after the fight"
    frame(mid-268,bottom-249,536,43)
    label(mid,bottom-221,caption,16,GOLD,bold,true)
 if sim.Vale.submerged(a.p) and a.hp>0 and not atlas.expanded and sim.raid.opens-sim.clock>sim.Dragon.WARNING and sim.raid.until<=sim.clock:
  box(mid-109,218,218,31,INK)
  label(mid,239,"River   ·   −38% speed",16,Color("93e3ff"),bold,true)

func draw_objective(sim,a):
 var r=a.role
 var mid=size.x/2
 var f=sim.crowns[a.t].fort
 var foe=sim.crowns[1-a.t].fort
 var title_text=["Settlement","Craft age","Steel age"][f.age]
 var goal_text="%d/2 sites    %d/%d supplies    %d/%d levels"%[mini(2,f.sites.size()),mini(sim.Fort.LOADS,f.supply),sim.Fort.LOADS,
  mini(sim.Fort.LEVELS,
  sim.Fort.levels(sim,a.t)),sim.Fort.LEVELS]
 var progress=f.study/sim.Fort.RESEARCH
 var colour=GOLD
 title_text+="   ·   %d%%"%floori(100.*f.study/sim.Fort.RESEARCH)
 if f.ready:
  title_text="Assault"
  goal_text="Gate absorbs %d%% of siege damage"%roundi(100.*sim.Fort.DIVERT)
  if not sim.Fort.living(sim,foe.gate):
   var left=sim.Fort.guards(sim,1-a.t)
   goal_text="Enter the courtyard   ·   %d guards left"%left if left else "Enter and defeat the King"
  else:
   var gate=sim.u[foe.gate]
   title_text="Gate   ·   %d HP"%ceili(gate.hp)
   progress=gate.hp/gate.cap
  if r==3:
   title_text="Royal siege"
   progress=0.
   if not sim.has(a.t,"armory") or not sim.has(a.t,"academy"): goal_text="Build an armory and university"
   elif f.held==0: goal_text="Claim a rich site to resume waves"
   else:
    var eta=ceili(maxf(0.,f.next_engine-sim.clock))
    var hp=sim.Fort.engine_health(f,maxf(f.next_engine,sim.clock))
    goal_text="%d/3 sites   ·   %d HP   ·   deploys in %ds"%[mini(f.held,3),hp,eta]
    progress=1.-float(eta)/sim.Fort.WAVE
 elif f.sites.is_empty(): goal_text="Clear gold rings   ·   Q workers to gather" if r==3 else "Clear gold-ringed camps for villagers"
 var at_den=sim.Dragon.awake(sim) and a.p.distance_to(sim.Dragon.DEN)<=sim.Dragon.RADIUS
 if at_den:
  var count=sim.raid.brood.size()
  title_text="Brood shield   %d%%"%(count*12) if count else "Exposed"
  goal_text="Kill hatchlings to weaken Veyra" if count else "Last hit wins the hoard and armor"
  progress=float(count)/sim.Dragon.MAX_BROOD
  colour=sim.Dragon.FIRE
 if f.alarm>sim.clock:
  progress=clampf((f.alarm-sim.clock)/sim.Fort.ALARM_TIME,0.,1.)
  var gate_up=sim.Fort.living(sim,f.gate)
  title_text=("%s   ·   %ds"%["Alarm" if gate_up else "Breach",ceili(f.alarm-sim.clock)])
  goal_text="B   Recall to defend the courtyard" if r!=3 else "F   Call army and heroes home"
  if r!=3 and a.return_cd>0: goal_text="Recall in %ds"%ceili(a.return_cd)
  if r!=3 and sim.Fort.inside(a.t,a.p):
   if gate_up: goal_text="Defend gate   ·   %d HP"%ceili(sim.u[f.gate].hp)
   else: goal_text="Protect the King   ·   %d guards"%sim.Fort.guards(sim,a.t)
  colour=Color("ffa078")
 if (focused() or game.tutorial) and f.alarm<=sim.clock and a.get("mark_end",0.)<=sim.clock and not at_den:
  return goal_text
 var royal_raid=r==3 and sim.Dragon.awake(sim) and game.focus.distance_to(sim.Dragon.DEN)<22. and game.world.in_sight(sim.Dragon.DEN)
 var routine=not f.ready and not at_den and f.alarm<=sim.clock
 if routine:
  var y=144 if royal_raid else 108
  var strip=Rect2(mid-207,y,414,33)
  draw_rect(strip,Color("091320e6"))
  var values=["%d%%"%floori(progress*100.),"%d/2"%mini(2,f.sites.size()),
   "%d/%d"%[mini(sim.Fort.LOADS,f.supply),sim.Fort.LOADS],"%d/%d"%[mini(sim.Fort.LEVELS,sim.Fort.levels(sim,a.t)),sim.Fort.LEVELS]]
  var titles=[title_text,"Rich sites","Supplies","Hero levels"]
  var hints=["Research progress toward assault readiness.","Clear gold-ringed camps and send villagers to gather there.",
   "Gather resources from rich sites to prepare the assault.","Earn levels with the Warrior and Wizard."]
  var offsets=[0,88,176,316,414]
  for i in 4:
   var x=strip.position.x+offsets[i]
   glyph(["academy","flag","cart","prism"][i],x+20,y+16,[GOLD,GOLD,FAINT,TEAMS[a.t]][i],.84)
   label(x+38,y+22,values[i],15,IVORY,bold)
   explain(Rect2(x,y,offsets[i+1]-offsets[i],33),titles[i],hints[i])
  if progress>0: box(strip.position.x,y+31,414*minf(1.,progress),2,GOLD)
 else:
  frame(mid-246,140,492,42)
  label(mid-232,166,title_text,14,colour,bold)
  label(mid+72,166,goal_text,14,IVORY,bold,true)
  bar(mid-244,178,488,3,progress,colour)
 if a.get("mark_end",0.)>sim.clock:
  box(mid-161,184,322,32,INK)
  label(mid,206,"SUNMARK   +12%% incoming   ·   %.1fs"%(a.mark_end-sim.clock),16,Color("ff967a"),bold,true)
 return goal_text

func skill_box(index:int) -> Rect2:
 return Rect2(size.x*.5+5+index*96,size.y-133,80,80)

func draw_action_bar(sim,a):
 var r=a.role
 var mid=size.x/2
 var bottom=size.y
 var bounds=action_bounds()
 var race=Loadouts.lineage(sim,a)
 var left=mid-264
 var center=Vector2(mid-336,bottom-100)
 var health=clampf(a.hp/a.cap,0.,1.)
 var life=Color("ff765c") if health<=.25 else Color("47dbac")
 var levels=r in [Roster.WARRIOR,Roster.WIZARD]
 var xp=1. if a.level==sim.MAX_LEVEL else a.xp/100.
 gradient(bounds,Color("16222df8"),Color("060e18fa"))
 box(mid-392,bottom-136,778,1,BRASS)
 box(mid-392,bottom-15,778,1,BRASS)
 gradient(Rect2(mid-395,bottom-135,374,84),Color(life,.13),Color(life,0.),true)
 art.portrait(self,center,46,r,race,BRASS,a.hp<=0)
 draw_arc(center,51,0,TAU,72,BASE,5,true)
 draw_arc(center,51,-PI*.5,-PI*.5+TAU*(xp if levels else health),72,GOLD if levels else life,3,true)
 if levels:
  var coin=center+Vector2(37,29)
  draw_circle(coin,16,BASE)
  draw_arc(coin,15,0,TAU,32,GOLD,2,true)
  label(coin.x,coin.y+6,str(a.level),17,GOLD,bold,true)
 label(left,bottom-110,Loadouts.TITLES[r][race],20,IVORY,title)
 glyph("heart",left+142,bottom-116,life,.74)
 label(left+201,bottom-110,"%d/%d"%[ceili(a.hp),a.cap],16,IVORY,bold,true)
 bar(left,bottom-101,241,15,health,life.darkened(.32))
 gradient(Rect2(left,bottom-101,241*health,12),life,Color(life,0.))
 for i in range(1,10): box(left+24.1*i,bottom-101,1,15,Color("07162166"))
 var detail=""
 match r:
  Roster.WIZARD:
   for i in 5: bar(left+i*35,bottom-75,32,7,(a.mana-i*Z.COST)/float(Z.COST),Color("77c9ff"))
   label(left+211,bottom-65,"%d MP"%a.mana,14,Color("93d8ff"),bold,true)
   detail="Mana   ·   Each spell costs %d. Basic hits restore 4."%Z.COST
  Roster.WARRIOR:
   for i in 3: box(left+58*i,bottom-75,53,7,GOLD if i<a.momentum else LINE)
   if a.momentum>0: bar(left,bottom-63,169,3,(a.expires-sim.clock)/W.WINDOW,GOLD)
   label(left+211,bottom-65,"Q+" if a.momentum==W.MAX_STACKS else "%d / 3"%a.momentum,14,GOLD,bold,true)
   detail="Momentum   ·   Three hits empower Q for 6s. "+W.BONUS[race]
  Roster.SHOOTER:
   var hits=S.threshold(a)
   for i in hits: box(left+i*54,bottom-75,49,7,Roster.COLORS[race] if i<a.charge else LINE)
   if a.barrier>0: bar(left,bottom-64,146,4,a.barrier/30.,Roster.COLORS[race])
   label(left+211,bottom-65,"%d / %d"%[a.charge,hits],14,IVORY,bold,true)
   detail=S.TRAITS[race]+"   ·   %d hits. "%hits+S.PASSIVE_TEXT[race]
   if a.renew_at>sim.clock: detail+="   Ally heal in %.1fs."%(a.renew_at-sim.clock)
  Roster.KING:
   glyph(["flag","soldier","archer","cavalry"][game.army],left+10,bottom-70,GOLD,.76)
   label(left+30,bottom-65,K.GROUPS[game.army],15,IVORY,bold)
   detail="Selected army group   ·   Tab cycles groups."
 explain(Rect2(mid-394,bottom-134,341,80),role_names[r]+"   ·   "+Loadouts.TITLES[r][race],detail)
 art.aura_badge(self,sim,a,center)
 if a.hp>0 and a.hp<a.cap:
  var delay=maxf(0.,a.get("recover_at",0.)-sim.clock)
  var rate=sim.recovery_rate(a)*a.cap
  if delay==0:
   box(left+241*health,bottom-101,241*minf(rate/a.cap,1.-health),15,Color("bcffd6"))
  var recovery="Recovery in %.1fs"%delay if delay>0 else "Recovering   +%d HP/s"%roundi(rate)
  explain(Rect2(left,bottom-104,241,21),recovery,"Avoid dealing or taking damage for %ds. Recover faster at home."%sim.RECOVERY_DELAY)
 box(mid-277,bottom-50,657,1,LINE)
 for j in 4:
  var card=skill_box(j)
  var hue=[Color("5ce0be"),Color("ff9b53"),Color("6cceff"),Color("eab4ff")][j]
  var royal=r==3 and j==3
  var racial=r==1 and j==3
  var ready=a.cd[j]<=0 and (r!=2 or a.mana>=Z.COST) and (not royal or sim.banks[a.t][3]>=K.WATER)
  var empowered=r==0 and j==0 and a.momentum==W.MAX_STACKS
  if empowered or racial: hue=Roster.COLORS[race]
  var duration=Loadouts.cooldown(r,race,j)
  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT)
  art.action(self,card,art.skill_id(r,race,j),j,ready,empowered,hue,a,duration,shifted)
  if hovered(card):
   var help=Loadouts.description(r,race,j)
   if royal: help+="   ·   %d water"%K.WATER
   if r==2: help=art.wizard_tip(self,j,shifted,help)
   var spell=Z.SHIFT_NAMES[j] if shifted else Loadouts.skill(r,race,j)
   explain(card,"%s   ·   %s   ·   %ss"%[("Shift + " if shifted else "")+KEYS[j],spell,duration],help)
 var baseline=bottom-27
 var toggle=layout_button()
 glyph("hud",mid-363,baseline-6,FAINT,.86)
 label(mid-338,baseline,"F7",15,GOLD,bold)
 explain(toggle,"HUD   ·   F7","Switch to the full layout." if compact else "Hide secondary panels.")
 glyph("home",mid-272,baseline-6,FAINT,.85)
 label(mid-249,baseline,"B" if a.return_cd<=0 else "%ds"%ceili(a.return_cd),15,GOLD,bold)
 explain(Rect2(mid-299,bottom-49,102,30),"Recall   ·   B","Channel for 3s. A fresh alarm or gate breach refreshes hero recall. Press B again to cancel.")
 if r in [0,2]:
  label(mid-130,baseline,"MAX" if a.level==sim.MAX_LEVEL else "%d / 100 XP"%a.xp,14,FAINT,bold,true)
  explain(Rect2(mid-195,bottom-49,130,30),"Experience","Defeat enemies to earn experience and talent points.")
 label(mid+49,baseline,"Release F1" if game.comms.inspecting else "Hold F1   ·   Inspect",15,GOLD,bold,true)
 if a.call_ready>sim.clock:
  glyph("clock",mid+241,baseline-6,FAINT,.83)
  label(mid+268,baseline,"%ds"%ceili(a.call_ready-sim.clock),15,GOLD,bold)
  explain(Rect2(mid+204,bottom-49,174,30),"Rally cooldown","Time before the next rally or backup call.")
 else:
  glyph("flag",mid+226,baseline-6,FAINT,.86)
  label(mid+247,baseline,"Z",15,GOLD,bold)
  explain(Rect2(mid+201,bottom-49,79,30),"Rally   ·   Z","Mark the aimed location for your team.")
  var backup=sim.Bots.helper_for(sim,a)!=null
  glyph("villager" if backup else "map",mid+319,baseline-6,FAINT,.86)
  label(mid+343,baseline,"V" if backup else "M",15,GOLD,bold)
  explain(Rect2(mid+288,bottom-49,92,30),"Request AI backup   ·   V" if backup else "Tactical map   ·   M")
 if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:
  box(mid-195,bottom-192,390,39,INK)
  label(mid,bottom-166,sim.notices[a.id][0],17,GOLD,bold,true)

func draw_overlays(sim,a,goal_text):
 var mid=size.x/2
 var cy=size.y/2
 var f=sim.crowns[a.t].fort
 atlas.draw()
 if game.roster: draw_roster(sim,a)
 if game.elapsed<game.graphics_notice:
  frame(mid-154,144,308,36)
  label(mid,168,"F8    /    "+game.GRAPHICS[game.graphics]+"    ·    %d FPS"%Engine.get_frames_per_second(),16,GOLD,bold,true)
 if a.blind>0: draw_rect(Rect2(Vector2.ZERO,size),Color(1,1,1,minf(1,a.blind)))
 if a.hit>0: draw_rect(Rect2(Vector2.ZERO,size),Color(1,.2,.1,.17))
 if game.roster: return
 if a.hp<=0 and not atlas.expanded:
  box(0,0,size.x,size.y,Color("08162880"))
  var x=mid-249
  var y=cy-79
  var tint_respawn=TEAMS[a.t]
  frame(x,y,498,158)
  gradient(Rect2(x+2,y+2,494,109),Color(tint_respawn,.14),Color(tint_respawn,0.),true)
  draw_circle(Vector2(x+62,y+58),38,BASE)
  draw_arc(Vector2(x+62,y+58),37,0,TAU,64,LINE,3,true)
  draw_arc(Vector2(x+62,y+58),37,-PI/2,-PI/2+TAU*clampf(a.respawn/maxf(1.,a.get("respawn_time",a.respawn)),0.,1.),64,tint_respawn,4,true)
  label(x+62,y+69,"%ds"%ceili(a.respawn),29,IVORY,bold,true)
  label(x+123,y+41,"Rescue underway" if a.has("carrier") else "Returning to the shrine",24,IVORY,title)
  label(x+123,y+68,RescueHUD.status(self,sim,a),15,tint_respawn,bold)
  var briefing="%d springs held    ·    %d active sites"%[sim.crowns[a.t].town.claims,f.held]
  if f.alarm>sim.clock: briefing="Castle under attack    ·    Defend the King"
  elif f.ready: briefing=goal_text
  elif sim.shrine_open(): briefing="Shrine open    ·    %ds remaining"%ceili(sim.shrine.closes-sim.clock)
  elif sim.Dragon.awake(sim): briefing="Veyra is awake at the northern mines"
  label(x+123,y+94,briefing,15,GOLD,bold)
  box(x+15,y+109,468,1,LINE)
  for i in 3:
   var bx=x+24+i*158
   keycap(bx,y+122,["M","L","T"][i])
   label(bx+33,y+139,["Battlefield","Water map","Roster"][i],15,FAINT,bold)
 if game.tutorial and not game.options and a.hp>0 and f.alarm<=sim.clock and a.get("mark_end",0.)<=sim.clock:
  if not sim.Dragon.awake(sim) or a.p.distance_to(sim.Dragon.DEN)>=22.: TutorialHUD.draw(self,sim,a)
 if game.options: match_options(sim,a)
 elif game.comms.active(): draw_comms(game.comms)


func palace_health(sim,team):
 for unit in sim.u.values():
  if unit.t==team and unit.k=="palace": return maxf(0.,unit.hp/unit.cap)
 return 0.

func team_board(sim,a,team,left,y,finished):
 var c=TEAMS[team]
 var friendly=team==a.t
 var palace=palace_health(sim,team)
 var king=sim.u[Roster.king(team)]
 var kills=0
 for slot in Roster.members(team): kills+=sim.u[slot].kills
 gradient(Rect2(left,y,556,100),c.darkened(.73),BASE,true)
 box(left,y,4,100,c)
 crown(Vector2(left+36,y+32),c,.77)
 label(left+67,y+41,Roster.TEAMS[team],30,IVORY,title)
 label(left+171,y+39,"YOUR TEAM" if friendly else "OPPONENTS",14,c,bold)
 label(left+322,y+39,"1 hero kill" if kills==1 else "%d hero kills"%kills,17,IVORY,bold)
 diamond(left+454,y+33,9,GOLD)
 diamond(left+454,y+33,4,BASE)
 label(left+470,y+39,"1 shrine" if king.captures==1 else "%d shrines"%king.captures,15,GOLD,bold)
 label(left+22,y+78,"Palace",16,FAINT,bold)
 bar(left+91,y+68,233,10,palace,c)
 label(left+362,y+79,"%d%%"%ceili(palace*100),16,c,bold,true)
 label(left+409,y+78,"King alive" if sim.king_alive(team) else "King down",16,IVORY if sim.king_alive(team) else FAINT,bold)
 label(left+18,y+128,"ROLE",13,FAINT,bold)
 label(left+198,y+128,"PLAYER",13,FAINT,bold,true)
 label(left+252,y+128,"LINEAGE" if finished else ("STATUS" if friendly else "LAST SEEN"),13,FAINT,bold)
 for j in 3: label(left+426+j*51,y+128,["K","D","A"][j],15,GOLD,bold,true)
 for role in 4:
  var b=sim.u[Roster.slot(team,role)]
  var human=sim.humans.has(b.id)
  var race=Loadouts.lineage(sim,b)
  var hero=K.POWERS[race] if role==Roster.KING else Loadouts.TITLES[role][race]
  var top=y+141+role*72
  var mine=b.id==a.id
  box(left,top,556,67,c.darkened(.8) if mine else Color("142838"))
  if mine:
   box(left,top,4,67,c)
   draw_rect(Rect2(left,top,556,67),Color(c,.52),false,1)
  role_icon(Vector2(left+31,top+34),role,c)
  label(left+60,top+28,role_names[role],18,IVORY,bold)
  label(left+60,top+51,hero,15,Roster.COLORS[race])
  box(left+165,top+21,66,25,Color(c,.14) if human else BASE)
  label(left+198,top+39,"YOU" if mine else ("PLAYER" if human else "AI"),13,c if human else FAINT,bold,true)
  if friendly and not finished:
   var action="%d / %d HP"%[ceili(b.hp),b.cap] if human else sim.Bots.TASKS[b.task]
   if not human and b.task==sim.Bots.Task.ESCORT and b.escort<0: action="Cover siege"
   if not human and b.escort>=0: action="Cover "+role_names[Roster.role(b.escort)]
   if b.hp<=0:
    action="Fallen" if role==3 and palace<=0 else "Return in %ds"%ceili(b.respawn)
   label(left+252,top+30,action,15,IVORY,bold)
   bar(left+252,top+43,129,6,b.hp/b.cap,c)
  else:
   var note="" if finished else game.world.scouting.hero_note(b.k,sim.clock)
   var offset=0 if finished else -11
   crest(Vector2(left+264,top+33+offset),race,.64)
   label(left+288,top+39+offset,Roster.RACES[race],15,Roster.COLORS[race],bold)
   if not finished: label(left+252,top+56,note if note else "—",14,FAINT,body)
  for j in 3:
   label(left+426+j*51,top+41,str([b.kills,b.deaths,b.assists][j]),20,IVORY if j==0 else FAINT,bold,true)

func draw_roster(sim,a,finished=false):
 buttons.clear()
 var x=size.x*.5-590
 var y=size.y*.5-318
 box(0,0,size.x,size.y,Color("030d1ac9"))
 frame(x,y,1180,636)
 var elapsed="%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60]
 if finished:
  var c=TEAMS[sim.winner]
  crown(Vector2(x+56,y+50),c,1.12)
  label(x+102,y+65,"Victory" if sim.winner==a.t else "Defeat",48,IVORY,title)
  label(x+326,y+59,Roster.TEAMS[sim.winner]+("   ·   Regicide" if not sim.king_alive(1-sim.winner) else "   ·   Siege victory"),21,c,bold)
  var funds="%d gold"%a.gold if a.role!=3 else "%d city gold"%sim.banks[a.t][0]
  label(x+946,y+58,elapsed+"    /    "+role_names[a.role]+"    /    "+funds,17,FAINT,bold,true)
 else:
  label(x+32,y+61,"Field roster",38,IVORY,title)
  var count=sim.humans.size()
  label(x+304,y+57,"%d %s    /    %d AI"%[count,"player" if count==1 else "players",8-count],17,FAINT,bold)
  diamond(x+780,y+51,5,TEAMS[0])
  label(x+798,y+57,"LIVE     "+elapsed,17,IVORY,bold)
  button(x+984,y+28,162,45,35,"T    Close")
 for team in 2: team_board(sim,a,team,x+24+576*team,y+99,finished)
 label(x+32,y+566,"K   Kills      D   Deaths      A   Assists",15,FAINT,bold)
 if finished:
  var town=sim.crowns[a.t].town
  label(x+32,y+600,"Your city    ·    %d food delivered    ·    %d births    ·    %d famine deaths"%[town.delivered,town.births,town.losses],15,IVORY)
  if game.mode=="solo":
   button(x+627,y+551,251,58,34,"Return to hall")
   button(x+896,y+551,251,58,6,"PLAY AGAIN     ›")
  else: button(x+807,y+551,340,58,34,"Return to hall")
 else:
  var town=sim.crowns[a.t].town
  var n=sim.Pop.census(sim,a.t)
  var economy="Your city    ·    %d/%d residents    ·    %d food    ·    %d rich water sites"%[n,sim.Pop.capacity(sim,a.t),town.food,town.claims]
  label(x+420,y+566,economy,15,Color("ff9368") if town.food<n else IVORY,bold)
  var hint="V    Call an AI teammate for 10s"
  if a.call_ready>sim.clock: hint="Backup ready in %ds"%ceili(a.call_ready-sim.clock)
  elif not sim.Bots.helper_for(sim,a): hint="No AI teammate available"
  label(x+32,y+601,hint,17,GOLD,bold)
  draw_scouting(sim,x+420,y+596)

func draw_scouting(sim,x,y):
 var reports=game.world.scouting
 var hint="Enemy sightings"
 for i in reports.KINDS.size():
  var kind=reports.KINDS[i]
  var age=reports.age(kind,sim.clock)
  var p=x+193+i*103
  var rect=Rect2(p-19,y-16,96,32)
  var hover=rect.has_point(get_local_mouse_position())
  if hover:
   hint=sim.Kingdoms.name_of(kind,sim.crowns[1-Roster.team(game.me)].race)
   draw_rect(rect,PANEL)
  var tone=GOLD if age else FAINT
  if kind=="farm": wheat(Vector2(p,y),tone,.86)
  else: glyph(kind,p,y,tone,.87)
  label(p+23,y+5,age if age else "—",15,tone,bold)
 label(x,y+6,hint,15,FAINT,bold)

func invite_caption():
 return game.lobby.feedback if game.elapsed<game.lobby.feedback_until else "Copy invite"

func match_options(sim,a):
 buttons.clear()
 var x=size.x*.5-428
 var y=size.y*.5-246
 box(0,0,size.x,size.y,Color("030c18b0"))
 if game.confirm_leave:
  frame(x+138,y+112,580,268)
  crown(Vector2(x+428,y+158),GOLD,.91)
  label(x+428,y+220,"Leave this match?",34,IVORY,title,true)
  var warning="Your solo game will end."
  if game.mode=="host": warning="Hosting will stop and disconnect every player."
  if game.mode=="join": warning="An AI teammate will take your place."
  label(x+428,y+259,warning,18,FAINT,body,true)
  button(x+168,y+297,250,51,32,"Stay")
  button(x+438,y+297,250,51,33,"Leave match")
  return
 frame(x,y,856,492)
 box(x+2,y+2,328,488,BASE)
 box(x+330,y+2,1,488,LINE)
 crown(Vector2(x+51,y+57),GOLD,.86)
 label(x+85,y+68,"Crownfall",38,IVORY,title)
 label(x+32,y+107,"Solo game paused" if game.mode=="solo" else "Online match continues",17,GOLD,bold)
 if game.mode=="host":
  button(x+32,y+122,266,40,6,"RESUME     ›")
  button(x+32,y+170,266,40,38,invite_caption())
 else: button(x+32,y+148,266,57,6,"RESUME     ›")
 button(x+32,y+220,266,47,9,"F8     Graphics    "+game.GRAPHICS[game.graphics])
 button(x+32,y+279,266,47,24,"Sound    "+("Off" if game.sound.muted else "On"))
 button(x+32,y+337,266,47,37,"F7     HUD    "+("Compact" if compact else "Full"))
 button(x+32,y+401,266,54,31,"Leave match")
 var left=x+362
 var role=a.role
 var race=Loadouts.lineage(sim,a)
 var hue=TEAMS[a.t]
 section(left,y+46,456,"ROLE GUIDE")
 role_icon(Vector2(left+22,y+91),role,hue)
 label(left+60,y+100,role_names[role],30,IVORY,title)
 label(left,y+138,["Click to chase. Nearby attacks are automatic.","WASD to move. Aim with mouse. Hold LMB to fire.",
  "WASD moves. Hold Shift for alternate spells. RMB previews walls.","WASD pans. Click to move. Tab cycles groups."][role],16,FAINT)
 for i in 4:
  var row=y+171+43*i
  keycap(left,row,KEYS[i],hue)
  label(left+37,row+17,Loadouts.skill(role,race,i),16,IVORY,bold)
  var text=Loadouts.description(role,race,i)
  var font_size=15
  while font_size>12 and body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>321: font_size-=1
  label(left+134,row+17,text,font_size,FAINT)
 if role==Roster.WIZARD: label(left,y+341,"Shift    Self heal   /   Frost pulse   /   Purify   /   Shatter",15,GOLD,bold)
 section(left,y+370,456,"QUICK KEYS")
 for i in 4:
  var at=Vector2(left+230*(i%2),y+391+37*floori(i/2.))
  keycap(at.x,at.y,["M","T","V","G" if role==3 else "B"][i])
  label(at.x+36,at.y+17,["Tactical map","Field roster","Call AI backup","Auto gather" if role==3 else "Recall home"][i],16,IVORY)


func draw_comms(chat):
 var x=size.x-358
 var y=size.y-182
 var voice=chat.voice
 var tint=TEAMS[Roster.team(game.me)]
 if chat.entry.visible:
  y-=80
  frame(x,y,338,80)
  label(x+12,y+24,"ALL" if chat.everyone else "TEAM",15,GOLD if chat.everyone else tint,bold)
  label(x+77,y+24,"%d / 120    Enter send    Esc cancel"%chat.entry.text.length(),14,FAINT)
 elif not focused():
  y-=34
  frame(x,y,338,34)
  glyph("wheel",x+22,y+17,GOLD,.82)
  label(x+43,y+22,"C",15,IVORY,bold)
  explain(Rect2(x,y,78,34),"Call wheel   ·   C","Hold C, move toward a call and release.")
  glyph("chat",x+102,y+17,FAINT,.85)
  label(x+126,y+22,"Enter",15,IVORY,bold)
  explain(Rect2(x+78,y,115,34),"Team chat   ·   Enter","Shift + Enter sends to everyone.")
  if game.mode=="solo":
   glyph("chat",x+214,y+17,GOLD,.85)
   label(x+234,y+22,"Shift + Enter",14,IVORY,bold)
   explain(Rect2(x+193,y,145,34),"All chat   ·   Shift + Enter")
  else:
   glyph("mic",x+224,y+17,TEAMS[1] if voice.muted else GOLD,.85)
   label(x+249,y+22,"X   /   J",14,IVORY,bold)
   explain(Rect2(x+193,y,145,34),"Team voice","Hold X to talk. J unmutes voice." if voice.muted else "Hold X to talk. J mutes voice.")
 var talking=PackedStringArray()
 for slot in voice.heard:
  if voice.heard[slot]>game.elapsed: talking.append(role_names[Roster.role(slot)])
 var status=""
 if not talking.is_empty() and not game.sound.muted: status="Speaking   ·   "+", ".join(talking)
 if voice.mic.playing:
  status="Team mic   ·   "+("No signal" if game.elapsed-voice.started>1.5 else "Live")
 if chat.until>game.elapsed: status=chat.notice
 if status!="":
  y-=34
  box(x,y,338,31,INK)
  diamond(x+15,y+15,5,tint)
  label(x+30,y+21,status,15,tint,bold)
  if voice.mic.playing: bar(x+222,y+12,102,7,minf(1.,voice.level*3),tint)
 for i in range(chat.history.size()-1,-1,-1):
  var line=chat.history[i]
  if not chat.entry.visible and game.elapsed-line.time>8: break
  var height=message_height(line.text)
  y-=height
  if y<chat_top: break
  var color=TEAMS[Roster.team(line.slot)]
  box(x,y,338,height-3,Color("091824ed"))
  box(x,y,3,height-3,color)
  label(x+12,y+18,role_names[Roster.role(line.slot)]+("   ·   You" if line.slot==game.me else ""),14,color,bold)
  label(x+276,y+18,"ALL" if line.global_chat else "TEAM",13,GOLD if line.global_chat else FAINT,bold)
  draw_multiline_string(body,Vector2(x+12,y+39),line.text,HORIZONTAL_ALIGNMENT_LEFT,314,16,-1,IVORY,
   TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE)
 if chat.wheel: draw_wheel(chat,tint)

func draw_wheel(chat,tint):
 var center=size*.5
 var choice=chat.selected()
 draw_circle(center,211,Color("061321ef"))
 draw_arc(center,209,0,TAU,128,GOLD,2,true)
 for i in 8:
  var angle=i*TAU/8-PI/2
  var dir=Vector2.from_angle(angle)
  var edge=Vector2.from_angle(angle-PI/8)
  var selected=i==choice
  if selected:
   draw_arc(center,143,angle-PI/8,angle+PI/8,32,tint.darkened(.53),124,true)
  draw_line(center+edge*80,center+edge*207,Color("557081"),1,true)
  var point=center+dir*145
  diamond(point.x,point.y-15,5 if selected else 3,GOLD if selected else tint)
  label(point.x,point.y+12,chat.CALLS[i],17,IVORY if selected else FAINT,bold,true)
 draw_arc(center,79,0,TAU,64,tint,1.5,true)
 label(center.x,center.y-5,"TEAM",15,tint,bold,true)
 label(center.x,center.y+19,"Cancel" if choice<0 else "Release C",17,GOLD,bold,true)
 if choice>=0:
  var tip=center+chat.offset.normalized()*79
  diamond(tip.x,tip.y,8,GOLD)
 box(center.x-151,center.y+219,302,32,INK)
 label(center.x,center.y+241,"Move to choose    ·    Esc cancels",16,IVORY,bold,true)
