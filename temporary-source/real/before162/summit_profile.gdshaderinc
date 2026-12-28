// Keep in sync with Arcana.surface_height. The rim and summit stay fixed.
float profile(vec2 d){
 float s=max(0.,1.-dot(d,d)/(radius*radius));
 // Ease the crest and toe around a long, even grade. Avoid the
 // abrupt changes of pitch that leave one end of a mount unsupported.
 float r=length(d)/radius;
 if(s<=0.) return 0.;
 float fall=(r-.1)/.8;
 if(r<.2) fall=r*r/.32;
 else if(r>.8) fall=1.-(1.-r)*(1.-r)/.32;
 float ridge=.87*d.x+.493*d.y;
 float crosscut=-.493*d.x+.87*d.y;
 float strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut);
 float joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5;
 float spine=1.-smoothstep(.4,7.4,abs(crosscut+.33*strata));
 float rock=3.35*joint+2.17*(spine-.48)+.43*strata;
 return clamp(height*(1.-fall)+s*(1.-s)*rock*smoothstep(.0,.39,s),.8*s*s,height);
}
