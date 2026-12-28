from pathlib import Path
p=Path('rts_hud.gd')
s=p.read_text().replace('static func summary(h,names,task,detail):','''static func shared_order(units,ids):
 var first=units[ids[0]]
 var order=first.get("directive",{}).get("verb",-1)
 for id in ids:
  var unit=units[id]
  if unit.get("directive",{}).get("verb",-1)!=order or unit.job!=first.job:
   return -2
 return order

static func summary(h,names,task,detail):''')
a=s.index(' if detail.begins_with("Ctrl")')
b=s.index(' var combat=line',a)
s=s[:a]+''' var order=shared_order(h.game.sim.u,ui.ids)
 if order==-2: line="Mixed orders"
 elif detail.begins_with("Ctrl"): line="Right-click to order"
 elif detail.begins_with("Working"): line=detail.replace("Working   ·   ","")
'''+s[b:]
s=s.replace('task+"\\n"+detail+"\\nClick to locate the selection.")','task+"\\n"+line+"\\nClick to locate the selection.")\n return order')
p.write_text(s)
p=Path("rts_controls.gd")
s=p.read_text().replace(' if h.focused():\n  Display.summary(h,names,task,detail)',' var order=Display.summary(h,names,task,detail) if h.focused() else -1').replace('   var active=g.placement==[Cmd.GATHER if workers else Cmd.ADVANCE,-2,Cmd.FARM,NEW_TOWN,-2][i]', '''   var active=false
   if not town:
    if g.placement>=0:
     active=(i==0 and g.placement==(Cmd.GATHER if workers else Cmd.ADVANCE)) or (workers and ((i==2 and g.placement==Cmd.FARM) or (i==3 and g.placement==NEW_TOWN)))
    else:
     active=(i==0 and not workers and order==RTS.MARCH) or (i==1 and order==RTS.HOLD)''').replace('   var icon=Rect2(r.position','   if active: h.box(r.position.x+2,r.end.y-3,r.size.x-4,2,h.GOLD)\n   var icon=Rect2(r.position')
p.write_text(s)
p=Path("battle_hud.gd")
s=p.read_text().replace('  var end=left+Vector2(drain,3.)','''  # The final loss is the last visible health, not the excess damage
  # or any earlier, still fading segment of the bar.
  var amount="−%d"%ceili(actor.previous_hp)
  var ink=Color(h.INK,alpha)
  var baseline=anchor+Vector2(-h.bold.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x*.5,-4.)
  h.draw_string_outline(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17,5,ink)
  h.draw_string(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("ffd899",alpha))
  var end=left+Vector2(drain,3.)''').replace('Color("ffd899",alpha)','Color(Color("ffd899"),alpha)')
p.write_text(s)
p=Path('test_king_ui.gd')
s=p.read_text().replace(' var ticks=0',''' var bold
 var losses=[]
 func draw_string_outline(_font,_pos,_text,_alignment,_width,_size,_outline,_color): pass
 func draw_string(_font,_pos,text,_alignment,_width,_size,_color): losses.append(text)
 var ticks=0''').replace(' var probe=BarProbe.new()',' var probe=BarProbe.new()\n probe.bold=h.bold').replace(' check(probe.leaders==2',' check(probe.losses==["−55"],"Final loss excludes the previous damage trail")\n check(probe.leaders==2')
p.write_text(s)
