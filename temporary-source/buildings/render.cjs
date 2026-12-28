const fs=require('fs'),{chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const dir='.tmp/buildings/';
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
uniform float zoom;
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
 gl_Position=zoom>0.?vec4(uv/zoom,z/75.-1.,1.):vec4(uv/-zoom,z*.999-.15,z);
}`
function shader(name){
let code=fs.readFileSync((name=='after'?'enamel':dir+'before')+'.gdshader','utf8').replace(/#include "res:\/\/(.*?)"/g,(_,f)=>fs.readFileSync(f,'utf8')).replace(/shader_type spatial;|render_mode .*?;|void vertex\(\)[\s\S]*?\/\/ Resolve.*?\n| : [^;\n]*;| = vec3\(0\.\);/g,x=>x.startsWith(' :')||x.startsWith(' =')?';':'').replaceAll('varying vec3','in vec3').replace('void fragment()', 'void surface_pass()');
return `#version 300 es
precision highp float;
precision highp sampler2D;
#define PI 3.14159265
#define TAU 6.2831853
uniform vec3 look,offset;
uniform float zoom;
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
 surface_pass();
 vec3 sun=normalize(vec3(-.67,.485,.562));
 if(local_pos.y<-.001)discard;vec3 c=ALBEDO*(vec3(.44,.48,.53)+vec3(.76,.67,.60)*max(0.,dot(sun,NORMAL)))+EMISSION;
 color=vec4(c,1.);
}`
}
(async()=>{
 let b=await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-background-networking']});
 try{
 let page=await b.newPage();
 await page.route('**/*',route=>{let key=new URL(route.request().url()).pathname.slice(1);let f=dir+key+'.bin';return route.fulfill(key==''?{contentType:'text/html',body:'<canvas width=1280 height=720></canvas>'}:{body:fs.readFileSync(fs.existsSync(f)?f:'.tmp/water/'+key+'.bin')})});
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
 let file=({portraits:'noise_map',wardrobe:'noise_map',veterans:'noise_map',court:'noise_map',vault:'sky',seabed:'soil_diff',swell_map:'swell'})[key]||key;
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
 for(let key of ['armory','academy','stable','palace','tower','farm','curtain']){
 let data=new Float32Array(await(await fetch('/'+name+key)).arrayBuffer());
 let vao=g.createVertexArray();g.bindVertexArray(vao);g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,data,g.STATIC_DRAW);
 [3,3,4,2,2].forEach((n,i)=>{g.enableVertexAttribArray(i);g.vertexAttribPointer(i,n,g.FLOAT,false,56,[0,12,24,40,48][i])});
 mesh[key]=[vao,data.length/14]
 }
 g.enable(g.DEPTH_TEST);g.clearColor(.155,.189,.205,1);
 function draw(items,target,d,a,p,z){
 g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);
 let back=[Math.sin(a)*Math.cos(p),Math.sin(p),Math.cos(a)*Math.cos(p)];
 g.uniform3fv(loc('eye'),back.map((v,i)=>v*d+target[i]));
 g.uniform3fv(loc('look'),back.map(v=>-v));g.uniform3f(loc('right'),Math.cos(a),0,-Math.sin(a));
 g.uniform3f(loc('up'),-Math.sin(a)*Math.sin(p),Math.cos(p),-Math.cos(a)*Math.sin(p));g.uniform1f(loc('zoom'),z);
 for(let [key,x=0,y=0,k=0] of items){
  let [vao,count]=mesh[key];g.bindVertexArray(vao);
  g.uniform3f(loc('offset'),x,y,k);g.drawArrays(g.TRIANGLES,0,count);
 }
 if(g.getError())throw Error('render');return canvas.toDataURL()
 }
 let row=[['stable',-5.5],['armory'],['academy',5.5]];
 return [
 draw([['stable']],[0,2.52,0],6.2,-.44,-.145,-.67),
 draw(row,[0,2.21,0],16.,-.2,.646,-.424),
 draw([...row,['palace',-3.4,0,-8],['tower',2.7,0,-7],['farm',5.4,0,5.],['curtain',5.9,0,-11],['curtain',-.1,0,-11]],[0,2.4,-3],48,0,.932,13.8),
 draw([['palace']],[0,5.68,0],12.2,-.38,-.34,-.738),
 draw([['academy']],[0,2.67,0],6.,-.57,-.17,-.62),
 draw([['armory']],[0,2.42,0],5.8,-.46,-.14,-.64),
 draw([['farm']],[0,1.,0],6.2,-.42,.5,-.53)
 ]
 },{code:shader(name),vs,name});
 shots.forEach((s,i)=>fs.writeFileSync(dir+name+i+'.png',Buffer.from(s.split(',')[1],'base64')))
 }
 }finally{await b.close()}
})()
