from pathlib import Path
def edit(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for old,new in pairs:
  assert old in s,old
  s=s.replace(old,new)
 p.write_text(s)
edit('hud_canvas',
 ('Color("a9bfc9")','Color("b6cbd5")'),
 (' label(x+16+inset,y+28,tip_title,17,GOLD,bold)',' label(x+16+inset,y+28,tip_title,fit(tip_title,title,20,width-32-inset),GOLD,title)'),
 ('func label(x,y,', '''func fit(text:String,font:Font,points:int,width:float) -> int:
 while points>12 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x>width:
  points-=1
 return points

func label(x,y,'''),
 (' label(x,y,text,15,BRASS,bold)',' label(x,y,text,16,GOLD,bold)'),
 ('text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+17','text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+17'),
 (' box(x,y,w*clampf(value,0,1),h,c)',''' var fill=w*clampf(value,0,1)
 if fill<=0: return
 if h<5: box(x,y,fill,h,c)
 else:
  gradient(Rect2(x,y,fill,h),c,c.darkened(.22))
  box(x,y,fill,1,Color(Color.WHITE,.25))'''),
 (''' draw_rect(rect.grow(2),Color("07132099"))
 draw_rect(rect,Color("091824ea"))
 draw_rect(rect,Color("b19b6888"),false,1)
 for dx in [0,w]:
  for dy in [0,h]: diamond(x+dx,y+dy,2,GOLD)''',''' draw_rect(Rect2(x-2,y+1,w+4,h+4),Color("02081066"))
 gradient(rect,Color("102534fa"),Color("06121ef7"))
 draw_rect(rect,Color("476071"),false,1)
 if h>=96 and w>=240:
  box(x+1,y+1,w-2,1,Color(BRASS,.48))
  for edge in [x,x+w]:
   box(edge if edge==x else edge-20,y,20,2,GOLD)
   diamond(edge,y+1,2.5,GOLD)'''),
 (''' box(x,y,24,22,Color("273845"))
 draw_rect(Rect2(x,y,24,22),Color("4b5c66"),false,1)
 label(x+12,y+16,key,11 if key=="Tab" else 15,c,bold,true)''',''' var rect=Rect2(x,y,24,22)
 gradient(rect,Color("304958"),Color("172935"))
 draw_rect(rect,Color("587383"),false,1)
 label(x+12,y+16,key,12 if key=="Tab" else 16,c,bold,true)'''))
edit('game',(' address.add_theme_stylebox_override("normal",entry)',' address.add_theme_font_override("font",hud.body)\n address.add_theme_stylebox_override("normal",entry)'),(' share_address.add_theme_stylebox_override',' share_address.add_theme_font_override("font",hud.body)\n share_address.add_theme_stylebox_override'))
edit('comms',(' entry.add_theme_font_size_override',' entry.add_theme_font_override("font",game.hud.body)\n entry.add_theme_font_size_override'))
edit('loadouts',('static func description(','''static func summary(role:int,race:int,index:int) -> String:
 if role==Roster.WARRIOR:
  return (Warrior.SHORT_FRONT if race in [0,3] else Warrior.SHORT_SHADE)[index]
 return description(role,race,index)

static func description('''))
edit('hud',
 (''' var fill = GOLD if id==6 else (Color("294354") if hover or selected else PANEL)
 box(x,y,w,h,fill.lightened(.1) if hover else fill)
 draw_rect(rect,GOLD if selected else Color("415465"),false,1)
 label(x+w/2,y+h/2+6,txt,17,INK if id==6 else (GOLD if selected else IVORY),bold,true)''',''' var primary=id==6
 var accent=TEAMS[1] if id==33 else GOLD
 var fill=GOLD if primary else (Color("253f50") if hover or selected else PANEL)
 gradient(rect,fill.lightened(.17 if hover else .06),fill.darkened(.07 if primary else .23))
 draw_rect(rect,accent if selected or hover or primary else Color("456073"),false,1)
 if selected: box(x+2,y+h-3,w-4,2,accent)
 var ink=INK if primary else (accent if selected or id==33 else IVORY)
 label(x+w/2,y+h/2+6,txt,fit(txt,bold,19 if primary else 17,w-14),ink,bold,true)'''),
 ('  var kit=W if r==0 else Z\n  var tips=kit.DETAILS[race] if r==2 else (W.SHORT_FRONT if race in [0,3] else W.SHORT_SHADE)','  var kit=W if r==0 else Z'),
 ('kit.SKILLS[race][j],tips[j],','kit.SKILLS[race][j],Loadouts.summary(r,race,j),'),
 ('''  label(left+37,row+17,Loadouts.skill(role,race,i),16,IVORY,bold)
  var text=Loadouts.description(role,race,i)
  var font_size=15
  while font_size>12 and body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>321: font_size-=1
  label(left+134,row+17,text,font_size,FAINT)''','''  var skill=Loadouts.skill(role,race,i)
  var summary=Loadouts.summary(role,race,i)
  label(left+37,row+5,skill,18,IVORY,title)
  label(left+37,row+23,summary,fit(summary,body,15,419),FAINT)
  art.icon(self,Rect2(left+420,row-6,32,32),art.skill_id(role,race,i))'''),
 ('fit(summary,body,15,419)','fit(summary,body,15,374)'),
 ('var row=y+171+43*i','var row=y+165+43*i'),
 ('   box(card.end.x-25,card.position.y,25,20,INK)\n   label(card.end.x-12,card.position.y+15,badge,16,GOLD if available else FAINT,bold,true)','''   if available: draw_rect(card,GOLD,false,1.5)
   box(card.end.x-20,card.position.y,20,18,GOLD if available else INK)
   label(card.end.x-10,card.position.y+14,badge,18 if available else 13,INK if available else FAINT,bold,true)'''),
 ('Production.display_name(item.kind),13,color','Production.display_name(item.kind),14,color'),
 ('row.position.y+14,key,11,tint','row.position.y+14,key,13,tint'),
 ('if locked: glyph("lock",row.end.x-6,row.position.y+7,FAINT,.56)','if locked: glyph("lock",row.end.x-9,row.position.y+9,FAINT,.63)'))
