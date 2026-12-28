from pathlib import Path
def patch(file,*pairs):
    p=Path(file)
    s=p.read_text()
    for a,b in pairs:
        assert a in s,a
        s=s.replace(a,b)
    p.write_text(s)
patch("surface_maps.gd",('"ashlar.png",','"ashlar.png","limestone.png",'))
patch("world.gd",('"res://art/surfaces/"+Surfaces.MAPS.blocks+"_nor_gl_1k.jpg"','"res://art/surfaces/limestone.png"'))
patch("enamel.gdshader",('blocks_nor_gl : repeat_enable,filter_linear_mipmap;', 'blocks_nor_gl : repeat_enable,filter_linear_mipmap_anisotropic;'),
('  bump=texture(blocks_nor_gl,map_uv).rg*2.-1.;','  bump=texture(cliff_nor_gl,map_uv).rg*2.-1.;'),
('  if(paving) rock=texture(blocks_diff,map_uv).rgb;', '''  if(paving){
   rock=texture(blocks_diff,map_uv).rgb;
   bump=texture(blocks_nor_gl,map_uv).rg*2.-1.;
  }'''),
('''   float crest=smoothstep(.22,.46,cut.g);
   rock=mix(cut*(1.07+.56*rock),rock,.19);
   bump*=.42;
   height+=.079*(crest-.5);''','''   // Linear XY normals and depth baked from the very same stone faces.
   // Fade the mortar at distance to avoid sparkling along thin joints.
   vec3 bed=texture(blocks_nor_gl,joint).rgb;
   float crest=smoothstep(.018,.32,bed.b);
   float close_view=1.-smoothstep(.008,.038,length(fwidth(joint)));
   float cavity=(1.-crest)*close_view;
   float salt=smoothstep(.54,.76,stain*.56+grain*.44);
   rock=mix(cut*(1.24+.32*rock),rock,.105);
   rock*=mix(vec3(1.),vec3(.86,.91,.79),salt);
   rock*=1.-.28*cavity;
   bump=(bed.rg*2.-1.)*(.58+.31*close_view);
   height+=.018*(bed.b-.5)*close_view;
   rough+=.11*cavity-.13*bed.b;'''))
patch("test_graphics.gd",('  check(stonework.get_width()', '''  var relief=world.kit.king0.surface_get_material(0).get_shader_parameter("blocks_nor_gl")
  check(relief.get_width()==(256 if level==0 else 1024),"Matching limestone relief follows quality")
  check(stonework.get_width()'''))
patch("ramparts.gd",(' band(center,3.66,1.03,4.98,1.03,STONE)', ''' # Battered foot, projecting string courses and a flared corbel table.
 # Stay within the existing buttresses. All four turrets share one draw.
 var granite=Color(.57,.52,.46,.4)
 band(center,-.24,1.57,.59,1.49,granite)
 band(center,.59,1.49,.83,1.34,STONE)
 band(center,.83,1.34,.96,1.34,granite)
 band(center,.96,1.34,1.03,1.24,STONE)
 band(center,1.03,1.24,3.18,1.21,STONE)
 band(center,3.18,1.21,3.31,1.39,granite)
 band(center,3.31,1.39,3.42,1.39,STONE)
 band(center,3.42,1.39,3.68,1.51,granite)
 band(center,3.68,1.51,3.89,1.51,STONE)
 band(center,3.89,1.51,4.06,1.34,STONE)
 band(center,4.06,1.34,4.16,1.34,granite)
 band(center,4.16,1.34,4.16,1.03,STONE)
 band(center,4.16,1.03,4.98,1.03,STONE)'''))
patch("wyrm.gdshader",('  c+=vec3(.43,.287,.15)*underside*(.43+.55*grain);','''  // Broken, burnished keratin wraps around the neck. A single broad
  // tint keeps the sternum and flank plates in the same value range.
  vec3 horn=vec3(.35,.222,.127)*(.61+.51*grain+.23*mottling);
  c=mix(c,horn,.48*underside);'''),
('  c+=pale*vec3(.281,.195,.103)*(.51+.68*grain+.14*folds);','''  float heat_band=smoothstep(1.34,3.57,p.y)*throat;
  c+=pale*vec3(.117,.083,.052)*(.51+.68*grain+.14*folds);
  glow+=vec3(.59,.097,.012)*heat_band*breath*pale*(.61-.38*folds);'''),
('  // Let front and back lighting', '''  // A travelling pressure wave lags behind the wrist. Deform all
  // matching bone and skin vertices together to keep the web closed.
  float slack=span*smoothstep(.47,3.7,trail)*(1.-settled);
  float billow=sin(beat*1.46-trail*1.73-span*3.8);
  VERTEX.y+=slack*(.142*billow-.18);
  VERTEX.z+=slack*(.094*billow+.076*sin(3.3*abs(local.x)+local.y));
  // Let front and back lighting'''))
patch('champion.gdshader',(' float metal=surface.b;', ''' // Reduce distant specular crawl on engraved edges. Work in UV
 // normal space so silhouette discontinuities do not flatten all metal.
 vec3 dx=dFdx(detail),dy=dFdy(detail);
 float variance=min(.18,(dot(dx,dx)+dot(dy,dy))*.43);
 float metal=surface.b;'''),(' NORMAL_MAP_DEPTH=.84;', ' NORMAL_MAP_DEPTH=.84-variance;'),('rough+.09*cavity','rough+.09*cavity+variance'),(' EMISSION=(sky_fill+', ''' vec3 world_normal=mat3(INV_VIEW_MATRIX)*bevel;
 float horizon=1.-abs(world_normal.y);
 vec3 wrap=vec3(.15,.186,.225)*horizon+vec3(.147,.093,.057)*max(0.,-world_normal.y);
 sky_fill+=paint*wrap*(1.-.74*metal);
 EMISSION=(sky_fill+'''))
patch('formation.gdshader',(' float step_angle=sin(INSTANCE_CUSTOM.x*TAU)*INSTANCE_CUSTOM.y;', ''' float cycle=INSTANCE_CUSTOM.x*TAU;
 float step_angle=sin(cycle)*INSTANCE_CUSTOM.y;'''),('  VERTEX.yz=pivot+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*(VERTEX.yz-pivot);','''  mat2 bend=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
  VERTEX.yz=pivot+bend*(VERTEX.yz-pivot);
  NORMAL.yz=bend*NORMAL.yz;
  float lift=max(0.,cos(cycle)*sign(leg)*(z<0.?-1.:1.));
  VERTEX.y+=.071*lift*INSTANCE_CUSTOM.y*(1.-smoothstep(.04,pivot.x,VERTEX.y));'''),('  VERTEX.y+=(.043*sin(INSTANCE_CUSTOM.x*TAU)*sin(INSTANCE_CUSTOM.x*TAU)-.025)*INSTANCE_CUSTOM.y;', '''  float upper=smoothstep(.68,1.64,VERTEX.y);
  float sway=sin(cycle-.48)*INSTANCE_CUSTOM.y;
  VERTEX.x+=upper*.033*sway;
  VERTEX.y+=(.043*sin(cycle)*sin(cycle)-.025)*INSTANCE_CUSTOM.y;'''))
patch("world.gd",('    var autumn=b.id%5<2','''    # Coherent stands of trees, with a few younger trees at each edge.
    # Sample once per model. Keep species stable across detail changes.
    var stand=sin(b.p.x*.164+b.p.y*.097)+cos(b.p.y*.248-b.p.x*.051)
    var autumn=stand+.16*(b.id%5)>.89'''),
('    if b.id%4==1 or (absf(b.p.y)>26. and b.id%2==0): model_key="spruce"+str(b.id%3)','''    var conifer=cos(.129*b.p.x-.195*b.p.y)+sin(.085*b.p.y+.119*b.p.x)
    if conifer+.23*(b.id%4)>(.59 if absf(b.p.y)>26. else 1.1): model_key="spruce"+str(b.id%3)
    var russet=model_key in ["maple2","copper2"]
    node.set_meta("distant_tree","young_fir" if model_key.begins_with("spruce") else ("autumn2" if russet else "grove2"))
    var height=.94+.13*sin(b.p.x*.27-b.p.y*.11)+.044*(b.id%4)
    node.set_meta("growth",Vector3(1.,height,1.)*(.79+.065*(b.id%7)))'''),
('int(b.id%5<2 and not model_key.begins_with("spruce"))','int(russet)'),
('''   if far:
    if key.begins_with("spruce"): key="young_fir"
    else: key="autumn2" if b.id%5<2 else "grove2"''','''   if far: key=n.get_meta("distant_tree")'''),
('   target_scale*=.79+.065*(b.id%7)','   target_scale*=n.get_meta("growth")'))
patch("meadow.gdshader",(' float shoulder=smoothstep(-.30,.27,dist+.59*(fine-.5));',''' // Ragged encroachment of turf varies with drainage. Preserve the road
 // centre from overhead while breaking up the border in low views.
 float intrusion=(split-.5)*.76+(fine-.5)*.61+(dust-.5)*.23;
 float shoulder=smoothstep(-.62,.57,dist+intrusion);
 float verge_band=4.*shoulder*(1.-shoulder);
 shoulder=mix(shoulder,smoothstep(.26,.69,.5+intrusion),.44*verge_band);
 fork=clamp(fork+fork*(1.-fork)*intrusion*1.86,0.,1.);'''),
(' float damp_track=track*fork*wet_soil;',''' float damp_track=track*fork*wet_soil*(1.-yard_cover);
 float churn=smoothstep(.24,.66,.64*grain+.36*split);
 float puddle=smoothstep(.25,.58,damp_track*(.55+churn));
 land*=1.-.24*puddle;
 land=mix(land,shingle*.86,verge_band*churn*.26*(1.-yard_cover));'''),
(' slope=mix(slope,dirt_n*.33,basin);',''' slope=mix(slope,dirt_n*.33,basin);
 slope*=1.-puddle*.87;'''),
(' EMISSION=wet*(stream*.06+fresnel*sky);',''' EMISSION=wet*(stream*.06+fresnel*sky)+vec3(.47,.58,.68)*puddle*fresnel*.56*(1.-wet);'''),
(' ROUGHNESS=mix(.94-.28*damp_track-.10*strand,.29,wet);',' ROUGHNESS=mix(.94-.28*damp_track-.10*strand-.38*puddle,.29,wet);'))
patch('water.gdshader',('  float focus=mix','''  // Refraction shifts the bed under ripples while the intertidal
  // rocks stay anchored to the same coastline as the beach shader.
  vec2 bed=p+up.xz*min(3.,depth)*.52;
  float pebble=texture(noise_map,bed*.37).r;
  float reef=smoothstep(.41,.68,pebble*.63+floor_noise*.37);
  float shelf=mu*(1.-smoothstep(.5,6.7,depth));
  vec3 sand=mix(vec3(.65,.573,.406),vec3(.139,.23,.181),reef);
  body=mix(body,sand*(.76+.42*pebble),.69*shelf);
  float wash=depth+.45*(pebble-.5)+.26*sin(TIME*1.69+detail*2.2);
  foam+=.58*(1.-smoothstep(.025,.31,abs(wash-.36)))*(.28+.72*lace);
  float focus=mix'''))
patch('arc.gdshader',('  c=dye*(.49+.42*hide+.7*light+.085*grain)*wear;', '''  // Burnished ridges and dark creases in the glove catch the sky
  // as the wrist turns, with a flat fallback for compact materials.
  float crease=detailed?smoothstep(.24,.76,texture_set.a):.5;
  c=dye*(.43+.42*hide+.7*light+.085*grain+.15*crease)*wear;
  c+=vec3(.14,.125,.104)*pow(1.-clamp(abs(dot(n,VIEW)),0.,1.),3.)*(.4+.6*crease);'''))
