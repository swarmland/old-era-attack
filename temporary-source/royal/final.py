from pathlib import Path
p=Path('hud_canvas.gd')
s=p.read_text().replace('  sigil(p,6,c)','''  draw_arc(p,9,0,TAU,32,c,2,true)
  for j in 4:
   var dir=Vector2.from_angle(j*PI/2.)
   draw_line(p+dir*4,p+dir*15,c,2,true)''')
s=s[:s.index('func sigil(')]+s[s.index('func keycap('):]
p.write_text(s)
p=Path('hud.gd')
s=p.read_text()
s=s[:s.index('func passive(')]+s[s.index('func wizard_display('):]
s=s.replace('  passive(a,col,"F   ·   "+hint+". Basic hits restore 4 mana. Counts show active summons and walls.")','''  frame(18,y,259,41)
  explain(Rect2(18,y,259,41),"F   ·   "+hint,"Counts show active summons and walls. Basic hits restore 4 mana.")''')
s=s.replace('  var y=passive_y(a)\n  var hint','  var y=passive_y(a)\n  var hint')
a=s.index('  keycap(82,y+36,"F")')
b=s.index(' if preview.walls:',a)
s=s[:a]+'''  keycap(29,y+10,"F")
  glyph("check" if preview.site else "lock",73,y+21,TEAMS[0] if preview.site else FAINT,.76)
  glyph("villager",123,y+21,col,.81)
  label(143,y+27,str(allies),15,IVORY,bold)
  glyph("tower",202,y+21,FAINT,.8)
  label(224,y+27,str(walls),15,IVORY,bold)
'''+s[b:]
s=s.replace(' return 353 if a.points>0 else 270',' return 353 if a.points>0 else (228 if a.items.is_empty() else 270)')
s=s.replace('func warrior_display(a,sim):','func warrior_display(a,sim):')
s=s.replace('  if a.cd[j]>0:', '  if a.cd[j]>0:')
s=s.replace(' var xp=1. if a.level==sim.MAX_LEVEL else a.xp/100.',' var xp=1. if a.level==sim.MAX_LEVEL else a.xp/100.')
s=s.replace('  for i in 5: bar(left+i*35,bottom-75,32,7,(a.mana-i*20)/20.,Color("77c9ff"))','  for i in 5: bar(left+i*35,bottom-75,32,7,(a.mana-i*Z.COST)/float(Z.COST),Color("77c9ff"))')
s=s.replace('  art.portrait(self,Vector2(x+28,y+25),20,b.role,Loadouts.lineage(sim,b),tint,b.hp<=0)','''  art.portrait(self,Vector2(x+28,y+25),20,b.role,Loadouts.lineage(sim,b),tint,b.hp<=0)
  atlas.champion(Vector2(x+44,y+39),tint,b.role,1.15,true)''')
p.write_text(s)
p=Path('tactical_map.gd')
s=p.read_text().replace('func champion(p,c,role,s):','func champion(p,c,role,s,detailed=false):').replace(' elif expanded:\n  ring(p,7*s,c,2.)',' elif expanded or detailed:\n  ring(p,7*s,c,2.)')
s=s.replace(' var trees=[]\n for b in sites:', ''' # On compact hero HUDs keep contested objectives and springs prominent.
 # Kings need every gathering target even while commanding in compact mode.
 var simple=not expanded and a.role!=Roster.KING and hud.focused()
 var trees=[]
 for b in sites:
  if simple and not b.rich and b.k!="water": continue''')
s=s.replace(' for b in actors:\n  if b.k=="dragon": continue',' for b in actors:\n  if b.k=="dragon": continue\n  if simple and b.t==a.t and b.k in ["villager","farm","wall"]: continue')
s=s.replace(' champion(p,hud.TEAMS[b.t],b.role,s if expanded else .77)',' champion(p,hud.TEAMS[b.t],b.role,s if expanded else .96,true)')
s=s.replace(' ring(p,(9.+sin(game.elapsed*4)*1.35)*s,Color("fff7c9ed"),1.5)',' ring(p,(12.+sin(game.elapsed*4)*1.35)*s,Color("fff7c9ed"),1.8)')
s=s.replace('  disc(p,7*s,INK)\n  for k in [1.18,.88]:','  disc(p,10*s,INK)\n  for k in [1.4,1.1]:')
p.write_text(s)
p=Path('render_review.gd')
s=p.read_text()
extra=Path('.tmp/royal/review.gd').read_text()
s=s.replace(' g.start("solo",false)', ' if "hud" in OS.get_cmdline_user_args():\n  g.hud.compact=k=="play-compact"\n '+extra[extra.index(' g.choose_lineage'):extra.index(' g.world.showcase')].rstrip())
s=s.replace('  g.world.render(g.sim,g.me,.016)','  if "hud" in OS.get_cmdline_user_args(): g.preview_spell()\n  g.world.render(g.sim,g.me,.016)')
s=s.replace(' if "valley" in OS.get_cmdline_user_args():',''' if "hud" in OS.get_cmdline_user_args():
  await shot("play-wizard",2,Vector2(-6,.5),-.19)
  await shot("play-compact",2,Vector2(-6,.5),-.19)
  await shot("play-storm",2,Vector2(-6,.5),-.19)
  await shot("play-king",3,Vector2(-79.,0),-.1,-PI/2,27.)
  await shot("play-shooter",1,Vector2(-20.,-.5),-.085)
  await shot("play-warrior",0,Vector2(0,15),-.1)
  await shot("play-dragon",1,Vector2(0,-33),.14,0.)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "valley" in OS.get_cmdline_user_args():''')
p.write_text(s)
