from pathlib import Path
p=Path('hud_art.gd')
s=p.read_text().replace('# Four rows in Roster order. Each column is a lineage or an action slot.', '''const Roster=preload("res://roster.gd")
# Base sheets follow Roster order. Variant sheets reserve the last row
# for the four alternate royal/shooter powers and the four shop items.''')
s=s.replace('var abilities=sheet("res://ui/abilities.webp")','''var skills=[sheet("res://ui/abilities.webp"),sheet("res://ui/martial.webp"),sheet("res://ui/arcane.webp")]''')
s=s.replace('func skill(h,rect,role,slot,tint=Color.WHITE):\n h.draw_texture_rect_region(abilities,rect,cell(abilities,role,slot),tint)','''static func skill_id(role:int,race:int,slot:int) -> int:
 if race>0:
  match role:
   Roster.WARRIOR: return 16+(race-1)*4+slot
   Roster.WIZARD: return 32+(race-1)*4+slot
   Roster.SHOOTER: 
    if slot==3: return 28+race-1
   Roster.KING:
    if slot==3: return 30+race-1
 return role*4+slot

func icon(h,rect,id:int,tint=Color.WHITE):
 var texture=skills[id/16]
 h.draw_texture_rect_region(texture,rect,cell(texture,(id%16)/4,id%4),tint)'''.replace('SHOOTER: ','SHOOTER:'))
s=s.replace('action(h,card,r,j,','action(h,card,id,j,').replace('var royal=r==h.Roster.KING and j==3','var royal=cost>0 and cost==h.K.WATER').replace('skill(h,card,r,j,','icon(h,card,id,')
s=s.replace('action(h,card,id,j,','action(h,card,id,j,').replace('remaining,duration,cost):','remaining,duration,royal):').replace(' var royal=cost>0 and cost==h.K.WATER',' var cost=h.K.WATER if royal else h.Z.COST')
p.write_text(s)
p=Path('hud.gd')
s=p.read_text().replace('art.skill(self,Rect2(x,y-5,48,48),game.pick,index)','art.icon(self,Rect2(x,y-5,48,48),art.skill_id(game.pick,game.selection(),index))')
s=s.replace('art.action(self,card,r,j,ready,empowered,hue,a.cd[j],duration,K.WATER if royal else Z.COST)','art.action(self,card,art.skill_id(r,race,j),j,ready,empowered,hue,a.cd[j],duration,royal)')
s=s.replace('var center=Vector2(mid-336,bottom-88)','var center=Vector2(mid-336,bottom-100)').replace('center,48,r,race','center,46,r,race').replace('center,53,','center,51,').replace('coin=center+Vector2(37,33)','coin=center+Vector2(37,29)')
s=s.replace('box(mid-384,bottom-51,768,1,LINE)','box(mid-277,bottom-50,657,1,LINE)')
s=s.replace('  glyph(OFFERS[i],x+5,143,hue,1.12)\n  label(tile_box.position.x+5,135,str(i+1),13,IVORY,bold)','''  art.icon(self,Rect2(x-18,122,36,36),44+i,Color.WHITE if ready or owned else FAINT)
  box(tile_box.position.x+1,120,16,18,BASE)
  label(tile_box.position.x+5,134,str(i+1),13,IVORY,bold)''')
s=s.replace('    glyph(OFFERS[item],x+28,232,OFFER_COLORS[item],.84)','    art.icon(self,Rect2(x+13,217,30,30),44+item)')
s=s.replace(' frame(18,78,259,181)',' frame(18,78,259,139 if a.items.is_empty() else 181)').replace(' for i in 4:\n  var x=29+i*60',' for i in (0 if a.items.is_empty() else 4):\n  var x=29+i*60')
a=s.index(' var full=a.momentum')
b=s.index(' if a.frenzy>',a)
s=s[:a]+s[b:]
s=s.replace('box(18,y+76,259,26,INK)','box(18,y,259,26,INK)').replace('label(148,y+94,','label(148,y+18,')
a=s.index(' if focused(): return\n var renewal=')
b=s.index('var chat_top=',a)
s=s[:a]+'\n'+s[b:]
s=s.replace('  return Rect2(18,78,259,passive_y(hero)+72-78).has_point(p)','  return Rect2(18,78,259,139 if hero.items.is_empty() else 181).has_point(p) or (hero.points>0 and Rect2(18,270,259,72).has_point(p))')
s=s.replace('   label(left+211,bottom-65,"Q+"','   if a.momentum>0: bar(left,bottom-63,169,3,(a.expires-sim.clock)/W.WINDOW,GOLD)\n   label(left+211,bottom-65,"Q+"')
s=s.replace('Three hits empower Q. "+W.BONUS','Three hits empower Q for 6s. "+W.BONUS')
s=s.replace('   detail=S.TRAITS[race]+"   ·   "+S.PASSIVE_TEXT[race]','   detail=S.TRAITS[race]+"   ·   %d hits. "%hits+S.PASSIVE_TEXT[race]\n   if a.renew_at>sim.clock: detail+="   Ally heal in %.1fs."%(a.renew_at-sim.clock)')
s=s.replace('var royal_raid=r==3 and sim.Dragon.awake(sim) and game.focus.distance_to(sim.Dragon.DEN)<22. and game.world.in_sight(sim.Dragon.DEN)','var royal_raid=r==3 and sim.Dragon.awake(sim) and game.focus.distance_to(sim.Dragon.DEN)<22. and game.world.in_sight(sim.Dragon.DEN)')
s=s.replace('var routine=not f.ready and not at_den and not royal_raid and f.alarm<=sim.clock','var routine=not f.ready and not at_den and f.alarm<=sim.clock').replace('  var y=108\n  var strip','  var y=144 if royal_raid else 108\n  var strip')
p.write_text(s)
