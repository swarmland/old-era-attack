// Flight, landing and weathering are shared by the opaque debris
// and the small contact patches in the existing ground effect batch.
float fragment_time(float seconds,vec2 timing){
 return clamp((seconds-.12*timing.y)/(.32+.55*timing.x),0.,1.);
}
float fragment_size(float age,float salt,float seed,float stone){
 float bulk=smoothstep(.28,.91,fract(salt+seed));
 float settle=1.-smoothstep(.42+salt*.18,1.,age);
 return settle*(.405+.404*bulk+.042*stone);
}
