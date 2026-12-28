p="hud_canvas.gd"
s=open(p).read().replace(' if game.comms.inspecting:', ' if game.comms.inspecting and tip_title.is_empty():')
s=s.replace(' var x=clampf(pointer.x+20,12.,size.x-width-12.)\n var y=pointer.y+24\n if y+height>size.y-12: y=pointer.y-height-20',''' var x=clampf(pointer.x-width*.5,12.,size.x-width-12.)
 var y=tip_rect.end.y+12.
 if tip_rect.end.x<=280:
  x=292.
  y=pointer.y-height*.5
 elif tip_rect.position.x>=size.x-358:
  x=size.x-375.-width
  y=pointer.y-height*.5
 elif y+height>size.y-12: y=tip_rect.position.y-height-12.''')
open(p,"w").write(s)
p='hud.gd'
s=open(p).read().replace('  label(x+42,121,heading,18,IVORY,title)\n  label(x+374,121,state,15,c,bold,true)','''  label(x+45,122,heading,18,IVORY,title)
  if s.owner>=0:
   glyph("check",x+366,116,c)
   label(x+390,122,Roster.TEAMS[s.owner],16,c,bold)
  elif sim.shrine_open(): label(x+374,121,state,15,c,bold,true)
  else:
   glyph("clock",x+390,116,c,.86)
   label(x+416,122,"%ds"%ceili(s.opens-sim.clock),16,c,bold)
  explain(Rect2(x,94,492,46),heading+"   ·   "+state,"Hold the shrine for four seconds to summon two treants.")''')
a=s.index('   if sim.bounty(b)>0:')
b=s.index('func draw_targeting',a)
s=s[:a]+'''   var badge=q+Vector2(0,-17)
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

''' +s[b:]
s=s.replace('  label(x+110,44,"King down" if not alive else Roster.RACES[sim.crowns[t].race],14,IVORY if alive else GOLD,body)','''  var race=sim.crowns[t].race
  if alive: crest(Vector2(x+130,37),race,.55)
  else: label(x+110,44,"King down",14,GOLD,body)
  atlas.castle(Vector2(x+182,37),tint,1.03)
  explain(Rect2(x,20,250,54),Roster.TEAMS[t]+"   ·   "+Roster.RACES[race],("Your keep" if t==a.t else "Enemy keep")+"   ·   %d%% health"%ceili(hp*100.))''')
s=s.replace(' label(mid-232,166,title_text,14,colour,bold)\n label(mid+72,166,goal_text,14,IVORY,bold,true)',''' if not f.ready and not at_den and f.alarm<=sim.clock:
  glyph("academy",mid-222,161,GOLD,.9)
  label(mid-198,167,"%d%%"%floori(progress*100.),16,GOLD,bold)
  glyph("flag",mid-117,161,GOLD,.9)
  label(mid-98,167,"%d / 2"%mini(2,f.sites.size()),15,IVORY,bold)
  glyph("cart",mid-17,161,FAINT,.9)
  label(mid+3,167,"%d / %d"%[mini(sim.Fort.LOADS,f.supply),sim.Fort.LOADS],15,IVORY,bold)
  glyph("prism",mid+141,161,TEAMS[a.t],.89)
  label(mid+161,167,"%d / %d"%[mini(sim.Fort.LEVELS,sim.Fort.levels(sim,a.t)),sim.Fort.LEVELS],15,IVORY,bold)
  explain(Rect2(mid-245,140,110,42),title_text,"Research progress toward assault readiness.")
  explain(Rect2(mid-135,140,100,42),"Rich sites","Clear gold-ringed camps and send villagers to gather there.")
  explain(Rect2(mid-35,140,155,42),"Supplies","Gather resources from rich sites to prepare the assault.")
  explain(Rect2(mid+120,140,125,42),"Hero levels","Earn levels with the Warrior and Wizard.")
 else:
  label(mid-232,166,title_text,14,colour,bold)
  label(mid+72,166,goal_text,14,IVORY,bold,true)''')
s=s.replace(' label(mid+49,baseline,"Hold F1   ·   Inspect",15,GOLD,bold,true)',' label(mid+49,baseline,"Release F1" if game.comms.inspecting else "Hold F1   ·   Inspect",15,GOLD,bold,true)')
s=s.replace(' var requirement="Owned" if owned else ("Inventory full" if a.items.size()>=Cmd.ITEM_LIMIT else "%d gold"%cost)',' var requirement="Owned" if owned else ("Inventory full" if a.items.size()>=Cmd.ITEM_LIMIT else "%d gold"%cost)')
s=s.replace('if role==3 and Rect2(18,78,259,503).has_point(p):','if role==3 and Rect2(18,78,259,503).has_point(p):')
open(p,'w').write(s)
p='tactical_map.gd'
s=open(p).read().replace(' hud.label(x+(24 if expanded else 15),y+(44 if expanded else 28),"The Sundered Vale",31 if expanded else 20,PAPER,hud.title)',''' if expanded: hud.label(x+24,y+44,"The Sundered Vale",31,PAPER,hud.title)
 else:
  hud.glyph("map",x+24,y+21,GOLD,.91)
  for i in 4: resource(Vector2(x+86+34*i,y+21),i,1.22)
  hud.explain(Rect2(x,y,338,42),"Tactical map   ·   M","Gold, timber, stone and water. Open the map for its full legend. L shows water supply.")''').replace(' hud.label(key+32,top+17,"Close" if expanded else "Expand",14,MUTED,hud.bold)',''' if expanded: hud.label(key+32,top+17,"Close",14,MUTED,hud.bold)
 else: hud.glyph("expand",key+60,top+11,MUTED,.85)''')
open(p,"w").write(s)
