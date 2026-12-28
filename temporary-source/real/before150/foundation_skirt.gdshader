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
 // Interrupt the apron with tufts at irregular distances from the wall.
 float width=working?2.05:1.24;
 float rut=1.-smoothstep(.56,1.32,abs(local.x+.22*(dust-.5)));
 float tread=rut*smoothstep(.0,.5,local.y)*.93;
 float rounded=length(max(q+.91,vec2(0.)))-.91;
 float edge=rounded+(dust-.5)*1.56+(grit-.5)*.62;
 float wet=1.-smoothstep(.0,.32,d+.15*(grit-.5));
 vec3 earth=texture(soil,world*.33).rgb;
 vec3 clay=mix(vec3(.75,.71,.62),vec3(1.19,1.02,.83),dust);
 // Water collects under the projecting sill. Foot traffic disturbs a
 // wider strip than the stones themselves, especially near each corner.
 float sill=1.-smoothstep(.01,.23,d+.09*(grit-.5));
 float cut=1.-smoothstep(.26,.87,d+.44*(dust-.5));
 float press=0.;
 float sawdust=0.;
 if(working){
  // The six scaffold pads sit two metres apart along both long walls.
  vec2 pad=abs(abs(local)-vec2(2.));
  pad.x=min(pad.x,abs(local.x));
  press=1.-smoothstep(.12,.5,length(pad));
  vec2 stack=abs(local-vec2(-3.04,-.92))-vec2(.39,1.);
  press=max(press,1.-smoothstep(.0,.27,length(max(stack,vec2(0.)))));
  vec2 apron=(local-vec2(-1.48,2.71))*vec2(.65,1.13);
  sawdust=(1.-smoothstep(.12,1.38,length(apron)+.49*(dust-.5)))*smoothstep(.13,.65,grit);
 }
 float grit_mask=smoothstep(.29,.69,grit+.26*(dust-.5));
 vec3 spoil=vec3(.41,.294,.183)*(.8+.4*grit);
 float churn=working?.62:.28;
 vec3 dirt=mix(earth*clay,spoil,churn*(.22+.78*grit_mask))*(1.-.09*cut-.19*tread);
 vec3 base=mix(dirt,vec3(.68,.47,.25),sawdust);
 ALBEDO=base*(1.-.49*max(sill,press));
 NORMAL_MAP=texture(soil_nor_gl,world*.33).rgb;
 NORMAL_MAP_DEPTH=1.14-.46*tread;
 AO=1.-.19*max(wet,press);
 ROUGHNESS=.94-.29*wet;
 SPECULAR=.14;
 float feather=1.-smoothstep(.04,width+tread*.34,edge);
 float boundary=max(abs(local.x)-half_span.x,abs(local.y)-half_span.y);
 ALPHA=max(max(press,sawdust),feather)*min(1.,.68+.24*cut+.26*grit)*(1.-smoothstep(2.,2.29,boundary));
}
