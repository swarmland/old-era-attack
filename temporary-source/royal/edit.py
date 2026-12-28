from pathlib import Path
p=Path('hud.gd')
s=p.read_text()
def splice(start,end,new):
 global s
 a=s.index(start)
 b=s.index(end,a)
 s=s[:a]+new+s[b:]
s=s.replace('var compact=false','var compact=false\nvar art=preload("res://hud_art.gd").new()')
s=s.replace(' sigil(Vector2(x+24,y+19),game.pick*4+index,c)',' art.skill(self,Rect2(x,y-5,48,48),game.pick,index)\n draw_rect(Rect2(x,y-5,48,48),BRASS,false,1.)')
s=s.replace('  crest(Vector2(left+34,y+78),i,.95)','  art.portrait(self,Vector2(left+34,y+79),25,r,i,c if i==race else LINE)')
s=s.replace('  role_icon(Vector2(x+28,y+26),b.role,tint)','  art.portrait(self,Vector2(x+28,y+25),20,b.role,Loadouts.lineage(sim,b),tint,b.hp<=0)')
s=s.replace('role_names[b.role]+"   ·   "+status','role_names[b.role]+"   ·   "+status')
splice(' frame(mid-332,16','func draw_field_hints',''' for t in 2:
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

''')
splice('  frame(x,94,492,46)',' if show_boss:', '''  var wide=sim.shrine_open() or s.owner>=0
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
''')
splice(' frame(mid-246,140,492,42)',' if a.get("mark_end",0.)>sim.clock:', ''' var routine=not f.ready and not at_den and f.alarm<=sim.clock
 if routine:
  var y=108
  var strip=Rect2(mid-207,y,414,33)
  draw_rect(strip,Color("091320e6"))
  var values=["%d%%"%floori(progress*100.),"%d/2"%mini(2,f.sites.size()),"%d/%d"%[mini(sim.Fort.LOADS,f.supply),sim.Fort.LOADS],"%d/%d"%[mini(sim.Fort.LEVELS,sim.Fort.levels(sim,a.t)),sim.Fort.LEVELS]]
  var titles=[title_text,"Rich sites","Supplies","Hero levels"]
  var hints=["Research progress toward assault readiness.","Clear gold-ringed camps and send villagers to gather there.","Gather resources from rich sites to prepare the assault.","Earn levels with the Warrior and Wizard."]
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
''')
p.write_text(s)
