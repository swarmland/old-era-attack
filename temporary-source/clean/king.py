from pathlib import Path
import re
def read(p):return Path(p+'.gd').read_text()
def save(p,s):Path(p+'.gd').write_text(s)
s=read('hud')
s=re.sub(r'( if game.me>=0 and game.player_role==Roster.\w+:) (if focused\(\): return .*)\n (return .*)',r'\1 \3\n \2',s)
save('hud',s)
s=read("hud_icons").replace(' "lock":[',''' "guard":[[-9,-7,0,-11,9,-7,8,3,0,11,-8,3,-9,-7],[0,-10,0,10]],
 "pick":[[-9,10,6,-7],[-6,-7,1,-9,7,-7,10,-1,10,4]],
 "hold":[[-5,-9,-5,9],[5,-9,5,9]],
 "march":[[-10,-8,-1,0,-10,8],[0,-8,9,0,0,8]],
 "cycle":[[-10,-1,-7,-7,0,-10,9,-5],[9,-10,9,-4,3,-4],[10,1,7,7,0,10,-9,5],[-9,10,-9,4,-3,4]],
 "settle":[[-11,-1,-2,-10,7,-1],[-8,-3,-8,9,0,9],[6,1,6,10],[2,5,10,5]],
 "clear":[[-8,-8,8,8],[8,-8,-8,8]],
 "lock":[''')
save('hud_icons',s)
s=read('king_hud')
worker='Rect2(h.army_bounds().position+Vector2(293,6),Vector2(100,26))'
s=s.replace(worker,'worker_box(h)').replace('static func command_panel','''static func worker_box(h):
 if h.focused(): return Rect2(h.army_bounds().position,Vector2(36,40))
 return '''+worker+'''

static func command_panel''')
i=s.index(' h.label(x+14');j=s.index(' h.explain(workers',i)
s=s[:i]+''' var workers=worker_box(h)
 if h.focused():
  h.glyph("villager",x+18,y+20,h.GOLD,.88)
 else:
'''+''.join(' '+l for l in s[i:j].splitlines(True) if 'var workers=' not in l)+s[j:]
for start,end,compact in [('  h.glyph(["flag"','  h.explain(r,K.GROUPS','''   h.glyph(["flag","soldier","archer","cavalry"][i],r.get_center().x,r.position.y+14,h.GOLD if selected else h.IVORY,.72)
   h.label(r.get_center().x,r.end.y-2,str(counts[i]),11,h.TEAMS[a.t],h.bold,true)'''),('  h.label(r.get_center().x,r.position.y+19','  h.explain(r,ORDER_NAMES','   h.Field.order(h,r,ORDER_NAMES[i],tint)')]:
 i=s.index(start);j=s.index(end,i)
 s=s[:i]+'  if h.focused():\n'+compact+'\n  else:\n'+''.join(' '+l for l in s[i:j].splitlines(True))+s[j:]
save('king_hud',s)
s=read('rts_controls').replace(' h.label(x,y+',' if not h.focused(): h.label(x,y+')
s=s.replace(' var labels=["Gather"', ''' if h.focused():
  var summary=Rect2(area.position,Vector2(190,40))
  h.label(x,y+25,"   ".join(names).left(20),14,h.GOLD,h.bold)
  h.explain(summary,"   ".join(names),task+"\\n"+detail)
 var labels=["Gather"''')
s=s.replace('  h.label(r.get_center().x,r.position.y+19','''  if h.focused():
   h.Field.order(h,r,labels[i],h.GOLD if h.hovered(r) else h.IVORY)
   h.explain(r,labels[i]+"   "+keys[i],"Apply to the selection.")
  else:
   h.label(r.get_center().x,r.position.y+19''').replace('  h.label(r.get_center().x,r.end.y-7','   h.label(r.get_center().x,r.end.y-7')
save('rts_controls',s)
