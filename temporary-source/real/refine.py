exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('summit.gdshader',('uniform float radius;', '''uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform float radius;'''),(' vec3 ice=vec3(.78,.83,.86)*(.79+.38*rock.g);',''' // Shattered seams break across projection axes. The worn apron
 // blends into the meadow before reaching the gameplay perimeter.
 float rubble=texture(noise_map,local.xz*.19+vec2(.53,.71)).r;
 float grit=texture(noise_map,local.xz*.78).r;
 float strata=texture(noise_map,vec2((local.x+local.z)*.084,local.y*.47+local.x*.076)).r;
 float joint=smoothstep(.12,.56,abs(strata-.48)+.32*rock.g);
 rock*=mix(vec3(.48,.42,.39),vec3(1.44,1.33,1.15),joint);
 snow*=smoothstep(.18,.61,rubble+.62*(grit-.5));
 moss=max(moss,smoothstep(.64,1.,r+.41*(rubble-.5)+.24*(grit-.5)));
 vec3 ice=vec3(.78,.83,.86)*(.79+.38*rock.g);'''),(' EMISSION=vec3(1.,.39,.04)*(1.-smoothstep(.0,.048,abs(r-.935)))*.62;', ''' float fissure=1.-smoothstep(.002,.022,abs(r-.932+.053*(rubble-.5)+.021*(grit-.5)));
 EMISSION=vec3(1.,.47,.12)*fissure*(.17+.49*smoothstep(.24,.68,rubble));'''))
edit('arcana_art.gd',('   mat.set_shader_parameter("radius",A.RANGE)','   mat.set_shader_parameter("noise_map",world.plinth_grain)\n   mat.set_shader_parameter("radius",A.RANGE)'))
edit('sky_light.gdshaderinc',('  float air=.225+.59*(1.-smoothstep(.0,.075,elevation));','''  float air=.37+.54*(1.-smoothstep(.0,.168,elevation));'''))
edit('troop_contact.gdshader',(' .51*body' if False else 'ALPHA=.51*body+.32*contact;', 'ALPHA=.62*body+.35*contact;'))
edit('citadel.gdshaderinc',(' land=mix(land,yard,smoothstep(.2,.78,edge));',''' // Uneven wear along the wall and gate interrupts the paving grid.
 vec2 wash=vec2(sin(p.x*.86+p.y*.39),sin(p.y*1.32-p.x*.21));
 float damp=smoothstep(.12,.89,.5+.19*(wash.x+wash.y)-.63*fleck);
 float moss=smoothstep(.39,.72,damp-.1*edge-1.3*fleck);
 yard=mix(yard,yard*vec3(.48,.62,.44),moss*.67);
 yard*=1.-.24*damp*(1.-smoothstep(.3,5.1,wall));
 land=mix(land,yard,smoothstep(.2,.78,edge));'''))
edit('hud.gd',('   draw_arc(center,radius,0,TAU,32,Color(INK,.8*fade),5,true)','''   if r==Roster.KING and game.marker_label in ["Move","March"] and not game.squad_ui.ids.is_empty():
    var origin=Vector2.ZERO
    var alive=0
    for id in game.squad_ui.ids:
     var member=sim.u.get(id)
     if member and member.t==a.t and member.hp>0:
      origin+=member.p
      alive+=1
    if alive>0:
     var start=cam.unproject_position(game.world.pos(origin/alive))
     if start.distance_to(center)>radius+28.:
      var axis=start.direction_to(center)
      var end=center-axis*(radius+6.)
      draw_dashed_line(start,end,Color(INK,.7*fade),4.,9.)
      draw_dashed_line(start,end,Color(GOLD,.86*fade),2.,9.)
   draw_arc(center,radius,0,TAU,32,Color(INK,.8*fade),5,true)'''))
