extends "res://hud_canvas.gd"
const Build=preload("res://build_hud.gd")
const Guide=preload("res://objective_guide.gd")
const FleetHUD=preload("res://fleet_hud.gd")
const BattleHUD=preload("res://battle_hud.gd")
const RescueHUD=preload("res://rescue_hud.gd")
const LobbyHUD=preload("res://lobby_hud.gd")
const TutorialHUD=preload("res://tutorial_hud.gd")
const Production=preload("res://production.gd")
const Loadouts=preload("res://loadouts.gd")
const Cmd=preload("res://commands.gd")
var atlas=preload("res://tactical_map.gd").new(self)
var role_names: Array = Roster.ROLES.map(func(job): return job.capitalize())
const NOTES = ["Front line   /   Click to move","First person   /   Precision fire","Click to move   /   Shape terrain","Overhead   /   Build a kingdom"]
var buttons = []
var objective_rect=Rect2()
const Field=preload("res://field_hud.gd")
var city=preload("res://city_report.gd").new()
var compact=true
var art=preload("res://hud_art.gd").new()
func focused() -> bool:
 return game.me>=0 and compact and not game.tutorial

func action_bounds() -> Rect2:
 if game.me>=0 and game.player_role==Roster.KING: return court().merge(city_bounds())
 if focused(): return Rect2(size.x*.5-207,size.y-71,414,56)
 return Rect2(size.x*.5-396,size.y-136,792,122)

func layout_button() -> Rect2:
 if focused(): return Field.LAYOUT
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
  var tips=kit.DETAILS[race] if r==2 else (W.SHORT_FRONT if race in [0,3] else W.SHORT_SHADE)
  for j in 4:
   ability(x+430*(j%2),y+137+floori(j/2.)*62,j,kit.SKILLS[race][j],tips[j],kit.TIMES[race][j],accent)
  tip=W.AURA_NAMES[race]+"   ·   8 m   /   "+W.AURA_TEXT[race] if r==0 else "Hold Shift for self heal, Frost pulse, Purify and Shatter. Each shares its usual key’s cooldown."
 else:
  var rows=([[S.TRAITS[race],S.PASSIVE_TEXT[race]],["E    "+S.POWERS[race],S.ACTIVE_TEXT[race]],["Charge","Land 3 hits on units. Charge fades after 4 seconds."]]
   if r==1 else [["Economy",K.ECONOMY[race]],[K.SPECIALISTS[race],K.ARMY[race]],["Steel age","Research shipbuilding and launch a fleet at the coast."]])
  for j in 3:
   label(x+16,y+153+j*39,rows[j][0],17,accent,bold)
   label(x+181,y+153+j*39,rows[j][1],17,IVORY)
  tip="1–9   Equip     Q   Swap     R   Reload     Z   Prone     F   Eagle     K   Armory" if r==1 else (
   "WASD   Pan     T   Groups     Right-click   March     Shift + Right-click   Guard     1–0   Production")
 box(x,y+266,848,38,accent.darkened(.86))
 diamond(x+22,y+285,5,accent)
 label(x+42,y+291,tip,16,accent,bold)

const ECONOMY=Rect2(18,78,259,124)
const KingHUD=preload("res://king_hud.gd")

func court():
 if focused(): return Rect2(size.x*.5-450,size.y-51,44,36)
 return Rect2(size.x*.5-565,size.y-162,248,148)

func army_bounds():
 if focused(): return Rect2(court().end.x+6,court().position.y,384,36)
 return Rect2(size.x*.5-308,size.y-162,406,148)

func city_bounds():
 if focused(): return Rect2(army_bounds().end.x+6,court().position.y,460,36)
 return Rect2(size.x*.5+107,size.y-162,458,148)

func king_panel_at(p):
 if not game.tutorial and city.contains(self,p): return true
 var fort=game.sim.crowns[game.sim.u[game.me].t].fort
 if focused(): return Field.panel_at(self,p,fort)
 return ECONOMY.has_point(p) or village_bounds().has_point(p) or FleetHUD.bounds(fort).has_point(p) or SHORTCUTS.has_point(p) or action_bounds().has_point(p)

const SHORTCUTS=Rect2(18,18,259,48)
const CHAT_BUTTON=Rect2(129,18,78,48)

func squad_box(i):
 if focused(): return Rect2(army_bounds().position+Vector2(38+i*38,1),Vector2(36,34))
 return Rect2(army_bounds().position+Vector2(12+i*96,37),Vector2(92,44))

func order_box(i):
 if focused(): return Rect2(army_bounds().position+Vector2(194+i*38,1),Vector2(36,34))
 return Rect2(army_bounds().position+Vector2(12+i*77,89),Vector2(73,48))

func order_action(i):
 return [Cmd.GATHER,Cmd.AUTO_GATHER,Cmd.march(game.army,false),Cmd.march(game.army,true),Cmd.HOME_GUARD][i]

func production_row(index:int) -> Rect2:
 if focused(): return Rect2(city_bounds().position+Vector2(3+38*index,1),Vector2(36,34))
 return Rect2(city_bounds().position+Vector2(74+62*(index%6),14+62*floori(index/6.)),Vector2(58,56))

func production_click(index):
 game.placement=-1
 city.opened=false
 if index==Production.SIEGE and not game.tutorial:
  var sim=game.sim
  if not sim.crowns[game.side].fort.ready or not sim.has(game.side,"armory") or not sim.has(game.side,"academy"):
   city.opened=true
   return
 if index==Production.CATALOG.size(): game.issue(Cmd.REINFORCE,Vector2.ZERO)
 elif Production.CATALOG[index].source==Production.BUILDING: game.placement=Cmd.production(index)
 else: game.squad_ui.train(game,index)

func inspect_box(index):
 if game.player_role==Roster.KING: return production_row(index)
 return skill_box(index)

func kingdom_totals(a,sim):
 var totals={army=[0,0,0,0],working=[0,0,0,0],free_workers=0,built={},farms=0,farmers=0,cargo=0,population=sim.crowns[a.t].town.idle}
 for b in sim.u.values():
  if b.t!=a.t or b.hp<=0: continue
  if sim.Pop.resident(b,a.t): totals.population+=1
  totals.population+=b.get("aboard",0)+sim.Garrison.residents(b)
  var group_index=K.group(b.k)
  if group_index>0 and not b.has("royal") and b.job!=-2:
   totals.army[group_index]+=1
   totals.army[0]+=1
  if b.k in sim.BASES: totals.built[b.k]=true
  if b.k=="farm": totals.farms+=1
  if b.k!="villager": continue
  totals.cargo+=b.cargo
  if not sim.RTS.controls(b,a.t): continue
  var duty=Field.Command.duty(sim,b)
  if duty==5: totals.farmers+=1
  elif duty==4: totals.free_workers+=1
  elif duty>=0: totals.working[duty]+=1
 return totals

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

func village_bounds():
 if focused(): return Field.VILLAGE
 return Rect2(size.x-358,263,338,145)

func village_action(index):
 var panel=village_bounds()
 if focused(): return Rect2(Field.VILLAGE.position+Vector2(index*90,0),Vector2(90,30))
 return Rect2(panel.position.x+12+index*160,panel.end.y-48,154,38)

func town_panel(a,sim,totals):
 var x=size.x-358
 var town=sim.crowns[a.t].town
 var n=totals.population
 var cap=sim.Pop.capacity(sim,a.t)
 var plots=sim.Pop.watered(sim,a.t,n)
 var farms=totals.farms
 var cargo=totals.cargo
 var farmers=totals.farmers
 var net=town.food-n
 var warn=Color("ff9368")
 var aqua=Color("75deea")
 var status=""
 var rate=sim.Pop.rate(town,n)
 if net<0:
  status="Need farmer" if farmers<mini(farms,plots) else "Awaiting harvest"
  if farms==0: status="Build a farm"
  elif cargo>=-net: status="Awaiting delivery"
  elif plots==0: status="Gather water"
  elif farmers*sim.Pop.load_food(sim.crowns[a.t].fort)<n and farmers>=plots: status=sim.Pop.pause_reason(farmers,plots,sim.Pop.plots(town))
 elif n>=sim.Pop.LIMIT: status="Population full"
 elif n>=cap: status="Claim a spring" if cap==sim.Pop.access(town) else "Gather water"
 elif rate<=0.: status="Grow more food"
 else: status="Birth in ~%ds"%ceili((1.-town.progress)/rate)
 var tint=warn if net<0 else (GOLD if n>=cap else aqua)
 var panel=village_bounds()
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
 explain(Rect2(x,314,338,42),"Castle food   ·   %d per meal"%n,delivery+"\nA shortfall at mealtime risks starvation.")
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
   label(r.position.x+105,cy+5,str(farms),15,warn if farms>plots else IVORY,bold,true)
   var price=Production.CATALOG[Production.FARM].cost
   var hint="%d wood. At the next meal, current water can irrigate up to %d of %d farms."%[price,mini(plots,farms),farms]
   explain(r,"Build a farm   ·   Y",hint+"\n"+Field.Command.farm_help(sim,a.t))
  else:
   atlas.resource(Vector2(r.position.x+56,cy),3,1.35)
   label(r.position.x+105,cy+5,str(town.claims),16,IVORY,bold,true)
   explain(r,"Water map   ·   L","%d springs held. Claim springs and gather water to support more residents and farms."%town.claims)

func offer_box(i:int,role:int) -> Rect2:
 var width=60 if role==Roster.SHOOTER else 80
 return Rect2(29+i*width,119,width-4,89)

func passive_y(a):
 return 353 if a.points>0 else (228 if a.items.is_empty() else 270)

func sidebar_click(p,role):
 if objective_rect.has_point(p) and not game.tutorial:
  game.set_map(true)
  return true
 if role==3 and village_bounds().has_point(p):
  if village_action(0).has_point(p): game.placement=Cmd.FARM
  if village_action(1).has_point(p): game.toggle_water()
  return true
 if focused():
  if Field.click(self,p,role): return true
  if role!=Roster.KING: return false
 elif SHORTCUTS.has_point(p): return true
 if Roster.click_hero(role):
  if Rect2(18,78,259,39).has_point(p):
   game.build_open=true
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
 if role==3 and Field.fleet_at(self,p,game.sim.crowns[game.sim.u[game.me].t].fort):
  FleetHUD.click(game,p)
  return true
 if role==Roster.KING:
  if court().has_point(p):
   game.placement=-1
   game.focus=game.sim.u[game.me].p
  if army_bounds().has_point(p):
   if game.squad_ui.click(self,p): return true
   KingHUD.group_click(self,p)
  if city_bounds().has_point(p):
   for j in Production.CATALOG.size()+1:
    if production_row(j).has_point(p): production_click(j)
  return king_panel_at(p)
 return false

func sidebar(a,sim):
 frame(SHORTCUTS.position.x,SHORTCUTS.position.y,SHORTCUTS.size.x,SHORTCUTS.size.y)
 glyph("roster",40,42,TEAMS[a.t],.84)
 label(60,48,"%d/8"%sim.humans.size(),15,IVORY,bold)
 keycap(96,31,"Tab")
 box(128,29,1,26,LINE)
 glyph("chat",148,42,GOLD if hovered(CHAT_BUTTON) else FAINT,.78)
 label(164,47,"Enter",13,IVORY,bold)
 box(206,29,1,26,LINE)
 label(214,48,"Esc",14,FAINT,bold)
 for j in 3: box(248,37+j*5,14,2,FAINT)
 var voice=game.comms.voice
 var help="Shift + Enter sends to everyone. Hold C for quick calls."
 if game.mode!="solo":
  help+=" Hold X to talk. "+voice.shortcut()+" toggles voice."
  if voice.muted: diamond(156,32,4,TEAMS[1])
 explain(Rect2(18,18,111,48),"Roster   ·   Tab","%s   ·   %d humans and %d bots. View both teams."%[game.mode.capitalize(),sim.humans.size(),8-sim.humans.size()])
 explain(CHAT_BUTTON,"Team chat   ·   Enter",help)
 explain(Rect2(207,18,70,48),"Match menu   ·   Esc","Role guide, sound, graphics and HUD options.")
 if a.role==3:
  frame(ECONOMY.position.x,ECONOMY.position.y,ECONOMY.size.x,ECONOMY.size.y)
  KingHUD.court_panel(self,sim,a)
  var race=sim.crowns[a.t].race
  var totals=kingdom_totals(a,sim)
  KingHUD.command_panel(self,a,totals.army)
  town_panel(a,sim,totals)
  FleetHUD.draw(self,sim,a)
  crest(Vector2(47,104),race,.77)
  label(72,112,Roster.RACES[race],22,Roster.COLORS[race],title)
  var bank=sim.banks[a.t]
  var working=totals.working
  glyph("villager",214,104,GOLD,.78)
  label(232,110,str(sim.crowns[a.t].town.idle),15,IVORY,bold)
  explain(Rect2(18,78,259,46),Roster.RACES[race],K.ECONOMY[race]+"   ·   Idle residents available to train")
  for i in 4:
   var p=Vector2(28+i%2*120,125+36*floori(i/2.))
   var tint=atlas.RESOURCE_COLORS[i]
   gradient(Rect2(p,Vector2(116,33)),Color(tint,.12),Color(tint,.02),true)
   atlas.resource(p+Vector2(13,16),i,1.25)
   var amount=str(bank[i])
   var digits=16 if amount.length()<5 else 14
   label(p.x+28,p.y+22,amount,digits,IVORY,bold)
   if working[i]>0:
    glyph("villager",p.x+83,p.y+16,FAINT,.56)
    label(p.x+102,p.y+22,str(working[i]),14,FAINT,bold,true)
   explain(Rect2(p,Vector2(116,33)),sim.Vale.RESOURCES[i],"%d stored   ·   %d assigned workers"%[bank[i],working[i]])
  var area=city_bounds()
  frame(area.position.x,area.position.y,area.size.x,area.size.y)
  for i in 2:
   label(area.position.x+37,area.position.y+47+62*i,["TRAIN","BUILD"][i],14,GOLD,bold,true)
  for j in Production.CATALOG.size():
   production_tile(sim,a,j,race,bank,totals.built)
  var reserve=production_row(Production.CATALOG.size())
  var deployed=sim.crowns[a.t].fort.reinforced
  draw_rect(reserve,Color(GOLD,.16 if hovered(reserve) else .06))
  draw_rect(reserve,BRASS,false)
  glyph("check" if deployed else "soldier",reserve.get_center().x+3,reserve.get_center().y+2,GOLD,1.03)
  label(reserve.position.x+6,reserve.position.y+15,"U",13,GOLD,bold)
  explain(reserve,"Royal guard   ·   U","Reserve deployed" if deployed else "Add two defenders to the courtyard for 60 gold and 80 stone.")
 else:
  if a.role==Roster.SHOOTER: ShooterHUD.summary(self,a)
  else: draw_shop(a)

func production_tile(sim,a,j,race,bank,built):
 var row=production_row(j)
 var item=Production.CATALOG[j]
 var locked=not Production.unlocked(sim.crowns[a.t].fort,j)
 for need in item.needs:
  if not built.has(Production.CATALOG[need].kind): locked=true
 var enough=Production.affordable(bank,j)
 var color=Roster.COLORS[race] if item.kind==K.SPECIALTY[race] else IVORY
 var chosen=game.placement==Cmd.production(j)
 var hot=hovered(row) or chosen
 if locked or not enough: color=FAINT
 gradient(row,Color(color,.18 if hot else .075),Color(color,.02),true)
 draw_rect(row,GOLD if hot else LINE,false,1.)
 var key="Y" if j==Production.FARM else str((j+1)%10)
 if focused() and not locked:
  var tint=GOLD if enough else FAINT
  label(row.position.x+5,row.position.y+11,key,10,tint,bold,true)
  box(row.position.x+3,row.end.y-2,row.size.x-6,2,Color(TEAMS[0] if j<Production.ARMORY else GOLD,.66 if enough else .2))
 elif not focused(): label(row.position.x+6,row.position.y+15,key,13,GOLD if enough and not locked else FAINT,bold)
 if j==Production.FARM: wheat(row.get_center(),color,.85 if focused() else 1.1)
 else: glyph(item.kind,row.get_center().x,row.get_center().y,color,.9 if focused() else 1.13)
 if locked: glyph("lock",row.end.x-6,row.position.y+7,FAINT,.56)
 if not hovered(row): return
 var verb="Build" if item.source==Production.BUILDING else "Train"
 var price="%d %s"%[item.cost,sim.Vale.RESOURCES[Production.resource(item)].to_lower()]
 if item.stone: price+="   ·   %d stone"%item.stone
 var reason=Production.prerequisite_error(sim,a.t,j)
 var hint=Production.hint(sim,a.t,j)
 if j==Production.SIEGE:
  hint="Converts a villager. Requires an armory, University and assault readiness. Press F2 for the live checklist."
 elif reason!="": hint=reason+"\n"+hint
 var title_text=K.name_of(item.kind,race)
 if j==Production.SIEGE and title_text!="Siege": title_text+=" (Siege)"
 explain(row,verb+" "+title_text+"   ·   "+key,price+"\n"+hint)

const OFFERS=["power","heart","blast","prism"]
const OFFER_NAMES=["Ember Gauntlet","Heart of Dawn","Echo Orb","Star Prism"]
const OFFER_STATS=["power","max HP","area radius","to charge passive"]

func offer_bonus(item:int,prior:Array) -> String:
 match item:
  0: return "+%d%%"%Cmd.power_percent(prior)
  1: return "+%d"%Cmd.vitality_hp(prior)
  2: return "+%.2f m"%Cmd.BLAST_RADIUS
  _: return "2 hits"

func offer_effect(item:int,prior:Array,role:int) -> String:
 var effect=offer_bonus(item,prior)+" "+OFFER_STATS[item]
 if role==Roster.SHOOTER: effect+="   ·   +%d gear HP"%Cmd.SHOOTER_GEAR_HP
 return effect

const OFFER_COLORS=[Color("ff985f"),Color("ff7484"),Color("77d9ff"),Color("da9aff")]

const Tonics=preload("res://tonics.gd")

func draw_shop(a):
 frame(18,78,259,139 if a.items.is_empty() else 181)
 glyph("bag",45,99,GOLD,.92)
 var tonics=Tonics.unlocked(a)
 label(69,105,"K   Build" if Roster.click_hero(a.role) else "%d / 4"%a.items.size(),15,GOLD,bold)
 atlas.resource(Vector2(185,99),0,1.1)
 label(203,105,str(a.gold),17,GOLD,bold)
 if tonics: Tonics.draw(self,a)
 if Roster.click_hero(a.role): explain(Rect2(18,78,259,40),"Build   ·   K","Rank up skills, compare all nine items, or forge your gear.")
 else: explain(Rect2(18,78,259,40),"Shop   ·   Four item slots","Use the number keys to purchase an upgrade. Bought items fill the slots below.")
 for i in (0 if tonics else (4 if a.role==Roster.SHOOTER else 3)):
  var tile_box=offer_box(i,a.role)
  var x=tile_box.get_center().x
  var cost=S.PRISM_COST if i==3 else Cmd.ITEM_COST
  var owned=i==3 and "Prism" in a.items
  var ready=not owned and a.gold>=cost and a.items.size()<Cmd.ITEM_LIMIT
  var hue=OFFER_COLORS[i] if ready or owned else FAINT
  gradient(tile_box,Color(hue,.18),Color(hue,.02))
  draw_rect(tile_box,Color(hue,.52),false,1.)
  var icon_rect=Rect2(x-21,120,42,42)
  draw_texture_rect(art.relics[i],icon_rect,false,Color.WHITE if ready or owned else FAINT)
  draw_rect(icon_rect,hue,false,1.)
  box(tile_box.position.x+1,120,16,18,BASE)
  var key=str(i+(5 if a.role==Roster.SHOOTER else 1))
  label(tile_box.position.x+5,134,key,13,IVORY,bold)
  label(x,177,offer_bonus(i,a.items),14,IVORY,bold,true)
  if owned: glyph("check",x,193,TEAMS[0],.71)
  else:
   atlas.resource(Vector2(x-15,194),0,.86)
   label(x+7,199,str(cost),14,GOLD if ready else FAINT,bold,true)
  if hovered(tile_box):
   var requirement="%d gold"%cost
   if owned: requirement="Equipped"
   elif a.items.size()>=Cmd.ITEM_LIMIT: requirement="Inventory full"
   elif a.gold<cost: requirement="Need %d more gold"%(cost-a.gold)
   explain(tile_box,OFFER_NAMES[i]+"   ·   "+key,offer_effect(i,a.items,a.role)+"   ·   "+requirement,art.relics[i])
 for i in (0 if a.items.is_empty() else 4):
  var x=29+i*60
  box(x,216,56,32,PANEL)
  if i>=a.items.size(): diamond(x+28,232,3,FAINT)
  else:
   var item=3 if a.items[i]=="Prism" else Cmd.ITEMS.find(a.items[i])
   if item>=0:
    var slot=Rect2(x,216,56,32)
    draw_texture_rect(art.relics[item],Rect2(x+13,217,30,30),false)
    draw_rect(slot,Color(OFFER_COLORS[item],.65),false,1.)
    if hovered(slot):
     explain(slot,OFFER_NAMES[item]+"   ·   Slot %d"%(i+1),offer_effect(item,a.items.slice(0,i),a.role),art.relics[item])
   elif item<0 and a.items[i] in Build.P.GEAR:
    glyph(Build.P.GLYPHS[Build.P.GEAR.find(a.items[i])],x+28,232,TEAMS[0])
 Build.shortcut(self,a)

func wizard_display(a,sim):
 var preview=game.world.spell_preview
 if Z.Arcana.human(a) and not focused(): game.world.arcana.dashboard(self,a,sim)
 if preview.is_empty() or preview.get("arcana",false): return
 if Z.Forest.elf(a) and not preview.get("shift",false):
  game.world.forest_art.preview(self,sim,a)
  return
 if a.spell: return
 if preview.get("shift",false):
  if a.cd[2]<=0 and a.mana>=Z.COST and a.blind<=0:
   art.cleanse_targets(self,sim,a,preview.q)
  return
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
 var shadow=a.get("shadow_until",0.)>sim.clock
 art.warrior_preview(self,a,shadow)
 var key="shadow_until" if shadow else ("dance_until" if W.front(a) else "swift_until")
 var seconds=a.get(key,0.)-sim.clock
 if seconds>0:
  var buff="Dark Side   +%d"%a.echo if shadow else ("Axe Dance" if W.front(a) else "Swift of Grace")
  box(18,y,259,26,INK)
  label(148,y+18,"%s   %.1fs"%[buff,seconds],15,col,bold,true)

const S=preload("res://shooter.gd")
const ShooterHUD=preload("res://shooter_hud.gd")
var chat_top=375

func message_height(text):
 return 34+body.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,314,16,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE).y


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
 var x=mid-246
 var raid=sim.raid
 var near_den=a.p.distance_to(sim.Dragon.DEN)<22. or (a.role==3 and game.focus.distance_to(sim.Dragon.DEN)<22.)
 var show_boss=sim.u.has(raid.id) and sim.Dragon.awake(sim) and near_den and game.world.in_sight(sim.Dragon.DEN)
 if show_boss:
  var dragon=sim.u[raid.id]
  frame(x,53,492,46)
  var move="Enraged" if raid.angry else "Dragon"
  if not raid.fight: move="Approach to engage"
  if a.p.distance_to(sim.Dragon.DEN)>sim.Dragon.RADIUS and a.role!=3: move="Move closer"
  label(mid-232,78,"VEYRA   /   "+move,15,sim.Dragon.FIRE,bold)
  label(mid+117,78,"%d HP   ·   %d hatchlings"%[ceili(dragon.hp),raid.brood.size()],15,GOLD,bold,true)
  bar(mid-232,86,464,7,dragon.hp/dragon.cap,sim.Dragon.FIRE)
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
 var y=atlas.panel.end.y+10 if focused() else (village_bounds().end.y+10 if a.role==3 else 264)
 var chat=game.comms
 var end=size.y-182-(80 if chat.entry.visible else 0)-34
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
  BattleHUD.squad(self,sim,a,y)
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
 return show_boss

func _draw():
 objective_rect=Rect2()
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
 if focused(): Field.header(self,sim,a)
 else:
  BattleHUD.score(self,sim,a)
  sidebar(a,sim)
 var show_boss=events(sim,a)
 draw_field_hints(sim,a)
 var objective=draw_objective(sim,a,show_boss)
 draw_action_bar(sim,a)
 Build.feedback(self,a)
 if a.role==Roster.KING: city.draw(self,sim,a)
 draw_overlays(sim,a,objective)
 if game.build_open:
  if a.role==Roster.SHOOTER: ShooterHUD.market(self,a)
  else: Build.draw(self,a)
  return
 draw_tip()
 if game.stalled():
  frame(size.x*.5-190,134,380,40)
  label(size.x*.5,161,"Waiting for host   ·   Controls paused",17,GOLD,bold,true)

# Use the exact painted rectangle. A raised map pin can be several metres
# from its resource when projected back onto the ground.
var site_pins={}

func pinned_resource(pixel):
 if atlas.expanded or atlas.panel.has_point(pixel) or king_panel_at(pixel): return null
 for id in site_pins:
  if not site_pins[id].has_point(pixel): continue
  var site=game.sim.u.get(id)
  if site and site.hp>0 and site.k in game.sim.SITES: return site
 return null

func draw_world_labels(sim,a):
 site_pins.clear()
 var cam=game.world.cam
 var r=a.role
 var bottom=size.y
 for b in game.world.label_units:
  if b.hp<=0: continue
  if b.k in sim.SITES:
   if r==3 and not atlas.expanded and game.placement in [-1,Cmd.GATHER] and (b.rich or b.k!="tree" or (b.stock==0 and game.world.in_sight(b.p))):
    var at=cam.unproject_position(game.world.pos(b.p,3.7))
    var visible_pin=at.y>83 and at.y<bottom-145 and at.x>280 and (at.x<size.x-365 or at.y>260)
    if focused(): visible_pin=at.y>114 and at.y<bottom-155 and at.x>20 and at.x<size.x-20 and not atlas.panel.grow(18).has_point(at)
    if visible_pin:
     var index=sim.SITES.find(b.k)
     var known=game.world.in_sight(b.p)
     box(at.x-18,at.y-18,36,36,INK)
     var pin=Rect2(at.x-18,at.y-18,36,36)
     site_pins[b.id]=pin
     draw_rect(pin,TEAMS[0] if pin.has_point(pointer) else (GOLD if b.rich else FAINT),false,1.5)
     atlas.resource(at,index,1.32)
     if known:
      Field.Command.stock_pin(self,sim,b,at,index)
      if sim.Vale.guarded(sim,b): diamond(at.x+17,at.y-15,6,TEAMS[2])
   continue
  var c = TEAMS[b.t] if b.id!=a.id else Color.WHITE
  var p = game.world.pos(b.p,7 if b.k=="palace" else (4.5 if sim.solid(b) else (3.4 if b.id<Roster.SIZE else 2.4)))
  if b.k=="dragon": continue
  if b.k=="tower": p=game.world.pos(b.p,sim.Garrison.deck(b)+sim.Garrison.HEIGHT+.45)
  if b.k=="siege": p.y-=game.world.arcana.height(b.p)
  if b.k=="shooter": p.y+=b.lift-.53*b.duck-1.65*b.get("crawl",0.)
  if b.k=="whelp": p.y=sim.Dragon.height(b,sim.clock)+.98
  if b.has("camp") and b.kind!=4: p.y=3.6
  if cam.is_position_behind(p) or b.id==a.id and Roster.mouse_look(r): continue
  var q = cam.unproject_position(p)
  if q.y<90 or q.y>bottom-134 or q.x< -85 or q.x>size.x+85: continue
  if r==3 and game.squad_ui.ids.has(b.id):
   var at=cam.unproject_position(game.world.pos(b.p,.12))
   icons.ring(self,at,clampf(410/game.zoom,7,18),Color("71ffedcc"),1.6)
  if b.get("stun_until",0.)>sim.clock or b.get("taunt_until",0.)>sim.clock:
   label(q.x,q.y-26,"STUN" if b.get("stun_until",0.)>sim.clock else "TAUNT",13,GOLD,bold,true)
  if b.k=="warrior": art.guard_arc(self,b,sim.clock,cam,TEAMS[b.t])
  if b.get("mark_end",0.)>sim.clock and b.mark_team==a.t:
   diamond(q.x-51,q.y-10,7,GOLD)
   diamond(q.x-51,q.y-10,4,INK)
  if b.id==a.target and Roster.click_hero(r):
   draw_arc(cam.unproject_position(game.world.pos(b.p,.1)),30,0,TAU,44,TEAMS[1],2.5,true)
  if b.get("slow_until",0.)>sim.clock: diamond(q.x+44,q.y-8,6,Color("95ccff"))
  if b.k in ["transport","warship"] and b.t==a.t and r==3:
   FleetHUD.mark(self,b,cam.unproject_position(game.world.pos(b.p,5.6)))
   continue
  if b.k=="tower" and r==3 and b.t==a.t: Field.Command.tower_crew(self,sim,b,q)
  if b.k=="villager" and b.cargo>0 and b.t==a.t and r==3:
   box(q.x-37,q.y-23,74,21,INK)
   label(q.x,q.y-7,"%d food"%b.cargo,14,GOLD,bold,true)
  elif b.k=="foundation" and b.t==a.t and r==3:
   label(q.x,q.y-16,"%s  %d%%"%[b.blueprint.capitalize(),b.progress*100],14,GOLD,bold,true)
   bar(q.x-42,q.y-10,84,4,b.progress,GOLD)
  elif b.k=="settlement" and b.t==a.t and r==3:
   label(q.x,q.y-16,"Settlement",14,GOLD,bold,true)
  elif b.k=="farm" and b.t==a.t and r==3:
   Field.Command.farm_label(self,b,q)
   if b.hp==b.cap: continue
  elif b.k=="siege" and (b.job==-2 or sim.Fort.bonus_percent(b,sim.clock)>0):
   var bonus=sim.Fort.bonus_percent(b,sim.clock)
   var tag="Royal siege   ·   %d"%ceili(b.hp)
   if bonus: tag="Next keep hit   +%d%%"%bonus
   box(q.x-79,q.y-23,158,22,INK)
   label(q.x,q.y-7,tag,13,GOLD,bold,true)
   if bonus: bar(q.x-78,q.y-4,156,3,(b.pressure_until-sim.clock)/sim.Fort.PRESSURE_WINDOW,GOLD)
  elif b.has("gate") or b.has("royal"):
   if b.t!=a.t and (not Roster.mouse_look(r) or b.p.distance_to(a.p)<22.):
    var tag="Royal guard" if b.has("royal") else ("Gate tower" if sim.crowns[a.t].fort.ready else "Gate sealed")
    box(q.x-51,q.y-22,102,21,INK)
    label(q.x,q.y-6,tag,13,GOLD,bold,true)
  elif b.id>=Roster.SIZE and b.hp==b.cap and b.k not in ["guard","whelp"]: continue
  if b.id<Roster.SIZE and b.t==a.t and Roster.mouse_look(r) and b.p.distance_to(a.p)<3: continue
  if b.has("camp") and b.kind!=4 and (not Roster.mouse_look(r) or a.p.distance_to(b.p)<14.):
   var casting=b.casting>sim.clock
   var caption=sim.Guardians.MOVES[b.kind] if casting else sim.Guardians.NAMES[b.kind]
   box(q.x-55,q.y-23,110,22,Color("812823") if casting else INK)
   label(q.x,q.y-7,caption,14,IVORY if casting else sim.Guardians.COLORS[b.kind],bold,true)
  var w = 65 if b.id<Roster.SIZE else 42
  bar(q.x-w/2,q.y,w,5,b.hp/b.cap,c)
  if b.get("spell"): bar(q.x-w/2,q.y+7,w,4,Z.progress(b.spell,sim.clock),Color("acccff"))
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
 if r==Roster.KING: Field.Command.targeting(self,sim,a,cam)
 if game.marker>0:
  draw_arc(cam.unproject_position(game.world.pos(game.last_target)),9+game.marker*18,0,TAU,32,GOLD,3)
 if Roster.mouse_look(r) and not game.eagle:
  if a.scope and a.weapon==1:
   var rad=bottom*.405
   draw_arc(size*.5,rad+size.x*.5,0,TAU,180,Color("06101bdd"),size.x,true)
   draw_arc(size*.5,rad,0,TAU,180,GOLD,2,true)
   for j in 4:
    var v=Vector2.from_angle(j*PI*.5)
    draw_line(size*.5+v*42,size*.5+v*rad,INK,1.5,true)
    for k in 5:
     var h=size*.5+v*(62+k*30)
     draw_line(h-v.orthogonal()*6,h+v.orthogonal()*6,INK,2)
  var gap=ShooterHUD.gap(a,sim.clock)
  for j in 4:
   var dir = Vector2.from_angle(j*PI/2)
   draw_line(size*.5+dir*gap,size*.5+dir*(gap+9.),INK,4)
   draw_line(size*.5+dir*gap,size*.5+dir*(gap+9.),IVORY,2)
 if r==0 and not focused(): warrior_display(a,sim)
 if r==1: ShooterHUD.display(self,a,sim)
 if r==2: wizard_display(a,sim)

func draw_field_hints(sim,a):
 var r=a.role
 var mid=size.x/2
 var bottom=size.y
 if r==3 and not atlas.expanded and game.placement<0 and a.hp>0 and not game.squad_ui.drag:
  if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock: return
  var cursor=get_local_mouse_position()
  if not king_panel_at(cursor) and cursor.y<bottom-138 and not atlas.panel.has_point(cursor):
   var site=sim.Vale.closest(sim,game.aim_point())
   var farm=sim.Pop.field_at(sim,a.t,game.aim_point())
   if farm:
    frame(mid-268,bottom-249,536,43)
    var task=farm.pause if not farm.crop and farm.pause!="" else ("Auto delivery" if farm.staffed else "Q   Assign one farmer")
    label(mid,bottom-221,"%s   ·   %d food per load"%[task,sim.Pop.load_food(sim.crowns[a.t].fort)],15,GOLD,bold,true)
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

func draw_objective(sim,a,show_boss):
 var r=a.role
 var mid=size.x/2
 var f=sim.crowns[a.t].fort
 var foe=sim.crowns[1-a.t].fort
 var title_text=""
 var goal_text=""
 var progress=1.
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
 var routine=not f.ready and not at_den and f.alarm<=sim.clock
 var s=sim.shrine
 var show_shrine=not game.tutorial and not show_boss and (not focused() or sim.shrine_open() or (s.opens-sim.clock<=5. and s.owner<0))
 var show_goals=not focused() and not game.tutorial
 if show_shrine: BattleHUD.shrine(self,sim,routine and show_goals)
 var y=103 if show_boss else (90 if show_shrine else 52)
 if routine and show_goals:
  Guide.next_step(self,sim,a,y if show_boss else 50)
 elif not routine and (show_goals or f.ready or at_den or f.alarm>sim.clock):
  var banner=Rect2(mid-246,y,492,42)
  draw_rect(banner,BattleHUD.DARK)
  gradient(banner,Color(colour,.18),Color(colour,0.),true)
  box(mid-246,y,3,42,colour)
  label(mid-232,y+26,title_text,14,colour,bold)
  label(mid+72,y+26,goal_text,14,IVORY,bold,true)
  bar(mid-244,y+38,488,3,progress,colour)
 if a.get("mark_end",0.)>sim.clock:
  box(mid-161,148,322,32,INK)
  label(mid,170,"SUNMARK   +12%% incoming   ·   %.1fs"%(a.mark_end-sim.clock),16,Color("ff967a"),bold,true)
 return goal_text

func skill_box(index:int) -> Rect2:
 if game.me>=0 and game.player_role==Roster.SHOOTER: return Rect2(size.x-400+index*96,size.y-61,80,40)
 if focused(): return Rect2(size.x*.5-8+index*54,size.y-67,48,48)
 return Rect2(size.x*.5+5+index*96,size.y-133,80,80)

func draw_action_bar(sim,a):
 if a.role==Roster.KING:
  return Field.Command.notice(self,sim,a)
 if focused(): return Field.belt(self,sim,a)
 if a.role==Roster.SHOOTER: return ShooterHUD.belt(self,sim,a)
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
 if a.get("return_until",0.)>sim.clock:
  var time_left=a.return_until-sim.clock
  var relief=Rect2(left,bottom-132,131,28)
  glyph("clock",left+10,bottom-117,life,.75)
  label(left+26,bottom-110,"+65%%   %ds"%ceili(time_left),16,life,bold)
  explain(relief,"Return from shrine","Faster travel for up to 30s or 300 m from home. Combat ends the bonus.")
 else: label(left,bottom-110,Loadouts.TITLES[r][race],20,IVORY,title)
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
   detail="Mana   ·   20 per spell. Basic hits restore 4."
   if Z.Forest.elf(a): detail+=" Meditation is free."
  Roster.WARRIOR:
   detail=W.AURA_TEXT[race]
   if W.front(a):
    for i in 4: box(left+43*i,bottom-75,39,7,GOLD if i<=W.rank(a) else LINE)
    label(left+211,bottom-65,"%d%% +8"%roundi(W.PROTECTION[W.rank(a)]*100),14,GOLD,bold,true)
    detail+=" Ranks at levels 1, 4, 7 and 10."
   else:
    label(left,bottom-65,"Light Step    +8%    ·    8 m",14,GOLD,bold)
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
 draw_skills(sim,a,r,race)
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
 if r==Roster.WIZARD and a.spell: art.cast_bar(self,a,sim.clock)
 elif sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:
  box(mid-195,bottom-192,390,39,INK)
  label(mid,bottom-166,sim.notices[a.id][0],17,GOLD,bold,true)

func draw_skills(sim,a,r,race):
 for j in 4:
  var card=skill_box(j)
  var hue=[Color("5ce0be"),Color("ff9b53"),Color("6cceff"),Color("eab4ff")][j]
  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT) and (j!=0 or Z.Arcana.human(a))
  var ready=a.cd[j]<=0 and (r!=2 or a.mana>=(Z.COST if shifted else Z.cost(a,j)))
  var empowered=r==0 and j==3 and maxf(a.get("dance_until",0.),a.get("shadow_until",0.))>sim.clock
  if empowered: hue=Roster.COLORS[race]
  var duration=W.cooldown(a,j) if r==0 else Build.P.cooldown(a,j,Loadouts.cooldown(r,race,j))
  art.action(self,card,art.skill_id(r,race,j),j,ready,empowered,hue,a,duration,shifted)
  for point in Build.P.rank(a,j): diamond(card.position.x+8+point*7,card.position.y+2,2.5,GOLD)
  if hovered(card):
   var help=Loadouts.description(r,race,j)
   if r==Roster.WARRIOR and j==0 and W.front(a):
    help+="   %d m  ·  %.1fs"%[W.CRY_RANGE[W.rank(a)],W.CRY_TIME[W.rank(a)]]
   if r==2: help=art.wizard_tip(self,j,shifted,help)
   var spell=Z.SHIFT_NAMES[j] if shifted else Loadouts.skill(r,race,j)
   explain(card,"%s   ·   %s   ·   %.1fs cooldown"%[("Shift + " if shifted else "")+KEYS[j],spell,duration],help)

func draw_overlays(sim,a,goal_text):
 var mid=size.x/2
 var cy=size.y/2
 var f=sim.crowns[a.t].fort
 atlas.draw()
 if game.roster: draw_roster(sim,a)
 if game.elapsed<game.graphics_notice:
  frame(mid-154,182,308,32)
  label(mid,204,"F8    /    "+game.GRAPHICS[game.graphics]+"    ·    %d FPS"%Engine.get_frames_per_second(),16,GOLD,bold,true)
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
   keycap(bx,y+122,["M","L","Tab"][i])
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
  var hero=K.SPECIALISTS[race] if role==Roster.KING else Loadouts.TITLES[role][race]
  var top=y+141+role*72
  var mine=b.id==a.id
  box(left,top,556,67,c.darkened(.8) if mine else Color("142838"))
  if mine:
   box(left,top,4,67,c)
   draw_rect(Rect2(left,top,556,67),Color(c,.52),false,1)
  role_icon(Vector2(left+31,top+34),role,c)
  var level=Roster.click_hero(role) and b.has("level") and (friendly or game.world.in_sight(b.p))
  label(left+60,top+28,role_names[role]+("  %d"%b.level if level else ""),17,IVORY,bold)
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
  button(x+984,y+28,162,45,35,"Tab    Close")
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
 label(left,y+138,["Click to move or chase. Scroll to zoom.","WASD   ·   Ctrl crouch   ·   Shift sprint   ·   Space jump",
  "Click to move or chase. Aim spells with the cursor.","Drag to select. Right-click for orders. N finds workers."][role],16,FAINT)
 for i in 4:
  var row=y+171+43*i
  if role==1:
   ShooterHUD.guide(self,a,i,left,row,hue)
   continue
  if role==Roster.KING:
   keycap(left,row,["Q","E","F","Y"][i],hue)
   label(left+37,row+17,["Gather","March","Defend","Farm"][i],16,IVORY,bold)
   var help=["Shift + Q assigns one worker.","Right-click to move. Shift holds ground.","Send everyone home to the castle.","Place a farm. One villager handles deliveries."]
   label(left+134,row+17,help[i],15,FAINT)
   continue
  keycap(left,row,KEYS[i],hue)
  label(left+37,row+17,Loadouts.skill(role,race,i),16,IVORY,bold)
  var text=Loadouts.description(role,race,i)
  var font_size=15
  while font_size>12 and body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>321: font_size-=1
  label(left+134,row+17,text,font_size,FAINT)
 if role==1: label(left,y+341,"E   "+S.POWERS[race]+"     ·     K   Armory     ·     G   Rescue",15,GOLD,bold)
 if role==Roster.WIZARD: label(left,y+341,"Shift    Self heal   /   Frost pulse   /   Purify   /   Shatter",15,GOLD,bold)
 section(left,y+370,456,"QUICK KEYS")
 for i in 4:
  var at=Vector2(left+230*(i%2),y+391+37*floori(i/2.))
  keycap(at.x,at.y,["M","Tab","V","G" if role==3 else "B"][i])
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
