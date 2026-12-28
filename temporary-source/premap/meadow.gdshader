shader_type spatial;
varying vec2 p;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
float noise(vec2 uv){return texture(noise_map,uv).r;}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 q=abs(p);
 float n=noise(p*.045);
 float grain=noise(p*.34);
 float fine=noise(p*1.2);
 float edge=(n-.5)*1.7+(grain-.5)*.57;
 float city=length((q-vec2(41.,0.))*vec2(1.,.87))-9.5;
 float dist=min(max(q.y-2.65,q.x-41.),city)+edge;
 vec3 grass=mix(vec3(.14,.32,.22),vec3(.61,.68,.26),smoothstep(.2,.85,n*.7+grain*.3));
 grass+=.055*(fine-.5)+.09*(grain-.5);
 vec2 path=p*vec2(1.1,1.44)+vec2(n,grain)*.087;
 path.x+=.5*mod(floor(path.y),2.);
 vec2 b=abs(fract(path)-.5);
 float tile=1.-smoothstep(.435,.497,length(max(b-.345,vec2(0.)))+.345);
 float stain=noise(floor(path)*.131);
 vec3 stone=mix(vec3(.41,.345,.31),vec3(.83,.745,.61),.27+.46*stain+.17*grain+.13*fine);
 stone*=.77+.23*tile;
 vec3 earth=vec3(.67,.48,.29)+.24*(grain-.5)+.1*(fine-.5);
 vec3 road=mix(earth,stone,1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5))));
 ALBEDO=mix(road,grass,smoothstep(-.26,.22,dist+.28*(fine-.5)))*(.94+.14*n);
 ROUGHNESS=.94;
}
