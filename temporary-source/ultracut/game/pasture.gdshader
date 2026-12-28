shader_type spatial;
render_mode cull_disabled;
uniform sampler2D surface : repeat_disable,filter_nearest;
uniform sampler2D trails : repeat_disable,filter_linear;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform vec2 town;
uniform vec2 center;
uniform float cell_size;
varying vec3 tint;

float mask(vec2 p){
 vec2 uv=p/vec2(textureSize(surface,0))+.5;
 float ground=textureLod(surface,uv,0.).r*255.;
 if(ground<.5 || ground>6.5) return 0.;
 vec2 city=abs(p+town*sign(p.x));
 if(city.x<13.5 && city.y<10.5) return 0.;
 if(city.x<23. && city.y<11. && (city.y<2.5 || abs(city.y-9.)<1.6)) return 0.;
 float trail=4.*(1.-textureLod(trails,uv,0.).r);
 vec2 q=abs(p);
 if(q.x<88.) trail=min(trail,q.y-.76);
 if(q.x<69.) trail=min(trail,abs(q.y-15.*(1.-smoothstep(9.,69.,q.x))));
 float bank=length(vec2(p.x-1.45*sin(p.y*.24),p.y-clamp(p.y,-32.,60.)));
 return smoothstep(1.67,2.64,trail)*smoothstep(2.26,2.87,bank)*smoothstep(11.,15.,length(p-vec2(0.,-46.)));
}

void vertex(){
 vec2 base=MODEL_MATRIX[3].xz;
 vec2 id=round(base/cell_size);
 float hash=fract(52.982*fract(dot(id,vec2(.06711056,.00583715))));
 float angle=TAU*hash;
 mat2 rot=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
 vec2 offset=rot*UV;
 vec2 p=base+offset;
 float falloff=1.-smoothstep(12.,18.5,length(center-p));
 float cover=mask(p)*falloff*(1.-smoothstep(15.,21.,CAMERA_POSITION_WORLD.y));
 vec2 variation=vec2(textureLod(noise_map,p*.029,1.5).r,textureLod(noise_map,p*.118,1.).r);
 float clump=smoothstep(.24,.79,dot(variation,vec2(.58,.42)));
 float height=cover*(.21+1.03*clump);
 float tip=COLOR.b;
 float wind=sin(dot(p,vec2(.62,.41))-TIME*1.93)+.42*sin(dot(p,vec2(1.54,-.61))-TIME*2.47);
 VERTEX.xz=offset+rot*VERTEX.xz*min(1.,height*2.7)+vec2(.042,.029)*wind*tip*tip*height;
 VERTEX.y=VERTEX.y*height-.012;
 float yellow=smoothstep(.4,.9,.51*COLOR.g+.49*variation.x);
 vec3 green=mix(vec3(.32,.405,.161),vec3(.676,.59,.29),yellow);
 float back=max(0.,dot(normalize(CAMERA_POSITION_WORLD-vec3(p.x,.2,p.y)),vec3(.67,-.49,-.56)));
 tint=green*(.72+.39*COLOR.r)*mix(vec3(.41,.49,.35),vec3(1.14,1.12,.98),tip);
 tint+=vec3(.14,.09,.027)*back*back*tip;
}
void fragment(){
 NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 ALBEDO=tint;
 EMISSION=tint*.105;
 ROUGHNESS=1.;
 SPECULAR=.08;
}
