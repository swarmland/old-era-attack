extends RefCounted

# Keep this screen about the player's job. The optional loadout view owns stats.
const CUSTOMIZE=43
const ROLES=[
 ["Melee hero","Fight up close and protect allies."],
 ["First person","Cover your team from a distance."],
 ["Spellcaster","Heal allies and reshape terrain."],
 ["Strategy","Run a city and command an army."]]
const CONTROLS=[
 "Click to move or attack. You control one hero.",
 "Move with WASD. Aim with the mouse.",
 "Click to move. Aim spells with the mouse.",
 "Select units and right-click to give orders. Your King stays home."]
const OPENINGS=[
 ["Clear a path","Defeat guards so villagers can gather resources."],
 ["Scout the road","Watch for enemies near mines and springs."],
 ["Travel with an ally","Stay behind a teammate as you approach a fight."],
 ["Put villagers to work","Select a villager and right-click a tree or mine."]]
const FINISHES=[
 ["Lead the assault","Protect siege units as they attack the castle."],
 ["Cover the advance","Watch the sides while your allies attack the gate."],
 ["Help your team break in","Keep allies alive as they push through the gate."],
 ["Attack the castle","Train siege to break the walls for your heroes."]]
const SPECIALTIES=[
 [["Protect your allies","Draw enemies close with Q, then stun them with E."],
  ["Strike and escape","Trace a slash with E, then teleport away with F."]],
 [["Mark enemies","Your hits help teammates deal more damage."],
  ["Stay mobile","Dash with E and stay near an ally to heal them."],
  ["Hold a position","Press E to shield allies inside a circle."]],
 [["Shape the fight","Aim at a group and cast a fireball with E."],
  ["Control a clearing","Heal with Q and draw a patch of roots with E."],
  ["Protect a crossing","Shield an ally with Q and raise walls with R."],
  ["Catch a group","Cast E to send lightning between enemies."]],
 [["Grow your army","Build an armory and train fast infantry."],
  ["Grow your army","Build an armory and train long-range archers."],
  ["Fortify your city","Build a tower and send an archer to staff it."]]]

static func steps(role,race):
 var kit=int(race in [1,2]) if role==0 else race
 return [OPENINGS[role],SPECIALTIES[role][kit],FINISHES[role]]

static func overview(h,x,y):
 var g=h.game
 var role=g.pick
 var race=g.selection()
 h.finish.parchment(h,Rect2(x-16,y+2,853,318))
 h.label(x,y+39,h.role_names[role],32,h.Build.RED,h.title)
 h.label(x+136,y+37,ROLES[role][1],18,h.Build.INK,h.bold)
 h.label(x,y+66,CONTROLS[role],17,h.Build.BROWN)
 h.button(x+608,y+10,214,42,CUSTOMIZE,"Team & character   ›")
 var choice=h.Roster.TEAMS[g.side]+"   ·   "+h.Roster.RACES[race]
 h.label(x+715,y+74,choice,15,[Color("11554a"),h.Build.RED][g.side],h.bold,true)
 var preview=Rect2(x,y+94,328,205)
 h.draw_texture_rect(h.art.views[role],preview,false)
 h.draw_rect(preview,h.Build.BROWN,false,2.)
 h.box(x+349,y+87,470,1,Color(h.Build.RULE,.55))
 var actions=steps(role,race)
 for i in actions.size():
  var line=y+120+i*75
  var c=h.Build.RED
  var center=Vector2(x+361,line+5)
  h.draw_circle(center,16,Color(c,.1))
  h.draw_arc(center,16,0,TAU,40,Color(c,.68),1.4,true)
  h.label(center.x,center.y+6,str(i+1),16,c,h.bold,true)
  h.label(x+389,line,actions[i][0],21,h.Build.INK,h.title)
  h.label(x+389,line+25,actions[i][1],16,h.Build.BROWN)

static func team(h,mid):
 var g=h.game
 h.label(mid,82,"Choose your team’s starting corner",16,h.IVORY,h.bold,true)
 for i in 2:
  var left=mid-246+i*250
  var c=h.TEAMS[i]
  h.tile(Rect2(left,94,242,44),4+i,g.side==i,c)
  h.label(left+15,123,h.Roster.TEAMS[i],21,c,h.title)
  h.label(left+105,122,["Bottom left","Top right"][i],15,h.IVORY)

static func sidebar(h,y):
 var g=h.game
 var rail=Rect2(0,0,532,h.size.y)
 h.finish.surface(h,rail,h.finish.WALNUT)
 h.finish.surface(h,Rect2(0,0,532,252+y),h.finish.DAMASK)
 h.gradient(rail,Color("1304012a"),Color("0b0503bd"))
 h.gradient(Rect2(0,176+y,532,76),Color("1b0c0700"),h.BASE)
 for edge in [9,521]: h.box(edge,0,1,h.size.y,Color(h.BRASS,.6))
 h.box(530,0,2,h.size.y,h.BRASS)
 h.gradient(Rect2(532,0,112,h.size.y),Color("1c0a0488"),Color("1c0a0400"),true)
 h.crown(Vector2(266,y+43),h.GOLD,.9)
 for side in [-1,1]: h.ornament(266+side*112,y+43,133,h.BRASS)
 h.game_title(266,y+115,440,56,true)
 h.label(266,y+154,"4  vs  4      ·      ONE PLAYER PER ROLE",15,h.GOLD,h.bold,true)
 h.label(266,y+193,"Gather resources together. Win by destroying",18,h.IVORY,h.body,true)
 h.label(266,y+218,"the enemy castle or defeating their King.",18,h.IVORY,h.body,true)
 h.section(46,y+270,440,"CHOOSE YOUR ROLE")
 for j in 4:
  var top=y+287+73*j
  var selected=g.pick==j
  h.tile(Rect2(46,top,440,66),j,selected,h.GOLD)
  h.art.portrait(h,Vector2(79,top+33),23,j,g.choices[j],h.GOLD if selected else h.LINE)
  h.label(114,top+27,h.role_names[j],20,h.IVORY,h.display)
  h.label(231,top+26,ROLES[j][0],15,h.GOLD if selected else h.FAINT,h.bold)
  h.label(114,top+51,ROLES[j][1],16,h.IVORY)
 h.section(46,y+613,440,"MATCH")

static func hall(h,y):
 var g=h.game
 var mid=h.size.x*.5
 var span=h.size.x
 h.box(0,0,span,h.size.y,Color("160c0638"))
 h.gradient(Rect2(0,0,span,y+270),Color("110805f7"),Color("11080500"))
 h.gradient(Rect2(0,y+310,span,h.size.y-y-310),Color("14080300"),Color("140803eb"))
 h.crown(Vector2(mid,y+33),h.GOLD,.82)
 for side in [-1,1]: h.ornament(mid+side*132,y+34,168,h.BRASS)
 h.game_title(mid,y+99,680,62,true)
 h.label(mid,y+132,"4  vs  4     ·     CHOOSE YOUR ROLE",17,h.IVORY,h.bold,true)
 h.gradient(Rect2(0,y+471,span,80),Color("14080300"),Color("100502ea"))
 h.label(mid,y+534,"Gather resources together. Destroy the enemy castle or defeat their King.",20,h.IVORY,h.bold,true)
 for j in 4:
  banner(h,mid+(j-1.5)*256,y+164,j)
 var lower=Rect2(mid-676,y+551,1352,336)
 h.finish.deck(h,lower)
 h.box(mid-197,y+561,1,314,h.BRASS)
 h.section(mid-654,y+592,440,"MATCH")
 overview(h,mid-172,y+559)

static func banner(h,mid,y,role):
 var g=h.game
 var active=g.pick==role
 var rect=Rect2(mid-112,y,224,322)
 var drop=14 if active else 0
 y+=drop
 rect.position.y=y
 var hover=rect.has_point(h.pointer)
 h.buttons.append([rect,role])
 h.finish.pennant(h,rect,active,hover)
 var center=Vector2(mid,y+92)
 var trim=h.GOLD if active or hover else h.BRASS
 h.draw_circle(center,63,h.INK,true,-1,true)
 h.draw_arc(center,61,0,TAU,64,trim,2,true)
 h.art.portrait(h,center,55,role,g.choices[role],trim)
 h.label(mid,y+194,h.role_names[role],36,h.IVORY,h.title,true)
 h.label(mid,y+224,ROLES[role][0],19,trim,h.bold,true)
 h.ornament(mid,y+245,115,trim)
 h.role_icon(Vector2(mid,y+273),role,trim)
 if active:
  h.draw_circle(Vector2(mid+43,y+132),15,h.GOLD,true,-1,true)
  h.glyph("check",mid+43,y+132,h.INK,.83)

static func match_controls(h,x,y):
 var g=h.game
 for j in 3:
  h.button(x+j*148,y,144,43,20+j,["Solo","Host game","Join game"][j],h.lobby_mode==j)
 var help=["You and 3 bots against 4 bots.","Create a lobby, then share the invite with friends.","Paste a friend’s invite or enter the host address."]
 h.label(x+220,y+74,help[h.lobby_mode],16,h.FAINT,h.body,true)
 g.address.position=Vector2(x,y+96)
 g.address.size=Vector2(334,40)
 if h.lobby_mode==0:
  h.button(x,y+96,440,40,36,"Start "+h.role_names[g.pick]+" tutorial")
 elif h.lobby_mode==1:
  h.button(x,y+96,216,40,40,"Invite only",g.locked)
  h.button(x+224,y+96,216,40,41,"Open by IP",not g.locked)
 else:
  h.button(x+344,y+96,96,40,42,"Paste")
 if g.mode=="connecting":
  var phase="Syncing match" if g.joining_slot>=0 else "Connecting"
  if g.retry.until>0.:
   var left=ceili(maxf(0.,g.retry.until-g.elapsed))
   phase="Reconnecting   %d:%02d"%[left/60,left%60]
  h.button(x,y+147,440,59,23,phase+"     /     Cancel")
 else:
  h.button(x,y+147,440,59,6,["PLAY WITH 7 BOTS","CREATE LOBBY","JOIN LOBBY"][h.lobby_mode]+"     ›")
 if g.status!="" and g.mode!="connecting":
  h.label(x+220,y+237,g.status,h.fit(g.status,h.bold,16,437),h.TEAMS[1],h.bold,true)
 else:
  h.button(x,y+219,148,34,9,"F8   "+g.GRAPHICS[g.graphics])
  h.button(x+155,y+219,130,34,24,"Sound   "+("Off" if g.sound.muted else "On"))
  h.button(x+292,y+219,148,34,44,"Music   "+g.sound.score.caption())
