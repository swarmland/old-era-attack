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
 h.label(x,y+39,"Your first match",26,h.GOLD,h.display)
 h.label(x,y+66,CONTROLS[role],17,h.FAINT)
 h.button(x+634,y+6,214,42,CUSTOMIZE,"Team & character   ›")
 var choice=h.Roster.TEAMS[g.side]+"   ·   "+h.Roster.RACES[race]
 h.label(x+741,y+70,choice,15,h.TEAMS[g.side],h.bold,true)
 var preview=Rect2(x,y+94,328,205)
 h.draw_texture_rect(h.art.views[role],preview,false)
 h.draw_rect(preview,h.BRASS,false,1.5)
 var actions=steps(role,race)
 for i in actions.size():
  var line=y+120+i*75
  var c=h.GOLD if i==0 else h.TEAMS[g.side]
  var center=Vector2(x+374,line+5)
  h.draw_circle(center,16,Color(c,.1))
  h.draw_arc(center,16,0,TAU,40,Color(c,.68),1.4,true)
  h.label(center.x,center.y+6,str(i+1),16,c,h.bold,true)
  h.label(x+407,line,actions[i][0],21,h.IVORY,h.title)
  h.label(x+407,line+25,actions[i][1],16,h.FAINT)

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
 h.finish.surface(h,rail,h.finish.LEATHER)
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
  h.art.badge(h,Vector2(79,top+33),h.art.ROLE+j,48,h.GOLD if selected else h.LINE)
  h.label(114,top+27,h.role_names[j],20,h.IVORY,h.display)
  h.label(231,top+26,ROLES[j][0],15,h.GOLD if selected else h.FAINT,h.bold)
  h.label(114,top+51,ROLES[j][1],16,h.IVORY)
 h.section(46,y+613,440,"MATCH")
 for j in 3:
  h.button(46+j*148,y+630,144,43,20+j,["Solo","Host game","Join game"][j],h.lobby_mode==j)
 var help=["You and 3 bots against 4 bots.","Create a lobby, then share the invite with friends.","Paste a friend’s invite or enter the host address."]
 h.label(266,y+706,help[h.lobby_mode],16,h.FAINT,h.body,true)
