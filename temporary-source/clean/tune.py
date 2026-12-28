from pathlib import Path
p=Path('tactical_map.gd');s=p.read_text().replace('  scale=118./EXTENT.y','  # Binary fraction keeps projected metre coordinates reversible at the screen edge.\n  scale=9./64.')
i=s.index('  if b.rich:\n   disc(p,12*s');j=s.index('  if assigned.has(b.id): ring',i)
s=s[:i]+'''  if not expanded and hud.focused():
   disc(p,3.,INK)
   if empty: ring(p,2.,MUTED,1.)
   elif b.rich: hud.diamond(p.x,p.y,2.5,RESOURCE_COLORS[i])
   else: disc(p,1.6,RESOURCE_COLORS[i])
   if b.rich and b.claim_end>sim.clock: ring(p,3.6,hud.TEAMS[b.owner],1.4)
  else:
'''+''.join(' '+l for l in s[i:j].splitlines(True))+s[j:]
p.write_text(s)
p=Path('test_map.gd');s=p.read_text().replace(' mouse(Vector2(60,131),1)',''' mouse(g.hud.Field.SHOP.get_center(),1)
 var ui=g.hud.Build
 var origin=ui.bounds(g.hud).position
 mouse(origin+ui.tile(6).get_center(),1)''').replace(' key(KEY_K)\n var ui=g.hud.Build\n var origin=ui.bounds(g.hud).position',' check(g.build_open,"Shop remains open to train skills")').replace('and g.sim.u[0].items[1]=="Striders"','and g.sim.u[0].items.size()==2 and g.sim.u[0].items[1]=="Striders"');p.write_text(s)
p=Path("field_hud.gd");s=p.read_text().replace(' for i in 2:\n  var color',' var integrity=[h.palace_health(sim,0),h.palace_health(sim,1)]\n for i in 2:\n  var color').replace('  h.atlas.castle(Vector2(mid+(-87 if i==0 else 87),29),color,.68)','''  var badge=Vector2(mid+(-87 if i==0 else 87),29)
  if sim.king_alive(i): h.atlas.castle(badge,color,.68)
  else: h.glyph("clear",badge.x,badge.y,color,.72)
  if a.t==i: h.diamond(badge.x,score.end.y,3,h.GOLD)''').replace('37,5,h.palace_health(sim,i)','37,5,integrity[i]').replace('100*h.palace_health(sim,0),100*h.palace_health(sim,1)','100*integrity[0],100*integrity[1]')
s=s.replace(' h.label(x+10,y+25,state,13',' h.label(x+10,y+25,state,11 if state.length()>11 else 13')
s=s.replace(' if a.loading>0 or a.drawing>0:', ''' h.ShooterHUD.context_hint(h,a,i,bomb,h.size.y-98)
 if a.loading>0 or a.drawing>0:''')
p.write_text(s)
p=Path('shooter_hud.gd');s=p.read_text();i=s.index(' var hint_text=""');j=s.index(' var power=',i);k=s.index('static func guide',j);s=s[:i]+' context_hint(h,a,index,bomb,y)\n'+s[j:k]+'static func context_hint(h,a,index,bomb,y):\n'+s[i:j]+'\n'+s[k:];p.write_text(s)
