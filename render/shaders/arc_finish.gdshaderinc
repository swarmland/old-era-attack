// Sunwatch, Windrunner and Runekeeper use the same dyes in both views.
vec3 lacquer(vec3 pigment,int kind,int lineage){
 if(kind==3 && pigment.b>pigment.r*1.55 && pigment.g<.36){
  if(lineage==1) return vec3(.042,.255,.196);
  if(lineage==2) return vec3(.32,.117,.065);
 }
 return pigment;
}
