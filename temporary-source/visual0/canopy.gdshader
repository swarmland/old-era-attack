shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying float crown;
varying vec3 point;
void vertex(){
 point=VERTEX;
 crown=smoothstep(1.7,5.4,VERTEX.y);
 vec3 root=MODEL_MATRIX[3].xyz;
 float wind=TIME*1.35+root.x*.42+root.z*.17;
 VERTEX.x+=crown*(sin(wind)*.099+sin(2.3*wind+VERTEX.z)*.04);
 VERTEX.z+=crown*cos(wind*1.3+VERTEX.x)*.06;
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec2 uv=point.xy+point.z*vec2(.67,-.76);
 float tuft=texture(noise_map,uv*.24).r;
 float detail=texture(noise_map,uv*.95).r;
 float leaf=step(.27,c.g)+step(.51,c.r);
 float facing=abs(dot(NORMAL,VIEW));
 float fleck=smoothstep(.44,.69,detail*.68+tuft*.32);
 vec3 foliage=mix(c,vec3(dot(c,vec3(.27,.62,.11))),.16);
 foliage*=.68+.44*tuft+.35*fleck;
 foliage+=vec3(.12,.105,.032)*fleck*crown;
 float bark=texture(noise_map,vec2(point.x+point.z,.09*point.y)*1.6).r;
 ALBEDO=mix(c*(.58+.74*bark),foliage,min(leaf,1.))*(.72+.28*crown);
 ROUGHNESS=1.;
 SPECULAR=.08;
 EMISSION=foliage*vec3(.28,.24,.11)*crown*(1.-facing)*(.5+fleck);
}
