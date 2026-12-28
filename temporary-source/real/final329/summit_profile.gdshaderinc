// Keep in sync with Arcana.surface_height. The rim and summit stay fixed.
float profile(vec2 d){
 float s=max(0.,1.-dot(d,d)/(radius*radius));
 if(s<=0.) return 0.;
 float ridge=.87*d.x+.493*d.y;
 float crosscut=-.493*d.x+.87*d.y;
 float strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut);
 float joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5;
 float spine=1.-smoothstep(.4,7.4,abs(crosscut+.33*strata));
 float rock=3.35*joint+2.17*(spine-.48)+.43*strata;
 float r=length(d)/radius;
 float notch=.5+.24*sin(1.14*ridge+.27*crosscut)+.26*sin(.97*crosscut+.24*ridge);
 float wear=.067*smoothstep(.44,.94,r)*notch*notch*notch*clamp(.65-.42*rock,0.,1.);
 float q=min(1.,r+wear);
 float fall=(q-.15)/.82;
 if(q<.30) fall=q*q/.492;
 else if(q>.94) fall=1.-(1.-q)*(1.-q)/.0984;
 return clamp(height*(1.-fall)+1.476*r*r*(1.-fall)*rock,.8*s*s,height);
}
