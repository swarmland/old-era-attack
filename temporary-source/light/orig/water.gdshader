shader_type spatial;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D land : filter_linear,repeat_disable;
varying vec2 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=point;
 float d=17.*(1.-texture(land,p/vec2(804.,486.)+.5).r);
 float n=texture(noise_map,p*vec2(.049,.14)+vec2(.004,0.)*TIME).r;
 float n2=texture(noise_map,p*vec2(.017,.043)-vec2(.009,.008)*TIME).r;
 vec3 sea=mix(vec3(.055,.235,.339),vec3(.135,.616,.627),1.-smoothstep(0.,11.,d+3.*n2-2.));
 float crest=sin(d*4.-TIME*1.35+n*2.+n2*4.);
 float white=max(smoothstep(.81,.9,n*.6+n2*.4),smoothstep(.84,1.,crest)*(1.-smoothstep(.5,3.,d)));
 ALBEDO=mix(sea+.16*(n2+n-1.),vec3(.72,.91,.88),white);
 ROUGHNESS=.54;
}
