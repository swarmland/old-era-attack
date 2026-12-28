from pathlib import Path
def edit(f,a,b):
 p=Path(f)
 s=p.read_text()
 assert s.count(a)==1,(f,a)
 p.write_text(s.replace(a,b))
edit("world.gd"," var parts={}\n for tri in data[1]:",""" # Open the silhouette by varying the length and spread of each spray.
 # The two lower corners stay fixed to the twig. Every triangle that
 # shares a tip gets exactly the same position before normal generation.
 if k in ["tree","maple","grove","autumn","coppice","copper"]:
  for tri in data[1]:
   if tri[4]!=4 or tri[5]!=0 or tri[6]!=1 or tri[7]!=2: continue
   var base=int(tri[1])
   var root=(points[base]+points[base+1])*.5
   var tip=(points[base+2]+points[base+3])*.5
   var wing=(points[base+3]-points[base+2])*.5
   var seed=sin(base*2.39996)
   var growth=.88+.32*seed
   var bough=(tip-root)*growth
   var spread=.72+.17*cos(base*1.543)
   var reach=Vector3(root.x,0.,root.z).normalized()
   tip=root+bough+reach*(.067+.159*seed)-Vector3.UP*.096*growth*growth
   points[base+2]=tip-wing*spread
   points[base+3]=tip+wing*spread
 var parts={}
 for tri in data[1]:""")
edit("canopy.gdshader"," float near_cut=1.-smoothstep(14.,37.,-VERTEX.z);"," float near_cut=1.-smoothstep(14.,37.,-VERTEX.z);")
edit("canopy.gdshader","  if(cover<(simple_mask?.41:.36+.18*near_cut)) discard;","""  // Keep the small openings in the crown when the spray is minified.
  float cutoff=mix(.446,.56,near_cut);
  if(cover<(simple_mask?.41:cutoff)) discard;""")
edit("canopy.gdshader","  float scatter=(.123+.19*value+.48*pow(glow,4.))*(.35+.65*openness);","""  float scatter=(.178+.245*value+.51*pow(glow,4.))*(.38+.62*openness);
  // Filtered light reaches the margins of each spray even on the
  // underside, where neighbouring leaves block direct sunlight.
  float outer=smoothstep(.54,.98,UV.y+.33*(value-.5));
  scatter+=outer*openness*(.17+.14*veins);""")
edit("troop_contact.gdshader","vec2(.25,.31)","vec2(.31,.39)")
edit("troop_contact.gdshader"," float receive=1.-smoothstep(.12,.36,abs(offset.z));",""" // Account for the footprint of a pixel projected obliquely on rock.
 float margin=min(.09,fwidth(patch_world.y)*1.5);
 float receive=1.-smoothstep(.13+margin,.36+margin,abs(offset.z));""")
edit("troop_contact.gdshader"," float broad=mix(.48,.36,mounted)*body+.23*contact*(1.-mounted);",""" float kernel=body*body;
 float broad=mix(.34,.27,mounted)*body+mix(.26,.21,mounted)*kernel+.29*contact*(1.-mounted);""")
edit("troop_contact.gdshader","hoof*(.29*body+.37*body*body*body)","hoof*(.42*body+.47*kernel)")
edit("summit.gdshader"," vec3 p=local*.64;"," vec3 p=local*.255;")
edit("summit.gdshader"," vec3 n=normalize(axis+.68*relief);",""" // A second, shorter grain breaks up broad slabs without repeating
 // the large fissures or dragging them down the side of the hill.
 vec2 flake_uv=vec2(local.x+local.z*.42,local.z-local.x*.42)*.86;
 flake_uv.y+=local.y*.31;
 vec2 flake=texture(cliff_nor_gl,flake_uv).rg*2.-1.;
 vec3 grain_axis=normalize(vec3(axis.y,-axis.x,0.)+vec3(.0001));
 vec3 grain_normal=grain_axis*flake.x+cross(axis,grain_axis)*flake.y;
 vec3 n=normalize(axis+.92*relief+.28*grain_normal);""")
edit("summit.gdshader"," float bed=sin(3.4*local.y+local.z*.97-local.x*.68+6.4*strata+2.7*rubble);",""" float fissures=local.y+local.z*.41-local.x*.13+.35*strata+.13*rubble+.052*grit;
 float bed=sin(7.3*fissures);
 float cleft=1.-smoothstep(.018,.092,abs(fract(fissures*1.16)-.5));
 float crag=smoothstep(.045,.205,1.-axis.y);
 rock*=1.-.48*cleft*crag;
 n=normalize(n+vec3(.04,.24,.13)*crag*bed);""")
edit('lifted_ground.gdshaderinc',' float cut=max(road*breakup*.72,(1.-apron)*exposed);',''' // Quiet shelves retain the old turf. Continuous inclined faces use
 // the three-plane stone projection instead of the flat road sampler.
 float escarpment=smoothstep(.052,.173,grade+.042*(grain-.5));
 float cut=max(escarpment,max(road*breakup*.72,(1.-apron)*exposed));''')
edit('lifted_ground.gdshaderinc','vec3 torn=mix(soil*vec3(.85,.76,.63),cliff,max(cliff_weight,chips));','vec3 torn=mix(soil*vec3(.85,.76,.63),cliff,max(escarpment,max(cliff_weight,chips)));')
