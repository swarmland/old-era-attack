from pathlib import Path
p=Path('welcome.gd')
s=p.read_text()
i=s.index('const CONTROLS=')
j=s.index('static func team',i)
s=s[:i]+'''const CONTROLS=[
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
 h.label(x,y+35,"Your first match",29,h.IVORY,h.title)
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
  h.label(x+407,line,actions[i][0],18,h.IVORY,h.bold)
  h.label(x+407,line+25,actions[i][1],16,h.FAINT)

'''+s[j:]
s=s.replace('mid,108','mid,82').replace('left,120','left,94').replace('left+15,149','left+15,123').replace('left+105,148','left+105,122').replace('Capture resources together. Win by destroying','Gather resources together. Win by destroying').replace('enemy keep','enemy castle').replace('CHOOSE HOW TO PLAY','CHOOSE YOUR ROLE').replace('["With bots","Host game","Join game"]','["Solo","Host game","Join game"]')
p.write_text(s)
p=Path('hud.gd')
s=p.read_text()
i=s.index('  var team=TEAMS[game.side]')
j=s.index(' for sign_x in [-1,1]:',i)
s=s[:i]+s[j:]
s=s.replace('label(mid,64,titles[race],43','label(mid,48,titles[race],39').replace('"Learn to play   ·   "+role_names[game.pick]+" tutorial"','"Start "+role_names[game.pick]+" tutorial"').replace('"CHOOSE A ROLE"','"JOIN LOBBY"')
p.write_text(s)
p=Path('hud_art.gd')
p.write_text(p.read_text().replace('var portraits=','var views=[]\nvar portraits=').replace('func _init():','func _init():\n for role in Roster.TEAM_SIZE: views.append(sheet("res://ui/view%d.webp"%role))'))
