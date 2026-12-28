from pathlib import Path
def patch(file,a,b):
 p=Path(file)
 s=p.read_text()
 assert s.count(a)==1,a
 p.write_text(s.replace(a,b))
patch("summit.gdshader"," if(fragmented){",''' // Exposed sediment runs through the entire uplift. Vary fracture
 // depth along each bed and collect loose chips on its lower lip.
 float bedding=local.y-.16*bed.x+.11*bed.y+.24*rubble+.12*strata+.048*grit;
 float course=fract(bedding*1.71);
 float crease=min(course,1.-course);
 float exposure=smoothstep(.039,.18,1.-hill.y)*smoothstep(.24,.64,rubble*.51+strata*.49);
 float joint=1.-smoothstep(.008,.095+.13*grit,crease);
 float dust=smoothstep(.4,.72,.47*grit+.29*rubble+.24*flecks+.18*(1.-course));
 float open_rock=(1.-paving)*(1.-.85*apron);
 vec3 scree_bed=gravel*vec3(1.18,1.08,.94);
 color=mix(color,scree_bed,open_rock*max(.58*exposure,.82*crown)*dust);
 color*=1.-.51*joint*exposure*open_rock;
 if(fragmented){''')
patch('summit.gdshader','  if(small_stone) color=mix(color,stone*(.49+.71*COLOR.r),.65+.29*proud);','''  // A broken ledge has a cool shaded seam, pale fresh fracture and
  // weathered top. Keep their contrast at the distance of a full unit.
  float lip=smoothstep(-.018,.068,chip_height);
  float side_face=1.-smoothstep(.35,.93,dot(axis,hill));
  float layers=1.-smoothstep(.01,.16,abs(fract(bedding*6.8)-.5));
  vec3 broken=stone*(.72+.74*COLOR.r)*(.83+.34*lip);
  broken*=1.-side_face*(.27+.45*layers);
  color=mix(color,broken,open_rock*(.36+.41*side_face));
  color*=mix(.56,1.,lip);
  if(small_stone){
   color=mix(color,mix(rock,gravel,.35)*(.39+1.23*COLOR.r),.88);
   color*=.42+.73*smoothstep(-.008,.034,chip_height);
  }''')
patch('formation.gd','return yaw+clampf(delta*blend,-4.6*dt,4.6*dt)','''var limit=dt*lerpf(3.35,4.6,smoothstep(.22,1.52,absf(delta)))
 return yaw+clampf(delta*blend,-limit,limit)''')
patch('champion.gd',' var spread=.072*settled',' var spread=.097*settled')
patch('champion.gd','lean+=.42*incline.y+.145*incline.length()', 'lean+=.57*incline.y+.205*incline.length()')
patch('champion.gd','  incline.x*=1.34','  incline.x*=1.59')
