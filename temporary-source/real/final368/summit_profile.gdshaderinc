// Keep in sync with Arcana.surface_height. The rim and summit stay fixed.
float profile(vec2 d){
 float s=max(0.,1.-dot(d,d)/(radius*radius));
 // Give the crest a broad cap and ease into the meadow over the
 // last 6% of the radius. The straight grade joins both quadratics.
 float r=length(d)/radius;
 if(s<=0.) return 0.;
 float fall=(r-.15)/.82;
 if(r<.30) fall=r*r/.492;
 else if(r>.94) fall=1.-(1.-r)*(1.-r)/.0984;
 float ridge=.87*d.x+.493*d.y;
 float crosscut=-.493*d.x+.87*d.y;
 float strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut);
 float joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5;
 float spine=1.-smoothstep(.4,7.4,abs(crosscut+.33*strata));
 float rock=3.35*joint+2.17*(spine-.48)+.43*strata;
 return clamp(height*(1.-fall)+1.476*r*r*(1.-fall)*rock,.8*s*s,height);
}
