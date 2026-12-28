shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D soil : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform sampler2DArray ground_normals : repeat_enable, filter_linear_mipmap;
uniform vec2 half_span;
uniform bool working;
uniform vec4 scaffold;
varying vec2 local;
varying vec2 world;
void vertex(){
 local=VERTEX.xz;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
 vec2 q=abs(local)-half_span;
 float d=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.);
 // The door step projects half a metre beyond the front of the hall.
 vec2 step_edge=abs(local-vec2(0.,1.82))-vec2(.96,.275);
 d=min(d,length(max(step_edge,vec2(0.))));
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
 float contact=1.-smoothstep(.016,.156,d+.045*(grit-.5));
 float sawdust=0.;
 float traffic=0.;
 float chips=0.;
 float groove=0.;
 float lime=0.;
 if(working){
  vec2 site=(local-scaffold.xy)/scaffold.zw;
  vec2 pad=abs(abs(site)-vec2(2.));
  vec2 jamb=abs(abs(site)-vec2(2.,1.51));
  pad.x=min(pad.x,abs(site.x));
  float gap=min(length(max(pad-vec2(.335,.175),vec2(0.))),
                length(max(jamb-vec2(.26,.155),vec2(0.))));
  press=1.-smoothstep(.0,.44,gap+.17*(grit-.5));
  vec2 stack=abs(site-vec2(-2.54,-.89))-vec2(.31,.91);
  vec2 stone=abs(site-vec2(2.44,0.))-vec2(.19,.8);
  float store=min(length(max(stack,vec2(0.))),length(max(stone,vec2(0.))));
  press=max(press,1.-smoothstep(.02,.46,store));
  vec2 tray=abs(site-vec2(-2.59,1.49))-vec2(.21,.42);
  float mixing=length(max(tray,vec2(0.)));
  // Contact at the cross sleepers, not the overhanging board ends.
  vec2 sleeper=vec2(abs(site.x+2.54),abs(abs(site.y+.89)-.57));
  gap=min(gap,length(max(sleeper-vec2(.345,.053),vec2(0.))));
  vec2 ladder=vec2(abs(abs(site.x-1.345)-.225),abs(site.y-2.94));
  gap=min(gap,length(max(ladder-vec2(.105,.12),vec2(0.))));
  gap=min(gap,min(mixing,length(max(stone,vec2(0.)))));
  contact=max(contact,1.-smoothstep(.008,.145,gap+.03*(grit-.5)));
  press=max(press,1.-smoothstep(.0,.17,mixing));
  lime=(1.-smoothstep(.08,.76,mixing+.27*(dust-.5)))*smoothstep(.38,.72,grit);
  // Two wheel cuts lead to the delivery stack. Splay them slightly
  // toward the yard entrance and leave a ridge between the wheels.
  float approach=site.x+2.56;
  float axle=site.y+.36+.23*approach;
  float wheel=abs(abs(axle)-.43+.08*(dust-.5));
  groove=(1.-smoothstep(.023,.135,wheel))*smoothstep(.11,.73,-approach);
  // Compacted mud follows the walkway around the posts and extends
  // to the ends of the lumber pile. Fray its outer edge into the turf.
  float path=length(max(abs(site)-vec2(1.88,1.78),vec2(0.)));
  float scuff=.65*(dust-.5)+.37*(grit-.5);
  traffic=1.-smoothstep(.33,1.58,min(path,store+.26)+1.4*scuff);
  traffic*=1.-.47*smoothstep(.27,.88,path)*smoothstep(.46,.81,dust);
  traffic=max(traffic,groove);
  vec2 bench=(site-vec2(.43,2.64))*vec2(.76,1.47);
  sawdust=1.-smoothstep(.22,1.32,length(bench)+scuff);
  chips=sawdust*smoothstep(.49,.68,grit);
  sawdust*=.28+.68*smoothstep(.32,.71,grit+.14*(dust-.5));
 }
 float grit_mask=smoothstep(.29,.69,grit+.26*(dust-.5));
 vec3 spoil=vec3(.41,.294,.183)*(.8+.4*grit);
 float churn=working?.62:.28;
 vec3 dirt=mix(earth*clay,spoil,churn*(.22+.78*grit_mask))*(1.-.09*cut-.19*tread);
 vec3 mud=earth*vec3(.72,.65,.58)*(.72+.51*grit_mask);
 dirt=mix(dirt,mud,traffic);
 traffic*=.72+.27*grit;
 vec3 base=mix(dirt,vec3(.77,.55,.32)*(.81+.35*dust),sawdust)+chips*vec3(.22,.16,.091);
 base=mix(base,vec3(.56,.49,.414)*(.68+.6*grit),lime*.71);
 base*=1.-.46*groove;
 ALBEDO=base*(1.-.49*max(sill,press))*(1.-.53*contact);
 NORMAL_MAP=texture(ground_normals,vec3(world*.33,0.)).rgb;
 NORMAL_MAP_DEPTH=1.14-.46*tread;
 AO=1.-.19*max(wet,press)-.38*contact;
 ROUGHNESS=.94-.29*max(wet,traffic*(1.-grit_mask));
 SPECULAR=.14;
 float feather=1.-smoothstep(.04,width+tread*.34,edge);
 if(working) feather*=1.-.53*smoothstep(.69,1.61,d);
 float boundary=max(abs(local.x)-half_span.x,abs(local.y)-half_span.y);
 float fade=working?smoothstep(2.35,2.79,boundary):smoothstep(2.,2.29,boundary);
 ALPHA=max(max(traffic,contact),max(max(press,sawdust),feather)*min(1.,.68+.24*cut+.26*grit))*(1.-fade);
}
