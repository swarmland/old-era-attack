from pathlib import Path
p=Path("test_king_ui.gd")
s=p.read_text().replace('func _initialize(): run.call_deferred()', '''func check_bar_space(h):
 var probe=BarProbe.new()
 var label=Rect2(370.,286.,68.,46.)
 probe.hero_labels.append(label)
 var badge_clear=true
 var separated=true
 var visible=true
 for zoom in [16.,26.,42.,60.]:
  var width=h.BattleHUD.troop_width(zoom)
  for side in [-1.,1.]:
   probe.troop_bar_cells.clear()
   var source=label.get_center()+Vector2(side*16.,0.)
   var placed=h.BattleHUD.troop_bar_anchor(probe,source,width)
   badge_clear=badge_clear and not label.intersects(Rect2(placed-Vector2(width*.5,1.),Vector2(width,8.)))
   probe.troop_bar_cells.clear()
   var first=h.BattleHUD.troop_bar_anchor(probe,Vector2(200.,320.),width)
   var last=h.BattleHUD.troop_bar_anchor(probe,first+Vector2(side*2.,13.),width,true)
   separated=separated and absf(first.x-last.x)>=width
   for x in [width*.5+1.,probe.size.x-width*.5-1.]:
    probe.troop_bar_cells.clear()
    var edge=Vector2(x,326.)
    h.BattleHUD.troop_bar_anchor(probe,edge,width)
    var spot=h.BattleHUD.troop_bar_anchor(probe,edge,width,true)
    visible=visible and spot!=edge and spot.x>=width*.5 and spot.x<=probe.size.x-width*.5
 check(badge_clear,"Left and right troop bars clear hero badges across command zoom levels")
 check(separated,"Nearby fading bars separate from a live row across command zoom levels")
 check(visible,"A departing bar turns inward at both viewport edges")
 var display_units={1:{job=-1,directive={verb=g.RTS.MARCH}},2:{job=-1,directive={verb=g.RTS.MARCH}}}
 var Display=preload("res://rts_hud.gd")
 check(Display.shared_order(display_units,[1,2])==g.RTS.MARCH,"A shared march can highlight the order button")
 display_units[2].directive.verb=g.RTS.HOLD
 check(Display.shared_order(display_units,[1,2])==-2,"Mixed orders never highlight a single action")
 display_units[1].directive.verb=g.RTS.HOLD
 check(Display.shared_order(display_units,[1,2])==g.RTS.HOLD,"A shared hold replaces the previous order")

func _initialize(): run.call_deferred()''').replace(' check_final_bar(h)\n',' check_final_bar(h)\n check_bar_space(h)\n')
p.write_text(s)
