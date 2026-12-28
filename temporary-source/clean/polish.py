from pathlib import Path
p=Path("test_map.gd");s=p.read_text().replace(' check(g.build_open and g.sim.u[0].ranks[0]==1 and g.sim.u[0].items.size()==2 and g.sim.u[0].items[1]=="Striders" and g.sim.u[0].forged==2,"Train, purchase and forge through the build panel")',''' var warrior=g.sim.u[0]
 check(g.build_open and warrior.ranks[0]==1 and warrior.items.size()==2 and warrior.items[1]=="Striders" and warrior.forged==2,"Train, purchase and forge through the build panel")''');p.write_text(s)
p=Path('ability_symbols.gd');s=p.read_text().replace(' 7:["ffbb57"', ''' 4:["ff8859","M24 4L28 15L39 9L35 21L45 26L33 30L36 42L24 35L12 42L15 30L3 26L13 21L9 9L20 15Z","M24 17V31M17 24H31"],
 5:["ffe398","M24 3L28 20L44 24L28 28L24 45L20 28L4 24L20 20Z","M8 8L15 15M33 33L40 40M40 8L33 15M15 33L8 40"],
 6:["74d8ff","M24 5A19 19 0 1 1 23.9 5M24 11A13 13 0 1 0 24.1 11","M24 3V17M24 31V45M3 24H17M31 24H45"],
 7:["ffbb57"''');p.write_text(s)
p=Path('test_menu.gd');p.write_text(p.read_text().replace('    if not shared: check(art.symbols.TILES.has(id)','    check(art.symbols.TILES.has(id)'))
p=Path('field_hud.gd');s=p.read_text().replace(' h.art.icon(h,Rect2(144,y+2,36,36),h.art.skill_id(a.role,a.lineage,3))',''' var power=Rect2(144,y+2,36,36)
 h.art.icon(h,power,h.art.skill_id(a.role,a.lineage,3),h.FAINT if a.cd[3]>0 else Color.WHITE)
 h.explain(power,"E   "+h.S.POWERS[a.lineage],h.S.ACTIVE_TEXT[a.lineage])
 h.explain(Rect2(16,y,122,40),"%d / %d HP"%[ceili(a.hp),a.cap],h.S.TRAITS[a.lineage]+"   ·   "+h.S.PASSIVE_TEXT[a.lineage])''').replace(' var state=h.S.NAMES[i]',''' h.explain(Rect2(x,y,169,40),h.S.NAMES[i],"1–9   Equip     Q   Swap     R   Reload     K   Armory")
 var state=h.S.NAMES[i]''')
s=s.replace('  h.glyph("guard",x+8,y+44,h.GOLD,.65)','  h.glyph("guard" if h.W.front(a) else "march",x+8,y+44,h.GOLD,.65)')
s=s.replace(' h.explain(court,"Locate',' if a.hp<a.cap: h.bar(court.position.x,court.position.y,44,3,a.hp/a.cap,h.TEAMS[1])\n h.explain(court,"Locate')
p.write_text(s)
p=Path('hud.gd');s=p.read_text().replace('  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT)','  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT) and (j!=0 or Z.Arcana.human(a))')
s=s.replace(' if not focused(): label(row.position.x+6',' if focused() and not locked: glyph("plus",row.end.x-6,row.position.y+7,GOLD if enough else FAINT,.44)\n elif not focused(): label(row.position.x+6')
s=s.replace('const ECONOMY=Rect2(18,78,259,124)\n\n','const ECONOMY=Rect2(18,78,259,124)\n')
s=s.replace('var compact=true\nvar art','var compact=true\nvar art').replace('var art=preload("res://hud_art.gd").new()\n\n','var art=preload("res://hud_art.gd").new()\n')
p.write_text(s)
p=Path('hud_art.gd');s=p.read_text().replace(' if wizard and not h.focused():',' if wizard and not h.focused() and (j!=0 or h.Z.Arcana.human(a)):').replace(' if shifted: return timing+', ' if j==0 and not h.Z.Arcana.human(mage): other="Shift + Q   Center on yourself"\n if shifted: return timing+');p.write_text(s)
p=Path('hud_icons.gd');s=p.read_text().replace(' "guard":[',' "plus":[[-10,0,10,0],[0,-10,0,10]],\n "guard":[');p.write_text(s)
