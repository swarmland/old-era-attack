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
