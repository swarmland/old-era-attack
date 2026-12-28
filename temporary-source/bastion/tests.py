from pathlib import Path
p=Path('test_graphics.gd')
s=p.read_text()
s=s.replace(' var state=hash([m.u,m.banks,m.strikes,m.clock])',''' var spring=m.u.values().filter(func(site):return site.k=="water")[0]
 var towers=m.u.values().filter(func(unit):return unit.k=="tower" and unit.t==0)
 var state=hash([m.u,m.banks,m.strikes,m.clock])''',1)
s=s.replace('  var fx=world.impacts','''  var plants=world.models[spring.id].get_node("Rushes")
  check(not plants.visible and plants.mesh==world.kit.spring_bank,"Wide zoom omits spring plants")
  var deck=world.models[towers[0].id].get_node("Parapet")
  check(deck.mesh==world.tower_art.crowns[0] and deck.mesh.get_surface_count()==1,"One inexpensive tower crown at strategic zoom")
  var fx=world.impacts''',1)
i=s.index(' var spring=m.u.values()')
j=s.index(' for level in [3,0,1,2,3]:',i)
s=s[:j]+''' g.zoom=23
 g.focus=towers[0].p
 g.camera(.016)
 g.set_graphics(3)
 world.render(m,g.me,.016)
 var crowns=world.tower_art.crowns
 check(crowns.size()==2 and crowns[0].get_faces().size()*3<crowns[1].get_faces().size(),"Distant watchtowers drop over two thirds of crown triangles")
 for tower in towers:
  var base=world.models[tower.id]
  check(base.get_node("Parapet").mesh==crowns[1],"Near watchtowers share detailed stonework")
  check(is_equal_approx(base.get_node("Sentry").position.y*base.scale.y,m.Garrison.deck(tower)),"Sentry remains aligned with deck")
 var mask=turf.paint.get_shader_parameter("surface").get_image()
 var center=Vector2i(spring.p)+m.Vale.Isles.HALF
 check(mask.get_pixelv(center).r==0. and m.Vale.Isles.surface.get_pixelv(center).r>0.,"Grass exclusion preserves spring navigation")
 check(world.models[spring.id].get_node("Rushes").visible,"Near springs display reeds at high detail")
 g.zoom=45
 g.focus=p
 g.camera(.016)
'''+s[j:]
p.write_text(s)
