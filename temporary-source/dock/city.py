from pathlib import Path
exec(Path('.tmp/dock/apply.py').read_text().split("change('hud'")[0])
change('city_report',('var opened=false:', 'var siege_open=false\nvar opened=false:'),('  if not value: investments.reset()','  if not value:\n   investments.reset()\n   siege_open=false'),
(' return Rect2(16 if h.focused() else 284,124,400,444)',''' var height=444
 if h.focused() and not investments.active: height=320 if siege_open else 244
 return Rect2(16 if h.focused() else 284,124,400,height)

func siege_button(h):
 return Rect2(panel(h).position+Vector2(12,158),Vector2(376,30))

func water_button(h):
 return Rect2(panel(h).position+Vector2(12,194),Vector2(376,40))'''),
(' if p.y<panel(h).position.y+32: opened=false',''' if h.focused():
  if siege_button(h).has_point(p):
   siege_open=not siege_open
   return true
  if not siege_open and water_button(h).has_point(p):
   g.toggle_water()
   return true
 if p.y<panel(h).position.y+32: opened=false'''),
(' if action(h).has_point(p):',' if (not h.focused() or siege_open) and action(h).has_point(p):'),
(' h.frame(x,y,400,444)\n h.box(x+2,y+2,396,440,h.BASE)',' h.frame(x,y,400,area.size.y)\n h.box(x+2,y+2,396,area.size.y-4,h.BASE)'),
(' h.label(x+14,y+176,"Siege",16,h.GOLD,h.bold)',''' if h.focused():
  var toggle_rect=siege_button(h)
  h.draw_rect(toggle_rect,Color(SEA,.22 if h.hovered(toggle_rect) else .09))
  h.glyph("siege",x+28,y+173,SEA,.78)
  h.label(x+46,y+178,"Siege",14,SEA,h.bold)
  var status="Requirements  ›"
  if siege_open: status="Hide details  −"
  elif siege_step(sim,a.t).index==P.SIEGE: status="Train siege  ›"
  h.label(x+306,y+178,status,13,h.GOLD,h.bold,true)
  h.explain(toggle_rect,"Siege",P.price(sim,P.SIEGE)+"\\nShow readiness, required buildings and the next step.")
  if not siege_open:
   water_summary(h,sim,a)
   return
 else:
  h.label(x+14,y+176,"Siege",16,h.GOLD,h.bold)'''),
(' h.label(x+95,y+176,P.price(sim,P.SIEGE),14,h.IVORY,h.bold)',' if not h.focused(): h.label(x+95,y+176,P.price(sim,P.SIEGE),14,h.IVORY,h.bold)'),
(' population(h,sim,a,x,y)',''' if not h.focused(): population(h,sim,a,x,y)

func water_summary(h,sim,a):
 var r=water_button(h)
 var n=sim.Pop.census(sim,a.t)
 var cap=sim.Pop.capacity(sim,a.t)
 var town=sim.crowns[a.t].town
 var c=h.GOLD if n>=cap else SEA
 h.draw_rect(r,Color(SEA,.2 if h.hovered(r) else .06))
 var p=r.position
 h.glyph("villager",p.x+16,p.y+17,c,.76)
 h.label(p.x+34,p.y+22,"%d / %d"%[n,cap],14,c,h.bold)
 h.label(p.x+111,p.y+22,"%d staffed springs"%town.supplied,13,h.IVORY,h.bold)
 h.label(p.x+294,p.y+22,"Water map  ›",13,h.GOLD,h.bold,true)
 h.bar(p.x+6,p.y+33,364,3,float(n)/cap,c)
 h.explain(r,"Population   ·   L",growth(sim,a.t,n)+"\\nAssign two villagers per captured spring to raise the cap.")'''))
change('hud',('   city.opened=true','   city.opened=true\n   city.siege_open=true'))
change('test_king_ui',(' check(h.city.opened,"Locked siege opens checklist")',' check(h.city.opened and h.city.siege_open,"Locked siege opens checklist")'),
(' key(KEY_F2)\n mouse(h.city.action(h).get_center())',' key(KEY_F2)\n check(not h.city.siege_open and not h.city.contains(h,h.city.action(h).get_center()),"Closed checklist leaves the field usable")\n mouse(h.city.siege_button(h).get_center())\n mouse(h.city.action(h).get_center())'),
(' key(KEY_F2)\n mouse(h.city.action(h).get_center())',' key(KEY_F2)\n mouse(h.city.siege_button(h).get_center())\n mouse(h.city.action(h).get_center())'))
change('rts_hud',('static func selection_box(h,i):\n return Rect2(Vector2(h.size.x*.5-426+i*65,h.tools.top(h)-43),Vector2(62,38))','''static func selection_box(h,i):
 var count=members(h.game).size()
 return Rect2(Vector2(h.size.x*.5-6+(i-count)*65,h.tools.top(h)-43),Vector2(62,38))'''),
('h.size.x*.5-30+i*50','h.size.x*.5+6+i*50'))
change('king_tools',('  if active and i==ORDERS: g.squad_ui.clear()','  if active and i==ORDERS: g.squad_ui.locate(g)'),
('  h.explain(r,NAMES[i],HELP[i])','  var hint="Click to locate your selection. Esc clears it." if i==ORDERS and ui.ids.size() else HELP[i]\n  h.explain(r,NAMES[i],hint)'))
