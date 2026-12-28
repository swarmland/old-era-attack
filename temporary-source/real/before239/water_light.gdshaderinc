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

// A gentle, outward travelling ring, shared by the spring and its reflection.
vec2 spring_slope(vec2 q,float seconds,float footprint){
 vec2 delta=q-vec2(.21,.08);
 float r=length(delta);
 float phase=22.*r-seconds*3.+.44*sin(7.*q.y+seconds);
 float envelope=smoothstep(.025,.18,r)*(1.-smoothstep(.54,1.7,r));
 float rings=cos(phase)*(.5+.5*sin(phase*.25))*.094*envelope;
 vec2 breeze=vec2(sin(q.x*6.+seconds*1.7),cos(q.y*9.-seconds*2.1));
 return (.022*breeze-rings*delta/max(.01,r))*(1.-smoothstep(.065,.23,footprint));
}
