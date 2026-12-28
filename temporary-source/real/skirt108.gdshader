shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D soil : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D soil_nor_gl : repeat_enable, filter_linear_mipmap;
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
 float width=working?2.26:1.63;
 float rut=1.-smoothstep(.56,1.32,abs(local.x+.22*(dust-.5)));
 float tread=rut*smoothstep(.0,.5,local.y)*.93;
 float edge=d+(dust-.5)*.96+(grit-.5)*.37;
 float wet=1.-smoothstep(.0,.32,d+.15*(grit-.5));
 vec3 earth=texture(soil,world*.33).rgb;
 vec3 clay=mix(vec3(.75,.71,.62),vec3(1.19,1.02,.83),dust);
 // Water collects under the projecting sill. Foot traffic disturbs a
 // wider strip than the stones themselves, especially near each corner.
 float sill=1.-smoothstep(.02,.53,d+.09*(grit-.5));
 float cut=1.-smoothstep(.26,.87,d+.44*(dust-.5));
 float press=0.;
 float sawdust=0.;
 if(working){
  // The six scaffold pads sit two metres apart along both long walls.
  vec2 pad=abs(abs(local)-vec2(2.));
  pad.x=min(pad.x,abs(local.x));
  press=1.-smoothstep(.12,.5,length(pad));
  vec2 apron=(local-vec2(-1.28,2.35))*vec2(.76,1.64);
  sawdust=(1.-smoothstep(.12,1.38,length(apron)+.49*(dust-.5)))*smoothstep(.26,.76,grit);
 }
 vec3 dirt=earth*clay*(1.-.26*cut-.17*tread);
 vec3 base=mix(dirt,vec3(.68,.47,.25),sawdust);
 ALBEDO=base*(1.-.62*max(sill,press));
 NORMAL_MAP=texture(soil_nor_gl,world*.33).rgb;
 NORMAL_MAP_DEPTH=1.14-.46*tread;
 AO=1.-.48*max(wet,press);
 ROUGHNESS=.94-.29*wet;
 SPECULAR=.14;
 ALPHA=(1.-smoothstep(.23,width+tread*.36,edge))*min(1.,.78+.22*cut+.14*grit);
}
