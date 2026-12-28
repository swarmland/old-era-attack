from pathlib import Path
exec(Path('.tmp/dock/apply.py').read_text().split("change('hud'")[0])
change('game',('var placement=-1','var placement=-1:\n set(value):\n  placement=value\n  if value>=0 and hud:\n   hud.tools.page=hud.tools.CLOSED\n   hud.city.opened=false'),(' if e.keycode in [KEY_R,KEY_Y,KEY_B,KEY_T,KEY_N,KEY_Q,KEY_E,KEY_F,KEY_G,KEY_H] or e.alt_pressed:', ' if e.keycode in [KEY_T,KEY_N,KEY_Q,KEY_E,KEY_F,KEY_G,KEY_H] or e.alt_pressed:'))
change('test_king_ui',(' mouse(first,1,false,true)',' mouse(cmd.group_box(h,0).get_center(),1,false,true)'),(' mouse(h.city.wall_button(h).get_center())',''' var tools=h.tools
 mouse(tools.tab(h,tools.TRAIN).get_center())
 check(tools.current(h)==tools.TRAIN and not tools.tile(h,tools.WALL).has_area(),"Train only shows recruits")
 mouse(tools.tab(h,tools.BUILD).get_center())
 check(tools.current(h)==tools.BUILD and not h.production_row(0).has_area(),"Switch tools without issuing an order")
 var wall=tools.tile(h,tools.WALL).get_center()
 key(KEY_ESCAPE)
 check(not h.king_panel_at(wall) and not g.options,"Escape releases the tray area before opening the menu")
 mouse(tools.tab(h,tools.BUILD).get_center())
 mouse(wall)'''))
change('test_map',(' mouse(g.hud.squad_box(1)',' var tools=g.hud.tools\n mouse(tools.tab(g.hud,tools.ORDERS).get_center(),1)\n mouse(g.hud.squad_box(1)'),(' mouse(g.hud.production_row(1)',' mouse(tools.tab(g.hud,tools.TRAIN).get_center(),1)\n mouse(g.hud.production_row(1)'),(' mouse(g.hud.order_box(0)',' mouse(tools.tab(g.hud,tools.ORDERS).get_center(),1)\n mouse(g.hud.order_box(0)'),(' mouse(g.hud.production_row(g.hud.Production.ARMORY)',' mouse(tools.tab(g.hud,tools.BUILD).get_center(),1)\n mouse(g.hud.production_row(g.hud.Production.ARMORY)'))
change('test_menu',(' check(g.hud.sidebar_click(g.hud.squad_box',' var tools=g.hud.tools\n check(tools.current(g.hud)==tools.CLOSED and not g.hud.city_bounds().has_area(),"King starts with trays folded")\n g.hud.sidebar_click(tools.tab(g.hud,tools.ORDERS).get_center(),3)\n check(g.hud.sidebar_click(g.hud.squad_box'),(' for j in g.hud.Production.CATALOG.size()+1:\n  check(g.hud.city_bounds().encloses(g.hud.production_row(j)),"Compact production tile fits")',''' for page in [tools.TRAIN,tools.BUILD]:
  g.hud.sidebar_click(tools.tab(g.hud,page).get_center(),3)
  for j in tools.items(g.hud):
   var tile=tools.tile(g.hud,j)
   check(tile.has_area() and g.hud.city_bounds().encloses(tile),"Compact production tile fits")
   for other in tools.items(g.hud):
    if other!=j: check(not tools.tile(g.hud,other).intersects(tile),"Each tool has its own target")'''))
