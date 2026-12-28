shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D soil : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform vec2 half_span;
uniform bool working;
varying vec2 local;
varying vec2 world;
void vertex(){
 local=VERTEX.xz;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
 vec2 q=abs(local)-half_span;
 float d=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.);
 float dust=texture(noise_map,world*.22).r;
 float grit=texture(noise_map,world*1.9).r;
 float width=working?2.24:1.25;
 float rut=1.-smoothstep(.56,1.32,abs(local.x+.22*(dust-.5)));
 float tread=rut*smoothstep(.0,.5,local.y)*.93;
 float edge=d+(dust-.5)*.96+(grit-.5)*.37;
 float wet=1.-smoothstep(.0,.32,d+.15*(grit-.5));
 vec3 earth=texture(soil,world*.33).rgb;
 vec3 clay=mix(vec3(.75,.71,.62),vec3(1.19,1.02,.83),dust);
 float sawdust=0.;
 if(working){
  vec2 apron=(local-vec2(-1.28,2.35))*vec2(.76,1.64);
  sawdust=(1.-smoothstep(.12,1.38,length(apron)+.49*(dust-.5)))*smoothstep(.26,.76,grit);
 }
 ALBEDO=mix(earth*clay*(1.-.56*wet-.15*tread),vec3(.74,.56,.34),sawdust);
 ROUGHNESS=.94-.29*wet;
 SPECULAR=.14;
 ALPHA=(1.-smoothstep(.23,width+tread*.36,edge))*(.7+.16*wet+.14*grit);
}
