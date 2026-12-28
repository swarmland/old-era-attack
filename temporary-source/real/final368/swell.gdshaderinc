// The surface pass and reflected rays must see the same tilted wave face.
// Lower tiers stop at the two broad bands. Leave the depth plane flat so
// the shoreline, boat waterlines and depth-based reflection mask agree.
uniform sampler2D swell_map : repeat_enable,filter_linear_mipmap;
vec3 ocean_normal(sampler2D field,vec2 p,float time,bool chop,float footprint,out vec3 bands,out vec2 caustics){
 caustics=vec2(.39);
 vec2 wind=vec2(p.x+.51*p.y,p.y-.46*p.x);
 float swell=texture(field,wind*vec2(.008,.023)+vec2(.001,-.007)*time).r;
 float eddy=texture(field,p*vec2(.061,.113)+vec2(.006,.029)*time).r;
 float crest=eddy;
 float phase=dot(wind,vec2(.19,1.63))-time*1.45+swell*5.;
 // Fade periodic slopes before the projected water spans half a wave
 // per pixel. Mipmaps already filter the irregular wave textures.
 float resolved=1.-smoothstep(.46,1.62,footprint);
 vec2 slope=vec2(swell-.5,eddy-.5)*.17+vec2(-.017,.035)*cos(phase)*resolved;
 if(chop){
  crest=texture(field,wind*vec2(.18,.45)+vec2(-.043,.073)*time).r;
  // Two crossing wave trains transport their refracted light together.
  vec2 wave_uv=p/12.+.011*vec2(swell,eddy);
  vec4 a=texture(swell_map,wave_uv+vec2(.008,-.022)*time);
  vec4 b=texture(swell_map,vec2(-wave_uv.y,wave_uv.x)*1.31+vec2(.011,.009)*time);
  // Broad groups carry short, steeper wavelets on their exposed side.
  float group=smoothstep(.23,.74,swell+.19*(eddy-.5));
  slope+=((a.rg-.5)*.272+vec2(b.g-.5,.5-b.r)*.162)*(.64+.76*group);
  float cross_sea=dot(p,vec2(.84,.36))-time*1.17+eddy*1.9+swell*4.8;
  slope+=vec2(.043,.018)*cos(cross_sea)*(.45+.67*group)*(1.-smoothstep(.22,1.4,footprint));
  slope+=vec2(crest-eddy,eddy-swell)*.074;
  caustics=mix(a.ba,b.ab,.41);
 }
 slope*=1.-smoothstep(1.6,5.4,footprint);
 bands=vec3(swell,eddy,crest);
 return normalize(vec3(slope.x,1.,slope.y));
}

// Channel coordinates keep streaks on the bends. Explicit mip levels also
// work in the reflection pass, where adjacent pixels may be land or props.
vec2 river_slope(sampler2D field,vec2 p,float seconds,float footprint,out vec4 flow){
 float across=p.x-1.45*sin(.24*p.y);
 float bend=.348*cos(.24*p.y);
 vec2 channel=vec2(across,p.y);
 float lod=log2(max(.001,footprint)*512.);
 float current=textureLod(field,channel*vec2(.16,.046)+vec2(0.,.035)*seconds,max(0.,lod-3.)).r;
 float ripple=textureLod(field,channel*vec2(.21,.39)+vec2(.021,.24)*seconds,max(0.,lod-1.4)).r;
 // Changes in channel speed shear the short waves. Warp the lookup
 // with the current rather than advancing every crest in a straight line.
 vec2 drift=vec2(current-.5,ripple-.5);
 vec2 uv=channel/7.+vec2(.0,.092*seconds)+vec2(.056,.025)*drift;
 vec4 chop=textureLod(swell_map,uv,max(0.,lod-1.34));
 // A weaker train crosses the main current obliquely. Rotate its
 // slopes back to channel space before combining the two normals.
 mat2 crosswind=mat2(vec2(.8,.6),vec2(-.6,.8));
 vec2 secondary=textureLod(swell_map,crosswind*(channel/4.6+vec2(-.026,.106)*seconds)+drift*.038,max(0.,lod-.81)).rg;
 float bar=textureLod(field,p*.069,max(0.,lod-3.86)).r;
 float ford=1.-smoothstep(.73,4.1,abs(abs(p.y)-15.)+1.9*(bar-.5));
 float cap=cos(12.*p.y+seconds*6.4+current*7.+ripple*2.3+across*2.3);
 vec2 slope=(chop.rg-.5)*vec2(.21,.215)+drift*.124;
 slope+=transpose(crosswind)*(secondary-.5)*.21;
 slope.y+=cap*(.018+.059*ford)*(.34+current)*(1.-smoothstep(.11,.36,footprint));
 // Short, oblique waves bunch up on the downstream side of each ford.
 float wake=1.-smoothstep(.35,2.65,abs(abs(p.y+2.35)-15.));
 float phase=18.*p.y+seconds*8.1+3.6*abs(across)+3.2*current;
 float train=cos(phase)*(.055+.081*ripple)*wake*(1.-smoothstep(.066,.21,footprint));
 // A slower, smoother reach separates the turbulent crossings.
 // Let wind wrinkle the larger sheets instead of breaking every ray.
 float shelter=smoothstep(1.12,2.31,abs(across));
 float run=smoothstep(.32,.68,current+.29*(bar-.5));
 float agitation=max(ford,.76*wake);
 slope*=mix(.27+.43*run,.92,agitation)*(1.-.45*shelter);
 float wind=cos(dot(channel,vec2(4.2,1.61))+1.38*seconds+current*3.4);
 // Short crests ride down the middle of the channel. Sheltered
 // margins retain enough uninterrupted surface for bank reflections.
 float race=cos(9.7*channel.y+5.3*seconds+3.2*across+5.*ripple+4.*current);
 float broken=smoothstep(.18,.72,chop.r+.34*drift.y)*(1.-smoothstep(.095,.33,footprint));
 slope+=(vec2(.013,.005)*wind+vec2(.014,.031)*race*broken*(.29+.71*run))*(1.-shelter);
 // Small capillary waves continue into sheltered banks.
 slope+=vec2(.008,.017)*sin(31.*across+19.*channel.y+5.3*seconds+7.*ripple)
        *shelter*(1.-smoothstep(.021,.084,footprint));
 slope+=vec2(.27*sign(across),1.)*train;
 flow=vec4(current,ripple,chop.b+max(0.,train)*2.3,ford);
 return vec2(slope.x,slope.y-bend*slope.x);
}
