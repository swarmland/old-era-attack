p='hud.gd'
s=open('.tmp/ui/'+p).read()
s=s[:s.index('func town_panel')]+open('.tmp/ui/town').read()+s[s.index('func sidebar_click'):]
s=s.replace('  if Rect2(size.x-346,410,314,45).has_point(p): game.placement=20+game.sim.Pop.FIELD','  if village_action(0).has_point(p): game.placement=20+game.sim.Pop.FIELD\n  if village_action(1).has_point(p): game.toggle_water()')
i=s.index(' var offset=212')
j=s.index(' var action="B   Recall"',i)
s=s[:i]+''' # Allocate the right rail from the top down. Active rallies outrank
 # transient kill events. Reserve room for recent chat and the voice bar.
 var y=478 if a.role==3 else 264
 var chat=game.comms
 var end=size.y-182-(80 if chat.entry.visible else 34)-34
 if not chat.history.is_empty() and (chat.entry.visible or game.elapsed-chat.history.back().time<=8): end-=64
 for caller in sim.rallies[a.t]:
  var order=sim.rallies[a.t][caller]
  if order.ends<=sim.clock or y+30>end: continue
  var who="You" if caller==a.id else NAMES[caller%4]
  var helper="Team" if order.helper<0 else NAMES[order.helper%4]
  var text="%s   ›   %s   ·   %dm   ·   %ds"%[who,helper,roundi(a.p.distance_to(order.p)),ceili(order.ends-sim.clock)]
  box(size.x-358,y,338,30,INK)
  label(size.x-346,y+20,"Rally   "+text,15,GOLD if caller==a.id else TEAMS[a.t],bold)
  y+=32
 for event in sim.feed:
  if y+30>end: break
  box(size.x-358,y,338,30,Color("071824dc"))
  box(size.x-358,y,4,30,TEAMS[event[1]])
  label(size.x-345,y+20,event[0],14,TEAMS[event[1]],bold)
  y+=34
 chat_top=y
'''+s[j:]
s=s.replace(' var x=mid-176',' var x=mid-246').replace('  frame(x,94,352,46)','  frame(x,94,492,46)\n  gradient(Rect2(x+1,95,490,44),Color(c,.15),Color(c,0.),true)').replace('  label(x+264,121,state,15,c,bold,true)','  label(x+374,121,state,15,c,bold,true)').replace('bar(x+5,133,342,4','bar(x+5,133,482,4')
s=s.replace('  frame(mid-231,94,462,46)','  frame(x,94,492,46)').replace('  label(mid-214,119','  label(mid-232,119').replace('bar(mid-215,127,430,7','bar(mid-232,127,464,7')
s=s.replace(' frame(mid-246,146,492,36)',' frame(mid-246,140,492,42)\n gradient(Rect2(mid-245,141,490,39),Color(colour,.12),Color(colour,0.),true)').replace(' label(mid-232,169',' label(mid-232,166').replace(' label(mid+72,169',' label(mid+72,166')
s=s.replace(' if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:\n  var cursor',' if r==3 and not atlas.expanded and game.placement<0 and a.hp>0:\n  var cursor').replace('  if cursor.x>280 and cursor.y<bottom-138','  if not Rect2(size.x-358,263,338,205).has_point(cursor) and cursor.x>280 and cursor.y<bottom-138')
open(p,'w').write(s)
