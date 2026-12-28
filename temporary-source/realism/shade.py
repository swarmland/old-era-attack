from pathlib import Path
p=Path('world.gd')
s=Path('.tmp/realism/original/world.gd').read_text().replace('func surface_type(k,key):','''# Negative UV2.y selects a wardrobe swatch or a face atlas quadrant.
const WARDROBE={
 "757471":-1., "team":-2., "741f29":-2., "623a31":-3., "845035":-3.,
 "75818a":-4., "46526a":-4., "8ea5b6":-4., "576473":-4., "bc743a":-4., "ffb733":-4.,
 "bd8462":-5., "cf996f":-6., "a26b4d":-7., "79814f":-8.
}

func surface_type(k,key):
 if key in ["757471","75818a"]: return .8
 if k=="shooter" and WARDROBE.get(key,0.)<=-5.: return .97''').replace(' if neutral: variants=1',' if neutral: variants=1\n var playable=k in FIGHTERS or k in MAGES or k in ["king","shooter"]').replace('   for tri in faces:\n    for corner','   for tri in faces:\n    var channel=WARDROBE.get(tri[0],0.) if playable else float(k=="wheat")\n    for corner').replace('     var channel=float(k=="wheat")\n','').replace('(k=="dragon" or k in FIGHTERS or k in MAGES or k in ["king","shooter"])','(k=="dragon" or playable)').replace(' Surfaces.bind_maps(enamel,',' Surfaces.bind(enamel,"wardrobe","res://art/wardrobe/materials.png")\n Surfaces.bind(enamel,"portraits","res://art/wardrobe/faces.png")\n Surfaces.bind_maps(enamel,')
p.write_text(s)
p=Path('enamel.gdshader')
s=Path('.tmp/realism/original/enamel.gdshader').read_text().replace('uniform vec3 stride','''uniform sampler2D wardrobe : repeat_disable,filter_linear_mipmap;
uniform sampler2D portraits : repeat_disable,filter_linear_mipmap;
uniform vec3 stride''')
a=s.index(' // Bind-space')
b=s.index(' axis=NORMAL;',a)
s=s[:a]+''' local_pos=VERTEX;
 // Compress the lid geometry and its texture together around the eye line.
 if(UV2.y < -4.5){
  vec2 delta=vec2(abs(VERTEX.x)-.0381,VERTEX.y-1.6589);
  float cycle=mod(TIME+MODEL_MATRIX[3].x*.18,4.67);
  float blink=1.-smoothstep(.012,.108,abs(cycle-.54));
  float lid=(1.-smoothstep(.011,.026,abs(delta.y)))*(1.-smoothstep(.017,.033,abs(delta.x)))*smoothstep(.104,.121,VERTEX.z);
  VERTEX.y-=delta.y*blink*.91*lid;
  local_pos.y+=.019*blink*lid;
 }
'''+s[b:]
s=s.replace(' float rim=pow',''' // Project in bind space so cloth and metal follow the articulated joints.
 // Mirror within each tile and bound the mip footprint at quadrant borders.
 float swatch=-round(UV2.y);
 if(swatch>0. && swatch<5.){
  vec2 plane=n.y>max(n.x,n.z)?p.xz:(n.x>n.z?p.zy:p.xy);
  float scale=swatch==1.?5.2:(swatch==2.?2.05:3.5);
  vec2 coord=plane*scale;
  vec2 tile=vec2(mod(swatch-1.,2.),floor((swatch-1.)*.5));
  vec2 atlas=(tile+.046+.908*abs(fract(coord*.5)*2.-1.))*.5;
  float lod=clamp(log2(max(.001,length(fwidth(coord))*435.)),0.,5.);
  vec3 fabric=textureLod(wardrobe,atlas,lod).rgb;
  if(swatch==1.) base=fabric*.96;
  if(swatch==2.){
   float gild=smoothstep(.01,.41,fabric.r-fabric.b);
   base=mix(base*(.54+fabric.g*1.29),fabric*.96,gild*.84);
   metal=gild*.46;
  }
  if(swatch==3.) base=mix(base,fabric,.77);
  if(swatch==4.) base*=.31+fabric.g*1.48;
  rough+=.4*(fabric.g-.4);
 }
 float rim=pow''')
s=s.replace('  EMISSION=ALBEDO*vec3','''  if(swatch>=5. && swatch<=8.){
   float race=swatch-5.;
   vec2 tile=vec2(mod(race,2.),floor(race*.5));
   vec2 uv=vec2(.5+p.x*5.34,(1.6589-p.y)*4.98+.278);
   if(race==2.) uv+=vec2(.022,-.026);
   if(race==3.) uv.x+=.017;
   if(race==0.) uv.x+=.013;
   float mask=smoothstep(.083,.131,p.z)*(1.-smoothstep(.36,.452,abs(uv.x-.5)));
   mask*=smoothstep(.005,.095,uv.y)*(1.-smoothstep(.89,.987,uv.y));
   vec3 face=texture(portraits,.5*(tile+clamp(uv,vec2(.02),vec2(.98)))).rgb;
   ALBEDO=mix(ALBEDO,face,mask);
  }
  EMISSION=ALBEDO*vec3''')
p.write_text(s)
