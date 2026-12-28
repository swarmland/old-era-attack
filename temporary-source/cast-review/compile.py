s=open('.tmp/buildings/render.cjs').read().replace('.tmp/buildings/','.tmp/cast-review/').replace('width=1280 height=720','width=640 height=640')
s=s[:s.index('layout(location=2)')]+"""layout(location=2) in vec2 tex;
layout(location=3) in vec4 tan4;
layout(location=4) in float oc;
out vec3 local_pos,axis,TANGENT,BINORMAL,VERTEX;
out vec4 COLOR;
out vec2 UV;
uniform float scale,a,y;
void main(){
 local_pos=pos;axis=norm;COLOR=vec4(vec3(oc),1.);UV=tex;
 TANGENT=tan4.xyz;BINORMAL=cross(norm,TANGENT)*tan4.w;
 vec3 p=pos-vec3(0.,y,0.);
 vec3 eye=vec3(sin(a),0.,cos(a));
 VERTEX=p-eye*3.;
 gl_Position=vec4(dot(p,vec3(eye.z,0,-eye.x))/scale,p.y/scale,-dot(p,eye),1.);
}`
"""+s[s.index('function shader'):]
s=s.replace("name=='after'?'enamel':dir+'before'", "name=='before'?dir+'before':'champion'").replace('in vec2 UV2;', 'in vec3 TANGENT,BINORMAL;vec3 NORMAL_MAP;float NORMAL_MAP_DEPTH,AO,AO_LIGHT_AFFECT;').replace('vec3 VIEW,','in vec3 axis,local_pos;vec3 VIEW,')
s=s[:s.index(' if(local_pos.y')]+""" vec2 slope=NORMAL_MAP.xy*2.-1.;
 vec3 n=normalize(NORMAL*sqrt(max(0.,1.-dot(slope,slope)))+NORMAL_MAP_DEPTH*(slope.x*TANGENT+slope.y*BINORMAL));
 float light=max(dot(n,sun),0.);
 vec3 c=ALBEDO*(1.-METALLIC*.76)*(vec3(.39,.42,.465)*AO+vec3(.78,.694,.61)*light)+EMISSION;
 float r=pow(ROUGHNESS,4.);
 float h=max(dot(n,normalize(sun+VIEW)),0.);
 float shine=r/max(.001,3.14*pow(1.+(r-1.)*h*h,2.));
 c+=min(vec3(.55),mix(vec3(.16*SPECULAR),ALBEDO,METALLIC)*shine*light*.5);
"""+s[s.index(' color=vec4(c,1.);'):]
s=s.replace('NORMAL=normalize(axis);','NORMAL=normalize(axis);SPECULAR=.5;').replace('for(let name of process.argv.slice(2))','for(let name of [process.argv[2]])').replace('const shots=await','await').replace(' let file=({',' if(["tooling","finish","dye"].includes(key))continue;let file=({')
s=s[:s.index(' const mesh={}')]
s+="""
 g.enable(g.DEPTH_TEST);g.clearColor(.24,.268,.279,1);
 let ab=g.createBuffer(),ix=g.createBuffer(),textures=[0,1,2].map(()=>g.createTexture());
 window.render=async(key,params)=>{
 let data=await(await fetch('/'+key)).arrayBuffer(),indices=await(await fetch('/'+key+'ix')).arrayBuffer();
 g.bindBuffer(g.ARRAY_BUFFER,ab);g.bufferData(g.ARRAY_BUFFER,data,g.STATIC_DRAW);
 [3,3,2,4,1].forEach((n,j)=>{g.enableVertexAttribArray(j);g.vertexAttribPointer(j,n,g.FLOAT,false,52,[0,12,24,32,48][j])});
 g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,ix);g.bufferData(g.ELEMENT_ARRAY_BUFFER,indices,g.STATIC_DRAW);
 for(let [j,k] of ['dye','tooling','finish'].entries()){
 let img=await createImageBitmap(await(await fetch('/'+key+k)).blob(),{colorSpaceConversion:'none'});
 g.activeTexture(g.TEXTURE0+i+j);g.bindTexture(g.TEXTURE_2D,textures[j]);g.uniform1i(loc(k),i+j);
 g.texImage2D(g.TEXTURE_2D,0,g.RGBA,g.RGBA,g.UNSIGNED_BYTE,img);g.generateMipmap(g.TEXTURE_2D);img.close()
 }
 for(let [k,v] of Object.entries(params))g['uniform'+v.length+'fv'](loc(k),v);
 return [[1.81,.28,0],[1.55,.55,-.22],[1.04,1.08,.1]].map(([y,s,a])=>{
 g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);g.uniform1f(loc('y'),y);g.uniform1f(loc('scale'),s);g.uniform1f(loc('a'),a);
 g.drawElements(g.TRIANGLES,indices.byteLength/4,g.UNSIGNED_INT,0);if(g.getError())throw Error('draw');return canvas.toDataURL()
 })
 }
 },{code:shader(name),vs,name});
 for(let key of process.argv.slice(3)){
 let params=fs.existsSync(dir+'params.json')?JSON.parse(fs.readFileSync(dir+'params.json'))[key]||{}:{};
 let shots=await page.evaluate(([k,p])=>window.render(k,p),[key,params]);
 shots.forEach((s,i)=>fs.writeFileSync(dir+name+key+i+'.png',Buffer.from(s.split(',')[1],'base64')))
 }
 }
 }finally{await b.close()}
})()
"""
open('.tmp/cast-review/cast.cjs','w').write(s)
