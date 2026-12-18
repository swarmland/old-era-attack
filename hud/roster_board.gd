extends RefCounted
const Roster=preload("res://sim/roster.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const Production=preload("res://sim/production.gd")
const LobbyHUD=preload("res://hud/lobby_hud.gd")

# The Tab field roster. Draws through the HUD's shared widgets and button list,
# so clicks resolve through hud.click like every other overlay.

static func draw(h,sim,a):
 h.buttons.clear()
 var x=h.size.x*.5-590
 var y=h.size.y*.5-318
 h.box(0,0,h.size.x,h.size.y,Color("030d1ac9"))
 h.frame(x,y,1180,636)
 var elapsed="%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60]
 h.label(x+32,y+61,"Field roster",38,h.IVORY,h.title)
 var count=sim.humans.size()
 h.label(x+304,y+57,"%d %s    /    %d AI"%[count,"player" if count==1 else "players",8-count],17,h.FAINT,h.bold)
 h.diamond(x+780,y+51,5,h.TEAMS[0])
 h.label(x+798,y+57,"LIVE     "+elapsed,17,h.IVORY,h.bold)
 h.button(x+984,y+28,162,45,35,"Tab    Close")
 for team in 2: team_board(h,sim,a,team,x+24+576*team,y+99)
 h.box(x+24,y+534,1132,1,h.LINE)
 h.label(x+32,y+566,"K   Kills      D   Deaths      A   Assists",16,h.FAINT,h.bold)
 var town=sim.crowns[a.t].town
 var n=sim.Pop.census(sim,a.t)
 var economy="Your city    ·    %d/%d residents    ·    %d food    ·    %d rich water sites"%[n,sim.Pop.capacity(sim,a.t),town.food,town.claims]
 h.label(x+420,y+566,economy,15,Color("ff9368") if town.food<Production.FOOD else h.IVORY,h.bold)
 var hint="V    Call an AI teammate for 10s"
 if a.call_ready>sim.clock: hint="Backup ready in %ds"%ceili(a.call_ready-sim.clock)
 elif not sim.Bots.helper_for(sim,a): hint="No AI teammate available"
 h.label(x+32,y+601,hint,17,h.GOLD,h.bold)
 draw_scouting(h,sim,x+420,y+596)

static func team_board(h,sim,a,team,left,y):
 var c=h.TEAMS[team]
 var friendly=team==a.t
 var palace=h.palace_health(sim,team)
 var king=sim.u[Roster.king(team)]
 var kills=0
 for slot in Roster.members(team): kills+=sim.u[slot].kills
 h.gradient(Rect2(left,y,556,100),c.darkened(.73),h.BASE,true)
 h.box(left,y,4,100,c)
 h.crown(Vector2(left+36,y+32),c,.77)
 h.label(left+67,y+41,Roster.TEAMS[team],30,h.IVORY,h.title)
 h.label(left+171,y+39,"YOUR TEAM" if friendly else "OPPONENTS",14,c,h.bold)
 h.label(left+322,y+39,"1 hero kill" if kills==1 else "%d hero kills"%kills,17,h.IVORY,h.bold)
 h.diamond(left+454,y+33,9,h.GOLD)
 h.diamond(left+454,y+33,4,h.BASE)
 h.label(left+470,y+39,"1 shrine" if king.captures==1 else "%d shrines"%king.captures,15,h.GOLD,h.bold)
 h.label(left+22,y+78,"Palace",16,h.FAINT,h.bold)
 h.bar(left+91,y+68,233,10,palace,c)
 h.label(left+362,y+79,"%d%%"%ceili(palace*100),16,c,h.bold,true)
 h.label(left+409,y+78,"King alive" if sim.king_alive(team) else "King down",16,h.IVORY if sim.king_alive(team) else h.FAINT,h.bold)
 h.label(left+18,y+128,"ROLE",14,h.FAINT,h.bold)
 h.label(left+198,y+128,"PLAYER",14,h.FAINT,h.bold,true)
 h.label(left+252,y+128,"STATUS" if friendly else "LAST SEEN",14,h.FAINT,h.bold)
 for j in 3: h.label(left+426+j*51,y+128,["K","D","A"][j],15,h.GOLD,h.bold,true)
 for role in 4:
  var b=sim.u[Roster.slot(team,role)]
  var human=sim.humans.has(b.id)
  var race=Loadouts.lineage(sim,b)
  var hero=Loadouts.TITLES[role][race]
  var top=y+141+role*72
  var mine=b.id==a.id
  h.box(left,top,556,67,c.darkened(.8) if mine else Color("2c1b12"))
  if mine:
   h.box(left,top,4,67,c)
   h.draw_rect(Rect2(left,top,556,67),Color(c,.52),false,1)
  h.role_icon(Vector2(left+31,top+34),role,c)
  var level=Roster.click_hero(role) and b.has("level") and (friendly or h.game.world.in_sight(b.p))
  h.label(left+60,top+28,h.role_names[role],18,h.IVORY,h.title)
  if level:
   h.draw_circle(Vector2(left+45,top+47),11,h.BASE)
   h.label(left+45,top+52,str(b.level),14,h.GOLD,h.bold,true)
  h.label(left+60,top+51,hero,15,Roster.COLORS[race])
  if h.game.mode=="host" and human and not mine:
   h.button(left+155,top+15,86,37,LobbyHUD.REMOVE+b.id,"Remove")
  else:
   h.box(left+165,top+21,66,25,Color(c,.14) if human else h.BASE)
   h.label(left+198,top+39,"YOU" if mine else ("PLAYER" if human else "AI"),13,c if human else h.FAINT,h.bold,true)
  if friendly:
   var action="%d / %d HP"%[ceili(b.hp),b.cap] if human else sim.Bots.TASKS[b.task]
   if not human and b.task==sim.Bots.Task.ESCORT and b.escort<0: action="Cover siege"
   if not human and b.escort>=0: action="Cover "+h.role_names[Roster.role(b.escort)]
   if b.hp<=0:
    action="Fallen" if role==3 and palace<=0 else "Return in %ds"%ceili(b.respawn)
   h.label(left+252,top+30,action,15,h.IVORY,h.bold)
   h.bar(left+252,top+43,129,6,b.hp/b.cap,c)
  else:
   var note=h.game.world.scouting.hero_note(b.k,sim.clock)
   h.crest(Vector2(left+264,top+22),race,.64)
   h.label(left+288,top+28,Roster.RACES[race],15,Roster.COLORS[race],h.bold)
   h.label(left+252,top+56,note if note else "—",14,h.FAINT,h.body)
  for j in 3:
   h.label(left+426+j*51,top+41,str([b.kills,b.deaths,b.assists][j]),20,h.IVORY if j==0 else h.FAINT,h.bold,true)

static func draw_scouting(h,sim,x,y):
 var reports=h.game.world.scouting
 var hint="Enemy sightings"
 for i in reports.KINDS.size():
  var kind=reports.KINDS[i]
  var age=reports.age(kind,sim.clock)
  var p=x+193+i*103
  var rect=Rect2(p-19,y-16,96,32)
  var hover=rect.has_point(h.get_local_mouse_position())
  if hover:
   hint=sim.Kingdoms.name_of(kind,sim.crowns[1-Roster.team(h.game.me)].race)
   h.draw_rect(rect,h.PANEL)
  var tone=h.GOLD if age else h.FAINT
  if kind=="farm": h.wheat(Vector2(p,y),tone,.86)
  else: h.glyph(kind,p,y,tone,.87)
  h.label(p+23,y+5,age if age else "—",15,tone,h.bold)
 h.label(x,y+6,hint,15,h.FAINT,h.bold)
