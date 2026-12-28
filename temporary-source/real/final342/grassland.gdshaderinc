// Shared habitat weights for the ground and the moving canopy.
// x = damp sedge, y = ripe oat grass, z = height of the local stand.
vec3 grassland(float moisture, float patch_noise, float detail){
 float water=moisture+.36*(patch_noise-.5)+.18*(detail-.5);
 float sedge=smoothstep(.51,.83,water);
 float oats=1.-smoothstep(.18,.46,water);
 float stand=smoothstep(.31,.68,.55*patch_noise+.45*detail);
 return vec3(sedge,oats,stand);
}

vec2 wind_uv(vec2 p,float seconds){
 vec2 breeze=vec2(.83,.55);
 return vec2(dot(p,breeze)*.048,dot(p,vec2(-.55,.83))*.014)-vec2(.052,.005)*seconds;
}

// Bend the repeat along broad drainage contours. A local offset keeps
// the blade scale nearly constant at the transition between two stands.
vec2 turf_warp(vec2 p,vec2 drainage,float field){
 vec2 axes=vec2(dot(p,vec2(.24,.17)),dot(p,vec2(-.14,.36)));
 return .27*(drainage-.5)+.43*sin(axes+vec2(1.7,-1.2)*field);
}

// Keep courses and verges registered across the foot of a raised summit.
vec2 paving_uv(vec2 p,float n,float grain,float moisture,float split){
 vec2 settle=vec2(n,.12*grain+.88*moisture)-.5;
 return p*.211+settle*.062+(vec2(grain,split)-.5)*.004;
}

float verge(float dist,float split,float fine,float dust,inout float fork,out float verge_band){
 float intrusion=(split-.5)*.76+(fine-.5)*.61+(dust-.5)*.23;
 float shoulder=smoothstep(-.62,.57,dist+intrusion);
 verge_band=4.*shoulder*(1.-shoulder);
 shoulder=mix(shoulder,smoothstep(.26,.69,.5+intrusion),.44*verge_band);
 fork=clamp(fork+fork*(1.-fork)*intrusion*1.86,0.,1.);
 return shoulder;
}
