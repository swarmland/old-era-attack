shader_type spatial;
render_mode diffuse_burley;
uniform float elapsed;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D blocks_diff : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 point;
varying vec3 face;
varying float tone;

void vertex(){
 vec3 travel=INSTANCE_CUSTOM.xyz;
 float seed=fract(INSTANCE_CUSTOM.w*173.53);
 float time=max(0.,elapsed-INSTANCE_CUSTOM.w);
 float size=length(MODEL_MATRIX[0].xyz);
 float drop=max(.01,-travel.y*size);
 float lift=.42+seed*2.1;
 float flight=(lift+sqrt(lift*lift+19.62*drop))/9.81;
 float t=min(time,flight);
 float u=t/flight;
 float bounce=clamp((time-flight)/.29,0.,1.);
 float angle=(u+.081*bounce)*(seed-.5)*14.;
 vec3 axis=normalize(vec3(.8,seed-.46,.72-seed));
 point=VERTEX;
 face=NORMAL;
 tone=seed;
 VERTEX=VERTEX*cos(angle)+cross(axis,VERTEX)*sin(angle)+axis*dot(axis,VERTEX)*(1.-cos(angle));
 NORMAL=NORMAL*cos(angle)+cross(axis,NORMAL)*sin(angle)+axis*dot(axis,NORMAL)*(1.-cos(angle));
 VERTEX.xz+=travel.xz*(u*.946+.054*bounce);
 VERTEX.y+=(lift*t-4.905*t*t+.47*bounce*(1.-bounce))/size;
}
void fragment(){
 vec2 p=abs(face.y)>.6?point.xz:vec2(abs(face.x)>abs(face.z)?point.z:point.x,point.y);
 vec2 uv=p*.15+vec2(tone,tone*.61);
 float grit=texture(noise_map,uv*7.).r;
 vec3 rock=texture(blocks_diff,uv).rgb;
 ALBEDO=(rock*.75+vec3(.14,.119,.098))*(.56+.59*tone)*(.64+.74*grit);
 ROUGHNESS=.91;
}
