exec(open('.tmp/polish/update.py').read().split("edit('hud_canvas'")[0])
edit('field_hud',
 (' h.label(101,36,"+%d"%points if points else "K",12,h.TEAMS[0] if points else h.FAINT,h.bold,true)',''' h.keycap(86,20,"K")
 if points:
  h.draw_rect(SHOP,h.GOLD,false)
  h.draw_circle(Vector2(111,17),10,h.GOLD,true,-1,true)
  h.label(111,22,str(points),14,h.INK,h.bold,true)'''),
 ('h.label(48,36,str(a.gold),12 if a.gold>=10000 else 15','h.label(45,36,str(a.gold),h.fit(str(a.gold),h.bold,16,39)'),
 ('h.label(x+10,y+25,state,11 if state.length()>11 else 13,h.FAINT,h.bold)','h.label(x+10,y+25,state,h.fit(state,h.bold,15,78),h.FAINT,h.bold)'),
 ('h.label(x+126,y+26,ammo,17','h.label(x+126,y+26,ammo,h.fit(ammo,h.bold,20,74)'),
 ('h.label(133,70,"%d/%d"%[n,cap],13','h.label(133,70,"%d/%d"%[n,cap],15'),
 ('h.label(47,70,str(food),14','h.label(47,70,str(food),16'),
 ('h.label(c.x+15,c.y+20,str(a.level),13','h.label(c.x+15,c.y+20,str(a.level),15'),
 ('h.label(x+22,y+16,"%d"%ceili(a.hp),17','h.label(x+22,y+16,"%d"%ceili(a.hp),19'))
edit('build_hud',
 (' var area=bounds(h)\n var x=', ' h.can_hover=true\n h.tip_title=""\n var area=bounds(h)\n var x='),
 ('"Skills    /    Lv %d"%a.level,23,h.IVORY,h.bold','"Skills   ·   Level %d"%a.level,28,h.IVORY,h.title'),
 ('"Armory",23,h.IVORY,h.bold','"Armory",28,h.IVORY,h.title'),
 ('"Permanent   ·   %d / 4 equipped   ·   Bottom two rows are unique"%a.items.size(),14','"%d / 4 equipped    ·    Only the first row can stack."%a.items.size(),16'),
 ('"Learn a skill, upgrade a rank or boost a stat",15','"Learn a skill, upgrade a rank or boost a stat",16'),
 ('  h.gradient(rect,Color(ink,.22 if hover else (.12 if ready else .04)),h.BASE)','''  h.gradient(rect,h.PANEL.lightened(.075) if hover else h.PANEL,h.BASE)
  if ready: h.draw_rect(rect,Color(h.GOLD,.1 if hover else .04))'''),
 ('   h.label(left+78,top+28,h.KEYS[i]+"   "+Loadouts.skill(a.role,a.lineage,i),16,h.IVORY,h.bold)','''   var skill=Loadouts.skill(a.role,a.lineage,i)
   h.keycap(left+76,top+11,h.KEYS[i])
   h.label(left+108,top+28,skill,h.fit(skill,h.title,19,186),h.IVORY,h.title)
   h.explain(rect,skill,Loadouts.description(a.role,a.lineage,i))'''),
 ('"%.1fs   ·   −%d%% per upgrade"','"%.1fs cooldown   ·   −%d%% per rank"'),
 ('   h.label(left+355,top+29,status,16,ink,h.bold,true)','''   if ready: h.box(left+315,top+9,80,26,h.GOLD)
   h.label(left+355,top+28,status,16,h.INK if ready else ink,h.bold,true)'''),
 ('   h.label(mid,top+56,item+"   "+("✓" if n>=0 and item in a.items else str(cost)),14,ink,h.bold,true)\n   h.label(mid,top+78,detail,13,h.IVORY,h.body,true)','''   var owned=n>=0 and item in a.items
   var price="✓" if owned else str(cost)
   h.label(mid,top+57,item+"   "+price,16,h.TEAMS[0] if owned else ink,h.bold,true)
   h.label(mid,top+79,detail,h.fit(detail,h.body,15,142),h.IVORY,h.body,true)
   var reason="%d gold"%cost
   if owned: reason="Already equipped"
   elif a.items.size()==Cmd.ITEM_LIMIT: reason="All slots full"
   elif not ready: reason="Need %d more gold"%(cost-a.gold)
   h.explain(rect,item+"   ·   "+reason,detail)'''),
 (' h.label(x+900,y+531,"K    Close",14,h.FAINT)',' h.label(x+900,y+531,"K    Close",15,h.GOLD,h.bold)\n h.draw_tip()'))
edit('hud_art',('h.box(x+42,card.position.y,38,17,h.BASE)','h.box(x+1,card.position.y,38,17,h.BASE)'),('h.label(x+61,card.position.y+13,"Shift"','h.label(x+20,card.position.y+13,"Shift"'),('12 if h.focused() else 16','14 if h.focused() else 16'))
edit('king_tools',('NAMES[i],14,tint','NAMES[i],16,tint'),('key,11,h.GOLD','key,13,h.GOLD'),('name,13,h.IVORY','name,14,h.IVORY'))
edit('city_report',('"City   F2",14','"City   F2",16'),('"Locate units",16,h.IVORY,h.bold','"Locate units",19,h.IVORY,h.title'),('"Click again to cycle locations",12','"Click again to cycle locations",14'),('h.Guide.AGES[f.age],16,h.GOLD,h.bold','h.Guide.AGES[f.age],18,h.GOLD,h.title'))
edit('rts_hud',('14 if bank[i]<10000 else 11','16 if bank[i]<1000 else 13'),('p.y+20,str(n),11','p.y+20,str(n),13'))
edit('tutorial_hud',('var font=h.bold if i==1 else h.body','var font=h.title if i==1 else h.body'),('  var n=20 if i==1 else 16\n  while n>12 and font.get_string_size(card[i],HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>443: n-=1','  var n=h.fit(card[i],font,22 if i==1 else 16,443)'))
edit('welcome',('actions[i][0],18,h.IVORY,h.bold','actions[i][0],21,h.IVORY,h.title'),('ROLES[j][0],14','ROLES[j][0],15'))
edit('tactical_map',('  hud.box(key,top,25,23,Color("35434a"))\n  hud.label(key+12,top+17,"M",15,GOLD,hud.bold,true)','  hud.keycap(key,top,"M")'),('hud.label(key+32,top+17,"Close",14','hud.label(key+32,top+17,"Close",16'))
