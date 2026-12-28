from pathlib import Path
p=Path('pasture.gd')
s=p.read_text().replace('func exclude_springs(sites):','static func grass_mask(sites):').replace(' paint.get_shader_parameter("surface").update(mask)',' return mask\n\nfunc exclude_springs(sites):\n paint.get_shader_parameter("surface").update(grass_mask(sites))')
p.write_text(s)
p=Path('test_graphics.gd')
s=p.read_text().replace('unit.k=="tower" and unit.t==0','unit.k=="tower" and unit.t==0 and unit.p.distance_to(m.u[3].p)<30.').replace('var mask=turf.paint.get_shader_parameter("surface").get_image()','var mask=turf.grass_mask(world.water_sites)')
s=s.replace(' g.zoom=45\n g.focus=p\n g.camera(.016)\n for level',''' g.zoom=45
 g.camera(.016)
 world.render(m,g.me,.016)
 var deck=world.models[towers[0].id].get_node("Parapet")
 check(deck.mesh==crowns[0] and deck.mesh.get_surface_count()==1,"One inexpensive tower crown at strategic zoom")
 g.focus=p
 g.camera(.016)
 for level''')
s=s.replace('  var deck=world.models[towers[0].id].get_node("Parapet")\n  check(deck.mesh==world.tower_art.crowns[0] and deck.mesh.get_surface_count()==1,"One inexpensive tower crown at strategic zoom")\n','')
p.write_text(s)
p=Path('enamel.gdshader')
s=p.read_text().replace('q*.38+vec2(.047,.063)*TIME','q*.127+vec2(.021,.029)*TIME').replace('q.yx*.63+vec2(-.057,.04)*TIME','q.yx*.21+vec2(-.028,.021)*TIME').replace('height=dot(flow,vec2(.026,.019))+.0024*rings;', 'height=dot(flow,vec2(.014,.009))+.0036*rings;').replace('vec3(.035,.292,.322)','vec3(.04,.37,.39)').replace('bed*vec3(.71,1.19,.91)','bed*vec3(.92,1.32,1.09)').replace('EMISSION=light*(.19+.56*rim)+base*.32;','EMISSION=light*(.24+.54*rim)+base*.41;')
p.write_text(s)
