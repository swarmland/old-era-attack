p='hud.gd'
s=open(p).read()
def take(start,end):
 global s
 a=s.index(start)
 b=s.index(end,a)
 val=s[a:b]
 s=s[:a]+s[b:]
 return val
base='extends Control\n\n'+take('const Roster=', 'const Loadouts=')+take('var game\n','var atlas=')+take('var title =','var role_names:')+take('const BRASS=', 'const KEYS=')+'\n'+take('var icons=','func focused()')+take('func _ready():','func button(')+take('func crest(','var lobby_mode')+take('func gradient(','func tile(')+take('func bar(','func village_action')
open('hud_canvas.gd','w').write(base.rstrip()+'\n')
s=s.replace('extends Control','extends "res://hud_canvas.gd"').replace('else "Water map   ·   L","Assign','else "Water map   ·   L",\n   "Assign')
take(' var left=mid-406',' var health=clampf(a.hp/a.cap')
s=s.replace(' var health=clampf(a.hp/a.cap',' var left=mid-306\n var center=Vector2(mid-351,bottom-91)\n var health=clampf(a.hp/a.cap').replace('mid-494,bottom-134,374','mid-394,bottom-134,349')
take(' var nameplate=role_names',' if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:')
s=s.replace(' if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:', ''' glyph("heart",left+10,bottom-113,life,.8)
 label(left+31,bottom-106,"%d / %d"%[ceili(a.hp),a.cap],18,IVORY,bold)
 if r in [0,2]: label(left+210,bottom-106,"Lv. %d"%a.level,15,GOLD,bold,true)
 bar(left,bottom-97,241,12,health,life)
 for i in range(1,10): box(left+24.1*i,bottom-97,1,12,Color("07162166"))
 var detail=""
 match r:
  Roster.WIZARD:
   for i in 5: bar(left+i*35,bottom-75,32,7,(a.mana-i*20)/20.,Color("77c9ff"))
   label(left+211,bottom-65,"%d MP"%a.mana,14,Color("93d8ff"),bold,true)
   detail="Mana   ·   Each spell costs %d. Basic hits restore 4."%Z.COST
  Roster.WARRIOR:
   for i in 3: box(left+58*i,bottom-75,53,7,GOLD if i<a.momentum else LINE)
   label(left+211,bottom-65,"Q+" if a.momentum==W.MAX_STACKS else "%d / 3"%a.momentum,14,GOLD,bold,true)
   detail="Momentum   ·   Three hits empower Q. "+W.BONUS[race]
  Roster.SHOOTER:
   var hits=S.threshold(a)
   for i in hits: box(left+i*54,bottom-75,49,7,Roster.COLORS[race] if i<a.charge else LINE)
   if a.barrier>0: bar(left,bottom-64,146,4,a.barrier/30.,Roster.COLORS[race])
   label(left+211,bottom-65,"%d / %d"%[a.charge,hits],14,IVORY,bold,true)
   detail=S.TRAITS[race]+"   ·   "+S.PASSIVE_TEXT[race]
  Roster.KING:
   glyph(["flag","soldier","archer","cavalry"][game.army],left+10,bottom-70,GOLD,.76)
   label(left+30,bottom-65,K.GROUPS[game.army],15,IVORY,bold)
   detail="Selected army group   ·   Tab cycles groups."
 explain(Rect2(mid-394,bottom-134,341,80),role_names[r]+"   ·   "+Loadouts.TITLES[r][race],detail)
 box(mid-384,bottom-51,768,1,LINE)
 if r in [0,2]: bar(mid-45,bottom-49,428,2,1. if a.level==sim.MAX_LEVEL else a.xp/100.,GOLD)
 for j in 4:
  var card=skill_box(j)
  var x=card.position.x
  var hue=[Color("5ce0be"),Color("ff9b53"),Color("6cceff"),Color("eab4ff")][j]
  var royal=r==3 and j==3
  var racial=r==1 and j==3
  var ready=a.cd[j]<=0 and (r!=2 or a.mana>=Z.COST) and (not royal or sim.banks[a.t][3]>=K.WATER)
  var empowered=r==0 and j==0 and a.momentum==W.MAX_STACKS
  if empowered or racial: hue=Roster.COLORS[race]
  var accent=hue if ready else FAINT
  gradient(card,accent.darkened(.7 if ready else .9),BASE)
  draw_rect(card,accent if empowered else accent.darkened(.52),false,2. if empowered else 1.)
  var duration=Loadouts.cooldown(r,race,j)
  var fraction=clampf(1.-a.cd[j]/duration,0.,1.)
  box(x,bottom-58,card.size.x*fraction,3,accent)
  var p=Vector2(x+65,bottom-92)
  if racial or royal: crest(p,race,.95)
  else: sigil(p,r*4+j,accent)
  if a.cd[j]>0:
   draw_rect(card,Color("020912ac"))
   draw_arc(p,25,-PI/2,-PI/2+TAU*fraction,48,hue,2.5,true)
   label(p.x,p.y+6,"%.1f"%a.cd[j],18,IVORY,bold,true)
  elif royal:
   atlas.resource(Vector2(x+14,bottom-75),3,.95)
   label(x+30,bottom-70,str(K.WATER),13,FAINT if ready else TEAMS[1],bold,true)
  elif not ready: label(x+19,bottom-71,"%d"%Z.COST,14,TEAMS[1],bold,true)
  keycap(x+6,bottom-118,KEYS[j],accent)
  if hovered(card):
   var help=Loadouts.description(r,race,j)
   if royal: help+="   ·   %d water"%K.WATER
   if r==2: help+="   ·   %d mana"%Z.COST
   explain(card,"%s   ·   %s   ·   %ss"%[KEYS[j],Loadouts.skill(r,race,j),duration],help)
 var baseline=bottom-27
 var toggle=layout_button()
 glyph("hud",mid-363,baseline-6,FAINT,.86)
 label(mid-338,baseline,"F7",15,GOLD,bold)
 explain(toggle,"HUD   ·   F7","Switch to the full layout." if compact else "Hide secondary panels.")
 glyph("home",mid-272,baseline-6,FAINT,.85)
 label(mid-249,baseline,"B" if a.return_cd<=0 else "%ds"%ceili(a.return_cd),15,GOLD,bold)
 explain(Rect2(mid-299,bottom-49,102,30),"Recall   ·   B","Return to the castle. Press B again to cancel.")
 if r in [0,2]:
  label(mid-130,baseline,"MAX" if a.level==sim.MAX_LEVEL else "%d / 100 XP"%a.xp,14,FAINT,bold,true)
  explain(Rect2(mid-195,bottom-49,130,30),"Experience","Defeat enemies to earn experience and talent points.")
 label(mid+49,baseline,"Hold F1   ·   Inspect",15,GOLD,bold,true)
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
 if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:''')
s=s.replace('func draw_action_bar(sim,a):','''func skill_box(index:int) -> Rect2:
 return Rect2(size.x*.5-45+index*109,size.y-125,101,69)

func draw_action_bar(sim,a):''')
take('  label(x+11,y+22,"C   Wheel"',' var talking=PackedStringArray()')
s=s.replace(' var talking=PackedStringArray()', '''  glyph("wheel",x+22,y+17,GOLD,.82)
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
 var talking=PackedStringArray()''')
s=s.replace('  label(x+10,y+18,role_names[b.role],15,IVORY,bold)\n  bar(x+10,y+24,90,4,b.hp/b.cap,tint)\n  label(x+10,y+46,status,14,tint if b.hp<=b.cap*.4 else FAINT,bold)','''  role_icon(Vector2(x+28,y+26),b.role,tint)
  var distance="%dm"%roundi(b.p.distance_to(a.p))
  if b.hp<=0: distance="%ds"%ceili(b.respawn) if b.respawn>0 else "×"
  label(x+78,y+31,distance,15,IVORY,bold,true)
  bar(x+7,y+48,96,4,b.hp/b.cap,tint)
  if b.recall>0 or sim.Bots.rally_order(sim,b): glyph("home" if b.recall>0 else "flag",x+95,y+10,GOLD,.55)
  explain(Rect2(x,y,110,56),role_names[b.role]+"   ·   "+status,"%d / %d HP"%[ceili(b.hp),b.cap])''')
open(p,'w').write(s)
