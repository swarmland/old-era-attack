// Keep in sync with Arcana.surface_height. The rim and summit stay fixed.
float profile(vec2 d){
 float s=max(0.,1.-dot(d,d)/(radius*radius));
 float strata=sin(dot(d,vec2(.77,.41))) * cos(dot(d,vec2(-.28,.91)));
 float fold=sin(dot(d,vec2(1.85,-.73))+.8*strata);
 // A tilted joint splits the ridge into unequal shoulders. Flat benches
 // give way to short scarps, with no displacement at the rim or apex.
 float joint=smoothstep(-3.,3.,.68*d.x-.55*d.y+.52*strata)-.5;
 float ledge=smoothstep(.17,.59,s+.07*strata);
 float bench=smoothstep(.55,.95,s-.12*joint+.026*fold);
 // Erosion cuts two gullies across the uplift. Keep the centre
 // and outer rim fixed while exposing alternating broad shoulders.
 float ridge=dot(d,vec2(.87,.493));
 float crosscut=dot(d,vec2(-.493,.87))+.54*strata;
 float spine=1.-smoothstep(1.7,6.5,abs(crosscut));
 float gully=1.-smoothstep(.2,2.9,abs(ridge+.31*crosscut+.18*fold));
 float rock=3.15*joint+.77*strata+.18*fold+1.14*(ledge+bench-2.*s)
           +3.12*(spine-.48)-1.38*gully;
 return clamp(height*s*s+s*(1.-s)*rock*smoothstep(.0,.26,s),.8*s*s,height);
}
