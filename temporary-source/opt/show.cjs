const fs=require('fs'),{chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const dir='.tmp/feel/';
const vs=`#version 300 es
precision highp float;
layout(location=0) in vec3 pos;
layout(location=1) in vec3 norm;
layout(location=2) in vec4 pig;
layout(location=3) in vec2 shade;
out vec3 local_pos,axis,VERTEX;
out vec4 COLOR;
layout(location=4) in vec2 cloth;out vec2 UV2,UV;
uniform vec3 eye,right,up,look,offset;
uniform float zoom,course;uniform bool shadowPass;
void main(){
 local_pos=pos;axis=norm;COLOR=pig;UV2=shade;UV=cloth;
 if(UV.x< -1.5){
  float u=-UV.x-2.,phase=14.4-7.5*u+offset.x*.51;
  local_pos.z+=u*(.17*sin(phase)+.058*sin(phase*1.89+UV.y));
  local_pos.y+=u*.062*sin(phase+.47);
 }
 VERTEX=local_pos+offset-eye;
 float z=dot(VERTEX,look);
 vec2 uv=vec2(dot(VERTEX,right)*.5625,dot(VERTEX,up));
 if(shadowPass){
  vec3 light=normalize(vec3(-.67,.485,.562));
  vec3 side=normalize(cross(vec3(0.,1.,0.),light));
  vec3 wp=local_pos+offset;
  gl_Position=vec4(dot(wp,side)/22.,dot(wp,cross(light,side))/22.,-dot(wp,light)/20.,1.);
 }else gl_Position=zoom>0.?vec4(uv/zoom,z/75.-1.,1.):vec4(uv/-zoom,z*.999-.15,z);
}`
function shader(name){
let code=fs.readFileSync((name=='after'?'enamel':dir+'before')+'.gdshader','utf8').replace(/#include "res:\/\/(.*?)"/g,(_,f)=>fs.readFileSync(f,'utf8')).replace(/shader_type spatial;|render_mode .*?;|void vertex\(\)[\s\S]*?\/\/ Resolve.*?\n| : [^;\n]*;| = vec3\(0\.\);/g,x=>x.startsWith(' :')||x.startsWith(' =')?';':'').replaceAll('varying vec3','in vec3').replace('void fragment()', 'void surface_pass()');
return `#version 300 es
precision highp float;
precision highp sampler2D;
#define PI 3.14159265
#define TAU 6.2831853
uniform vec3 eye,look,offset;
uniform sampler2D groundTexture;uniform sampler2D soilTexture;uniform sampler2D shadows;
uniform float zoom,course;uniform bool shadowPass;
const float TIME=4.;
mat4 VIEW_MATRIX=mat4(1.),INV_VIEW_MATRIX=mat4(1.),MODEL_MATRIX=mat4(1.);
in vec3 VERTEX;in vec4 COLOR;in vec2 UV2;
in vec2 UV;
vec3 VIEW,NORMAL,ALBEDO,EMISSION;
float ROUGHNESS,SPECULAR,METALLIC;
out vec4 color;
${code}
void main(){
 VIEW=zoom>0.?-look:normalize(-VERTEX);
 MODEL_MATRIX[3].xyz=offset;
 NORMAL=normalize(axis);
 if(shadowPass){
  if(COLOR.a<-.5 && (local_pos.y>course || UV.x< -1.5))discard;
  color=vec4(1.);return;
 }
 vec3 wp=local_pos+offset;
 if(COLOR.a>4.){color=vec4(sky_light(normalize(VERTEX),0.),1.);return;}
 if(COLOR.a>2.){
 vec2 xz=wp.xz;
 float scatter=texture(noise_map,xz*.17).r;
 float road=smoothstep(.65,1.6,abs(xz.x)+scatter*.84-.49);
 float yard=smoothstep(2.1,3.6,max(abs(xz.x),abs(xz.y))+.54*scatter);
 ALBEDO=mix(texture(soilTexture,xz*.36).rgb,texture(groundTexture,xz*.41).rgb,road*yard);
 ALBEDO*=.43+.58*scatter;
 float patchiness=texture(noise_map,xz*.034).r;
 ALBEDO=mix(ALBEDO,texture(groundTexture,xz*.18).rgb*vec3(.52,.62,.41),smoothstep(.32,.66,patchiness+.22*scatter)*yard*road);
 for(int j=0;j<3;j++){
 vec2 building=vec2[3](vec2(-6,-5),vec2(8,0),vec2(3,-9))[j];
 vec2 gap=abs(xz-building);
 ALBEDO*=.43+.57*smoothstep(1.7,2.99,max(gap.x,gap.y));
 }
 ALBEDO*=.52+.48*smoothstep(1.83,2.57,max(abs(xz.x),abs(xz.y)*1.18));
 EMISSION=vec3(0.); METALLIC=0.; ROUGHNESS=.94;
 }else if(COLOR.a<-.5){
 vec3 site=local_pos;vec3 face_axis=axis;float AO;METALLIC=0.;
 
 vec3 n=abs(face_axis);
 vec2 plane=n.y>max(n.x,n.z)?site.xz:(n.x>n.z?site.zy:site.xy);
 vec2 uv=plane*vec2(1.,-1.);
 float grain=texture(noise_map,uv*vec2(.42,1.49)).r;
 float dust=texture(noise_map,uv*3.9).r;
 float top=course+.062*(grain-.5);
 if(site.y>top || UV.x< -1.5) discard;
 vec3 pigment=COLOR.rgb;
 bool wood=(-COLOR.a-1.)>.55 && (-COLOR.a-1.)<.635;
 bool slate=(-COLOR.a-1.)>=.635 && (-COLOR.a-1.)<.69;
 bool masonry=(-COLOR.a-1.)>.37 && (-COLOR.a-1.)<.43;
 vec2 coord=uv*.29;
 vec2 bump=vec2(0.);
 if(masonry || slate){
  if(slate) coord=vec2(n.x>n.z?site.z:site.x,-site.y)*vec2(.6,.8);
  vec3 relief=texture(blocks_nor_gl,coord).rgb;
  vec3 rock=texture(blocks_diff,coord).rgb;
  pigment*=mix(.58,1.05,smoothstep(.01,.33,relief.b))*(.31+rock*1.62);
  bump=relief.rg*2.-1.;
 }else if(wood){
  coord=(site.y>1.9?uv.yx:uv)*vec2(.39,.27);
  pigment*=.53+1.96*texture(planks_diff,coord).rgb;
  bump=texture(planks_nor_gl,coord).rg*2.-1.;
 }
 vec3 u=cross(dFdy(VERTEX),NORMAL);
 vec3 v=cross(NORMAL,dFdx(VERTEX));
 vec3 t=u*dFdx(coord.x)+v*dFdy(coord.x);
 vec3 b=u*dFdx(coord.y)+v*dFdy(coord.y);
 NORMAL=normalize(NORMAL+(t*bump.x-b*bump.y)*.72*inversesqrt(max(1.e-12,max(dot(t,t),dot(b,b)))));
 if((-COLOR.a-1.)>.91) pigment=vec3(.108,.092,.078);
 pigment=mix(pigment,vec3(.73,.595,.417),.33*(1.-smoothstep(.0,.105,top-site.y)));
 float openness=(1.-.73*UV2.x)*mix(.55,1.,smoothstep(.0,.81,site.y+.34*(dust-.5)));
 ALBEDO=pigment*openness*(.71+.33*grain+.23*dust);
 ROUGHNESS=.82+.12*dust;
 AO=openness;
 EMISSION=ALBEDO*.14;
}

 else surface_pass();
 vec3 sun=normalize(vec3(-.67,.485,.562));
 vec3 side=normalize(cross(vec3(0.,1.,0.),sun));
 vec3 at=wp+.014*normalize(axis);
 vec2 sc=vec2(dot(at,side),dot(at,cross(sun,side)))/44.+.5;
 float cover=0.;
 for(int x=-2;x<=2;x++)for(int y=-2;y<=2;y++){
  cover+=step(.49983-dot(at,sun)/40.,texture(shadows,sc+vec2(x,y)/1840.).r)*.04;
 }
 cover=mix(1.,cover,smoothstep(.003,.12,min(min(sc.x,sc.y),1.-max(sc.x,sc.y))));
 float diffuse=max(0.,dot(sun,NORMAL));
 vec3 c=ALBEDO*(vec3(.43,.49,.57)+vec3(.13)*NORMAL.y+vec3(1.07,.91,.73)*diffuse*cover)+EMISSION;
 c+=vec3(1.,.92,.8)*pow(max(0.,dot(NORMAL,normalize(VIEW+sun))),mix(78.,16.,ROUGHNESS))*cover*(.032+METALLIC*.25);
 c=mix(c,vec3(.77,.83,.88),smoothstep(13.,85.,length(VERTEX)));
 c=clamp(c,0.,1.);
 color=vec4(c,1.);
}`
}
(async()=>{
 let b=await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-background-networking']});
 try{
 let page=await b.newPage();
 await page.route('**/*',route=>{let key=new URL(route.request().url()).pathname.slice(1);let f=(/^after[0-3]$/.test(key)?dir:'.tmp/buildings/')+key+'.bin';return route.fulfill(key==''?{contentType:'text/html',body:'<canvas width=1280 height=720></canvas>'}:{body:fs.readFileSync(fs.existsSync(f)?f:'.tmp/water/'+key+'.bin')})});
 await page.goto('http://localhost/');
 for(let name of process.argv.slice(2)){
 const shots=await page.evaluate(async ({code,vs,name})=>{
 let canvas=document.querySelector('canvas'),g=canvas.getContext('webgl2',{preserveDrawingBuffer:true});
 g.getExtension('OES_texture_float_linear');g.getExtension('EXT_color_buffer_float');
 let prog=g.createProgram();
 function stage(type,s){let sh=g.createShader(type);g.shaderSource(sh,s);g.compileShader(sh);if(!g.getShaderParameter(sh,g.COMPILE_STATUS))throw Error(g.getShaderInfoLog(sh));g.attachShader(prog,sh)}
 stage(g.VERTEX_SHADER,vs);
 stage(g.FRAGMENT_SHADER,code);g.linkProgram(prog);if(!g.getProgramParameter(prog,g.LINK_STATUS))throw Error(g.getProgramInfoLog(prog));g.useProgram(prog);
 const loc=n=>g.getUniformLocation(prog,n);
 g.uniform1i(loc('chop'),1);g.uniform2f(loc('map_extent'),1152,840);g.uniform2f(loc('city_offset'),-327,240);
 let i=0;
 for(let [,key] of code.matchAll(/uniform sampler2D (\w+);/g)){
 if(key=='shadows')continue;
 let file=({groundTexture:'turf_diff',soilTexture:'soil_diff',portraits:'noise_map',wardrobe:'noise_map',veterans:'noise_map',court:'noise_map',vault:'sky',seabed:'soil_diff',swell_map:'swell'})[key]||key;
 let buf=await (await fetch('/'+file)).arrayBuffer();
 let [w,h]=({blocks_diff:[2048,2048],sky:[2048,1024],skyline:[6144,576],watershed:[2304,1680],sward:[2048,2048],noise_map:[512,512],trails:[1152,840]})[file]||[1024,1024];
 g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,g.createTexture());g.uniform1i(loc(key),i++);
 let hdr=file=='sky';
 g.texImage2D(g.TEXTURE_2D,0,hdr?g.RGBA32F:g.RGBA,w,h,0,g.RGBA,hdr?g.FLOAT:g.UNSIGNED_BYTE,hdr?new Float32Array(buf):new Uint8Array(buf));
 g.generateMipmap(g.TEXTURE_2D);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);
 if(['watershed','trails'].includes(key))for(let k of [g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE);
 if(g.getError())throw Error(key);
 }
 const mesh={};
 for(let key of [0,1,2,3,4,'stable','academy','farm','curtain']){
 let data;
 if(key!==4)data=new Float32Array(await(await fetch('/'+name+key)).arrayBuffer());
 else{
 let v=[];
 let corners=[[-1,-1],[1,-1],[1,1],[-1,-1],[1,1],[-1,1]];
 for(let [x,z] of corners)v.push(88*x,-.002,88*z,0,1,0,1,1,1,3,0,0,0,0);
 for(let [x,y] of corners)v.push(960*x,400*y,-103,0,0,1,1,1,1,6,0,0,0,0);
 data=new Float32Array(v)
 }
 let vao=g.createVertexArray();g.bindVertexArray(vao);g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,data,g.STATIC_DRAW);
 [3,3,4,2,2].forEach((n,i)=>{g.enableVertexAttribArray(i);g.vertexAttribPointer(i,n,g.FLOAT,false,56,[0,12,24,40,48][i])});
 mesh[key]=[vao,data.length/14]
 }
 g.enable(g.DEPTH_TEST);g.clearColor(.155,.189,.205,1);
 let fb=g.createFramebuffer();g.bindFramebuffer(g.FRAMEBUFFER,fb);
 let tex=g.createTexture();g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,tex);
 g.texImage2D(g.TEXTURE_2D,0,g.DEPTH_COMPONENT24,2048,2048,0,g.DEPTH_COMPONENT,g.UNSIGNED_INT,null);
 g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.NEAREST);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MAG_FILTER,g.NEAREST);
 g.framebufferTexture2D(g.FRAMEBUFFER,g.DEPTH_ATTACHMENT,g.TEXTURE_2D,tex,0);g.drawBuffers([g.NONE]);g.readBuffer(g.NONE);
 g.uniform1i(loc('shadows'),i);
 function draw(items,target,d,a,p,z){
 g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);
 let back=[Math.sin(a)*Math.cos(p),Math.sin(p),Math.cos(a)*Math.cos(p)];
 g.uniform3fv(loc('eye'),back.map((v,i)=>v*d+target[i]));
 g.uniform3fv(loc('look'),back.map(v=>-v));g.uniform3f(loc('right'),Math.cos(a),0,-Math.sin(a));
 g.uniform3f(loc('up'),-Math.sin(a)*Math.sin(p),Math.cos(p),-Math.cos(a)*Math.sin(p));g.uniform1f(loc('zoom'),z);
 for(let pass of [true,false]){
 g.uniform1i(loc('shadowPass'),+pass);g.bindFramebuffer(g.FRAMEBUFFER,pass?fb:null);g.bindTexture(g.TEXTURE_2D,pass?null:tex);
 g.viewport(0,0,pass?2048:canvas.width,pass?2048:canvas.height);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);
 for(let [key,x=0,y=0,k=0] of items){
 g.uniform1f(loc('course'),[1.45,2.9,4.785,20,20][key]||20);
  let [vao,count]=mesh[key];g.bindVertexArray(vao);
  g.uniform3f(loc('offset'),x,y,k);g.drawArrays(g.TRIANGLES,0,count);
 }
 } if(g.getError())throw Error('render');return canvas.toDataURL()
 }
 return [0,1,2,3].map(k=>draw([[k],[4],['stable',-6,0,-5],['academy',8,0,0],['farm',3,0,-9],['curtain',11,0,-9]],[0,2.37,0],12.6,-.56,.54,-.354))
 },{code:shader(name),vs,name});
 shots.forEach((s,i)=>fs.writeFileSync('.tmp/opt/'+name+i+'.png',Buffer.from(s.split(',')[1],'base64')))
 }
 }finally{await b.close()}
})()
