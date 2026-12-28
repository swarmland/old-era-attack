p='world.gd'
s=open(p).read().replace(' for k in data:\n  var material',''' var surfaces=preload("res://surface_maps.gd")
 surfaces.bind_maps(enamel,["cliff","blocks","planks"])
 surfaces.bind_maps(canopy,["bark"])
 for k in data:
  var material''')
open(p,'w').write(s)
p='landscape.gd'
s=open(p).read().replace(' if path!="field":',' if path=="meadow": preload("res://surface_maps.gd").bind_maps(m,["turf","soil","pavers"])\n if path!="field":')
open(p,'w').write(s)
def prepare(p,keys):
    s=open(p).read()
    declarations=''.join('uniform sampler2D '+key+'_'+suffix+' : repeat_enable,filter_linear_mipmap_anisotropic;\n' for key in keys for suffix in ['diff','nor_gl'])
    return s.replace('uniform sampler2D noise_map',declarations+'uniform sampler2D noise_map')
p='meadow.gdshader'
s=prepare(p,['turf','soil','pavers'])
s=s[:s.index(' vec3 grass=')]+''' // Two orientations keep the tiling inconspicuous over a whole valley.
 vec2 turf_uv=p*.244;
 vec2 soil_uv=p*.285;
 vec2 street_uv=p*.211+(vec2(n,grain)-.5)*.012;
 vec3 turf=texture(turf_diff,turf_uv).rgb;
 vec3 grass=mix(turf,turf.gbr*.24+turf*.76,.36);
 grass*=mix(vec3(.74,.86,.73),vec3(1.37,1.31,1.13),smoothstep(.21,.82,n));
 vec3 stone=texture(pavers_diff,street_uv).rgb*vec3(1.19,1.1,.97);
 float paving=1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5)));
 vec3 earth=texture(soil_diff,soil_uv).rgb*vec3(1.28,1.12,.97);
''' +s[s.index(' // Flank trails'):]
s=s[:s.index(' float gravel=')]+''' float shoulder=smoothstep(-.30,.27,dist+.59*(fine-.5));
 float turf_weight=shoulder*(1.-fork);
 float stone_weight=(1.-shoulder)*paving;
 vec3 soil=earth*(.91+.21*split-.18*track*fork)+.084*(dust-.5);
 vec3 land=grass*turf_weight+stone*stone_weight+soil*(1.-turf_weight-stone_weight);
 land=mix(land,earth*vec3(.83,.89,.88),1.-smoothstep(2.25,3.04,shore));
''' +s[s.index(' float cloud='):]
s=s[:s.index(' // Reconstruct')]+''' // Map the OpenGL tangent frame to the horizontal game plane.
 vec2 grass_n=texture(turf_nor_gl,turf_uv).rg*2.-1.;
 vec2 dirt_n=texture(soil_nor_gl,soil_uv).rg*2.-1.;
 vec2 rock_n=texture(pavers_nor_gl,street_uv).rg*2.-1.;
 vec2 slope=(grass_n*turf_weight*.55+rock_n*stone_weight*.85+dirt_n*(1.-turf_weight-stone_weight)*.71)*vec2(-1.,1.);
''' +s[s.index(' vec2 waves='):]
open(p,'w').write(s)
p='enamel.gdshader'
s=prepare(p,['cliff','blocks','planks']).replace('varying vec3 local_pos;', 'varying vec3 local_pos;\nvarying vec3 axis;').replace(' local_pos=VERTEX;', ' local_pos=VERTEX;\n axis=NORMAL;')
s=s[:s.index(' if(kind==2.)')]+''' // Dominant-axis projection follows the model as it turns. Preserve the
 // orientation of the stone courses around both sides of a corner.
 vec3 n=abs(axis);
 vec2 map_uv=n.y>max(n.x,n.z)?p.xz:(n.x>n.z?p.zy:p.xy);
 map_uv*=vec2(1.,-1.);
 vec2 bump=vec2(0.);
 if(kind==2.){
  map_uv*=.31;
  vec3 rock=texture(blocks_diff,map_uv).rgb;
  bump=texture(blocks_nor_gl,map_uv).rg*2.-1.;
  base*=.32+1.59*rock;
  height*=.26;
 }else if(kind==0.){
  map_uv*=.41;
  base*=.37+1.55*texture(cliff_diff,map_uv).rgb;
  bump=texture(cliff_nor_gl,map_uv).rg*2.-1.;
  height*=.35;
''' +s[s.index('  float weather='):]
s=s.replace('  if(pool){','  if(pool){\n   bump=vec2(0.);')
s=s.replace(' NORMAL=relief(VERTEX,NORMAL,height);',''' if(wood){
  map_uv=map_uv.yx*.44;
  base*=.53+1.75*texture(planks_diff,map_uv).rgb;
  bump=texture(planks_nor_gl,map_uv).rg*2.-1.;
 }
 // Cotangent frame from screen derivatives gives the relief the right
 // orientation even on opposite faces and nonuniformly scaled scenery.
 vec3 du=cross(dFdy(VERTEX),NORMAL);
 vec3 dv=cross(NORMAL,dFdx(VERTEX));
 vec3 t=du*dFdx(map_uv.x)+dv*dFdy(map_uv.x);
 vec3 b=du*dFdx(map_uv.y)+dv*dFdy(map_uv.y);
 float inv=inversesqrt(max(1.e-12,max(dot(t,t),dot(b,b))));
 NORMAL=normalize(relief(VERTEX,NORMAL,height)+(t*bump.x-b*bump.y)*inv*.79);''')
open(p,'w').write(s)
p='canopy.gdshader'
s=prepare(p,['bark'])
s=s[:s.index('  vec2 uv=')]+'''  vec2 uv=vec2(point.x+point.z*.83,-point.y)*.59;
  vec3 wood=texture(bark_diff,uv).rgb;
  vec2 bump=texture(bark_nor_gl,uv).rg*2.-1.;
  vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
  NORMAL=normalize(NORMAL+.54*(bump.x*cross(up,NORMAL)+bump.y*up));
  ALBEDO=(wood*.76+c*.39)*(.58+.42*smoothstep(0.,1.,point.y));
'''+s[s.index(' }\n ROUGHNESS='):]
open(p,'w').write(s)
