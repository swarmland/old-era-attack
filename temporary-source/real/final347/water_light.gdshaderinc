// Surface colours are display-referred in the compatibility renderer.
// Leave a little diffuse skylight at normal incidence and resolve the
// grazing reflection against the same normal used by the ray pass.
float water_reflectance(float mu){
 return .054+.88*pow(1.-clamp(mu,0.,1.),5.);
}

vec3 water_glint(vec3 ray,float footprint){
 vec3 sun=normalize(vec3(-.67,.485,.562));
 float sun_dot=clamp(dot(ray,sun),0.,1.);
 // Integrate a wider, dimmer highlight as small ripples drop out.
 float sharp=mix(580.,82.,smoothstep(.012,.35,footprint));
 float sparkle=pow(sun_dot,sharp)*sharp*.004;
 return vec3(1.,.875,.65)*(sparkle+.14*pow(sun_dot,36.));
}

// The water plane remains at the shoreline. Trace a refracted ray to
// a shallow bed below it, including the shallower apparent depth at
// grazing angles. A flat reference plane prevents the ray leaving the
// pool when viewed along the surface.
vec2 bed_offset(vec3 incident,vec2 tilt,float vertical_depth){
 vec3 ray=refract(incident,normalize(vec3(tilt.x,1.,tilt.y)),.75);
 return ray.xz*(vertical_depth/max(.55,-ray.y));
}

float inland_reflection(float mu){
 // Convert the sky contribution to display space on dark inland water.
 return .11+.77*pow(1.-clamp(mu,0.,1.),3.);
}

// Broken wavelets move with the breeze. A brief outward pulse from
// the source travels through them, with a different phase at each pool.
vec2 spring_slope(sampler2D field,vec2 q,vec2 center,float seconds,float footprint){
 float lod=max(0.,log2(max(.001,footprint)*120.));
 vec2 uv=q*.23+center*.019;
 float a=textureLod(field,uv+vec2(.031,-.029)*seconds,lod).r;
 float b=textureLod(field,uv.yx*1.34+vec2(-.046,.019)*seconds,lod+.42).r;
 float wind=dot(q,vec2(7.,12.))+seconds*2.2+3.8*a;
 vec2 breeze=.18*(vec2(a,b)-.5)+vec2(.009,.016)*cos(wind);
 float seed=fract(dot(center,vec2(.157,.293)));
 vec2 delta=q-vec2(.46*seed-.23,.18-.29*seed);
 float r=length(delta);
 float phase=r+(.093*a+.064*b)-mod(.32*seconds+seed*2.6,2.6);
 float envelope=(1.-smoothstep(.04,.49,abs(phase)))*smoothstep(.05,.29,r)*(1.-smoothstep(.51,1.58,r));
 vec2 ring=delta/max(.01,r)*cos(25.*phase)*envelope*.058;
 return (breeze*.47-ring*.86)*(1.-smoothstep(.065,.23,footprint));
}
