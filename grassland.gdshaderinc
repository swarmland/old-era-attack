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
